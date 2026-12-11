import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/daily_workout/widgets/daily_exercise_tile.dart';
import 'package:resolve/view/daily_workout/widgets/daily_hero_card.dart';
import 'package:resolve/view/daily_workout/widgets/daily_rest_day_card.dart';
import 'package:resolve/view/daily_workout/widgets/daily_start_button.dart';
import 'package:resolve/view/daily_workout/widgets/daily_workout_header.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/viewmodel/daily_workout_viewmodel.dart';

class DailyWorkoutScreen extends StatefulWidget {
  const DailyWorkoutScreen({super.key});

  @override
  State<DailyWorkoutScreen> createState() => _DailyWorkoutScreenState();
}

class _DailyWorkoutScreenState extends State<DailyWorkoutScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _staggerCtrl;
  final Set<String> _checkedExerciseIds = {};
  bool _hasAnimatedEntrance = false;

  @override
  void initState() {
    super.initState();
    _staggerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DailyWorkoutViewModel>().load();
    });
  }

  @override
  void dispose() {
    _staggerCtrl.dispose();
    super.dispose();
  }

  void _triggerStaggerOnce() {
    if (_hasAnimatedEntrance) return;
    _hasAnimatedEntrance = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _staggerCtrl.forward(from: 0);
    });
  }

  void _toggleExerciseChecked(String exerciseId) {
    setState(() {
      if (!_checkedExerciseIds.remove(exerciseId)) {
        _checkedExerciseIds.add(exerciseId);
      }
    });
  }

  void _startWorkout() {
    Navigator.of(context).pushNamed(AppRoutes.workoutSession);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DailyWorkoutViewModel>();
    final showStartButton = !vm.isLoading &&
        vm.errorMessage == null &&
        !vm.isRestDay &&
        vm.todayExercises.isNotEmpty;

    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Today's Workout",
          style: AppTextStyles.headlineSm.copyWith(color: Colors.white),
        ),
      ),
      body: _buildBody(context, vm),
      bottomNavigationBar: showStartButton
          ? Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: ProfileColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: DailyStartButton(onPressed: _startWorkout),
              ),
            )
          : null,
    );
  }

  Widget _buildBody(BuildContext context, DailyWorkoutViewModel vm) {
    if (vm.isLoading && vm.todayPlan == null) {
      return const _DailyLoadingState();
    }

    if (vm.errorMessage != null) {
      return _DailyErrorState(
        message: vm.errorMessage!,
        onRetry: () => context.read<DailyWorkoutViewModel>().load(),
      );
    }

    final now = DateTime.now();
    final plan = vm.todayPlan;

    if (vm.isRestDay) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DailyWorkoutHeader(date: now),
            const SizedBox(height: 18),
            _DailyFadeSlideIn(
              delayMs: 40,
              child: DailyRestDayCard(description: plan?.description),
            ),
          ],
        ),
      );
    }

    if (plan == null || vm.isEmpty || vm.todayExercises.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DailyWorkoutHeader(date: now),
            const SizedBox(height: 18),
            _DailyEmptyState(
              onRefresh: () => context.read<DailyWorkoutViewModel>().load(),
            ),
          ],
        ),
      );
    }

    final exercises = vm.todayExercises;
    _triggerStaggerOnce();
    final checkedCount = exercises
        .where((item) => _checkedExerciseIds.contains(item.id))
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DailyWorkoutHeader(date: now),
          const SizedBox(height: 18),
          _DailyFadeSlideIn(
            delayMs: 40,
            child: DailyHeroCard(
              plan: plan,
              totalExercises: vm.totalExercises,
              estimatedMinutes: vm.estimatedMinutes,
              completedCount: checkedCount,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  "TODAY'S EXERCISES",
                  style: AppTextStyles.labelSm.copyWith(
                    color: ProfileColors.mid,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              Text(
                '${vm.totalExercises} ${vm.totalExercises == 1 ? 'move' : 'moves'}',
                style: AppTextStyles.labelMd.copyWith(color: ProfileColors.mid),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < exercises.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _DailyStaggeredTile(
              controller: _staggerCtrl,
              index: i,
              child: DailyExerciseTile(
                item: exercises[i],
                isChecked: _checkedExerciseIds.contains(exercises[i].id),
                onToggle: () => _toggleExerciseChecked(exercises[i].id),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DailyStaggeredTile extends StatelessWidget {
  final AnimationController controller;
  final int index;
  final Widget child;

  const _DailyStaggeredTile({
    required this.controller,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final start = (0.08 * index).clamp(0.0, 0.55);
    final end = (start + 0.45).clamp(0.45, 1.0);
    final curved = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(curved);

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: slide,
        child: child,
      ),
    );
  }
}

class _DailyFadeSlideIn extends StatelessWidget {
  final int delayMs;
  final Widget child;

  const _DailyFadeSlideIn({
    required this.delayMs,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 240 + delayMs),
      curve: Curves.easeOut,
      builder: (context, value, widgetChild) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: widgetChild,
          ),
        );
      },
      child: child,
    );
  }
}

class _DailyLoadingState extends StatelessWidget {
  const _DailyLoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(ProfileColors.accent),
          ),
          const SizedBox(height: 16),
          Text(
            "Loading today's workout...",
            style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
          ),
        ],
      ),
    );
  }
}

class _DailyErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _DailyErrorState({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: ProfileColors.mid,
            ),
            const SizedBox(height: 14),
            Text(
              "Could not load today's workout",
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineSm.copyWith(
                color: ProfileColors.dark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                'Try again',
                style: AppTextStyles.labelMd.copyWith(
                  color: ProfileColors.dark,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ProfileColors.accent,
                foregroundColor: ProfileColors.dark,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyEmptyState extends StatelessWidget {
  final VoidCallback onRefresh;

  const _DailyEmptyState({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ProfileColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.fitness_center_outlined,
            size: 52,
            color: ProfileColors.mid,
          ),
          const SizedBox(height: 14),
          Text(
            'No workout scheduled yet',
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineSm.copyWith(
              color: ProfileColors.dark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We could not find exercises for today. Make sure your exercise catalog is loaded and try again.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(
              'Refresh',
              style: AppTextStyles.labelMd.copyWith(color: ProfileColors.dark),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: ProfileColors.accent,
              foregroundColor: ProfileColors.dark,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
