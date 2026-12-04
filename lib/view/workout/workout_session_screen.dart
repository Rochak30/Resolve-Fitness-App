// Owner: Rochak

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/view/workout/widgets/exercise_card.dart';
import 'package:resolve/view/workout/widgets/exercise_progress_bar.dart';
import 'package:resolve/view/workout/widgets/set_card.dart';
import 'package:resolve/view/workout/widgets/workout_header.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';

class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen({super.key});

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  // ---------- Timer ----------
  Timer? _timer;
  int _seconds = 0;

  // ---------- Load the workout ----------
  @override
  void initState() {
    super.initState();
    // Waits for the first frame, so the screen is ready to be updated.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutViewModel>().load();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    setState(() {
      _seconds++;
    });
  }

  // ---------- Actions ----------
  void _openGuide(WorkoutExercise exercise) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('The guide for ${exercise.name} is coming soon')),
    );
  }

  void _close() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    final WorkoutViewModel viewModel = context.watch<WorkoutViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: _buildBody(viewModel)),
    );
  }

  // ---------- Page content ----------
  Widget _buildBody(WorkoutViewModel viewModel) {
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
              onPressed: viewModel.load,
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
            onClose: _close,
            onGuide: () => _openGuide(exercise),
            onEnd: _close,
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}
