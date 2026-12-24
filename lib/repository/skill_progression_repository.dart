import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:resolve/model/skill_progression.dart';
import 'package:resolve/model/training_preferences.dart';

/// Thrown when skill progress is accessed without a signed-in user.
class SkillNotSignedInException implements Exception {
  final String message;

  const SkillNotSignedInException([
    this.message = 'User is not signed in.',
  ]);

  @override
  String toString() => message;
}

class SkillProgressionRepository {
  static const String _skillsCollection = 'skill_progressions';
  static const String _usersCollection = 'users';
  static const String _progressSubcollection = 'skill_progress';

  final FirebaseAuth? _customAuth;
  final FirebaseFirestore? _customFirestore;

  SkillProgressionRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _customAuth = auth,
        _customFirestore = firestore;

  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _customFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _progressCollection() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.trim().isEmpty) {
      throw const SkillNotSignedInException();
    }
    return _db
        .collection(_usersCollection)
        .doc(uid)
        .collection(_progressSubcollection);
  }

  /// Fetches the shared skill progression catalog from Firestore.
  /// Falls back to the built-in default catalog if Firestore is empty or
  /// unreachable.
  Future<List<SkillProgression>> fetchSkills() async {
    try {
      final snapshot = await _db.collection(_skillsCollection).get();
      if (snapshot.docs.isEmpty) {
        // Fallback: built-in default skills used when Firestore is empty.
        return List<SkillProgression>.unmodifiable(_defaultSkills);
      }

      final List<SkillProgression> skills = [];
      for (final doc in snapshot.docs) {
        try {
          skills.add(SkillProgression.fromMap(doc.id, doc.data()));
        } catch (_) {
          // Skip malformed skill documents instead of failing the catalog.
        }
      }

      if (skills.isEmpty) {
        // Fallback: built-in default skills if no valid docs could be parsed.
        return List<SkillProgression>.unmodifiable(_defaultSkills);
      }

      skills.sort((a, b) {
        const order = {
          'push_up': 0,
          'pull_up': 1,
          'pistol_squat': 2,
          'run_5k': 3,
        };
        final aIdx = order[a.id] ?? 99;
        final bIdx = order[b.id] ?? 99;
        if (aIdx != bIdx) return aIdx.compareTo(bIdx);
        return a.name.compareTo(b.name);
      });
      return List<SkillProgression>.unmodifiable(skills);
    } catch (_) {
      // Fallback: built-in default skills used when Firestore is unreachable.
      return List<SkillProgression>.unmodifiable(_defaultSkills);
    }
  }

  /// Fetches the signed-in user's progress across all skills from
  /// `users/{uid}/skill_progress`. Throws [SkillNotSignedInException] if no
  /// user is signed in.
  Future<Map<String, SkillProgress>> fetchAllProgress() async {
    final col = _progressCollection();
    final snapshot = await col.get();

    final Map<String, SkillProgress> progress = {};
    for (final doc in snapshot.docs) {
      progress[doc.id] = SkillProgress.fromMap(doc.id, doc.data());
    }
    return progress;
  }

  /// Marks or unmarks [stepOrder] for [skillId] using a merge write with
  /// `FieldValue.arrayUnion` or `FieldValue.arrayRemove`.
  Future<void> setStepCompleted(
    String skillId,
    int stepOrder,
    bool completed,
  ) async {
    final docRef = _progressCollection().doc(skillId);
    await docRef.set(
      {
        'skillId': skillId,
        'completedSteps': completed
            ? FieldValue.arrayUnion([stepOrder])
            : FieldValue.arrayRemove([stepOrder]),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// MANUAL / ADMIN-ONLY: Seeds any missing default skill documents into
  /// Firestore collection `skill_progressions`. Never called automatically.
  Future<void> seedSkillsIfMissing() async {
    final col = _db.collection(_skillsCollection);
    final existing = await col.get();
    final existingIds = existing.docs.map((doc) => doc.id).toSet();

    final missing =
        _defaultSkills.where((skill) => !existingIds.contains(skill.id)).toList();
    if (missing.isEmpty) return;

    final batch = _db.batch();
    for (final skill in missing) {
      batch.set(col.doc(skill.id), skill.toMap());
    }
    await batch.commit();
  }

  static String _startImg(String skillId, int order) =>
      'assets/images/skill_${skillId}_step${order}_start.jpg';

  static String _endImg(String skillId, int order) =>
      'assets/images/skill_${skillId}_step${order}_end.jpg';

  // Fallback: built-in default skill progressions when Firestore is empty or
  // unreachable, and source data for manual `seedSkillsIfMissing()`.
  static final List<SkillProgression> _defaultSkills = [
    SkillProgression(
      id: 'push_up',
      name: 'Push-Up',
      description:
          'Build pressing strength and core stability from wall presses to unilateral archer push-ups.',
      category: TrainingType.calisthenics.name,
      iconKey: 'push_up',
      steps: [
        SkillStep(
          order: 1,
          title: 'Wall Push-Up',
          description:
              'Stand arm’s length from a sturdy wall and press away with a rigid plank line.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 15,
          sets: 3,
          formCues: const [
            'Place palms flat at chest height slightly wider than shoulders.',
            'Keep glutes and abs braced so hips stay aligned with heels.',
            'Lower chest gently toward the wall with elbows angled 45 degrees.',
          ],
          safetyTip: 'Avoid shrugging your shoulders toward your ears.',
          startImage: _startImg('push_up', 1),
          endImage: _endImg('push_up', 1),
        ),
        SkillStep(
          order: 2,
          title: 'Incline Push-Up',
          description:
              'Use a stable bench, box, or counter to increase load gradually while mastering form.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 12,
          sets: 3,
          formCues: const [
            'Hands grip the edge of a sturdy elevated surface.',
            'Lower sternum to the edge while keeping elbows tucked at 45 degrees.',
            'Press smoothly until arms lock out without flaring ribs.',
          ],
          safetyTip: 'Ensure the bench or box cannot slide before starting.',
          startImage: _startImg('push_up', 2),
          endImage: _endImg('push_up', 2),
        ),
        SkillStep(
          order: 3,
          title: 'Knee Push-Up',
          description:
              'Perform push-ups from the knees on a mat to bridge incline presses to full floor reps.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 12,
          sets: 3,
          formCues: const [
            'Keep a straight line from shoulders through hips to knees.',
            'Touch chest near the floor with controlled 2-second descent.',
            'Drive palms evenly through the ground to finish each rep.',
          ],
          safetyTip: 'Place a folded mat under knees to protect patellar tendons.',
          startImage: _startImg('push_up', 3),
          endImage: _endImg('push_up', 3),
        ),
        SkillStep(
          order: 4,
          title: 'Full Push-Up',
          description:
              'Classic strict floor push-up on toes with full range of motion and tight core.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 10,
          sets: 3,
          formCues: const [
            'Stack wrists directly beneath shoulders and spread fingers wide.',
            'Brace quads and glutes so your lower back does not sag.',
            'Lower until chest hovers an inch above the floor, then press cleanly.',
          ],
          safetyTip: 'Stop a set early if your lower back begins to dip.',
          startImage: _startImg('push_up', 4),
          endImage: _endImg('push_up', 4),
        ),
        SkillStep(
          order: 5,
          title: 'Archer Push-Up',
          description:
              'Shift weight primarily onto one pressing arm while the opposite arm extends straight.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 8,
          sets: 3,
          formCues: const [
            'Take a wide hand stance with fingers turned slightly outward.',
            'Bend one elbow and lower chest toward that working hand.',
            'Keep the assisting arm straight and alternate sides evenly.',
          ],
          safetyTip: 'Warm up wrists thoroughly before loading wide angles.',
          startImage: _startImg('push_up', 5),
          endImage: _endImg('push_up', 5),
        ),
      ],
    ),
    SkillProgression(
      id: 'pull_up',
      name: 'Pull-Up',
      description:
          'Develop grip, scapular control, and vertical pulling power toward strict pull-ups.',
      category: TrainingType.calisthenics.name,
      iconKey: 'pull_up',
      steps: [
        SkillStep(
          order: 1,
          title: 'Dead Hang',
          description:
              'Hang comfortably from an overhead bar to build grip endurance and shoulder health.',
          requirementType: SkillRequirementType.holdSeconds,
          requirementValue: 30,
          sets: 3,
          formCues: const [
            'Grip the bar just outside shoulder width with thumbs wrapped.',
            'Keep legs together slightly in front in a hollow-body line.',
            'Breathe steadily and avoid swinging on the bar.',
          ],
          safetyTip: 'Step down smoothly onto a box instead of dropping if fatigued.',
          startImage: _startImg('pull_up', 1),
          endImage: _endImg('pull_up', 1),
        ),
        SkillStep(
          order: 2,
          title: 'Scapular Pull',
          description:
              'Pull shoulder blades down and back with straight arms to initiate every pull-up.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 10,
          sets: 3,
          formCues: const [
            'Start from a passive hang with elbows completely locked.',
            'Depress shoulder blades away from ears to lift chest slightly.',
            'Pause 1 second at the top before lowering under control.',
          ],
          safetyTip: 'Do not bend your elbows or jerk with your neck.',
          startImage: _startImg('pull_up', 2),
          endImage: _endImg('pull_up', 2),
        ),
        SkillStep(
          order: 3,
          title: 'Negative Pull-Up',
          description:
              'Use a box to start at the top of the bar and lower slowly to build eccentric strength.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 6,
          sets: 3,
          formCues: const [
            'Step up so your chin starts comfortably above the bar.',
            'Lower yourself smoothly over 4 to 5 full seconds.',
            'Finish all the way down to a full straight-arm hang.',
          ],
          safetyTip: 'Avoid jumping violently up to the bar; always use a step.',
          startImage: _startImg('pull_up', 3),
          endImage: _endImg('pull_up', 3),
        ),
        SkillStep(
          order: 4,
          title: 'Assisted Pull-Up with Band',
          description:
              'Loop a resistance band under your feet or knees to practice the full pulling path.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 8,
          sets: 3,
          formCues: const [
            'Secure the band evenly around the bar and under one foot.',
            'Lead with your chest toward the bar rather than reaching your chin.',
            'Control the descent so the band does not snap you downward.',
          ],
          safetyTip: 'Inspect the band for cracks and keep it away from your face.',
          startImage: _startImg('pull_up', 4),
          endImage: _endImg('pull_up', 4),
        ),
        SkillStep(
          order: 5,
          title: 'Full Pull-Up',
          description:
              'Unassisted strict pull-up from dead hang until chin clears the bar cleanly.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 6,
          sets: 3,
          formCues: const [
            'Begin each rep from a dead hang with zero kipping or leg swing.',
            'Drive elbows down toward your ribs until chin clears the bar.',
            'Lower smoothly back to full elbow extension between reps.',
          ],
          safetyTip: 'Rest 2 minutes between sets to keep reps crisp and shoulder-safe.',
          startImage: _startImg('pull_up', 5),
          endImage: _endImg('pull_up', 5),
        ),
      ],
    ),
    SkillProgression(
      id: 'pistol_squat',
      name: 'Pistol Squat',
      description:
          'Progress ankle mobility, balance, and single-leg strength up to a strict pistol squat.',
      category: TrainingType.calisthenics.name,
      iconKey: 'pistol_squat',
      steps: [
        SkillStep(
          order: 1,
          title: 'Box Squat',
          description:
              'Sit back onto a knee-high box or bench to groove depth, balance, and knee tracking.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 12,
          sets: 3,
          formCues: const [
            'Stand with feet shoulder-width apart and toes slightly turned out.',
            'Sit hips back gently onto the box without plopping down.',
            'Drive through mid-foot and heel to stand tall.',
          ],
          safetyTip: 'Keep knees aligned over your second and third toes.',
          startImage: _startImg('pistol_squat', 1),
          endImage: _endImg('pistol_squat', 1),
        ),
        SkillStep(
          order: 2,
          title: 'Bodyweight Squat',
          description:
              'Full-depth unassisted two-legged squat with upright torso and planted heels.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 15,
          sets: 3,
          formCues: const [
            'Keep entire foot rooted, especially big toe and heel.',
            'Descend until hip crease drops just below knee level.',
            'Reach arms forward for counterbalance if needed.',
          ],
          safetyTip: 'Do not force depth if your heels lift off the floor.',
          startImage: _startImg('pistol_squat', 2),
          endImage: _endImg('pistol_squat', 2),
        ),
        SkillStep(
          order: 3,
          title: 'Split Squat',
          description:
              'Bias one leg at a time in a staggered stance to build unilateral quad and glute strength.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 10,
          sets: 3,
          formCues: const [
            'Take a hip-width staggered stance like standing on train tracks.',
            'Lower back knee toward the floor while front shin stays steady.',
            'Push through the front foot to return to standing.',
          ],
          safetyTip: 'Use a mat under your back knee and avoid slamming into the floor.',
          startImage: _startImg('pistol_squat', 3),
          endImage: _endImg('pistol_squat', 3),
        ),
        SkillStep(
          order: 4,
          title: 'Assisted Pistol Squat',
          description:
              'Hold a doorframe, TRX strap, or rack lightly for balance while squatting on one leg.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 6,
          sets: 3,
          formCues: const [
            'Extend the non-working leg straight forward off the floor.',
            'Use minimal finger pressure on support only to stay balanced.',
            'Control the bottom position without bouncing out of the hole.',
          ],
          safetyTip: 'Stop if you feel sharp pinching in the front of the knee or hip.',
          startImage: _startImg('pistol_squat', 4),
          endImage: _endImg('pistol_squat', 4),
        ),
        SkillStep(
          order: 5,
          title: 'Full Pistol Squat',
          description:
              'Strict unassisted single-leg squat to full depth and back up on each side.',
          requirementType: SkillRequirementType.reps,
          requirementValue: 5,
          sets: 3,
          formCues: const [
            'Reach both arms forward and keep the free heel elevated.',
            'Lower smoothly until hamstring rests lightly against calf.',
            'Drive straight up through the planted foot without twisting.',
          ],
          safetyTip: 'Train both legs evenly and rest if balance breaks down.',
          startImage: _startImg('pistol_squat', 5),
          endImage: _endImg('pistol_squat', 5),
        ),
      ],
    ),
    SkillProgression(
      id: 'run_5k',
      name: 'Run 5K',
      description:
          'Beginner-friendly walk-to-run endurance ladder designed to reach a comfortable 5K run.',
      category: TrainingType.running.name,
      iconKey: 'run_5k',
      steps: [
        SkillStep(
          order: 1,
          title: 'Walk 20 Min',
          description:
              'Establish an easy, brisk walking habit to condition joints, feet, and aerobic base.',
          requirementType: SkillRequirementType.durationMinutes,
          requirementValue: 20,
          sets: 1,
          formCues: const [
            'Keep posture tall with relaxed shoulders and natural arm swing.',
            'Walk at a brisk pace where you can still speak in full sentences.',
            'Land softly mid-foot and roll smoothly through your toes.',
          ],
          safetyTip: 'Wear supportive running shoes and hydrate before heading out.',
          startImage: _startImg('run_5k', 1),
          endImage: _endImg('run_5k', 1),
        ),
        SkillStep(
          order: 2,
          title: 'Run 1 Min / Walk 2 Min',
          description:
              'Alternate gentle 1-minute jog intervals with 2-minute walking recoveries.',
          requirementType: SkillRequirementType.durationMinutes,
          requirementValue: 18,
          sets: 6,
          formCues: const [
            'Keep your jog conversational — slower than you think you should go.',
            'Take short, quick steps directly beneath your hips.',
            'Use the full 2-minute walk to let breathing settle completely.',
          ],
          safetyTip: 'Avoid sprinting the first interval; consistency beats speed.',
          startImage: _startImg('run_5k', 2),
          endImage: _endImg('run_5k', 2),
        ),
        SkillStep(
          order: 3,
          title: 'Run 3 Min / Walk 1 Min',
          description:
              'Extend running blocks to 3 minutes with brief 1-minute brisk walk resets.',
          requirementType: SkillRequirementType.durationMinutes,
          requirementValue: 20,
          sets: 5,
          formCues: const [
            'Maintain relaxed jaw and hands as intervals get longer.',
            'Keep cadence light to reduce impact on shins and knees.',
            'Breathe rhythmically through nose and mouth together.',
          ],
          safetyTip: 'Take at least one rest day between interval sessions.',
          startImage: _startImg('run_5k', 3),
          endImage: _endImg('run_5k', 3),
        ),
        SkillStep(
          order: 4,
          title: 'Run 10 Min Continuous',
          description:
              'Build mental and aerobic rhythm with two steady 10-minute continuous runs.',
          requirementType: SkillRequirementType.durationMinutes,
          requirementValue: 10,
          sets: 2,
          formCues: const [
            'Start with a 5-minute brisk walk warm-up before beginning.',
            'Hold an even conversational pace across all 10 minutes.',
            'Keep eyes focused 10–15 meters ahead rather than at your feet.',
          ],
          safetyTip: 'If shin soreness appears, repeat this step an extra week.',
          startImage: _startImg('run_5k', 4),
          endImage: _endImg('run_5k', 4),
        ),
        SkillStep(
          order: 5,
          title: 'Run 5K',
          description:
              'Complete a full continuous 5-kilometer run at a steady, sustainable effort.',
          requirementType: SkillRequirementType.durationMinutes,
          requirementValue: 30,
          sets: 1,
          formCues: const [
            'Start the first kilometer conservatively to save energy for the finish.',
            'Check posture every kilometer: tall torso, loose arms.',
            'Cooldown with a 5-minute walk and light calf stretches afterward.',
          ],
          safetyTip: 'Fuel lightly 1–2 hours prior and listen to any sharp joint pain.',
          startImage: _startImg('run_5k', 5),
          endImage: _endImg('run_5k', 5),
        ),
      ],
    ),
  ];
}
