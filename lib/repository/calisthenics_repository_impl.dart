import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:resolve/model/calisthenics_program.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/repository/calisthenics_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Firestore layout:
/// - `calisthenics_programs/{id}` — shared catalog (seeded on first read).
/// - `users/{uid}/calisthenics_programs/{id}` — programs the signed-in
///   user created themselves (`isCustom == true`).
/// - `calisthenics_logs/{id}` — logged sessions (`userId` stamped), the
///   raw input for volume tracking and progressive overload.
///
/// Favorites / started IDs / session logs are also kept in
/// SharedPreferences so the module works fully offline; the bundled
/// [_seedPrograms] catalog is the offline fallback for the catalog itself
/// (same pattern as HomeWorkout/HIIT).
class CalisthenicsRepositoryImpl implements CalisthenicsRepository {
  static const String _collection = 'calisthenics_programs';
  static const String _logsCollection = 'calisthenics_logs';
  static const String _favoritesKey = 'resolve_calisthenics_favorites';
  static const String _startedKey = 'resolve_calisthenics_started';
  static const String _logsKey = 'resolve_calisthenics_logs';
  static const String _customKey = 'resolve_calisthenics_custom_programs';

  final FirebaseFirestore? _customFirestore;
  final bool _useFirestore;

  CalisthenicsRepositoryImpl({
    FirebaseFirestore? firestore,
    this._useFirestore = true,
  }) : _customFirestore = firestore;

  FirebaseFirestore? get _db {
    if (!_useFirestore) return null;
    if (_customFirestore != null) return _customFirestore;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseFirestore.instance;
  }

