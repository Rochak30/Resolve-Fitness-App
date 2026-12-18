// Owner: Rochak

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/hiit_workout.dart';
import 'package:resolve/model/home_workout.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/model/workout_session.dart';
import 'package:resolve/repository/exercise_guide_repository_impl.dart';
import 'package:resolve/view/workout/exercise_guide_screen.dart';
import 'package:resolve/view/workout/widgets/exercise_card.dart';
import 'package:resolve/view/workout/widgets/exercise_progress_bar.dart';
import 'package:resolve/view/workout/widgets/logged_sets.dart';
import 'package:resolve/view/workout/widgets/rest_timer_card.dart';
import 'package:resolve/view/workout/widgets/set_card.dart';
import 'package:resolve/view/workout/widgets/workout_bottom_bar.dart';
import 'package:resolve/view/workout/widgets/workout_header.dart';
import 'package:resolve/view/workout/widgets/workout_summary.dart';
import 'package:resolve/viewmodel/exercise_guide_viewmodel.dart';
import 'package:resolve/viewmodel/hiit_workout_viewmodel.dart';
import 'package:resolve/viewmodel/home_workout_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';

class WorkoutSessionScreen extends StatefulWidget {
  // A workout picked from a program. Leave it empty for today's workout.
  final WorkoutSession? session;
  final WorkoutSession? initialSession;
  final HomeWorkout? homeWorkout;
  final HiitWorkout? hiitWorkout;

  const WorkoutSessionScreen({
    super.key,
    this.session,
    this.initialSession,
    this.homeWorkout,
    this.hiitWorkout,
  });

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  // ---------- Timer ----------
  Timer? _timer;
  int _seconds = 0;
  int _restLeft = 0; // Seconds of rest left. 0 means not resting.
  bool _recordedCompletion = false;

  // ---------- Load the workout ----------
  @override
  void initState() {
    super.initState();
    // Waits for the first frame, so the screen is ready to be updated.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<WorkoutViewModel>();
      final chosen = widget.session ?? widget.initialSession;
      if (chosen != null) {
        vm.loadSession(chosen);
      } else {
        vm.load();
      }
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    // The workout clock stops once the workout is finished.
    if (context.read<WorkoutViewModel>().isFinished) return;

    setState(() {
      _seconds++;
      if (_restLeft > 0) _restLeft--;
    });
  }

