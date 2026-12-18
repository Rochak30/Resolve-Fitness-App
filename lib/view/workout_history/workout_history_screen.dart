import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/completed_workout.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout_history/widgets/history_filter_bar.dart';
import 'package:resolve/view/workout_history/widgets/history_formatters.dart';
import 'package:resolve/view/workout_history/widgets/history_state_view.dart';
import 'package:resolve/view/workout_history/widgets/history_summary_header.dart';
import 'package:resolve/view/workout_history/widgets/history_workout_card.dart';
import 'package:resolve/view/workout_history/workout_history_detail_screen.dart';
import 'package:resolve/viewmodel/workout_history_viewmodel.dart';

class WorkoutHistoryScreen extends StatefulWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  State<WorkoutHistoryScreen> createState() => _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends State<WorkoutHistoryScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _staggerController;
  bool _hasPlayedIntro = false;
  int _cachedActiveDaysLast7 = 0;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WorkoutHistoryViewModel>().load();
    });
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  void _ensureCardsAnimated(bool reduceMotion) {
    if (_hasPlayedIntro) return;
    _hasPlayedIntro = true;
    if (reduceMotion) {
      _staggerController.value = 1.0;
    } else {
      _staggerController.forward(from: 0);
    }
  }

  int _computeActiveDaysLast7(List<CompletedWorkout> workouts) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final windowStart = today.subtract(const Duration(days: 6));
    final Set<DateTime> activeDays = {};

    for (final workout in workouts) {
      final day = DateTime(
        workout.date.year,
        workout.date.month,
        workout.date.day,
      );
      if (!day.isBefore(windowStart) && !day.isAfter(today)) {
        activeDays.add(day);
      }
    }
    return activeDays.length.clamp(0, 7);
  }

  Future<void> _pickDate(WorkoutHistoryViewModel vm) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: vm.selectedDate ?? now,
      firstDate: DateTime(2020),
      lastDate: now.add(const Duration(days: 1)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ProfileColors.dark,
              onPrimary: Colors.white,
              secondary: ProfileColors.accent,
              surface: Colors.white,
              onSurface: ProfileColors.dark,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (!mounted || picked == null) return;
    vm.selectDate(picked);
  }

  void _openDetails(CompletedWorkout workout) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
        reverseTransitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => WorkoutHistoryDetailScreen(workout: workout),
        transitionsBuilder: (_, animation, _, child) {
          if (reduceMotion) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'History',
          style: AppTextStyles.headlineSm.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Consumer<WorkoutHistoryViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: ProfileColors.dark),
                    const SizedBox(height: 12),
                    Text(
                      'Loading workout history...',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: ProfileColors.mid,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (vm.notSignedIn) {
              return HistoryStateView.notSignedIn(
                onLogin: () => Navigator.of(context).pushNamed(AppRoutes.login),
              );
            }

            if (vm.errorMessage != null) {
              return HistoryStateView.error(
                message: vm.errorMessage!,
                onRetry: vm.load,
              );
            }

            if (vm.isEmpty) {
              return HistoryStateView.empty(
                onStartWorkout: () =>
                    Navigator.of(context).pushNamed(AppRoutes.dailyWorkout),
              );
            }

            if (!vm.hasFilters) {
              _cachedActiveDaysLast7 = _computeActiveDaysLast7(vm.workouts);
            }

            if (vm.workouts.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _ensureCardsAnimated(reduceMotion);
              });
            }

            final grouped = vm.groupedByDate;
            final dateEntries = grouped.entries.toList();

            return RefreshIndicator(
              color: ProfileColors.dark,
              onRefresh: vm.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  HistorySummaryHeader(
                    totalWorkouts: vm.totalWorkouts,
                    totalDurationSeconds: vm.totalDurationSeconds,
                    activeDaysLast7: _cachedActiveDaysLast7,
                  ),
                  const SizedBox(height: 16),
                  HistoryFilterBar(
                    selectedTrainingType: vm.selectedTrainingType,
                    selectedDate: vm.selectedDate,
                    hasFilters: vm.hasFilters,
                    onSelectTrainingType: vm.selectTrainingType,
                    onPickDate: () => _pickDate(vm),
                    onClearFilters: vm.clearFilters,
                  ),
                  const SizedBox(height: 16),
                  if (vm.noResults)
                    HistoryStateView.noResults(onClearFilters: vm.clearFilters)
                  else
                    ..._buildGroupedTimeline(dateEntries, reduceMotion),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildGroupedTimeline(
    List<MapEntry<DateTime, List<CompletedWorkout>>> dateEntries,
    bool reduceMotion,
  ) {
    final List<Widget> widgets = [];
    int cardIndex = 0;

    for (int g = 0; g < dateEntries.length; g++) {
      final entry = dateEntries[g];
      if (g > 0) widgets.add(const SizedBox(height: 18));

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: ProfileColors.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  HistoryFormatters.formatGroupDate(entry.key),
                  style: AppTextStyles.labelLg.copyWith(
                    color: ProfileColors.dark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${entry.value.length} '
                '${entry.value.length == 1 ? 'session' : 'sessions'}',
                style: AppTextStyles.bodySm.copyWith(
                  color: ProfileColors.mid,
                ),
              ),
            ],
          ),
        ),
      );

      for (int i = 0; i < entry.value.length; i++) {
        final workout = entry.value[i];
        final currentIndex = cardIndex++;
        if (i > 0) widgets.add(const SizedBox(height: 12));

        final card = HistoryWorkoutCard(
          workout: workout,
          onTap: () => _openDetails(workout),
        );

        if (reduceMotion) {
          widgets.add(card);
        } else {
          final start = (currentIndex * 0.08).clamp(0.0, 0.65);
          final end = (start + 0.35).clamp(0.0, 1.0);
          final animation = CurvedAnimation(
            parent: _staggerController,
            curve: Interval(start, end, curve: Curves.easeOutCubic),
          );
          widgets.add(
            FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.08),
                  end: Offset.zero,
                ).animate(animation),
                child: card,
              ),
            ),
          );
        }
      }
    }

    return widgets;
  }
}
