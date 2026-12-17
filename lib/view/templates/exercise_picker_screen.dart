// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/exercise.dart';
import 'package:resolve/view/dashboard/widgets/info_chip.dart';
import 'package:resolve/view/widgets/app_text_field.dart';
import 'package:resolve/viewmodel/workout_builder_viewmodel.dart';

// Lets the user tick the exercises to put in the workout.
class ExercisePickerScreen extends StatefulWidget {
  const ExercisePickerScreen({super.key});

  @override
  State<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends State<ExercisePickerScreen> {
  // ---------- Load the exercises ----------
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutBuilderViewModel>().loadLibrary();
    });
  }

  // ---------- Actions ----------
  void _toggle(WorkoutBuilderViewModel viewModel, Exercise exercise) {
    if (viewModel.isAdded(exercise.id)) {
      viewModel.removeExercise(exercise.id);
    } else {
      viewModel.addExercise(exercise);
    }
  }

  @override
  Widget build(BuildContext context) {
    final WorkoutBuilderViewModel viewModel = context
        .watch<WorkoutBuilderViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        title: const Text(
          'Add exercises',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          // ---------- Search and muscle chips ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: AppTextField(
              hint: 'Search exercises',
              prefixIcon: const Icon(Icons.search, color: AppColors.grey),
              onChanged: viewModel.setSearch,
            ),
          ),
          _buildMuscleChips(viewModel),
          const SizedBox(height: 8),

          // ---------- Exercises ----------
          Expanded(child: _buildList(viewModel)),
        ],
      ),
      bottomNavigationBar: _buildDoneButton(viewModel),
    );
  }

  // ---------- Muscle chips ----------
  Widget _buildMuscleChips(WorkoutBuilderViewModel viewModel) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip('All', viewModel.muscleFilter == null, () {
            viewModel.setMuscleFilter(null);
          }),
          for (final MuscleGroup muscle in MuscleGroup.values)
            _chip(muscle.label, viewModel.muscleFilter == muscle, () {
              viewModel.setMuscleFilter(muscle);
            }),
        ],
      ),
    );
  }

  Widget _chip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: AppColors.green,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.border),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textDark,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ---------- Exercise list ----------
  Widget _buildList(WorkoutBuilderViewModel viewModel) {
    if (viewModel.isLibraryLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green),
      );
    }

    if (viewModel.libraryError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(viewModel.libraryError!),
            TextButton(
              onPressed: viewModel.loadLibrary,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    final List<Exercise> results = viewModel.results;
    if (results.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No exercises found.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.grey, fontSize: 14),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: results.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final Exercise exercise = results[index];
        final bool isAdded = viewModel.isAdded(exercise.id);

        return GestureDetector(
          onTap: () => _toggle(viewModel, exercise),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isAdded ? AppColors.mint : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isAdded ? AppColors.green : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: [
                          InfoChip(text: exercise.muscleGroup.label),
                          InfoChip(
                            text: exercise.equipment.label,
                            isHighlighted: false,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  isAdded ? Icons.check_circle : Icons.add_circle_outline,
                  color: isAdded ? AppColors.green : AppColors.grey,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------- Done button ----------
  Widget _buildDoneButton(WorkoutBuilderViewModel viewModel) {
    final int count = viewModel.exercises.length;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              count == 0 ? 'Done' : 'Done ($count)',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
