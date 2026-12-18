import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:resolve/model/hiit_workout.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/repository/hiit_workout_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Firestore layout:
/// - `hiit_workouts/{id}` — shared catalog (seeded on first read).
/// - `users/{uid}/hiit_workouts/{id}` — workouts the user built themselves.
/// - `hiit_workout_logs/{id}` — completion logs (synced best-effort).
///
/// Favorites / completed IDs / logs are also kept in SharedPreferences so
/// the module works fully offline; the bundled [_seedWorkouts] catalog is
/// the offline fallback for the catalog itself (same pattern as HomeWorkout).
class HiitWorkoutRepositoryImpl implements HiitWorkoutRepository {
  static const String _collection = 'hiit_workouts';
  static const String _logsCollection = 'hiit_workout_logs';
  static const String _favoritesKey = 'resolve_hiit_workout_favorites';
  static const String _completedKey = 'resolve_hiit_workout_completed';
  static const String _logsKey = 'resolve_hiit_workout_logs';
  static const String _customKey = 'resolve_hiit_custom_workouts';

  final FirebaseFirestore? _customFirestore;
  final bool _useFirestore;

  HiitWorkoutRepositoryImpl({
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

  @override
  Future<List<HiitWorkout>> fetchAll() async {
    final List<HiitWorkout> catalog = await _fetchCatalog().catchError(
      (_) => <HiitWorkout>[],
    );
    final List<HiitWorkout> custom = await _fetchCustom().catchError(
      (_) => <HiitWorkout>[],
    );

    final byId = <String, HiitWorkout>{};
    for (final w in catalog) {
      if (w.exercises.isNotEmpty) byId[w.id] = w;
    }
    for (final w in custom) {
      if (w.exercises.isNotEmpty) byId[w.id] = w;
    }
    if (byId.isEmpty) {
      return List<HiitWorkout>.unmodifiable(_seedWorkouts);
    }
    final merged = byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
    return List<HiitWorkout>.unmodifiable(merged);
  }

  Future<List<HiitWorkout>> _fetchCatalog() async {
    final db = _db;
    if (db == null) return _seedWorkouts;
    try {
      await seedIfEmpty();
      final snapshot = await db.collection(_collection).get();
      final List<HiitWorkout> remote = [];
      for (final doc in snapshot.docs) {
        try {
          final parsed = HiitWorkout.fromMap(doc.id, doc.data());
          if (parsed.exercises.isNotEmpty) remote.add(parsed);
        } catch (_) {
          // Skip malformed documents instead of failing the whole list.
        }
      }
      return remote.isNotEmpty ? remote : _seedWorkouts;
    } catch (_) {
      return _seedWorkouts;
    }
  }

  Future<List<HiitWorkout>> _fetchCustom() async {
    final List<HiitWorkout> results = [];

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
                  HiitWorkout.fromMap(
                    (item['_id'] as String?) ?? '',
                    Map<String, dynamic>.from(item),
                  ),
                );
              } catch (_) {}
            }
          }
        }
      }
    } catch (_) {}

    // Merge the signed-in user's Firestore workouts.
    final col = _customCollection;
    if (col != null) {
      try {
        final snapshot = await col.get();
        for (final doc in snapshot.docs) {
          try {
            results.add(HiitWorkout.fromMap(doc.id, doc.data()));
          } catch (_) {}
        }
      } catch (_) {
        // Keep the locally cached customs.
      }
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
    for (final workout in _seedWorkouts) {
      batch.set(col.doc(workout.id), workout.toMap());
    }
    await batch.commit();
  }

  @override
  Future<HiitWorkout> createCustomWorkout(HiitWorkout workout) async {
    final uid = _uid;
    final stamped = workout.copyWith(ownerId: uid, isCustom: true);
    String id = stamped.id;

    final col = _customCollection;
    if (col != null && id.isEmpty) {
      id = col.doc().id;
    }
    if (id.isEmpty) {
      id = 'hiit_custom_${DateTime.now().millisecondsSinceEpoch.toString()}';
    }
    final saved = stamped.copyWith(id: id);

    // Always cache locally so it survives offline / signed-out use.
    await _saveCustomLocally(saved);

    if (col != null) {
      try {
        await col.doc(id).set(saved.toMap());
      } catch (_) {
        // Local copy is already saved; sync retries on next fetch.
      }
    }
    return saved;
  }

  Future<void> _saveCustomLocally(HiitWorkout workout) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await _fetchCustom();
    final byId = {for (final w in existing) w.id: w};
    byId[workout.id] = workout;
    final encoded = byId.values
        .map((w) => {...w.toMap(), '_id': w.id})
        .toList();
    await prefs.setString(_customKey, json.encode(encoded));
  }

  @override
  Future<void> deleteCustomWorkout(String workoutId) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await _fetchCustom();
    final remaining = existing.where((w) => w.id != workoutId).toList();
    final encoded = remaining.map((w) => {...w.toMap(), '_id': w.id}).toList();
    await prefs.setString(_customKey, json.encode(encoded));

    final col = _customCollection;
    if (col != null) {
      try {
        await col.doc(workoutId).delete();
      } catch (_) {
        // Already removed locally.
      }
    }
  }

  @override
  Future<Set<String>> loadFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_favoritesKey);
    if (raw == null || raw.trim().isEmpty) return <String>{};

    final decoded = json.decode(raw);
    if (decoded is! List) return <String>{};
    return decoded.whereType<String>().toSet();
  }

  @override
  Future<void> saveFavoriteIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = ids.toList()..sort();
    final success = await prefs.setString(_favoritesKey, json.encode(sorted));
    if (!success) {
      throw Exception('Failed to save favorite HIIT workouts.');
    }
  }

  @override
  Future<Set<String>> loadCompletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_completedKey);
    if (raw == null || raw.trim().isEmpty) return <String>{};

    final decoded = json.decode(raw);
    if (decoded is! List) return <String>{};
    return decoded.whereType<String>().toSet();
  }

  @override
  Future<List<HiitWorkoutCompletionLog>> loadCompletionLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_logsKey);
    if (raw == null || raw.trim().isEmpty) {
      return const <HiitWorkoutCompletionLog>[];
    }
    final decoded = json.decode(raw);
    if (decoded is! List) return const <HiitWorkoutCompletionLog>[];
    return decoded
        .whereType<Map>()
        .map(
          (m) => HiitWorkoutCompletionLog.fromMap(Map<String, dynamic>.from(m)),
        )
        .toList();
  }

  @override
  Future<void> logCompletion(HiitWorkoutCompletionLog log) async {
    final prefs = await SharedPreferences.getInstance();

    final completed = await loadCompletedIds();
    completed.add(log.workoutId);
    final sortedCompleted = completed.toList()..sort();
    await prefs.setString(_completedKey, json.encode(sortedCompleted));

    final logs = [...await loadCompletionLogs()];
    logs.insert(0, log);
    if (logs.length > 50) {
      logs.removeRange(50, logs.length);
    }
    await prefs.setString(
      _logsKey,
      json.encode(logs.map((l) => l.toMap()).toList()),
    );

    final db = _db;
    if (db != null) {
      try {
        final payload = {...log.toMap(), 'userId': ?_uid};
        await db.collection(_logsCollection).add(payload);
      } catch (_) {
        // Keep completion saved locally if offline.
      }
    }
  }

  static WorkoutExercise _move({
    required String id,
    required String name,
    required String category,
    required String muscle,
    required String cue,
    required String tempo,
    required int sets,
    required int reps,
    required int restSeconds,
    String equipment = 'Bodyweight',
    String imagePath = '',
    double targetKg = 0,
  }) {
    return WorkoutExercise(
      id: id,
      name: name,
      category: category,
      muscle: muscle,
      equipment: equipment,
      cue: cue,
      tempo: tempo,
      imagePath: imagePath,
      sets: sets,
      targetKg: targetKg,
      targetReps: reps,
      benchmarkKg: targetKg,
      benchmarkReps: reps,
      restSeconds: restSeconds,
    );
  }

  static final List<HiitWorkout> _seedWorkouts = [
    // ---------------- HIIT ----------------
    HiitWorkout(
      id: 'hiit_001',
      title: 'Tabata Torch',
      subtitle: 'Classic 20/10 Tabata intervals to spike your heart rate fast.',
      durationMinutes: 12,
      category: HiitCategory.hiit,
      level: FitnessLevel.intermediate,
      rounds: 8,
      workSeconds: 20,
      restSeconds: 10,
      equipment: const ['Bodyweight'],
      recoveryTip: 'Keep the 10s rests truly short — walk in place and breathe out through your mouth.',
      exercises: [
        _move(
          id: 'hiit_ex_001',
          name: 'Jumping Jacks',
          category: 'Warm-up',
          muscle: 'Full body',
          cue: 'Stay tall and snap arms overhead every rep.',
          tempo: 'Fast',
          sets: 8,
          reps: 12,
          restSeconds: 10,
        ),
        _move(
          id: 'hiit_ex_002',
          name: 'High Knees',
          category: 'Cardio',
          muscle: 'Hip flexors & legs',
          cue: 'Drive knees above hip height with strong arm pump.',
          tempo: 'Fast',
          sets: 8,
          reps: 14,
          restSeconds: 10,
        ),
        _move(
          id: 'hiit_ex_003',
          name: 'Bodyweight Burpees',
          category: 'Conditioning',
          muscle: 'Full body',
          cue: 'Step back instead of jumping if form breaks down.',
          tempo: 'Explosive',
          sets: 8,
          reps: 6,
          restSeconds: 10,
        ),
        _move(
          id: 'hiit_ex_004',
          name: 'Mountain Climbers',
          category: 'Core cardio',
          muscle: 'Core & shoulders',
          cue: 'Keep hips level and shoulders stacked over wrists.',
          tempo: 'Fast',
          sets: 8,
          reps: 14,
          restSeconds: 10,
        ),
      ],
    ),
    HiitWorkout(
      id: 'hiit_002',
      title: '40/20 Fat Burn',
      subtitle: 'Longer work intervals building stamina and leg power.',
      durationMinutes: 16,
      category: HiitCategory.hiit,
      level: FitnessLevel.beginner,
      rounds: 6,
      workSeconds: 40,
      restSeconds: 20,
      equipment: const ['Bodyweight'],
      recoveryTip: 'Round 1 should feel easy — pace yourself so round 6 still has clean form.',
      exercises: [
        _move(
          id: 'hiit_ex_005',
          name: 'Bodyweight Air Squats',
          category: 'Lower body',
          muscle: 'Quads & glutes',
          cue: 'Sit hips back, heels glued down, chest tall.',
          tempo: '1-0-1-0',
          sets: 6,
          reps: 16,
          restSeconds: 20,
        ),
        _move(
          id: 'hiit_ex_006',
          name: 'Push-Ups',
          category: 'Upper body',
          muscle: 'Chest & triceps',
          cue: 'Straight line shoulders to heels; drop knees if needed.',
          tempo: '2-0-1-0',
          sets: 6,
          reps: 10,
          restSeconds: 20,
        ),
        _move(
          id: 'hiit_ex_007',
          name: 'Alternating Reverse Lunges',
          category: 'Lower body',
          muscle: 'Glutes & quads',
          cue: 'Drive through the front heel to stand tall.',
          tempo: '2-0-1-0',
          sets: 6,
          reps: 12,
          restSeconds: 20,
        ),
        _move(
          id: 'hiit_ex_008',
          name: 'Plank Shoulder Taps',
          category: 'Core',
          muscle: 'Core & shoulders',
          cue: 'Keep hips still — widen feet slightly for balance.',
          tempo: '1-1-1-0',
          sets: 6,
          reps: 16,
          restSeconds: 20,
        ),
        _move(
          id: 'hiit_ex_009',
          name: 'Glute Bridges',
          category: 'Posterior',
          muscle: 'Glutes & hamstrings',
          cue: 'Squeeze glutes at the top without arching your back.',
          tempo: '1-1-2-0',
          sets: 6,
          reps: 16,
          restSeconds: 20,
        ),
      ],
    ),
    HiitWorkout(
      id: 'hiit_003',
      title: 'EMOM Engine Builder',
      subtitle: 'Every minute on the minute — sprint-style conditioning.',
      durationMinutes: 20,
      category: HiitCategory.hiit,
      level: FitnessLevel.advanced,
      rounds: 10,
      workSeconds: 40,
      restSeconds: 20,
      equipment: const ['Bodyweight'],
      recoveryTip: 'Use the remaining seconds of each minute to reset your breathing before the next block.',
      exercises: [
        _move(
          id: 'hiit_ex_010',
          name: 'Squat Jumps',
          category: 'Power',
          muscle: 'Quads & glutes',
          cue: 'Land soft on mid-foot and immediately reset posture.',
          tempo: 'Explosive',
          sets: 10,
          reps: 12,
          restSeconds: 20,
        ),
        _move(
          id: 'hiit_ex_011',
          name: 'Burpee Tuck Jumps',
          category: 'Conditioning',
          muscle: 'Full body',
          cue: 'Explode up, knees to chest, land with bent knees.',
          tempo: 'Explosive',
          sets: 10,
          reps: 8,
          restSeconds: 20,
        ),
        _move(
          id: 'hiit_ex_012',
          name: 'Skater Hops',
          category: 'Agility',
          muscle: 'Glutes & calves',
          cue: 'Stick each landing for a beat before hopping across.',
          tempo: 'Fast',
          sets: 10,
          reps: 16,
          restSeconds: 20,
        ),
        _move(
          id: 'hiit_ex_013',
          name: 'Bicycle Crunches',
          category: 'Core',
          muscle: 'Abs & obliques',
          cue: 'Rotate from the ribcage, extend the free leg fully.',
          tempo: '2-0-2-0',
          sets: 10,
          reps: 20,
          restSeconds: 20,
        ),
      ],
    ),

    // ---------------- FUNCTIONAL ----------------
    HiitWorkout(
      id: 'hiit_004',
      title: 'Functional Strength Circuit',
      subtitle: 'Squat, hinge, push, pull and carry patterns for real-world strength.',
      durationMinutes: 25,
      category: HiitCategory.functional,
      level: FitnessLevel.intermediate,
      rounds: 4,
      workSeconds: 45,
      restSeconds: 30,
      equipment: const ['Dumbbells'],
      recoveryTip: 'Leave 1–2 reps in the tank on hinge movements to keep your back position perfect.',
      exercises: [
        _move(
          id: 'hiit_ex_014',
          name: 'Goblet Squat',
          category: 'Squat',
          muscle: 'Quads & glutes',
          cue: 'Hold one dumbbell at your chest, elbows inside knees.',
          tempo: '2-1-1-0',
          sets: 4,
          reps: 12,
          restSeconds: 30,
          equipment: 'Dumbbell',
          targetKg: 10,
        ),
        _move(
          id: 'hiit_ex_015',
          name: 'Dumbbell Romanian Deadlift',
          category: 'Hinge',
          muscle: 'Hamstrings & glutes',
          cue: 'Soft knees, push hips back, dumbbells slide down thighs.',
          tempo: '2-1-1-0',
          sets: 4,
          reps: 12,
          restSeconds: 30,
          equipment: 'Dumbbells',
          targetKg: 12,
        ),
        _move(
          id: 'hiit_ex_016',
          name: 'Dumbbell Bent-Over Row',
          category: 'Pull',
          muscle: 'Back & biceps',
          cue: 'Hinge to 45°, pull elbows past your ribs.',
          tempo: '2-1-1-0',
          sets: 4,
          reps: 12,
          restSeconds: 30,
          equipment: 'Dumbbells',
          targetKg: 12,
        ),
        _move(
          id: 'hiit_ex_017',
          name: 'Half-Kneeling Press',
          category: 'Push',
          muscle: 'Shoulders & core',
          cue: 'Squeeze the glute of the kneeling leg as you press.',
          tempo: '2-0-1-0',
          sets: 4,
          reps: 10,
          restSeconds: 30,
          equipment: 'Dumbbell',
          targetKg: 8,
        ),
        _move(
          id: 'hiit_ex_018',
          name: 'Farmer Carry March',
          category: 'Carry',
          muscle: 'Grip, core & traps',
          cue: 'Heavy dumbbells at your sides, tall chest, march in place.',
          tempo: 'Steady',
          sets: 4,
          reps: 20,
          restSeconds: 30,
          equipment: 'Dumbbells',
          targetKg: 16,
        ),
      ],
    ),
    HiitWorkout(
      id: 'hiit_005',
      title: 'Athletic Movement Flow',
      subtitle:
          'Agility, rotation and single-leg control — move like an athlete.',
      durationMinutes: 20,
      category: HiitCategory.functional,
      level: FitnessLevel.beginner,
      rounds: 3,
      workSeconds: 40,
      restSeconds: 20,
      equipment: const ['Bodyweight', 'Resistance Band'],
      recoveryTip: 'Quality over speed: stick every single-leg landing for one full second.',
      exercises: [
        _move(
          id: 'hiit_ex_019',
          name: 'Lateral Bounds',
          category: 'Agility',
          muscle: 'Glutes & calves',
          cue: 'Push off sideways and land soft on one leg.',
          tempo: 'Fast',
          sets: 3,
          reps: 12,
          restSeconds: 20,
        ),
        _move(
          id: 'hiit_ex_020',
          name: 'Single-Leg Romanian Deadlift Reach',
          category: 'Balance',
          muscle: 'Hamstrings & glutes',
          cue: 'Hinge on one leg, opposite foot reaches back.',
          tempo: '2-1-2-0',
          sets: 3,
          reps: 8,
          restSeconds: 20,
        ),
        _move(
          id: 'hiit_ex_021',
          name: 'Pallof Press',
          category: 'Anti-rotation',
          muscle: 'Core & obliques',
          cue: 'Band anchored at chest height; press out without rotating.',
          tempo: '2-1-2-0',
          sets: 3,
          reps: 10,
          restSeconds: 20,
          equipment: 'Band',
        ),
        _move(
          id: 'hiit_ex_022',
          name: 'Bear Crawl',
          category: 'Locomotion',
          muscle: 'Shoulders & core',
          cue: 'Knees hover an inch off the floor, crawl opposite hand/foot.',
          tempo: 'Steady',
          sets: 3,
          reps: 12,
          restSeconds: 20,
        ),
      ],
    ),
    HiitWorkout(
      id: 'hiit_006',
      title: 'Full-Body Functional Burner',
      subtitle: 'Kettlebell-style swings, thrusters and presses in one sweaty circuit.',
      durationMinutes: 30,
      category: HiitCategory.functional,
      level: FitnessLevel.advanced,
      rounds: 5,
      workSeconds: 45,
      restSeconds: 30,
      equipment: const ['Kettlebell', 'Dumbbells'],
      recoveryTip: 'Hydrate aggressively after this one — functional circuits raise sweat loss fast.',
      exercises: [
        _move(
          id: 'hiit_ex_023',
          name: 'Kettlebell Swing',
          category: 'Hinge power',
          muscle: 'Glutes & hamstrings',
          cue: 'Snap hips, bell floats to chest height — not an arm lift.',
          tempo: 'Explosive',
          sets: 5,
          reps: 15,
          restSeconds: 30,
          equipment: 'Kettlebell',
          targetKg: 16,
        ),
        _move(
          id: 'hiit_ex_024',
          name: 'Dumbbell Thruster',
          category: 'Squat + press',
          muscle: 'Legs & shoulders',
          cue: 'Squat deep, drive up and press overhead in one motion.',
          tempo: 'Explosive',
          sets: 5,
          reps: 12,
          restSeconds: 30,
          equipment: 'Dumbbells',
          targetKg: 8,
        ),
        _move(
          id: 'hiit_ex_025',
          name: 'Renegade Row',
          category: 'Push + pull',
          muscle: 'Chest, back & core',
          cue: 'Plank position; row one dumbbell while resisting rotation.',
          tempo: '2-1-2-0',
          sets: 5,
          reps: 12,
          restSeconds: 30,
          equipment: 'Dumbbells',
          targetKg: 10,
        ),
        _move(
          id: 'hiit_ex_026',
          name: 'Walking Lunges',
          category: 'Lower body',
          muscle: 'Quads & glutes',
          cue: 'Long stride, torso tall, drive through the front heel.',
          tempo: '2-0-1-0',
          sets: 5,
          reps: 16,
          restSeconds: 30,
          equipment: 'Dumbbells',
          targetKg: 10,
        ),
      ],
    ),

    // ---------------- CALISTHENICS ----------------
    HiitWorkout(
      id: 'hiit_007',
      title: 'Calisthenics Foundation',
      subtitle:
          'Master the basics: push-up, dip, squat and hollow-body control.',
      durationMinutes: 25,
      category: HiitCategory.calisthenics,
      level: FitnessLevel.beginner,
      rounds: 3,
      workSeconds: 45,
      restSeconds: 30,
      equipment: const ['Bodyweight'],
      recoveryTip: 'Scapular push-ups between sets keep your shoulders healthy and strong.',
      exercises: [
        _move(
          id: 'hiit_ex_027',
          name: 'Push-Ups',
          category: 'Push',
          muscle: 'Chest & triceps',
          cue: 'Full lockout at the top, body in one straight line.',
          tempo: '2-0-1-0',
          sets: 3,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_028',
          name: 'Bench Dips',
          category: 'Push',
          muscle: 'Triceps & chest',
          cue: 'Back close to the bench, shoulders away from ears.',
          tempo: '2-0-1-0',
          sets: 3,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_029',
          name: 'Bodyweight Squats',
          category: 'Legs',
          muscle: 'Quads & glutes',
          cue: 'Knees track over toes, reach full depth.',
          tempo: '2-1-1-0',
          sets: 3,
          reps: 18,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_030',
          name: 'Hollow Body Hold',
          category: 'Core',
          muscle: 'Anterior core',
          cue: 'Lower back pressed into the floor the whole hold.',
          tempo: 'Hold',
          sets: 3,
          reps: 20,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_031',
          name: 'Scapular Push-Ups',
          category: 'Shoulder health',
          muscle: 'Serratus & shoulders',
          cue: 'Arms straight, only squeeze shoulder blades together/apart.',
          tempo: '2-1-2-0',
          sets: 3,
          reps: 12,
          restSeconds: 30,
        ),
      ],
    ),
    HiitWorkout(
      id: 'hiit_008',
      title: 'Upper Body Beast',
      subtitle: 'Push-up variations, pike presses and dips for a powerful upper body.',
      durationMinutes: 30,
      category: HiitCategory.calisthenics,
      level: FitnessLevel.intermediate,
      rounds: 4,
      workSeconds: 40,
      restSeconds: 30,
      equipment: const ['Bodyweight'],
      recoveryTip: 'Stretch your chest in a doorway for 30s per side after the final round.',
      exercises: [
        _move(
          id: 'hiit_ex_032',
          name: 'Diamond Push-Ups',
          category: 'Triceps',
          muscle: 'Triceps & inner chest',
          cue: 'Thumbs under sternum, elbows grazing your ribs.',
          tempo: '2-0-1-0',
          sets: 4,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_033',
          name: 'Pike Push-Ups',
          category: 'Shoulders',
          muscle: 'Deltoids & triceps',
          cue: 'Hips high, forehead lowers ahead of your hands.',
          tempo: '2-0-1-0',
          sets: 4,
          reps: 10,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_034',
          name: 'Archer Push-Ups',
          category: 'Unilateral push',
          muscle: 'Chest & shoulders',
          cue: 'One arm bends, the other stays straight and supports.',
          tempo: '2-1-1-0',
          sets: 4,
          reps: 10,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_035',
          name: 'Plank to Down-Dog',
          category: 'Mobility',
          muscle: 'Shoulders & hamstrings',
          cue: 'Push the floor away as hips rise into an inverted V.',
          tempo: '2-1-2-0',
          sets: 4,
          reps: 12,
          restSeconds: 30,
        ),
      ],
    ),
    HiitWorkout(
      id: 'hiit_009',
      title: 'Legs & Core Control',
      subtitle:
          'Single-leg strength, pistol progressions and deep core endurance.',
      durationMinutes: 30,
      category: HiitCategory.calisthenics,
      level: FitnessLevel.advanced,
      rounds: 4,
      workSeconds: 45,
      restSeconds: 30,
      equipment: const ['Bodyweight'],
      recoveryTip:
          'Walk for two minutes after the finisher to flush out leg fatigue.',
      exercises: [
        _move(
          id: 'hiit_ex_036',
          name: 'Bulgarian Split Squats',
          category: 'Single-leg',
          muscle: 'Quads & glutes',
          cue: 'Rear foot on a low bench, torso slightly forward.',
          tempo: '2-1-1-0',
          sets: 4,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_037',
          name: 'Shrimp Squat Progression',
          category: 'Skill',
          muscle: 'Quads & balance',
          cue: 'Hover the back knee and reach the free leg forward.',
          tempo: '2-1-1-0',
          sets: 4,
          reps: 8,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_038',
          name: 'Dead Bug',
          category: 'Core control',
          muscle: 'Deep transverse abs',
          cue: 'Lower back glued to the mat as opposite limbs extend.',
          tempo: '2-1-2-0',
          sets: 4,
          reps: 14,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_039',
          name: 'Forearm Plank',
          category: 'Endurance',
          muscle: 'Core',
          cue: 'Push forearms down, ribs tucked, steady breathing.',
          tempo: 'Hold',
          sets: 4,
          reps: 30,
          restSeconds: 30,
        ),
      ],
    ),

    // ---------------- CROSSFIT-STYLE WODs ----------------
    HiitWorkout(
      id: 'hiit_010',
      title: 'WOD: Cindy Scaled',
      subtitle: '20-minute AMRAP — as many rounds as possible, steady pace.',
      durationMinutes: 20,
      category: HiitCategory.crossfit,
      level: FitnessLevel.intermediate,
      rounds: 5,
      workSeconds: 45,
      restSeconds: 15,
      equipment: const ['Bodyweight'],
      recoveryTip: 'Pace the first two rounds at 70% — Cindy is won by not blowing up early.',
      exercises: [
        _move(
          id: 'hiit_ex_040',
          name: 'Pull-Ups (or Body Rows)',
          category: 'Pull',
          muscle: 'Back & biceps',
          cue: 'Use a band or inverted row until strict pull-ups are solid.',
          tempo: '2-0-1-0',
          sets: 5,
          reps: 5,
          restSeconds: 15,
        ),
        _move(
          id: 'hiit_ex_041',
          name: 'Push-Ups',
          category: 'Push',
          muscle: 'Chest & triceps',
          cue: 'Break sets early rather than grinding to failure.',
          tempo: 'Fast',
          sets: 5,
          reps: 10,
          restSeconds: 15,
        ),
        _move(
          id: 'hiit_ex_042',
          name: 'Air Squats',
          category: 'Legs',
          muscle: 'Quads & glutes',
          cue: 'Full hip extension at the top of every rep.',
          tempo: 'Fast',
          sets: 5,
          reps: 15,
          restSeconds: 15,
        ),
      ],
    ),
    HiitWorkout(
      id: 'hiit_011',
      title: 'WOD: Fran-Style Ladder',
      subtitle: '21-15-9 descending ladder of thrusters and burpees, for time.',
      durationMinutes: 18,
      category: HiitCategory.crossfit,
      level: FitnessLevel.advanced,
      rounds: 3,
      workSeconds: 45,
      restSeconds: 20,
      equipment: const ['Dumbbells'],
      recoveryTip:
          'Chalk your hands and shake out your shoulders between ladder rungs.',
      exercises: [
        _move(
          id: 'hiit_ex_043',
          name: 'Dumbbell Thrusters',
          category: 'Squat + press',
          muscle: 'Legs & shoulders',
          cue: 'Drive from the legs — the press should feel like a bonus.',
          tempo: 'Explosive',
          sets: 3,
          reps: 15,
          restSeconds: 20,
          equipment: 'Dumbbells',
          targetKg: 10,
        ),
        _move(
          id: 'hiit_ex_044',
          name: 'Burpees',
          category: 'Conditioning',
          muscle: 'Full body',
          cue: 'Quick drop, strong plank, jump and clap overhead.',
          tempo: 'Explosive',
          sets: 3,
          reps: 12,
          restSeconds: 20,
        ),
        _move(
          id: 'hiit_ex_045',
          name: 'Mountain Climbers',
          category: 'Core finisher',
          muscle: 'Core & hip flexors',
          cue: 'Fast knees, level hips, breathe rhythmically.',
          tempo: 'Fast',
          sets: 3,
          reps: 24,
          restSeconds: 20,
        ),
      ],
    ),
    HiitWorkout(
      id: 'hiit_012',
      title: 'WOD: Hero Metcon',
      subtitle:
          'Long-haul for-time metcon mixing swings, wall-sits and carries.',
      durationMinutes: 35,
      category: HiitCategory.crossfit,
      level: FitnessLevel.advanced,
      rounds: 5,
      workSeconds: 50,
      restSeconds: 30,
      equipment: const ['Kettlebell', 'Dumbbells'],
      recoveryTip:
          'Hero WODs are a grind — embrace the final round and finish strong.',
      exercises: [
        _move(
          id: 'hiit_ex_046',
          name: 'Kettlebell Swings',
          category: 'Hinge power',
          muscle: 'Glutes & hamstrings',
          cue: 'Hike the bell back like a football snap, snap hips to stand.',
          tempo: 'Explosive',
          sets: 5,
          reps: 20,
          restSeconds: 30,
          equipment: 'Kettlebell',
          targetKg: 20,
        ),
        _move(
          id: 'hiit_ex_047',
          name: 'Wall Sit',
          category: 'Isometric legs',
          muscle: 'Quads',
          cue: 'Thighs parallel, back flat, hands off knees.',
          tempo: 'Hold',
          sets: 5,
          reps: 30,
          restSeconds: 30,
        ),
        _move(
          id: 'hiit_ex_048',
          name: 'Suitcase Carry',
          category: 'Carry',
          muscle: 'Grip & core',
          cue: 'One heavy dumbbell, tall posture, no leaning away.',
          tempo: 'Steady',
          sets: 5,
          reps: 20,
          restSeconds: 30,
          equipment: 'Dumbbell',
          targetKg: 20,
        ),
        _move(
          id: 'hiit_ex_049',
          name: 'Burpees',
          category: 'Conditioning',
          muscle: 'Full body',
          cue: 'Stay smooth — survival pace wins long metcons.',
          tempo: 'Steady',
          sets: 5,
          reps: 10,
          restSeconds: 30,
        ),
      ],
    ),
  ];
}
