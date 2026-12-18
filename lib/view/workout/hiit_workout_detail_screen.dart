import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/hiit_workout.dart';
import 'package:resolve/repository/exercise_guide_repository_impl.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_header_and_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_plan_sections.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout/exercise_guide_screen.dart';
import 'package:resolve/view/workout/interval_timer_screen.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/viewmodel/exercise_guide_viewmodel.dart';
import 'package:resolve/viewmodel/hiit_workout_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';

/// Preview screen for a selected [HiitWorkout]: interval structure,
/// exercise list, recovery tip, pre-seeded interval timer and session start
/// (which records completion back into the HIIT module).
class HiitWorkoutDetailScreen extends StatelessWidget {
  final HiitWorkout workout;
  final String avatarInitials;

  const HiitWorkoutDetailScreen({
    super.key,
    required this.workout,
    this.avatarInitials = 'AS',
  });

  static IconData _iconForCategory(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('mobility') || normalized.contains('stretch')) {
      return Icons.self_improvement_rounded;
    }
    if (normalized.contains('cardio') ||
        normalized.contains('metcon') ||
        normalized.contains('conditioning')) {
      return Icons.directions_run_rounded;
    }
    if (normalized.contains('core') || normalized.contains('oblique')) {
      return Icons.bolt_rounded;
    }
    return Icons.accessibility_new_rounded;
  }

  void _openExerciseGuide(BuildContext context, String exerciseId) {
    ExerciseGuideViewModel? existingVm;
    try {
      existingVm = context.read<ExerciseGuideViewModel>();
    } on ProviderNotFoundException {
      existingVm = null;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => existingVm != null
            ? ChangeNotifierProvider.value(
                value: existingVm,
                child: ExerciseGuideScreen(exerciseId: exerciseId),
              )
            : ChangeNotifierProvider(
                create: (_) => ExerciseGuideViewModel(
                  repository: ExerciseGuideRepositoryImpl(),
                ),
                child: ExerciseGuideScreen(exerciseId: exerciseId),
              ),
      ),
    );
  }

  void _startWorkout(BuildContext context) {
    WorkoutViewModel? existingVm;
    try {
      existingVm = context.read<WorkoutViewModel>();
    } on ProviderNotFoundException {
      existingVm = null;
    }

    final session = workout.toWorkoutSession();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => existingVm != null
            ? ChangeNotifierProvider.value(
                value: existingVm,
                child: WorkoutSessionScreen(
                  initialSession: session,
                  hiitWorkout: workout,
                ),
              )
            : ChangeNotifierProvider(
                create: (_) =>
                    WorkoutViewModel(repository: WorkoutRepositoryImpl()),
                child: WorkoutSessionScreen(
                  initialSession: session,
                  hiitWorkout: workout,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    HiitWorkoutViewModel? hiitVm;
    try {
      hiitVm = context.watch<HiitWorkoutViewModel>();
    } on ProviderNotFoundException {
      hiitVm = null;
    }

    final isFavorite = hiitVm?.isFavorite(workout.id) ?? false;
    final isCompleted = hiitVm?.isCompleted(workout.id) ?? false;
    final exercises = workout.exercises;
    final snapshotSummary =
        '${workout.moveCount} MOVES • ${workout.totalSets} SETS • ~${workout.durationMinutes} MIN';

    return Scaffold(
      backgroundColor: ProfileColors.background,
      body: Column(
        children: [
          SelectionTopBar(
            showNotifications: false,
            avatarInitials: avatarInitials,
            onNotificationsTap: () {},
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
                    programSubtitle: 'HIIT & FUNCTIONAL',
                    programTitle: workout.category.badgeLabel,
                    onBack: () => Navigator.of(context).pop(),
                    trailing: SelectionCircleButton(
                      icon: isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: isFavorite
                          ? const Color(0xFFE85D26)
                          : ProfileColors.dark,
                      tooltip: isFavorite
                          ? 'Remove from favorites'
                          : 'Save to favorites',
                      onTap: () => hiitVm?.toggleFavorite(workout.id),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SelectionSummaryCard(
                    dateLabel:
                        '${workout.category.badgeLabel} • ${workout.intervalLabel}',
                    title: workout.title,
                    description: workout.subtitle,
                    exerciseCount: workout.moveCount,
                    totalSets: workout.totalSets,
                    estimatedTime: '${workout.durationMinutes}m',
                    levelCode: workout.levelCode,
                  ),
                  const SizedBox(height: 14),
                  _IntervalStructureCard(workout: workout),
                  if (isCompleted) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F4EC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.teal),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.green,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Completed — nice work. Run it again to beat your last time.',
                            style: AppTextStyles.bodyMd.copyWith(
                              color: ProfileColors.dark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  for (int i = 0; i < exercises.length; i++) ...[
                    PlannedExerciseCard(
                      item: PlannedExerciseItem(
                        order: i + 1,
                        name: exercises[i].name,
                        tag: exercises[i].category,
                        sets: exercises[i].sets,
                        reps: exercises[i].targetReps,
                        restSeconds: exercises[i].restSeconds,
                        icon: _iconForCategory(exercises[i].category),
                      ),
                      onTap: () => _openExerciseGuide(context, exercises[i].id),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 8),
                  RecoveryTipCard(
                    title: 'RECOVERY TIP',
                    body: workout.recoveryTip,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => IntervalTimerScreen(
                          initialWorkSeconds: workout.workSeconds,
                          initialRestSeconds: workout.restSeconds,
                          initialRounds: workout.rounds,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.timer_outlined, size: 18),
                    label: const Text(
                      'INTERVAL TIMER',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.green,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.teal),
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  RoutineSnapshotBar(
                    snapshotSummary: snapshotSummary,
                    onStartWorkout: () => _startWorkout(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: ScanButton.forComingSoon(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: DashboardBottomNav.forTab(
        context,
        selectedIndex: 1,
        onCurrentTabTap: () => Navigator.of(context).pop(),
      ),
    );
  }
}

/// Work/rest/rounds/equipment structure of the workout, at a glance.
class _IntervalStructureCard extends StatelessWidget {
  final HiitWorkout workout;

  const _IntervalStructureCard({required this.workout});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'INTERVAL STRUCTURE',
            style: AppTextStyles.labelSm.copyWith(
              letterSpacing: 0.8,
              color: const Color(0xFFE85D26),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _StructureCell(
                label: 'WORK',
                value: '${workout.workSeconds}s',
                highlight: true,
              ),
              _StructureCell(label: 'REST', value: '${workout.restSeconds}s'),
              _StructureCell(label: 'ROUNDS', value: '${workout.rounds}'),
              _StructureCell(
                label: 'LEVEL',
                value: workout.level.label.toUpperCase(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.fitness_center_rounded,
                size: 16,
                color: ProfileColors.mid,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  workout.equipmentLabel,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: ProfileColors.mid,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StructureCell extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StructureCell({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: AppTextStyles.headlineSm.copyWith(
                fontWeight: FontWeight.w800,
                color: highlight ? const Color(0xFFE85D26) : ProfileColors.dark,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              fontSize: 9.5,
              letterSpacing: 0.4,
              color: ProfileColors.mid,
            ),
          ),
        ],
      ),
    );
  }
}
