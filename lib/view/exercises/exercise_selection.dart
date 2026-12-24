import 'package:flutter/material.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_header_and_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_plan_sections.dart';
import 'package:resolve/view/profile/profile_colors.dart';

class ExerciseSelectionScreen extends StatefulWidget {
  const ExerciseSelectionScreen({super.key});

  @override
  State<ExerciseSelectionScreen> createState() =>
      _ExerciseSelectionScreenState();
}

class _ExerciseSelectionScreenState extends State<ExerciseSelectionScreen> {
  int _selectedDayIndex = 0;

  static const List<MicrocycleDayItem> _microcycleDays = [
    MicrocycleDayItem(dayCode: 'MON', focusLabel: 'Arms'),
    MicrocycleDayItem(dayCode: 'TUE', focusLabel: 'Chest'),
    MicrocycleDayItem(dayCode: 'WED', focusLabel: 'Back'),
    MicrocycleDayItem(dayCode: 'THU', focusLabel: 'Rest', isRest: true),
    MicrocycleDayItem(dayCode: 'FRI', focusLabel: 'Delts'),
    MicrocycleDayItem(dayCode: 'SAT', focusLabel: 'Legs'),
    MicrocycleDayItem(dayCode: 'SUN', focusLabel: 'Rest', isRest: true),
  ];

