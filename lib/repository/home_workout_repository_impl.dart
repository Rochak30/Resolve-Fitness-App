import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:resolve/model/home_workout.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/repository/home_workout_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeWorkoutRepositoryImpl implements HomeWorkoutRepository {
  static const String _collection = 'home_workouts';
  static const String _logsCollection = 'home_workout_logs';
  static const String _favoritesKey = 'resolve_home_workout_favorites';
  static const String _completedKey = 'resolve_home_workout_completed';
  static const String _logsKey = 'resolve_home_workout_logs';

  final FirebaseFirestore? _customFirestore;
  final bool _useFirestore;

  HomeWorkoutRepositoryImpl({
    FirebaseFirestore? firestore,
    this._useFirestore = true,
  }) : _customFirestore = firestore;

  FirebaseFirestore? get _db {
    if (!_useFirestore) return null;
    if (_customFirestore != null) return _customFirestore;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseFirestore.instance;
  }

  @override
  Future<List<HomeWorkout>> fetchAll() async {
    final db = _db;
    if (db != null) {
      try {
        await seedIfEmpty();
        final snapshot = await db.collection(_collection).get();
        final List<HomeWorkout> remote = [];
        for (final doc in snapshot.docs) {
          try {
            final parsed = HomeWorkout.fromMap(doc.id, doc.data());
            if (parsed.exercises.isNotEmpty) {
              remote.add(parsed);
            }
          } catch (_) {
            // Skip malformed documents instead of failing the whole list.
          }
        }
        if (remote.isNotEmpty) {
          remote.sort((a, b) => a.id.compareTo(b.id));
          return remote;
        }
      } catch (_) {
        // Offline / load-shedding fallback: serve bundled bodyweight catalog.
      }
    }

    return List<HomeWorkout>.unmodifiable(_seedWorkouts);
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
      throw Exception('Failed to save favorite home workouts.');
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
  Future<void> logCompletion(HomeWorkoutCompletionLog log) async {
    final prefs = await SharedPreferences.getInstance();

    final completed = await loadCompletedIds();
    completed.add(log.workoutId);
    final sortedCompleted = completed.toList()..sort();
    await prefs.setString(_completedKey, json.encode(sortedCompleted));

    final rawLogs = prefs.getString(_logsKey);
    final List<Map<String, dynamic>> logs = [];
    if (rawLogs != null && rawLogs.trim().isNotEmpty) {
      final decoded = json.decode(rawLogs);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map) {
            logs.add(Map<String, dynamic>.from(item));
          }
        }
      }
    }
    logs.insert(0, log.toMap());
    if (logs.length > 50) {
      logs.removeRange(50, logs.length);
    }
    await prefs.setString(_logsKey, json.encode(logs));

    final db = _db;
    if (db != null) {
      try {
        String? uid;
        if (Firebase.apps.isNotEmpty) {
          uid = FirebaseAuth.instance.currentUser?.uid;
        }
        final payload = {
          ...log.toMap(),
          'userId': ?uid,
        };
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
      targetKg: 0,
      targetReps: reps,
      benchmarkKg: 0,
      benchmarkReps: reps,
      restSeconds: restSeconds,
    );
  }

  static final List<HomeWorkout> _seedWorkouts = [
    // ---------- SHORT & SHARP (8-15 min) ----------
    HomeWorkout(
      id: 'hw_001',
      title: 'Morning Wake-Up Flow',
      subtitle:
          'Gentle full-body bodyweight flow for small spaces and quick starts.',
      durationMinutes: 10,
      focus: HomeWorkoutFocus.fullBody,
      level: FitnessLevel.beginner,
      rounds: 2,
      restSeconds: 0,
      recoveryTip:
          'Open a window for fresh morning air and sip warm water right after finishing.',
      exercises: [
        _move(
          id: 'ex_012',
          name: 'Cat-Cow Thoracic Mobility',
          category: 'Mobility',
          muscle: 'Spine & back',
          cue: 'Move slowly with your breath: inhale arch, exhale round.',
          tempo: '2-1-2-1',
          sets: 2,
          reps: 10,
          restSeconds: 0,
        ),
        _move(
          id: 'ex_030',
          name: "World's Greatest Stretch",
          category: 'Mobility',
          muscle: 'Hips & thoracic',
          cue: 'Step wide into a deep lunge and rotate your chest toward your knee.',
          tempo: '2-2-2-0',
          sets: 2,
          reps: 8,
          restSeconds: 0,
        ),
        _move(
          id: 'hw_ex_001',
          name: 'Bodyweight Air Squats',
          category: 'Lower Body',
          muscle: 'Quads & glutes',
          cue: 'Sit hips back and keep your heels glued to the floor.',
          tempo: '2-0-1-0',
          sets: 2,
          reps: 15,
          restSeconds: 0,
        ),
        _move(
          id: 'ex_005',
          name: 'Push-Ups',
          category: 'Upper Body',
          muscle: 'Chest & triceps',
          cue: 'Keep a straight plank line from shoulders to heels; drop knees if needed.',
          tempo: '2-0-1-0',
          sets: 2,
          reps: 10,
          restSeconds: 0,
        ),
        _move(
          id: 'hw_ex_002',
          name: 'Glute Bridges',
          category: 'Posterior',
          muscle: 'Glutes & hamstrings',
          cue: 'Drive through your heels and squeeze glutes at the top without arching your lower back.',
          tempo: '1-1-2-0',
          sets: 2,
          reps: 15,
          restSeconds: 0,
        ),
        _move(
          id: 'ex_034',
          name: 'Forearm Plank',
          category: 'Core',
          muscle: 'Abs & stabilizers',
          cue: 'Brace your ribs down and breathe steadily for every rep count.',
          tempo: 'Hold',
          sets: 2,
          reps: 20,
          restSeconds: 0,
        ),
      ],
    ),
    HomeWorkout(
      id: 'hw_002',
      title: 'Core Crusher Express',
      subtitle:
          'Targeted mat session for deep core stability and rotational control.',
      durationMinutes: 12,
      focus: HomeWorkoutFocus.core,
      level: FitnessLevel.intermediate,
      rounds: 3,
      restSeconds: 20,
      recoveryTip:
          'Relax your hip flexors with 60 seconds of gentle cobra stretch after round 3.',
      exercises: [
        _move(
          id: 'hw_ex_003',
          name: 'Dead Bug',
          category: 'Core Control',
          muscle: 'Deep transverse abs',
          cue: 'Press your lower back flat into the mat as opposite arm and leg extend.',
          tempo: '2-1-2-0',
          sets: 3,
          reps: 12,
          restSeconds: 20,
        ),
        _move(
          id: 'ex_035',
          name: 'Mountain Climbers',
          category: 'Conditioning',
          muscle: 'Core & shoulders',
          cue: 'Keep hips level and drive knees swiftly toward your chest.',
          tempo: '1-0-1-0',
          sets: 3,
          reps: 20,
          restSeconds: 20,
        ),
        _move(
          id: 'hw_ex_004',
          name: 'Bicycle Crunches',
          category: 'Obliques',
          muscle: 'Abs & obliques',
          cue: 'Rotate from your ribcage rather than pulling on your neck.',
          tempo: '2-0-2-0',
          sets: 3,
          reps: 16,
          restSeconds: 20,
        ),
        _move(
          id: 'hw_ex_005',
          name: 'Plank Shoulder Taps',
          category: 'Anti-Rotation',
          muscle: 'Core & shoulders',
          cue: 'Widen your feet slightly and keep your hips completely still.',
          tempo: '1-1-1-0',
          sets: 3,
          reps: 16,
          restSeconds: 20,
        ),
        _move(
          id: 'hw_ex_006',
          name: 'Hollow Body Hold',
          category: 'Isometric',
          muscle: 'Anterior core',
          cue: 'Tuck pelvis slightly and press lower spine into the floor.',
          tempo: 'Hold',
          sets: 3,
          reps: 25,
          restSeconds: 20,
        ),
      ],
    ),
    HomeWorkout(
      id: 'hw_003',
      title: 'Rooftop Upper Burner',
      subtitle:
          'Crisp push-and-posture circuit requiring only floor space and a sturdy chair.',
      durationMinutes: 14,
      focus: HomeWorkoutFocus.upper,
      level: FitnessLevel.intermediate,
      rounds: 3,
      restSeconds: 20,
      recoveryTip:
          'Shake out your wrists and stretch your chest in a doorway between rounds.',
      exercises: [
        _move(
          id: 'ex_005',
          name: 'Push-Ups',
          category: 'Compound',
          muscle: 'Chest & triceps',
          cue: 'Lower chest between thumbs with elbows at a 45-degree angle.',
          tempo: '2-0-1-0',
          sets: 3,
          reps: 12,
          restSeconds: 20,
        ),
        _move(
          id: 'ex_017',
          name: 'Pike Push-Ups',
          category: 'Shoulders',
          muscle: 'Deltoids & triceps',
          cue: 'Push hips high into an inverted V and lower forehead smoothly ahead of hands.',
          tempo: '2-0-1-0',
          sets: 3,
          reps: 10,
          restSeconds: 20,
        ),
        _move(
          id: 'ex_023',
          name: 'Tricep Bench Dips',
          category: 'Triceps',
          muscle: 'Triceps',
          cue: 'Keep your back close to the chair or bed edge and shoulders down.',
          tempo: '2-0-1-0',
          imagePath: 'assets/images/exercise_ex023_1.jpg',
          sets: 3,
          reps: 12,
          restSeconds: 20,
        ),
        _move(
          id: 'ex_018',
          name: 'Scapular Wall Slides',
          category: 'Posture',
          muscle: 'Upper back & shoulders',
          cue: 'Keep wrists and forearms pressed lightly against the wall as you glide up.',
          tempo: '2-1-2-0',
          sets: 3,
          reps: 12,
          restSeconds: 20,
        ),
        _move(
          id: 'hw_ex_007',
          name: 'Diamond Push-Ups',
          category: 'Finisher',
          muscle: 'Triceps & inner chest',
          cue: 'Form a narrow triangle with thumbs and index fingers; lower with control.',
          tempo: '2-0-1-0',
          sets: 3,
          reps: 8,
          restSeconds: 20,
        ),
      ],
    ),
    HomeWorkout(
      id: 'hw_004',
      title: 'Zero-Noise Flat Cardio',
      subtitle:
          'Apartment-friendly low-impact cardio with zero jumping for late evenings.',
      durationMinutes: 8,
      focus: HomeWorkoutFocus.cardio,
      level: FitnessLevel.beginner,
      rounds: 2,
      restSeconds: 15,
      recoveryTip:
          'Keep nasal breathing steady; low-impact circuits raise heart rate without stressing joints.',
      exercises: [
        _move(
          id: 'hw_ex_008',
          name: 'Inchworm Walkouts',
          category: 'Warmup',
          muscle: 'Full body & hamstrings',
          cue: 'Hinge at the hips, walk hands out to a strong plank, then walk back cleanly.',
          tempo: '2-1-2-0',
          sets: 2,
          reps: 8,
          restSeconds: 15,
        ),
        _move(
          id: 'hw_ex_009',
          name: 'Shadow Boxing Combo',
          category: 'Cardio',
          muscle: 'Shoulders & core',
          cue: 'Stay light on the balls of your feet and snap crisp jab-cross punches.',
          tempo: 'Fast',
          sets: 2,
          reps: 30,
          restSeconds: 15,
        ),
        _move(
          id: 'ex_035',
          name: 'Mountain Climbers',
          category: 'Cardio',
          muscle: 'Core & hip flexors',
          cue: 'Step or glide quietly without stomping your feet on the floor.',
          tempo: '1-0-1-0',
          sets: 2,
          reps: 20,
          restSeconds: 15,
        ),
        _move(
          id: 'hw_ex_001',
          name: 'Bodyweight Air Squats',
          category: 'Conditioning',
          muscle: 'Quads & glutes',
          cue: 'Move at a brisk rhythm while keeping chest upright.',
          tempo: '1-0-1-0',
          sets: 2,
          reps: 16,
          restSeconds: 15,
        ),
      ],
    ),
    HomeWorkout(
      id: 'hw_005',
      title: 'Quick Leg Ladder',
      subtitle:
          'Compact lower-body strength circuit to build quad and glute endurance.',
      durationMinutes: 15,
      focus: HomeWorkoutFocus.legs,
      level: FitnessLevel.intermediate,
      rounds: 3,
      restSeconds: 20,
      recoveryTip:
          'Walk around for 2 minutes after the final wall sit to flush out leg fatigue.',
      exercises: [
        _move(
          id: 'hw_ex_001',
          name: 'Bodyweight Air Squats',
          category: 'Quads',
          muscle: 'Quads & glutes',
          cue: 'Push knees gently outward over toes and reach full depth.',
          tempo: '2-1-1-0',
          sets: 3,
          reps: 18,
          restSeconds: 20,
        ),
        _move(
          id: 'hw_ex_010',
          name: 'Alternating Reverse Lunges',
          category: 'Unilateral',
          muscle: 'Glutes & quads',
          cue: 'Step straight back and drive through your front heel to stand.',
          tempo: '2-0-1-0',
          sets: 3,
          reps: 16,
          restSeconds: 20,
        ),
        _move(
          id: 'hw_ex_002',
          name: 'Glute Bridges',
          category: 'Posterior',
          muscle: 'Glutes & hamstrings',
          cue: 'Pause for a full second at peak hip extension.',
          tempo: '1-1-2-0',
          sets: 3,
          reps: 18,
          restSeconds: 20,
        ),
        _move(
          id: 'hw_ex_011',
          name: 'Bulgarian Split Squats',
          category: 'Strength',
          muscle: 'Quads & glutes',
          cue: 'Rest rear foot lightly on a low stool or couch edge; stay tall.',
          tempo: '2-0-1-0',
          sets: 3,
          reps: 10,
          restSeconds: 20,
        ),
        _move(
          id: 'hw_ex_012',
          name: 'Wall Sit',
          category: 'Finisher',
          muscle: 'Quads',
          cue: 'Slide down until thighs are parallel to the floor; keep hands off knees.',
          tempo: 'Hold',
          sets: 3,
          reps: 35,
          restSeconds: 20,
        ),
      ],
    ),
    HomeWorkout(
      id: 'hw_006',
      title: 'Power-Outage HIIT',
      subtitle:
          'High-output 12-minute interval burst using zero gear and minimal floor space.',
      durationMinutes: 12,
      focus: HomeWorkoutFocus.cardio,
      level: FitnessLevel.advanced,
      rounds: 4,
      restSeconds: 15,
      recoveryTip:
          'Replenish fluids right away; high-tempo intervals at elevation raise breath rate quickly.',
      exercises: [
        _move(
          id: 'hw_ex_013',
          name: 'Jumping Jacks',
          category: 'Warmup',
          muscle: 'Full body',
          cue: 'Stay tall and snap arms cleanly overhead on every rep.',
          tempo: 'Fast',
          sets: 4,
          reps: 25,
          restSeconds: 15,
        ),
        _move(
          id: 'ex_029',
          name: 'High Knees',
          category: 'Cardio',
          muscle: 'Hip flexors & legs',
          cue: 'Pump your arms briskly and bring knees above hip height.',
          tempo: 'Fast',
          sets: 4,
          reps: 30,
          restSeconds: 15,
        ),
        _move(
          id: 'hw_ex_014',
          name: 'Bodyweight Burpees',
          category: 'Conditioning',
          muscle: 'Full body',
          cue: 'Snap hips back to stand tall; step back instead of jumping if fatigued.',
          tempo: 'Explosive',
          sets: 4,
          reps: 10,
          restSeconds: 15,
        ),
        _move(
          id: 'ex_035',
          name: 'Mountain Climbers',
          category: 'Core Cardio',
          muscle: 'Core & shoulders',
          cue: 'Keep shoulders stacked over wrists and drive knees fast.',
          tempo: 'Fast',
          sets: 4,
          reps: 24,
          restSeconds: 15,
        ),
        _move(
          id: 'ex_034',
          name: 'Forearm Plank',
          category: 'Recovery Hold',
          muscle: 'Core',
          cue: 'Control your heart rate with deep belly breaths during the hold.',
          tempo: 'Hold',
          sets: 4,
          reps: 25,
          restSeconds: 15,
        ),
      ],
    ),

    // ---------- FULL HOME SESSIONS (30-45 min) ----------
    HomeWorkout(
      id: 'hw_007',
      title: 'Full Body Foundation',
      subtitle:
          'Balanced 30-minute bodyweight session building strength, posture, and mobility.',
      durationMinutes: 30,
      focus: HomeWorkoutFocus.fullBody,
      level: FitnessLevel.beginner,
      rounds: 3,
      restSeconds: 30,
      recoveryTip:
          'Pair this session with a protein-rich home meal and 5 minutes of slow nasal breathing.',
      exercises: [
        _move(
          id: 'ex_030',
          name: "World's Greatest Stretch",
          category: 'Mobility',
          muscle: 'Full body',
          cue: 'Open hips and upper back smoothly on both left and right sides.',
          tempo: '2-2-2-0',
          sets: 3,
          reps: 8,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_001',
          name: 'Bodyweight Air Squats',
          category: 'Legs',
          muscle: 'Quads & glutes',
          cue: 'Control the 2-second descent and stand tall cleanly.',
          tempo: '2-1-1-0',
          sets: 3,
          reps: 15,
          restSeconds: 30,
        ),
        _move(
          id: 'ex_005',
          name: 'Push-Ups',
          category: 'Upper',
          muscle: 'Chest & arms',
          cue: 'Keep core braced and body straight; incline on a sturdy table if needed.',
          tempo: '2-0-1-0',
          sets: 3,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_010',
          name: 'Alternating Reverse Lunges',
          category: 'Legs',
          muscle: 'Glutes & legs',
          cue: 'Keep front knee steady over mid-foot as you lower.',
          tempo: '2-0-1-0',
          sets: 3,
          reps: 14,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_002',
          name: 'Glute Bridges',
          category: 'Posterior',
          muscle: 'Glutes & lower back',
          cue: 'Squeeze glutes at the top for 2 seconds each rep.',
          tempo: '1-2-2-0',
          sets: 3,
          reps: 15,
          restSeconds: 30,
        ),
        _move(
          id: 'ex_034',
          name: 'Forearm Plank',
          category: 'Core',
          muscle: 'Core',
          cue: 'Hold steady tension without letting hips sag.',
          tempo: 'Hold',
          sets: 3,
          reps: 30,
          restSeconds: 30,
        ),
      ],
    ),
    HomeWorkout(
      id: 'hw_008',
      title: 'Bodyweight Strength Builder',
      subtitle:
          'Long-form upper-body hypertrophy block using tempo push-ups, dips, and wall control.',
      durationMinutes: 40,
      focus: HomeWorkoutFocus.upper,
      level: FitnessLevel.intermediate,
      rounds: 4,
      restSeconds: 45,
      recoveryTip:
          'Stretch pectorals and triceps gently after finishing to restore shoulder range of motion.',
      exercises: [
        _move(
          id: 'hw_ex_008',
          name: 'Inchworm Walkouts',
          category: 'Warmup',
          muscle: 'Shoulders & core',
          cue: 'Lock out arms firmly at plank before walking back.',
          tempo: '2-1-2-0',
          sets: 4,
          reps: 8,
          restSeconds: 45,
        ),
        _move(
          id: 'ex_005',
          name: 'Push-Ups',
          category: 'Chest',
          muscle: 'Chest & triceps',
          cue: 'Take a full 3 seconds lowering down for deep chest tension.',
          tempo: '3-1-1-0',
          sets: 4,
          reps: 14,
          restSeconds: 45,
        ),
        _move(
          id: 'ex_017',
          name: 'Pike Push-Ups',
          category: 'Shoulders',
          muscle: 'Front & side delts',
          cue: 'Keep elbows tucked slightly inward rather than flaring wide.',
          tempo: '3-0-1-0',
          sets: 4,
          reps: 10,
          restSeconds: 45,
        ),
        _move(
          id: 'ex_023',
          name: 'Tricep Bench Dips',
          category: 'Arms',
          muscle: 'Triceps',
          cue: 'Straighten legs to increase challenge; keep shoulders away from ears.',
          tempo: '2-0-1-0',
          imagePath: 'assets/images/exercise_ex023_1.jpg',
          sets: 4,
          reps: 14,
          restSeconds: 45,
        ),
        _move(
          id: 'hw_ex_007',
          name: 'Diamond Push-Ups',
          category: 'Triceps',
          muscle: 'Triceps & inner chest',
          cue: 'Keep elbows grazing your ribs as you lower cleanly.',
          tempo: '2-1-1-0',
          sets: 4,
          reps: 10,
          restSeconds: 45,
        ),
        _move(
          id: 'ex_006',
          name: 'Doorway Chest Opener Stretch',
          category: 'Mobility',
          muscle: 'Chest & front delts',
          cue: 'Breathe deeply into your ribcage to open tight pressing muscles.',
          tempo: 'Hold',
          sets: 4,
          reps: 20,
          restSeconds: 45,
        ),
      ],
    ),
    HomeWorkout(
      id: 'hw_009',
      title: 'Lower Body Powerhouse',
      subtitle:
          'Extended leg strength & unilateral stability session without weights.',
      durationMinutes: 35,
      focus: HomeWorkoutFocus.legs,
      level: FitnessLevel.intermediate,
      rounds: 4,
      restSeconds: 45,
      recoveryTip:
          'Elevate your feet for 3 minutes post-session if legs feel heavy.',
      exercises: [
        _move(
          id: 'ex_030',
          name: "World's Greatest Stretch",
          category: 'Mobility',
          muscle: 'Hips & groin',
          cue: 'Sink comfortably into each lunge before switching legs.',
          tempo: '2-2-2-0',
          sets: 4,
          reps: 8,
          restSeconds: 45,
        ),
        _move(
          id: 'hw_ex_001',
          name: 'Bodyweight Air Squats',
          category: 'Compound',
          muscle: 'Quads & glutes',
          cue: 'Slow 3-second negative on every rep to maximize leg tension.',
          tempo: '3-1-1-0',
          sets: 4,
          reps: 20,
          restSeconds: 45,
        ),
        _move(
          id: 'hw_ex_011',
          name: 'Bulgarian Split Squats',
          category: 'Unilateral',
          muscle: 'Quads & glutes',
          cue: 'Keep torso slightly leaned forward for strong glute engagement.',
          tempo: '2-1-1-0',
          sets: 4,
          reps: 12,
          restSeconds: 45,
        ),
        _move(
          id: 'hw_ex_010',
          name: 'Alternating Reverse Lunges',
          category: 'Control',
          muscle: 'Quads & hamstrings',
          cue: 'Maintain smooth balance without pushing off the back toes.',
          tempo: '2-0-1-0',
          sets: 4,
          reps: 16,
          restSeconds: 45,
        ),
        _move(
          id: 'hw_ex_002',
          name: 'Glute Bridges',
          category: 'Posterior',
          muscle: 'Glutes & hamstrings',
          cue: 'Pause at peak contraction and avoid overarching lower back.',
          tempo: '1-2-2-0',
          sets: 4,
          reps: 20,
          restSeconds: 45,
        ),
        _move(
          id: 'hw_ex_012',
          name: 'Wall Sit',
          category: 'Finisher',
          muscle: 'Quads',
          cue: 'Keep back flat against the wall and breathe evenly.',
          tempo: 'Hold',
          sets: 4,
          reps: 45,
          restSeconds: 45,
        ),
      ],
    ),
    HomeWorkout(
      id: 'hw_010',
      title: 'Deep Core & Posture',
      subtitle:
          '30-minute spine-friendly core endurance and thoracic posture reset.',
      durationMinutes: 30,
      focus: HomeWorkoutFocus.core,
      level: FitnessLevel.beginner,
      rounds: 3,
      restSeconds: 30,
      recoveryTip:
          'Ideal after long desk hours—keep shoulders relaxed away from your ears.',
      exercises: [
        _move(
          id: 'ex_012',
          name: 'Cat-Cow Thoracic Mobility',
          category: 'Spine Prep',
          muscle: 'Back & core',
          cue: 'Articulate each vertebra calmly with slow exhales.',
          tempo: '2-1-2-1',
          sets: 3,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'ex_036',
          name: 'Thoracic Spine Rotation',
          category: 'Mobility',
          muscle: 'Mid-back & obliques',
          cue: 'Follow your top elbow with your eyes as you rotate open.',
          tempo: '2-1-2-0',
          sets: 3,
          reps: 10,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_003',
          name: 'Dead Bug',
          category: 'Deep Core',
          muscle: 'Transverse abdominis',
          cue: 'Exhale fully as opposite arm and leg reach long.',
          tempo: '2-1-2-0',
          sets: 3,
          reps: 14,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_005',
          name: 'Plank Shoulder Taps',
          category: 'Stability',
          muscle: 'Core & scapulae',
          cue: 'Minimize hip sway by squeezing glutes lightly.',
          tempo: '1-1-1-0',
          sets: 3,
          reps: 16,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_004',
          name: 'Bicycle Crunches',
          category: 'Obliques',
          muscle: 'Obliques',
          cue: 'Extend the straight leg fully and keep chin tucked comfortably.',
          tempo: '2-0-2-0',
          sets: 3,
          reps: 18,
          restSeconds: 30,
        ),
        _move(
          id: 'ex_034',
          name: 'Forearm Plank',
          category: 'Endurance',
          muscle: 'Core',
          cue: 'Push forearms down firmly into the floor throughout the hold.',
          tempo: 'Hold',
          sets: 3,
          reps: 35,
          restSeconds: 30,
        ),
      ],
    ),
    HomeWorkout(
      id: 'hw_011',
      title: 'Kathmandu Stamina Circuit',
      subtitle:
          '45-minute aerobic engine builder designed for endurance without equipment.',
      durationMinutes: 45,
      focus: HomeWorkoutFocus.cardio,
      level: FitnessLevel.advanced,
      rounds: 5,
      restSeconds: 30,
      recoveryTip:
          'Pace round 1–2 smoothly so your breath stays steady through round 5 at 1,400m altitude.',
      exercises: [
        _move(
          id: 'hw_ex_013',
          name: 'Jumping Jacks',
          category: 'Aerobic',
          muscle: 'Full body',
          cue: 'Land softly on mid-foot with relaxed shoulders.',
          tempo: 'Steady',
          sets: 5,
          reps: 35,
          restSeconds: 30,
        ),
        _move(
          id: 'ex_029',
          name: 'High Knees',
          category: 'Cardio',
          muscle: 'Legs & cardio',
          cue: 'Quick ground contacts and strong arm drive.',
          tempo: 'Fast',
          sets: 5,
          reps: 30,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_014',
          name: 'Bodyweight Burpees',
          category: 'Metcon',
          muscle: 'Full body',
          cue: 'Maintain crisp plank posture on every drop.',
          tempo: 'Steady',
          sets: 5,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_009',
          name: 'Shadow Boxing Combo',
          category: 'Endurance',
          muscle: 'Shoulders & core',
          cue: 'Keep hands returning to guard after each punch combination.',
          tempo: 'Fast',
          sets: 5,
          reps: 35,
          restSeconds: 30,
        ),
        _move(
          id: 'ex_035',
          name: 'Mountain Climbers',
          category: 'Core Cardio',
          muscle: 'Core & legs',
          cue: 'Stay tight through your midline and keep breathing rhythmically.',
          tempo: 'Fast',
          sets: 5,
          reps: 24,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_001',
          name: 'Bodyweight Air Squats',
          category: 'Finisher',
          muscle: 'Quads & glutes',
          cue: 'Keep upright chest even when breathing hard.',
          tempo: '1-0-1-0',
          sets: 5,
          reps: 20,
          restSeconds: 30,
        ),
      ],
    ),
    HomeWorkout(
      id: 'hw_012',
      title: 'Athletic Total Conditioning',
      subtitle:
          '40-minute full-body strength and athletic power circuit for advanced athletes.',
      durationMinutes: 40,
      focus: HomeWorkoutFocus.fullBody,
      level: FitnessLevel.advanced,
      rounds: 4,
      restSeconds: 30,
      recoveryTip:
          'Finish with 3 minutes of thoracic rotations and deep diaphragmatic breathing.',
      exercises: [
        _move(
          id: 'hw_ex_008',
          name: 'Inchworm Walkouts',
          category: 'Prep',
          muscle: 'Full body',
          cue: 'Move deliberately to prime hamstrings, core, and shoulders.',
          tempo: '2-1-2-0',
          sets: 4,
          reps: 10,
          restSeconds: 30,
        ),
        _move(
          id: 'ex_017',
          name: 'Pike Push-Ups',
          category: 'Upper Power',
          muscle: 'Shoulders & triceps',
          cue: 'Press strongly through palms at the top of each rep.',
          tempo: '2-0-1-0',
          sets: 4,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_011',
          name: 'Bulgarian Split Squats',
          category: 'Lower Power',
          muscle: 'Quads & glutes',
          cue: 'Stay balanced and drive smoothly out of the bottom.',
          tempo: '2-1-1-0',
          sets: 4,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_007',
          name: 'Diamond Push-Ups',
          category: 'Upper Strength',
          muscle: 'Triceps & chest',
          cue: 'Keep body rigid with zero hip sag.',
          tempo: '2-0-1-0',
          sets: 4,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_014',
          name: 'Bodyweight Burpees',
          category: 'Conditioning',
          muscle: 'Full body',
          cue: 'Explode upward smoothly with soft knee landings.',
          tempo: 'Fast',
          sets: 4,
          reps: 12,
          restSeconds: 30,
        ),
        _move(
          id: 'hw_ex_006',
          name: 'Hollow Body Hold',
          category: 'Core Finisher',
          muscle: 'Anterior core',
          cue: 'Keep lower back pinned firmly to the floor.',
          tempo: 'Hold',
          sets: 4,
          reps: 30,
          restSeconds: 30,
        ),
      ],
    ),
  ];
}