  // ---------- Actions ----------
  void _openGuide(WorkoutExercise exercise) {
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
                child: ExerciseGuideScreen(exerciseId: exercise.id),
              )
            : ChangeNotifierProvider(
                create: (_) => ExerciseGuideViewModel(
                  repository: ExerciseGuideRepositoryImpl(),
                ),
                child: ExerciseGuideScreen(exerciseId: exercise.id),
              ),
      ),
    );
  }

  void _recordIfFinished(WorkoutViewModel viewModel) {
    if (_recordedCompletion || !viewModel.isFinished) return;

    final hiitWorkout = widget.hiitWorkout;
    if (hiitWorkout != null) {
      _recordedCompletion = true;
      try {
        context.read<HiitWorkoutViewModel>().recordSessionCompletion(
          workout: hiitWorkout,
          durationSeconds: _seconds,
          completedSets: viewModel.completedSets,
          totalVolume: viewModel.totalVolume,
        );
      } on ProviderNotFoundException {
        // Safe when rendered without HiitWorkoutViewModel.
      }
      return;
    }

    final homeWorkout = widget.homeWorkout;
    if (homeWorkout == null) return;

    _recordedCompletion = true;
    try {
      context.read<HomeWorkoutViewModel>().recordSessionCompletion(
        workout: homeWorkout,
        durationSeconds: _seconds,
        completedSets: viewModel.completedSets,
        totalVolume: viewModel.totalVolume,
      );
    } on ProviderNotFoundException {
      // Safe when WorkoutSessionScreen is rendered without HomeWorkoutViewModel.
    }
  }

  void _logSet() {
    final WorkoutViewModel viewModel = context.read<WorkoutViewModel>();
    final int rest = viewModel.exercise!.restSeconds;
    viewModel.logSet();
    _recordIfFinished(viewModel);
    // No rest needed after the very last set.
    setState(() => _restLeft = viewModel.isFinished ? 0 : rest);
  }

  void _skipExercise() {
    final WorkoutViewModel viewModel = context.read<WorkoutViewModel>();
    viewModel.skipExercise();
    _recordIfFinished(viewModel);
    setState(() => _restLeft = 0);
  }

  void _openIntervalTimer() {
    Navigator.of(context).pushNamed(AppRoutes.intervalTimer);
  }

  Future<void> _askToEnd() async {
    final bool? end = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End workout?'),
        content: const Text('The sets you logged today will not be saved yet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep going'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('End workout'),
          ),
        ],
      ),
    );
    if (end == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final WorkoutViewModel viewModel = context.watch<WorkoutViewModel>();

    // Asks first when the phone's back button is pressed mid-workout.
    return PopScope(
      canPop: viewModel.session == null || viewModel.isFinished,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _askToEnd();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(child: _buildBody(viewModel)),
      ),
    );
  }

  // ---------- Page content ----------
  Widget _buildBody(WorkoutViewModel viewModel) {
    if (viewModel.isFinished) {
      return WorkoutSummary(
        seconds: _seconds,
        sets: viewModel.completedSets,
        volume: viewModel.totalVolume,
        doneLabel: widget.hiitWorkout != null
            ? 'Back to HIIT workouts'
            : widget.homeWorkout != null
            ? 'Back to home workout'
            : 'Back to dashboard',
        onDone: () => Navigator.pop(context),
      );
    }

    final WorkoutExercise? exercise = viewModel.exercise;

    // Nothing to show yet: either still loading, or loading failed.
    if (exercise == null) {
      if (viewModel.errorMessage == null) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.green),
        );
      }
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(viewModel.errorMessage!),
            TextButton(
              onPressed: () =>
                  viewModel.load(widget.session ?? widget.initialSession),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // ---------- Header ----------
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: WorkoutHeader(
            title: viewModel.session!.title,
            seconds: _seconds,
            onClose: _askToEnd,
            onGuide: () => _openGuide(exercise),
            onEnd: _askToEnd,
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                // ---------- Progress ----------
                ExerciseProgressBar(
                  current: viewModel.exerciseIndex,
                  total: viewModel.session!.exercises.length,
                  percent: viewModel.percentComplete,
                ),
                const SizedBox(height: 16),

                // ---------- Current exercise ----------
                ExerciseCard(
                  exercise: exercise,
                  onGuide: () => _openGuide(exercise),
                ),
                const SizedBox(height: 14),

                // ---------- Current set ----------
                SetCard(
                  exercise: exercise,
                  currentSet: viewModel.currentSet,
                  kg: viewModel.kg,
                  onKgChange: viewModel.changeKg,
                  reps: viewModel.reps,
                  onRepsChange: viewModel.changeReps,
                  rpe: viewModel.rpe,
                  onRpeSelected: viewModel.selectRpe,
                ),

                // ---------- Sets already done ----------
                LoggedSets(
                  sets: viewModel.currentLogs,
                  isBodyweight: exercise.targetKg == 0,
                ),
              ],
            ),
          ),
        ),

        // ---------- Rest timer or log button ----------
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: _restLeft > 0
              ? RestTimerCard(
                  secondsLeft: _restLeft,
                  onAddTime: () => setState(() => _restLeft += 15),
                  onSkip: () => setState(() => _restLeft = 0),
                )
              : WorkoutBottomBar(
                  setNumber: viewModel.currentSet,
                  restSeconds: exercise.restSeconds,
                  nextName: viewModel.nextExercise?.name,
                  onLogSet: _logSet,
                  onSkipExercise: _skipExercise,
                  onIntervalTimer: _openIntervalTimer,
                ),
        ),
      ],
    );
  }
}