  static const Map<int, _WorkoutDayPreset> _presets = {
    0: _WorkoutDayPreset(
      cycleProgressLabel: 'Day 1 of 6',
      dateLabel: 'MONDAY, NOV 2',
      title: 'ARMS DAY',
      description: 'Biceps peak tension & tricep horseshoe overload protocol.',
      estimatedTime: '50m',
      snapshotTime: '~50 MIN',
      levelCode: 'INT',
      volumeFocus: 'Hypertrophy volume',
      recoveryTitle: 'KATHMANDU VALLEY RECOVERY TIP',
      recoveryBody: 'Hydrate aggressively between supersets. Higher elevation increases respiratory fluid loss during high-tempo arm pump cycles.',
      exercises: [
        PlannedExerciseItem(
          order: 1,
          name: 'Barbell Bicep Curl',
          tag: 'BICEPS',
          sets: 3,
          reps: 12,
          restSeconds: 60,
          icon: Icons.fitness_center_rounded,
        ),
        PlannedExerciseItem(
          order: 2,
          name: 'Hammer Curl',
          tag: 'BRACHIALIS',
          sets: 3,
          reps: 12,
          restSeconds: 60,
          icon: Icons.fitness_center_outlined,
        ),
        PlannedExerciseItem(
          order: 3,
          name: 'Preacher Curl',
          tag: 'PEAK',
          sets: 3,
          reps: 10,
          restSeconds: 60,
          icon: Icons.sports_gymnastics_rounded,
        ),
        PlannedExerciseItem(
          order: 4,
          name: 'Tricep Pushdown',
          tag: 'TRICEPS',
          sets: 3,
          reps: 12,
          restSeconds: 60,
          icon: Icons.cable_rounded,
        ),
        PlannedExerciseItem(
          order: 5,
          name: 'Overhead Tricep Extension',
          tag: 'LONG HEAD',
          sets: 3,
          reps: 12,
          restSeconds: 60,
          icon: Icons.accessibility_new_rounded,
        ),
        PlannedExerciseItem(
          order: 6,
          name: 'Close-Grip Push-Ups',
          tag: 'FINISHER',
          sets: 2,
          reps: 15,
          restSeconds: 60,
          icon: Icons.self_improvement_rounded,
        ),
      ],
    ),
    1: _WorkoutDayPreset(
      cycleProgressLabel: 'Day 2 of 6',
      dateLabel: 'TUESDAY, NOV 3',
      title: 'CHEST DAY',
      description:
          'Upper-pectoral incline drive & controlled eccentric chest flyes.',
      estimatedTime: '55m',
      snapshotTime: '~55 MIN',
      levelCode: 'INT',
      volumeFocus: 'Strength & hypertrophy',
      recoveryTitle: 'KATHMANDU VALLEY RECOVERY TIP',
      recoveryBody: 'Keep scapulae retracted on pressing sets and take full nasal breaths between heavy compounds at altitude.',
      exercises: [
        PlannedExerciseItem(
          order: 1,
          name: 'Barbell Bench Press',
          tag: 'COMPOUND',
          sets: 4,
          reps: 8,
          restSeconds: 90,
          icon: Icons.fitness_center_rounded,
        ),
        PlannedExerciseItem(
          order: 2,
          name: 'Incline Dumbbell Press',
          tag: 'UPPER CHEST',
          sets: 3,
          reps: 10,
          restSeconds: 75,
          icon: Icons.fitness_center_outlined,
        ),
        PlannedExerciseItem(
          order: 3,
          name: 'Cable Chest Fly',
          tag: 'ISOLATION',
          sets: 3,
          reps: 12,
          restSeconds: 60,
          icon: Icons.cable_rounded,
        ),
        PlannedExerciseItem(
          order: 4,
          name: 'Chest Press Machine',
          tag: 'MID CHEST',
          sets: 3,
          reps: 12,
          restSeconds: 60,
          icon: Icons.precision_manufacturing_outlined,
        ),
        PlannedExerciseItem(
          order: 5,
          name: 'Push-Ups',
          tag: 'FINISHER',
          sets: 2,
          reps: 15,
          restSeconds: 60,
          icon: Icons.accessibility_new_rounded,
        ),
      ],
    ),
    2: _WorkoutDayPreset(
      cycleProgressLabel: 'Day 3 of 6',
      dateLabel: 'WEDNESDAY, NOV 4',
      title: 'BACK DAY',
      description: 'Vertical lat width & mid-back thickness rowing sequence.',
      estimatedTime: '55m',
      snapshotTime: '~55 MIN',
      levelCode: 'INT',
      volumeFocus: 'Posterior chain volume',
      recoveryTitle: 'KATHMANDU VALLEY RECOVERY TIP',
      recoveryBody: 'Use controlled 2-second eccentrics on rows and replenish electrolytes after dense compound pulling blocks.',
      exercises: [
        PlannedExerciseItem(
          order: 1,
          name: 'Barbell Bent-Over Row',
          tag: 'THICKNESS',
          sets: 4,
          reps: 8,
          restSeconds: 90,
          icon: Icons.fitness_center_rounded,
        ),
        PlannedExerciseItem(
          order: 2,
          name: 'Lat Pulldown',
          tag: 'LATS',
          sets: 3,
          reps: 12,
          restSeconds: 60,
          icon: Icons.cable_rounded,
        ),
        PlannedExerciseItem(
          order: 3,
          name: 'Single-Arm Dumbbell Row',
          tag: 'UNILATERAL',
          sets: 3,
          reps: 10,
          restSeconds: 60,
          icon: Icons.fitness_center_outlined,
        ),
        PlannedExerciseItem(
          order: 4,
          name: 'Seated Row Machine',
          tag: 'MID BACK',
          sets: 3,
          reps: 12,
          restSeconds: 60,
          icon: Icons.precision_manufacturing_outlined,
        ),
      ],
    ),
    4: _WorkoutDayPreset(
      cycleProgressLabel: 'Day 5 of 6',
      dateLabel: 'FRIDAY, NOV 6',
      title: 'DELTS DAY',
      description:
          'Overhead pressing power & 3D lateral-rear shoulder sculpting.',
      estimatedTime: '45m',
      snapshotTime: '~45 MIN',
      levelCode: 'INT',
      volumeFocus: 'Shoulder cap focus',
      recoveryTitle: 'KATHMANDU VALLEY RECOVERY TIP',
      recoveryBody: 'Warm up rotator cuffs with scapular slides before pressing and keep rest periods steady for clean form.',
      exercises: [
        PlannedExerciseItem(
          order: 1,
          name: 'Barbell Overhead Press',
          tag: 'FRONT DELT',
          sets: 4,
          reps: 8,
          restSeconds: 90,
          icon: Icons.fitness_center_rounded,
        ),
        PlannedExerciseItem(
          order: 2,
          name: 'Dumbbell Lateral Raise',
          tag: 'SIDE DELT',
          sets: 4,
          reps: 15,
          restSeconds: 60,
          icon: Icons.fitness_center_outlined,
        ),
        PlannedExerciseItem(
          order: 3,
          name: 'Cable Face Pull',
          tag: 'REAR DELT',
          sets: 3,
          reps: 15,
          restSeconds: 60,
          icon: Icons.cable_rounded,
        ),
        PlannedExerciseItem(
          order: 4,
          name: 'Shoulder Press Machine',
          tag: 'FINISHER',
          sets: 3,
          reps: 12,
          restSeconds: 60,
          icon: Icons.precision_manufacturing_outlined,
        ),
      ],
    ),
    5: _WorkoutDayPreset(
      cycleProgressLabel: 'Day 6 of 6',
      dateLabel: 'SATURDAY, NOV 7',
      title: 'LEGS DAY',
      description: 'Lower-body squat mechanics, quad drive, and glute-hamstring balance.',
      estimatedTime: '60m',
      snapshotTime: '~60 MIN',
      levelCode: 'INT',
      volumeFocus: 'Lower body strength',
      recoveryTitle: 'KATHMANDU VALLEY RECOVERY TIP',
      recoveryBody: 'Extended oxygen recovery helps on heavy squat sets; stay hydrated and pace your warm-up ramp.',
      exercises: [
        PlannedExerciseItem(
          order: 1,
          name: 'Barbell Back Squat',
          tag: 'QUADS',
          sets: 4,
          reps: 8,
          restSeconds: 120,
          icon: Icons.fitness_center_rounded,
        ),
        PlannedExerciseItem(
          order: 2,
          name: 'Leg Press Machine',
          tag: 'VOLUME',
          sets: 3,
          reps: 12,
          restSeconds: 90,
          icon: Icons.precision_manufacturing_outlined,
        ),
        PlannedExerciseItem(
          order: 3,
          name: 'Dumbbell Goblet Squat',
          tag: 'DEPTH',
          sets: 3,
          reps: 12,
          restSeconds: 60,
          icon: Icons.fitness_center_outlined,
        ),
        PlannedExerciseItem(
          order: 4,
          name: 'Cable Pull-Through',
          tag: 'POSTERIOR',
          sets: 3,
          reps: 15,
          restSeconds: 60,
          icon: Icons.cable_rounded,
        ),
      ],
    ),
  };

