import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/home_workout.dart';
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
import 'package:resolve/viewmodel/home_workout_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';

/// Preview screen for a selected [HomeWorkout], reusing the existing
/// session preview cards before launching [WorkoutSessionScreen].
class HomeWorkoutDetailScreen extends StatelessWidget {
  final HomeWorkout workout;
  final String avatarInitials;

  const HomeWorkoutDetailScreen({
    super.key,
    required this.workout,
    this.avatarInitials = 'AS',
  });

  static IconData _iconForCategory(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('mobility') || normalized.contains('stretch')) {
      return Icons.self_improvement_rounded;
    }
    if (normalized.contains('cardio') || normalized.contains('metcon')) {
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
                  homeWorkout: workout,
                ),
              )
            : ChangeNotifierProvider(
                create: (_) =>
                    WorkoutViewModel(repository: WorkoutRepositoryImpl()),
                child: WorkoutSessionScreen(
                  initialSession: session,
                  homeWorkout: workout,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    HomeWorkoutViewModel? homeVm;
    try {
      homeVm = context.watch<HomeWorkoutViewModel>();
    } on ProviderNotFoundException {
      homeVm = null;
    }

    final isFavorite = homeVm?.isFavorite(workout.id) ?? false;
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
            onAvatarTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SelectionContextBar(
                    programSubtitle: 'HOME WORKOUTS',
                    programTitle: workout.focus.badgeLabel,
                    onBack: () => Navigator.of(context).pop(),
                    trailing: SelectionCircleButton(
                      icon: isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: isFavorite ? AppColors.green : ProfileColors.dark,
                      tooltip: isFavorite
                          ? 'Remove from favorites'
                          : 'Save to favorites',
                      onTap: () => homeVm?.toggleFavorite(workout.id),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SelectionSummaryCard(
                    dateLabel: 'NO EQUIPMENT • ${workout.restLabel.toUpperCase()}',
                    title: workout.title,
                    description: workout.subtitle,
                    exerciseCount: workout.moveCount,
                    totalSets: workout.totalSets,
                    estimatedTime: '${workout.durationMinutes}m',
                    levelCode: workout.levelCode,
                  ),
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
                    title: 'HOME RECOVERY TIP',
                    body: workout.recoveryTip,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const IntervalTimerScreen(),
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
