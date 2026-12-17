import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/completed_workout.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/view/workout_history/widgets/history_exercise_tile.dart';
import 'package:resolve/view/workout_history/widgets/history_formatters.dart';

class WorkoutHistoryDetailScreen extends StatelessWidget {
  final CompletedWorkout workout;

  const WorkoutHistoryDetailScreen({
    super.key,
    required this.workout,
  });

  void _repeatWorkout(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WorkoutSessionScreen(
          session: workout.toWorkoutSession(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final heroTag = HistoryFormatters.heroTagForWorkout(
      workout.id,
      workout.date,
    );

    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Workout Details',
          style: AppTextStyles.headlineSm.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailOverviewCard(workout: workout, heroTag: heroTag),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Exercises',
                      style: AppTextStyles.headlineSm.copyWith(
                        color: ProfileColors.dark,
                      ),
                    ),
                  ),
                  Text(
                    '${workout.exerciseCount} '
                    '${workout.exerciseCount == 1 ? 'exercise' : 'exercises'}',
                    style: AppTextStyles.labelMd.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (workout.exercises.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ProfileColors.border),
                  ),
                  child: Text(
                    'No exercises were recorded in this session.',
                    style: AppTextStyles.bodyMd.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                )
              else
                for (int i = 0; i < workout.exercises.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  HistoryExerciseTile(
                    completedExercise: workout.exercises[i],
                    initiallyExpanded: i == 0,
                  ),
                ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(
              top: BorderSide(color: ProfileColors.border),
            ),
            boxShadow: [
              BoxShadow(
                color: ProfileColors.dark.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _repeatWorkout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: ProfileColors.dark,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.replay_rounded, color: ProfileColors.accent),
              label: Text(
                'Repeat Workout',
                style: AppTextStyles.labelLg.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailOverviewCard extends StatelessWidget {
  final CompletedWorkout workout;
  final String heroTag;

  const _DetailOverviewCard({
    required this.workout,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ProfileColors.dark,
            ProfileColors.mid,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: heroTag,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: ProfileColors.accent.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    HistoryFormatters.trainingTypeIcon(workout.trainingType),
                    color: Colors.white,
                    size: 25,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.title,
                      style: AppTextStyles.headlineLg.copyWith(
                        color: Colors.white,
                        fontSize: 22,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${HistoryFormatters.formatShortDate(workout.date)} • '
                      '${HistoryFormatters.formatTime(workout.date)}',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _OverviewBadge(
                icon: HistoryFormatters.trainingTypeIcon(workout.trainingType),
                label: HistoryFormatters.trainingTypeLabel(workout.trainingType),
              ),
              _OverviewBadge(
                icon: Icons.timer_outlined,
                label: HistoryFormatters.formatDuration(
                  workout.durationSeconds,
                ),
              ),
              _OverviewBadge(
                icon: Icons.layers_outlined,
                label: '${workout.totalSets} sets',
              ),
              _OverviewBadge(
                icon: Icons.monitor_weight_outlined,
                label: HistoryFormatters.formatWeight(workout.totalVolumeKg),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _OverviewBadge({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ProfileColors.accent.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: ProfileColors.accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