  void _showPreviewMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _handleSelectDay(int index) {
    final day = _microcycleDays[index];
    if (day.isRest || !_presets.containsKey(index)) {
      _showPreviewMessage('${day.dayCode} is a scheduled rest & recovery day.');
      return;
    }
    setState(() => _selectedDayIndex = index);
  }

  void _openExerciseSearch() {
    Navigator.of(context).pushNamed(AppRoutes.exerciseSearchAndFilters);
  }

  @override
  Widget build(BuildContext context) {
    final preset = _presets[_selectedDayIndex]!;
    final totalSets = preset.exercises.fold<int>(
      0,
      (sum, item) => sum + item.sets,
    );
    final exerciseCount = preset.exercises.length;
    final snapshotSummary =
        '$exerciseCount EXERCISES • $totalSets SETS • ${preset.snapshotTime}';

    return Scaffold(
      backgroundColor: ProfileColors.background,
      body: Column(
        children: [
          SelectionTopBar(
            onNotificationsTap: () =>
                _showPreviewMessage('No new training notifications'),
            onAvatarTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.profile),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SelectionContextBar(
                    programSubtitle: 'KATHMANDU STRENGTH',
                    programTitle: 'WEIGHT TRAINING',
                    onBack: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        _showPreviewMessage('Already at workout overview');
                      }
                    },
                    onCalendarTap: () => _showPreviewMessage(
                      'Microcycle calendar coming in a later sprint',
                    ),
                    onMenuTap: _openExerciseSearch,
                  ),
                  const SizedBox(height: 14),
                  _HiitEntryCard(
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.hiitWorkouts),
                  ),
                  const SizedBox(height: 10),
                  _RepTrackersEntryCard(
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.repTrackers),
                  ),
                  const SizedBox(height: 14),
                  SelectionSummaryCard(
                    dateLabel: preset.dateLabel,
                    title: preset.title,
                    description: preset.description,
                    exerciseCount: exerciseCount,
                    totalSets: totalSets,
                    estimatedTime: preset.estimatedTime,
                    levelCode: preset.levelCode,
                  ),
                  const SizedBox(height: 18),
                  WeeklyMicrocycleStrip(
                    days: _microcycleDays,
                    selectedIndex: _selectedDayIndex,
                    progressLabel: preset.cycleProgressLabel,
                    onSelectDay: _handleSelectDay,
                  ),
                  const SizedBox(height: 20),
                  WorkoutActionsHeader(
                    subtitle:
                        '$exerciseCount planned exercises • ${preset.volumeFocus}',
                    onEditTap: () => _showPreviewMessage(
                      'Workout editor coming in a later sprint',
                    ),
                    onAddMoveTap: _openExerciseSearch,
                    onReorderTap: () => _showPreviewMessage(
                      'Reorder moves coming in a later sprint',
                    ),
                    onSwapAllTap: () => _showPreviewMessage(
                      'Swap all exercises coming in a later sprint',
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final exercise in preset.exercises) ...[
                    PlannedExerciseCard(
                      item: exercise,
                      onTap: () => _showPreviewMessage(
                        '${exercise.name} • ${exercise.sets} sets x ${exercise.reps} reps',
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 8),
                  RecoveryTipCard(
                    title: preset.recoveryTitle,
                    body: preset.recoveryBody,
                  ),
                  const SizedBox(height: 16),
                  RoutineSnapshotBar(
                    snapshotSummary: snapshotSummary,
                    onStartWorkout: () => _showPreviewMessage(
                      'Starting ${preset.title} session…',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: ScanButton.forComingSoon(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: DashboardBottomNav.forTab(context, selectedIndex: 1),
    );
  }
}

/// Entry point to the HIIT & Functional module (intervals, functional
/// training, calisthenics and CrossFit-style WODs) from the Workout page.
class _HiitEntryCard extends StatelessWidget {
  final VoidCallback onTap;

  const _HiitEntryCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1A262B),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFE85D26).withAlpha(38),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: Color(0xFFE85D26),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HIIT & FUNCTIONAL',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Intervals • Functional • Calisthenics • CrossFit WODs',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(0xFFB0BEC5), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFFE85D26)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RepTrackersEntryCard extends StatelessWidget {
  final VoidCallback onTap;

  const _RepTrackersEntryCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: ProfileColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCF2EE),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.sports_gymnastics,
                  color: Color(0xFF1F7A70),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PULL-UP & PUSH-UP TRACKERS',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ProfileColors.dark,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Count reps, rest between sets and beat your daily goal',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ProfileColors.mid,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF1F7A70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutDayPreset {
  final String cycleProgressLabel;
  final String dateLabel;
  final String title;
  final String description;
  final String estimatedTime;
  final String snapshotTime;
  final String levelCode;
  final String volumeFocus;
  final String recoveryTitle;
  final String recoveryBody;
  final List<PlannedExerciseItem> exercises;

  const _WorkoutDayPreset({
    required this.cycleProgressLabel,
    required this.dateLabel,
    required this.title,
    required this.description,
    required this.estimatedTime,
    required this.snapshotTime,
    required this.levelCode,
    required this.volumeFocus,
    required this.recoveryTitle,
    required this.recoveryBody,
    required this.exercises,
  });
}
