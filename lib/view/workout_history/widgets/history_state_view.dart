import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';

class HistoryStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const HistoryStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  factory HistoryStateView.empty({required VoidCallback onStartWorkout}) {
    return HistoryStateView(
      icon: Icons.history_toggle_off_rounded,
      title: 'No workouts yet',
      message:
          'Complete a gym workout and your sessions, sets, and progress will appear here.',
      actionLabel: 'Start a workout',
      onAction: onStartWorkout,
    );
  }

  factory HistoryStateView.noResults({required VoidCallback onClearFilters}) {
    return HistoryStateView(
      icon: Icons.filter_alt_off_outlined,
      title: 'No matching workouts',
      message: 'Try changing or clearing your active filters to see more logs.',
      actionLabel: 'Clear filters',
      onAction: onClearFilters,
    );
  }

  factory HistoryStateView.error({
    required String message,
    required VoidCallback onRetry,
  }) {
    return HistoryStateView(
      icon: Icons.cloud_off_rounded,
      title: 'Could not load history',
      message: message,
      actionLabel: 'Retry',
      onAction: onRetry,
    );
  }

  factory HistoryStateView.notSignedIn({VoidCallback? onLogin}) {
    return HistoryStateView(
      icon: Icons.lock_outline_rounded,
      title: 'Please log in',
      message: 'Sign in to view and save your personal workout history.',
      actionLabel: onLogin != null ? 'Log in' : null,
      onAction: onLogin,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ProfileColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: ProfileColors.accent.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: ProfileColors.dark,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineSm.copyWith(
                  color: ProfileColors.dark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(
                  color: ProfileColors.mid,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ProfileColors.dark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    actionLabel!,
                    style: AppTextStyles.labelLg.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