  String? get _uid {
    if (Firebase.apps.isEmpty) return null;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>>? get _customCollection {
    final db = _db;
    final uid = _uid;
    if (db == null || uid == null) return null;
    return db.collection('users').doc(uid).collection(_collection);
  }

  // ------------------------------------------------------------------
  // Catalog
  // ------------------------------------------------------------------
  @override
  Future<List<CalisthenicsProgram>> fetchAll() async {
    final List<CalisthenicsProgram> catalog = await _fetchCatalog().catchError(
      (_) => <CalisthenicsProgram>[],
    );
    final List<CalisthenicsProgram> custom = await _fetchCustom().catchError(
      (_) => <CalisthenicsProgram>[],
    );

    final byId = <String, CalisthenicsProgram>{};
    for (final p in catalog) {
      if (p.week.isNotEmpty) byId[p.id] = p;
    }
    for (final p in custom) {
      if (p.week.isNotEmpty) byId[p.id] = p;
    }
    if (byId.isEmpty) {
      return List<CalisthenicsProgram>.unmodifiable(_seedPrograms);
    }
    final merged = byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
    return List<CalisthenicsProgram>.unmodifiable(merged);
  }

  Future<List<CalisthenicsProgram>> _fetchCatalog() async {
    final db = _db;
    if (db == null) return _seedPrograms;
    try {
      await seedIfEmpty();
      final snapshot = await db.collection(_collection).get();
      final List<CalisthenicsProgram> remote = [];
      for (final doc in snapshot.docs) {
        try {
          final parsed = CalisthenicsProgram.fromMap(doc.id, doc.data());
          if (parsed.week.isNotEmpty) remote.add(parsed);
        } catch (_) {
          // Skip malformed documents instead of failing the whole list.
        }
      }
      return remote.isNotEmpty ? remote : _seedPrograms;
    } catch (_) {
      return _seedPrograms;
    }
  }

  Future<List<CalisthenicsProgram>> _fetchCustom() async {
    final List<CalisthenicsProgram> results = [];

    // Local cache first (works signed-out / offline).
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_customKey);
      if (raw != null && raw.trim().isNotEmpty) {
        final decoded = json.decode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              try {
                results.add(
                  CalisthenicsProgram.fromMap(
                    (item['_id'] as String?) ?? '',
                    Map<String, dynamic>.from(item),
                  ),
                );
              } catch (_) {
                // Skip malformed cached programs.
              }
            }
          }
        }
      }
    } catch (_) {
      // No local cache available.
    }
    if (results.isNotEmpty) return results;

    final col = _customCollection;
    final db = _db;
    if (col == null || db == null) return results;
    try {
      final snapshot = await col.get();
      for (final doc in snapshot.docs) {
        try {
          final parsed = CalisthenicsProgram.fromMap(doc.id, doc.data());
          if (parsed.week.isNotEmpty) results.add(parsed);
        } catch (_) {
          // Skip malformed documents.
        }
      }
    } catch (_) {
      // Offline: local cache above is the fallback.
    }
    return results;
  }

  @override
  Future<void> seedIfEmpty() async {
    final db = _db;
    if (db == null) return;

    final col = db.collection(_collection);
    final existing = await col.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final batch = db.batch();
    for (final program in _seedPrograms) {
      batch.set(col.doc(program.id), program.toMap());
    }
    await batch.commit();
  }

  @override
  Future<CalisthenicsProgram> createCustomProgram(
    CalisthenicsProgram program,
  ) async {
    final col = _customCollection;
    final String id;
    if (col != null) {
      id = col.doc().id;
    } else if (program.id.trim().isNotEmpty && !program.id.startsWith('cal_')) {
      id = program.id.trim();
    } else {
      id = 'cal_usr_${DateTime.now().millisecondsSinceEpoch}';
    }

    final saved = program.copyWith(id: id, isCustom: true, ownerId: _uid);

    // Local cache (offline / signed-out source of truth, like HIIT).
    final prefs = await SharedPreferences.getInstance();
    final existing = await _fetchCustom();
    final merged = [
      for (final p in existing)
        if (p.id != saved.id) p,
      saved,
    ];
    final payload = merged
        .map((p) => {...p.toMap(), '_id': p.id})
        .toList();
    await prefs.setString(_customKey, json.encode(payload));

    // Best-effort Firestore write to users/{uid}/calisthenics_programs.
    if (col != null) {
      try {
        await col.doc(saved.id).set(saved.toMap());
      } catch (_) {
        // Keep the locally cached copy if offline.
      }
    }
    return saved;
  }

  @override
  Future<void> deleteCustomProgram(String programId) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await _fetchCustom();
    final remaining = [
      for (final p in existing)
        if (p.id != programId) p,
    ];
    final payload = remaining
        .map((p) => {...p.toMap(), '_id': p.id})
        .toList();
    await prefs.setString(_customKey, json.encode(payload));

    final col = _customCollection;
    if (col != null) {
      try {
        await col.doc(programId).delete();
      } catch (_) {
        // Local delete already applied.
      }
    }
  }

  // ------------------------------------------------------------------
  // Favorites / started (local, same as HIIT/home)
  // ------------------------------------------------------------------
  Future<Set<String>> _loadIdSet(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.trim().isEmpty) return <String>{};
    final decoded = json.decode(raw);
    if (decoded is! List) return <String>{};
    return decoded.whereType<String>().toSet();
  }

  Future<void> _saveIdSet(String key, Set<String> ids, String what) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = ids.toList()..sort();
    final success = await prefs.setString(key, json.encode(sorted));
    if (!success) {
      throw Exception('Failed to save $what.');
    }
  }

  @override
  Future<Set<String>> loadFavoriteIds() => _loadIdSet(_favoritesKey);

  @override
  Future<void> saveFavoriteIds(Set<String> ids) =>
      _saveIdSet(_favoritesKey, ids, 'favorite calisthenics programs');

  @override
  Future<Set<String>> loadStartedIds() => _loadIdSet(_startedKey);

  @override
  Future<void> saveStartedIds(Set<String> ids) =>
      _saveIdSet(_startedKey, ids, 'started calisthenics programs');

  // ------------------------------------------------------------------
  // Session logs (volume + overload raw input)
  // ------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> _readLocalLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_logsKey);
    if (raw == null || raw.trim().isEmpty) return [];
    final decoded = json.decode(raw);
    if (decoded is! List) return [];
    return [
      for (final item in decoded)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  Future<void> _writeLocalLogs(List<Map<String, dynamic>> logs) async {
    final prefs = await SharedPreferences.getInstance();
    final capped = logs.length > 100 ? logs.sublist(0, 100) : logs;
    await prefs.setString(_logsKey, json.encode(capped));
  }

  @override
  Future<List<CalisthenicsSessionLog>> loadSessionLogs({
    String? programId,
  }) async {
    final byKey = <String, CalisthenicsSessionLog>{};

    String keyFor(CalisthenicsSessionLog log) {
      if (log.id.isNotEmpty) return 'id:${log.id}';
      final setCount = log.sets.length;
      final firstSet = log.sets.isEmpty ? '' : log.sets.first.exerciseId;
      return 'k:${log.programId}|${log.completedAt.toIso8601String()}|$setCount|$firstSet';
    }

    // Local cache first (offline source of truth).
    try {
      for (final raw in await _readLocalLogs()) {
        try {
          final parsed = CalisthenicsSessionLog.fromMap(raw);
          if (programId == null || parsed.programId == programId) {
            byKey[keyFor(parsed)] = parsed;
          }
        } catch (_) {
          // Skip malformed cached log.
        }
      }
    } catch (_) {
      // No local cache available.
    }

    // Best-effort Firestore read of this user's logs.
    final db = _db;
    final uid = _uid;
    if (db != null && uid != null) {
      try {
        var query = db
            .collection(_logsCollection)
            .where('userId', isEqualTo: uid);
        if (programId != null) {
          query = query.where('programId', isEqualTo: programId);
        }
        final snapshot = await query.get();
        for (final doc in snapshot.docs) {
          try {
            final parsed = CalisthenicsSessionLog.fromMap({
              ...doc.data(),
              '_id': doc.id,
            });
            byKey[keyFor(parsed)] = parsed;
          } catch (_) {
            // Skip malformed remote log.
          }
        }
      } catch (_) {
        // Offline: local logs above are the fallback.
      }
    }

    final logs = byKey.values.toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return List<CalisthenicsSessionLog>.unmodifiable(logs);
  }

  @override
  Future<CalisthenicsSessionLog> logSession(
    CalisthenicsSessionLog log,
  ) async {
    var saved = log;

    // 1) Local cache (works signed-out / offline).
    final local = await _readLocalLogs();
    local.insert(0, saved.toMap());
    await _writeLocalLogs(local);

    // Mark the program as started locally.
    final started = await loadStartedIds();
    if (saved.programId.isNotEmpty && !started.contains(saved.programId)) {
      started.add(saved.programId);
      await saveStartedIds(started);
    }

    // 2) Best-effort Firestore sync to calisthenics_logs.
    final db = _db;
    if (db != null) {
      try {
        final payload = {...saved.toMap(), 'userId': ?_uid};
        final ref = await db.collection(_logsCollection).add(payload);
        saved = saved.copyWith(id: ref.id);
      } catch (_) {
        // Keep the session in the local cache if offline.
      }
    }
    return saved;
  }

  // ------------------------------------------------------------------
  // Seed catalog (also exported to test_data/ for Firestore import)
  // ------------------------------------------------------------------
  static CalisthenicsLevel _lvl(
    String name,
    int sets,
    int minReps,
    int maxReps, {
    int holdSeconds = 0,
  }) {
    return CalisthenicsLevel(
      name: name,
      sets: sets,
      minReps: minReps,
      maxReps: maxReps,
      holdSeconds: holdSeconds,
    );
  }

  static CalisthenicsExercise _ex({
    required String id,
    required String name,
    required String category,
    required String muscle,
    required String cue,
    required String tempo,
    required int restSeconds,
    required List<CalisthenicsLevel> levels,
    bool isHold = false,
    int startLevelIndex = 0,
  }) {
    return CalisthenicsExercise(
      id: id,
      name: name,
      category: category,
      muscle: muscle,
      cue: cue,
      tempo: tempo,
      restSeconds: restSeconds,
      isHold: isHold,
      levels: levels,
      startLevelIndex: startLevelIndex,
    );
  }

  static CalisthenicsDay _day(
    int weekday,
    String title,
    List<CalisthenicsExercise> exercises,
  ) {
    return CalisthenicsDay(weekday: weekday, title: title, exercises: exercises);
  }

  static CalisthenicsDay _rest(int weekday, [String title = 'Rest & Mobility']) {
    return CalisthenicsDay(weekday: weekday, title: title, isRest: true);
  }

  static final List<CalisthenicsProgram> _seedPrograms = [
    // ---------------------------------------------------------------
    CalisthenicsProgram(
      id: 'cal_001',
      title: 'Beginner Foundations',
      subtitle: 'Your first six weeks of bodyweight strength.',
      description:
          'A full-body starter program. Three short sessions a week with push, squat, row and core basics, plus a simple rule: add reps each week, then move to the harder variation.',
      durationMinutes: 35,
      weeks: 6,
      focus: CalisthenicsFocus.fullBody,
      goal: CalisthenicsGoal.strength,
      level: FitnessLevel.beginner,
      equipment: const [],
      recoveryTip:
          'Leave one or two reps in the tank. Calisthenics rewards clean reps over grinding to failure.',
      progressionNote:
          'Add 2 reps per set each week. When every set hits the top of the range at RPE 8 or below, move up one level.',
      repsPerWeek: 2,
      week: [
        _day(1, 'Full Body A', [
          _ex(
            id: 'cal_ex_incline_pushup',
            name: 'Push-Up Progression',
            category: 'Push',
            muscle: 'Chest',
            cue: 'Body in one line. Lower chest to the surface, press the floor away.',
            tempo: '2-0-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Wall Push-Up', 3, 8, 12),
              _lvl('Incline Push-Up', 3, 8, 12),
              _lvl('Full Push-Up', 3, 5, 10),
              _lvl('Decline Push-Up', 3, 5, 8),
            ],
            startLevelIndex: 1,
          ),
          _ex(
            id: 'cal_ex_squat',
            name: 'Squat Progression',
            category: 'Legs',
            muscle: 'Quads',
            cue: 'Sit hips back and down, heels glued to the floor, knees track over toes.',
            tempo: '2-0-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Sit-to-Stand', 3, 8, 12),
              _lvl('Air Squat', 3, 10, 15),
              _lvl('Split Squat', 3, 8, 12),
            ],
            startLevelIndex: 1,
          ),
          _ex(
            id: 'cal_ex_table_row',
            name: 'Horizontal Row',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Heels on the floor, body straight. Pull your chest to the table edge.',
            tempo: '2-1-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Table Row (bent knees)', 3, 8, 12),
              _lvl('Table Row (straight legs)', 3, 8, 12),
            ],
            startLevelIndex: 0,
          ),
          _ex(
            id: 'cal_ex_plank',
            name: 'Forearm Plank',
            category: 'Core',
            muscle: 'Core',
            cue: 'Ribs down, glutes squeezed. Breathe steadily through the hold.',
            tempo: 'Hold',
            restSeconds: 45,
            isHold: true,
            levels: [
              _lvl('Knee Plank', 3, 0, 0, holdSeconds: 20),
              _lvl('Forearm Plank', 3, 0, 0, holdSeconds: 30),
              _lvl('Plank Shoulder Taps', 3, 0, 0, holdSeconds: 40),
            ],
          ),
        ]),
        _rest(2),
        _day(3, 'Full Body B', [
          _ex(
            id: 'cal_ex_incline_pushup',
            name: 'Push-Up Progression',
            category: 'Push',
            muscle: 'Chest',
            cue: 'Body in one line. Lower chest to the surface, press the floor away.',
            tempo: '2-0-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Wall Push-Up', 3, 8, 12),
              _lvl('Incline Push-Up', 3, 8, 12),
              _lvl('Full Push-Up', 3, 5, 10),
              _lvl('Decline Push-Up', 3, 5, 8),
            ],
            startLevelIndex: 1,
          ),
          _ex(
            id: 'cal_ex_glute_bridge',
            name: 'Glute Bridge',
            category: 'Legs',
            muscle: 'Glutes',
            cue: 'Drive through your heels and squeeze for one second at the top.',
            tempo: '1-1-2-0',
            restSeconds: 60,
            levels: [
              _lvl('Glute Bridge', 3, 10, 15),
              _lvl('Single-Leg Bridge', 3, 8, 12),
            ],
          ),
          _ex(
            id: 'cal_ex_dead_bug',
            name: 'Dead Bug',
            category: 'Core',
            muscle: 'Core',
            cue: 'Press your lower back flat into the floor as opposite arm and leg extend.',
            tempo: '2-1-2-0',
            restSeconds: 45,
            levels: [
              _lvl('Dead Bug (small range)', 3, 8, 12),
              _lvl('Dead Bug (full range)', 3, 10, 16),
            ],
          ),
        ]),
        _rest(4),
        _day(5, 'Full Body C', [
          _ex(
            id: 'cal_ex_squat',
            name: 'Squat Progression',
            category: 'Legs',
            muscle: 'Quads',
            cue: 'Sit hips back and down, heels glued to the floor, knees track over toes.',
            tempo: '2-0-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Sit-to-Stand', 3, 8, 12),
              _lvl('Air Squat', 3, 10, 15),
              _lvl('Split Squat', 3, 8, 12),
            ],
            startLevelIndex: 1,
          ),
          _ex(
            id: 'cal_ex_table_row',
            name: 'Horizontal Row',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Heels on the floor, body straight. Pull your chest to the table edge.',
            tempo: '2-1-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Table Row (bent knees)', 3, 8, 12),
              _lvl('Table Row (straight legs)', 3, 8, 12),
            ],
          ),
          _ex(
            id: 'cal_ex_plank',
            name: 'Forearm Plank',
            category: 'Core',
            muscle: 'Core',
            cue: 'Ribs down, glutes squeezed. Breathe steadily through the hold.',
            tempo: 'Hold',
            restSeconds: 45,
            isHold: true,
            levels: [
              _lvl('Knee Plank', 3, 0, 0, holdSeconds: 20),
              _lvl('Forearm Plank', 3, 0, 0, holdSeconds: 30),
              _lvl('Plank Shoulder Taps', 3, 0, 0, holdSeconds: 40),
            ],
          ),
        ]),
        _rest(6),
        _rest(7, 'Walk & Mobility'),
      ],
    ),

    // ---------------------------------------------------------------
    CalisthenicsProgram(
      id: 'cal_002',
      title: 'Push Strength Foundations',
      subtitle: 'Build a stronger, bigger push-up.',
      description:
          'Three push-focused days a week: horizontal press, overhead press and triceps. Volume climbs week to week until you own the hardest variation.',
      durationMinutes: 40,
      weeks: 8,
      focus: CalisthenicsFocus.push,
      goal: CalisthenicsGoal.muscleGain,
      level: FitnessLevel.beginner,
      equipment: const ['Chair or sturdy bench'],
      recoveryTip:
          'Push muscles need 48 hours. Alternate hard push days with pull/legs days.',
      progressionNote:
          'Top out a variation at RPE 8 or below, then level up. Track weekly push reps — aim to beat last week by 5–10%.',
      repsPerWeek: 2,
      week: [
        _day(1, 'Push A — Press', [
          _ex(
            id: 'cal_ex_pushup',
            name: 'Push-Up',
            category: 'Push',
            muscle: 'Chest',
            cue: 'Elbows about 45 degrees from your torso. Full range, every rep.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Incline Push-Up', 4, 8, 12),
              _lvl('Full Push-Up', 4, 6, 12),
              _lvl('Decline Push-Up', 4, 5, 10),
              _lvl('Archer Push-Up', 3, 6, 10),
            ],
          ),
          _ex(
            id: 'cal_ex_pike_pushup',
            name: 'Pike Push-Up',
            category: 'Push',
            muscle: 'Shoulders',
            cue: 'Hips high, head to the floor in front of your hands.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Elevated Pike Push-Up', 3, 6, 10),
              _lvl('Pike Push-Up', 3, 5, 10),
              _lvl('Feet-Elevated Pike Push-Up', 3, 5, 8),
            ],
          ),
          _ex(
            id: 'cal_ex_dip',
            name: 'Bench Dip',
            category: 'Push',
            muscle: 'Triceps',
            cue: 'Back close to the bench, chest tall, shoulders away from your ears.',
            tempo: '2-0-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Bench Dip (knees bent)', 3, 8, 12),
              _lvl('Bench Dip (legs straight)', 3, 8, 12),
              _lvl('Bench Dip (feet elevated)', 3, 6, 10),
            ],
          ),
        ]),
        _rest(2),
        _day(3, 'Push B — Shoulders', [
          _ex(
            id: 'cal_ex_pike_pushup',
            name: 'Pike Push-Up',
            category: 'Push',
            muscle: 'Shoulders',
            cue: 'Hips high, head to the floor in front of your hands.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Elevated Pike Push-Up', 3, 6, 10),
              _lvl('Pike Push-Up', 3, 5, 10),
              _lvl('Feet-Elevated Pike Push-Up', 3, 5, 8),
            ],
          ),
          _ex(
            id: 'cal_ex_pushup',
            name: 'Push-Up',
            category: 'Push',
            muscle: 'Chest',
            cue: 'Elbows about 45 degrees from your torso. Full range, every rep.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Incline Push-Up', 4, 8, 12),
              _lvl('Full Push-Up', 4, 6, 12),
              _lvl('Decline Push-Up', 4, 5, 10),
              _lvl('Archer Push-Up', 3, 6, 10),
            ],
          ),
          _ex(
            id: 'cal_ex_diamond_pushup',
            name: 'Diamond Push-Up',
            category: 'Push',
            muscle: 'Triceps',
            cue: 'Thumbs and index fingers form a diamond under your sternum.',
            tempo: '2-0-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Close-Grip Push-Up', 3, 6, 10),
              _lvl('Diamond Push-Up', 3, 5, 10),
            ],
          ),
        ]),
        _rest(4),
        _day(5, 'Push C — Volume', [
          _ex(
            id: 'cal_ex_pushup',
            name: 'Push-Up',
            category: 'Push',
            muscle: 'Chest',
            cue: 'Elbows about 45 degrees from your torso. Full range, every rep.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Incline Push-Up', 4, 8, 12),
              _lvl('Full Push-Up', 4, 6, 12),
              _lvl('Decline Push-Up', 4, 5, 10),
              _lvl('Archer Push-Up', 3, 6, 10),
            ],
          ),
          _ex(
            id: 'cal_ex_dip',
            name: 'Bench Dip',
            category: 'Push',
            muscle: 'Triceps',
            cue: 'Back close to the bench, chest tall, shoulders away from your ears.',
            tempo: '2-0-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Bench Dip (knees bent)', 3, 8, 12),
              _lvl('Bench Dip (legs straight)', 3, 8, 12),
              _lvl('Bench Dip (feet elevated)', 3, 6, 10),
            ],
          ),
          _ex(
            id: 'cal_ex_wall_handstand',
            name: 'Wall Handstand Hold',
            category: 'Push',
            muscle: 'Shoulders',
            cue: 'Kick up gently, stack wrists under shoulders, look at the floor.',
            tempo: 'Hold',
            restSeconds: 90,
            isHold: true,
            levels: [
              _lvl('Wall Plank Lean', 3, 0, 0, holdSeconds: 20),
              _lvl('Wall Handstand Hold', 3, 0, 0, holdSeconds: 30),
              _lvl('Wall Handstand Shoulder Taps', 3, 0, 0, holdSeconds: 30),
            ],
          ),
        ]),
        _rest(6),
        _rest(7),
      ],
    ),

    // ---------------------------------------------------------------
    CalisthenicsProgram(
      id: 'cal_003',
      title: 'Pull & Posture',
      subtitle: 'Rows, hangs and your first pull-up.',
      description:
          'Build the pulling strength most push-heavy routines miss: dead hangs, scapular pulls, rows and negatives marching toward your first strict pull-up.',
      durationMinutes: 40,
      weeks: 8,
      focus: CalisthenicsFocus.pull,
      goal: CalisthenicsGoal.strength,
      level: FitnessLevel.intermediate,
      equipment: const ['Pull-up bar or sturdy doorframe', 'Table for rows'],
      recoveryTip:
          'Grip fatigues fast. Rest fully between pull sets and shake out your hands.',
      progressionNote:
          'Add reps to rows weekly. For pull-ups: negatives first (5s down), then half reps, then full reps.',
      repsPerWeek: 2,
      week: [
        _day(1, 'Pull A — Rows', [
          _ex(
            id: 'cal_ex_row',
            name: 'Australian Row',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Body straight like a plank. Pull the bar/table to your lower chest.',
            tempo: '2-1-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Table Row (bent knees)', 4, 8, 12),
              _lvl('Table Row (straight legs)', 4, 8, 12),
              _lvl('Feet-Elevated Row', 3, 6, 10),
            ],
          ),
          _ex(
            id: 'cal_ex_dead_hang',
            name: 'Dead Hang',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Hang fully relaxed, then gently engage lats without shrugging.',
            tempo: 'Hold',
            restSeconds: 60,
            isHold: true,
            levels: [
              _lvl('Dead Hang', 3, 0, 0, holdSeconds: 20),
              _lvl('Dead Hang', 3, 0, 0, holdSeconds: 40),
              _lvl('Scapular Pulls', 3, 5, 8),
            ],
          ),
        ]),
        _rest(2),
        _day(3, 'Pull B — Negatives', [
          _ex(
            id: 'cal_ex_pullup',
            name: 'Pull-Up Progression',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Jump or step to the top, lower for a slow count of five.',
            tempo: '5-0-1-0',
            restSeconds: 120,
            levels: [
              _lvl('Scapular Pulls', 3, 5, 8),
              _lvl('Negative Pull-Up', 3, 3, 5),
              _lvl('Half-Range Pull-Up', 3, 3, 5),
              _lvl('Full Pull-Up', 3, 2, 6),
            ],
          ),
          _ex(
            id: 'cal_ex_row',
            name: 'Australian Row',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Body straight like a plank. Pull the bar/table to your lower chest.',
            tempo: '2-1-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Table Row (bent knees)', 4, 8, 12),
              _lvl('Table Row (straight legs)', 4, 8, 12),
              _lvl('Feet-Elevated Row', 3, 6, 10),
            ],
          ),
        ]),
        _rest(4),
        _day(5, 'Pull C — Volume', [
          _ex(
            id: 'cal_ex_pullup',
            name: 'Pull-Up Progression',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Jump or step to the top, lower for a slow count of five.',
            tempo: '5-0-1-0',
            restSeconds: 120,
            levels: [
              _lvl('Scapular Pulls', 3, 5, 8),
              _lvl('Negative Pull-Up', 3, 3, 5),
              _lvl('Half-Range Pull-Up', 3, 3, 5),
              _lvl('Full Pull-Up', 3, 2, 6),
            ],
          ),
          _ex(
            id: 'cal_ex_dead_hang',
            name: 'Dead Hang',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Hang fully relaxed, then gently engage lats without shrugging.',
            tempo: 'Hold',
            restSeconds: 60,
            isHold: true,
            levels: [
              _lvl('Dead Hang', 3, 0, 0, holdSeconds: 20),
              _lvl('Dead Hang', 3, 0, 0, holdSeconds: 40),
              _lvl('Scapular Pulls', 3, 5, 8),
            ],
          ),
        ]),
        _rest(6),
        _rest(7),
      ],
    ),

    // ---------------------------------------------------------------
    CalisthenicsProgram(
      id: 'cal_004',
      title: 'Legs & Balance',
      subtitle: 'Strong quads, glutes and single-leg control.',
      description:
          'Two leg days and one balance day a week: squats, split squats, hinges and single-leg work that builds strength without any weights.',
      durationMinutes: 40,
      weeks: 6,
      focus: CalisthenicsFocus.legs,
      goal: CalisthenicsGoal.muscleGain,
      level: FitnessLevel.beginner,
      equipment: const ['Chair or low step'],
      recoveryTip:
          'Walk for 5–10 minutes after leg day to flush out soreness.',
      progressionNote:
          'Add 2 reps per set weekly. Switch to the harder single-leg variation when form stays perfect at top reps.',
      repsPerWeek: 2,
      week: [
        _day(1, 'Legs A — Squat', [
          _ex(
            id: 'cal_ex_squat',
            name: 'Squat Progression',
            category: 'Legs',
            muscle: 'Quads',
            cue: 'Chest tall, knees track over toes, stand through the whole foot.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Sit-to-Stand', 3, 8, 12),
              _lvl('Air Squat', 3, 12, 20),
              _lvl('Tempo Squat (3s down)', 3, 10, 15),
            ],
          ),
          _ex(
            id: 'cal_ex_split_squat',
            name: 'Split Squat',
            category: 'Legs',
            muscle: 'Quads',
            cue: 'Long stance, torso tall, drop straight down.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Split Squat (supported)', 3, 8, 12),
              _lvl('Bulgarian Split Squat', 3, 8, 12),
            ],
          ),
          _ex(
            id: 'cal_ex_calf_raise',
            name: 'Calf Raises',
            category: 'Legs',
            muscle: 'Calves',
            cue: 'Full stretch at the bottom, pause at the top.',
            tempo: '2-1-2-0',
            restSeconds: 60,
            levels: [
              _lvl('Two-Leg Calf Raise', 3, 12, 20),
              _lvl('Single-Leg Calf Raise', 3, 10, 15),
            ],
          ),
        ]),
        _rest(2),
        _day(3, 'Balance & Hinge', [
          _ex(
            id: 'cal_ex_sl_rdl',
            name: 'Single-Leg Romanian Deadlift',
            category: 'Legs',
            muscle: 'Glutes',
            cue: 'Hinge from the hips, reach back leg long, keep hips square.',
            tempo: '2-0-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Supported SL RDL', 3, 8, 12),
              _lvl('Single-Leg RDL', 3, 8, 12),
            ],
          ),
          _ex(
            id: 'cal_ex_glute_bridge',
            name: 'Glute Bridge',
            category: 'Legs',
            muscle: 'Glutes',
            cue: 'Drive through your heels and squeeze for one second at the top.',
            tempo: '1-1-2-0',
            restSeconds: 60,
            levels: [
              _lvl('Glute Bridge', 3, 12, 20),
              _lvl('Single-Leg Bridge', 3, 8, 12),
            ],
          ),
          _ex(
            id: 'cal_ex_wall_sit',
            name: 'Wall Sit',
            category: 'Legs',
            muscle: 'Quads',
            cue: 'Thighs parallel to the floor, back flat on the wall.',
            tempo: 'Hold',
            restSeconds: 60,
            isHold: true,
            levels: [
              _lvl('Wall Sit', 3, 0, 0, holdSeconds: 30),
              _lvl('Wall Sit + Calf Raises', 3, 0, 0, holdSeconds: 40),
            ],
          ),
        ]),
        _rest(4),
        _day(5, 'Legs B — Volume', [
          _ex(
            id: 'cal_ex_squat',
            name: 'Squat Progression',
            category: 'Legs',
            muscle: 'Quads',
            cue: 'Chest tall, knees track over toes, stand through the whole foot.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Sit-to-Stand', 3, 8, 12),
              _lvl('Air Squat', 3, 12, 20),
              _lvl('Tempo Squat (3s down)', 3, 10, 15),
            ],
          ),
          _ex(
            id: 'cal_ex_split_squat',
            name: 'Split Squat',
            category: 'Legs',
            muscle: 'Quads',
            cue: 'Long stance, torso tall, drop straight down.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Split Squat (supported)', 3, 8, 12),
              _lvl('Bulgarian Split Squat', 3, 8, 12),
            ],
          ),
          _ex(
            id: 'cal_ex_sl_rdl',
            name: 'Single-Leg Romanian Deadlift',
            category: 'Legs',
            muscle: 'Glutes',
            cue: 'Hinge from the hips, reach back leg long, keep hips square.',
            tempo: '2-0-1-0',
            restSeconds: 60,
            levels: [
              _lvl('Supported SL RDL', 3, 8, 12),
              _lvl('Single-Leg RDL', 3, 8, 12),
            ],
          ),
        ]),
        _rest(6),
        _rest(7),
      ],
    ),

    // ---------------------------------------------------------------
    CalisthenicsProgram(
      id: 'cal_005',
      title: 'Core Control',
      subtitle: 'Anti-extension, anti-rotation, real midline strength.',
      description:
          'Three core days a week built on dead bugs, planks, hollow holds and carries of tension — no endless crunches, just control that transfers everywhere.',
      durationMinutes: 25,
      weeks: 6,
      focus: CalisthenicsFocus.core,
      goal: CalisthenicsGoal.endurance,
      level: FitnessLevel.beginner,
      equipment: const [],
      recoveryTip:
          'Breathe behind the brace. If you cannot breathe, the brace is too hard for this level.',
      progressionNote:
          'Add seconds to holds and reps to dead bugs weekly. Level up when every set is solid at RPE 8 or below.',
      repsPerWeek: 2,
      week: [
        _day(1, 'Core A — Stability', [
          _ex(
            id: 'cal_ex_dead_bug',
            name: 'Dead Bug',
            category: 'Core',
            muscle: 'Core',
            cue: 'Exhale fully as opposite arm and leg reach long.',
            tempo: '2-1-2-0',
            restSeconds: 45,
            levels: [
              _lvl('Dead Bug (small range)', 3, 8, 12),
              _lvl('Dead Bug (full range)', 3, 10, 16),
            ],
          ),
          _ex(
            id: 'cal_ex_plank',
            name: 'Forearm Plank',
            category: 'Core',
            muscle: 'Core',
            cue: 'Push the floor away, ribs down, glutes on.',
            tempo: 'Hold',
            restSeconds: 45,
            isHold: true,
            levels: [
              _lvl('Knee Plank', 3, 0, 0, holdSeconds: 20),
              _lvl('Forearm Plank', 3, 0, 0, holdSeconds: 30),
              _lvl('Long-Lever Plank', 3, 0, 0, holdSeconds: 40),
            ],
          ),
          _ex(
            id: 'cal_ex_shoulder_tap',
            name: 'Plank Shoulder Taps',
            category: 'Core',
            muscle: 'Core',
            cue: 'Widen your feet slightly and keep hips completely still.',
            tempo: '1-1-1-0',
            restSeconds: 45,
            levels: [
              _lvl('Plank Shoulder Taps', 3, 10, 20),
              _lvl('Plank to Pike Taps', 3, 8, 14),
            ],
          ),
        ]),
        _rest(2),
        _day(3, 'Core B — Hollow', [
          _ex(
            id: 'cal_ex_hollow_hold',
            name: 'Hollow Body Hold',
            category: 'Core',
            muscle: 'Core',
            cue: 'Lower back pinned to the floor, arms and legs long.',
            tempo: 'Hold',
            restSeconds: 60,
            isHold: true,
            levels: [
              _lvl('Tuck Hollow Hold', 3, 0, 0, holdSeconds: 15),
              _lvl('Hollow Hold (one leg)', 3, 0, 0, holdSeconds: 25),
              _lvl('Full Hollow Hold', 3, 0, 0, holdSeconds: 35),
            ],
          ),
          _ex(
            id: 'cal_ex_dead_bug',
            name: 'Dead Bug',
            category: 'Core',
            muscle: 'Core',
            cue: 'Exhale fully as opposite arm and leg reach long.',
            tempo: '2-1-2-0',
            restSeconds: 45,
            levels: [
              _lvl('Dead Bug (small range)', 3, 8, 12),
              _lvl('Dead Bug (full range)', 3, 10, 16),
            ],
          ),
        ]),
        _rest(4),
        _day(5, 'Core C — Rotation', [
          _ex(
            id: 'cal_ex_bicycle',
            name: 'Bicycle Crunch',
            category: 'Core',
            muscle: 'Obliques',
            cue: 'Rotate from your ribcage, extend the straight leg fully.',
            tempo: '2-0-2-0',
            restSeconds: 45,
            levels: [
              _lvl('Bicycle Crunch (slow)', 3, 10, 16),
              _lvl('Bicycle Crunch + Pause', 3, 10, 16),
            ],
          ),
          _ex(
            id: 'cal_ex_plank',
            name: 'Forearm Plank',
            category: 'Core',
            muscle: 'Core',
            cue: 'Push the floor away, ribs down, glutes on.',
            tempo: 'Hold',
            restSeconds: 45,
            isHold: true,
            levels: [
              _lvl('Knee Plank', 3, 0, 0, holdSeconds: 20),
              _lvl('Forearm Plank', 3, 0, 0, holdSeconds: 30),
              _lvl('Long-Lever Plank', 3, 0, 0, holdSeconds: 40),
            ],
          ),
          _ex(
            id: 'cal_ex_mountain_climber',
            name: 'Mountain Climbers',
            category: 'Core',
            muscle: 'Core',
            cue: 'Hips level, knees drive fast toward your chest.',
            tempo: 'Fast',
            restSeconds: 45,
            levels: [
              _lvl('Slow Mountain Climbers', 3, 16, 24),
              _lvl('Fast Mountain Climbers', 3, 20, 30),
            ],
          ),
        ]),
        _rest(6),
        _rest(7),
      ],
    ),

    // ---------------------------------------------------------------
    CalisthenicsProgram(
      id: 'cal_006',
      title: 'Muscle-Up Progression',
      subtitle: 'Explosive pull, transition, straight-bar dip.',
      description:
          'Ten weeks from solid pull-ups to your first muscle-up: explosive high pulls, false-grip hangs, transition drills and straight-bar dips, with deloads built into the plan.',
      durationMinutes: 50,
      weeks: 10,
      focus: CalisthenicsFocus.fullBody,
      goal: CalisthenicsGoal.skill,
      level: FitnessLevel.advanced,
      equipment: const ['Pull-up bar'],
      recoveryTip:
          'Skill work goes first while fresh. Never grind muscle-up attempts when fatigued.',
      progressionNote:
          'Add reps to explosive pulls weekly; add seconds to false-grip hangs. Only chase the full muscle-up every third week.',
      repsPerWeek: 1,
      week: [
        _day(1, 'Skill A — High Pull', [
          _ex(
            id: 'cal_ex_pullup',
            name: 'Pull-Up Progression',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Pull explosively, chest to bar. Control every negative.',
            tempo: '1-0-3-0',
            restSeconds: 120,
            levels: [
              _lvl('Full Pull-Up', 4, 3, 6),
              _lvl('Chest-to-Bar Pull-Up', 4, 2, 5),
              _lvl('Explosive High Pull', 3, 2, 4),
            ],
          ),
          _ex(
            id: 'cal_ex_false_grip',
            name: 'False Grip Hang',
            category: 'Pull',
            muscle: 'Forearms',
            cue: 'Wrist bent over the bar, knuckles down, hang tall.',
            tempo: 'Hold',
            restSeconds: 60,
            isHold: true,
            levels: [
              _lvl('False Grip Hang', 3, 0, 0, holdSeconds: 15),
              _lvl('False Grip Hang', 3, 0, 0, holdSeconds: 25),
            ],
          ),
        ]),
        _day(2, 'Strength B — Dip', [
          _ex(
            id: 'cal_ex_straight_dip',
            name: 'Straight-Bar Dip',
            category: 'Push',
            muscle: 'Chest',
            cue: 'Support on the low bar, lean forward, lower to parallel.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Bench Dip (feet elevated)', 3, 8, 12),
              _lvl('Straight-Bar Dip (knees bent)', 3, 5, 8),
              _lvl('Straight-Bar Dip', 3, 5, 10),
            ],
          ),
          _ex(
            id: 'cal_ex_explosive_pushup',
            name: 'Explosive Push-Up',
            category: 'Push',
            muscle: 'Chest',
            cue: 'Press hard enough to leave the floor, land soft.',
            tempo: 'Fast',
            restSeconds: 90,
            levels: [
              _lvl('Clap Push-Up (from knees)', 3, 5, 8),
              _lvl('Explosive Push-Up', 3, 5, 8),
            ],
          ),
        ]),
        _rest(3),
        _day(4, 'Skill B — Transition', [
          _ex(
            id: 'cal_ex_pullup',
            name: 'Pull-Up Progression',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Pull explosively, chest to bar. Control every negative.',
            tempo: '1-0-3-0',
            restSeconds: 120,
            levels: [
              _lvl('Full Pull-Up', 4, 3, 6),
              _lvl('Chest-to-Bar Pull-Up', 4, 2, 5),
              _lvl('Explosive High Pull', 3, 2, 4),
            ],
          ),
          _ex(
            id: 'cal_ex_transition_drill',
            name: 'Transition Drill',
            category: 'Skill',
            muscle: 'Back',
            cue: 'Band or feet-assisted: pull high, roll chest over, press out.',
            tempo: '2-1-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Band-Assisted Transition', 3, 3, 5),
              _lvl('Feet-Assisted Muscle-Up', 3, 2, 4),
              _lvl('Strict Muscle-Up Attempts', 3, 1, 3),
            ],
          ),
        ]),
        _rest(5),
        _day(6, 'Skill C — Full Attempts', [
          _ex(
            id: 'cal_ex_pullup',
            name: 'Pull-Up Progression',
            category: 'Pull',
            muscle: 'Back',
            cue: 'Pull explosively, chest to bar. Control every negative.',
            tempo: '1-0-3-0',
            restSeconds: 120,
            levels: [
              _lvl('Full Pull-Up', 4, 3, 6),
              _lvl('Chest-to-Bar Pull-Up', 4, 2, 5),
              _lvl('Explosive High Pull', 3, 2, 4),
            ],
          ),
          _ex(
            id: 'cal_ex_straight_dip',
            name: 'Straight-Bar Dip',
            category: 'Push',
            muscle: 'Chest',
            cue: 'Support on the low bar, lean forward, lower to parallel.',
            tempo: '2-0-1-0',
            restSeconds: 90,
            levels: [
              _lvl('Bench Dip (feet elevated)', 3, 8, 12),
              _lvl('Straight-Bar Dip (knees bent)', 3, 5, 8),
              _lvl('Straight-Bar Dip', 3, 5, 10),
            ],
          ),
        ]),
        _rest(7),
      ],
    ),
  ];
}
