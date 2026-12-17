// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_template.dart';
import 'package:resolve/view/dashboard/widgets/info_chip.dart';
import 'package:resolve/view/templates/widgets/stepper_field.dart';
import 'package:resolve/view/workout/widgets/format_kg.dart';
import 'package:resolve/viewmodel/workout_builder_viewmodel.dart';

// One exercise in the workout being built, with its sets, reps, weight and rest.
class BuilderExerciseCard extends StatelessWidget {
  final TemplateExercise exercise;
  final int index;

  const BuilderExerciseCard({
    super.key,
    required this.exercise,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final WorkoutBuilderViewModel viewModel = context
        .read<WorkoutBuilderViewModel>();
    final String id = exercise.exerciseId;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- Name, drag handle and remove ----------
          Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(Icons.drag_handle, color: AppColors.grey),
                ),
              ),
              Expanded(
                child: Text(
                  exercise.name,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => viewModel.removeExercise(id),
                tooltip: 'Remove ${exercise.name}',
                icon: const Icon(Icons.close, size: 20),
                color: AppColors.grey,
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              InfoChip(text: exercise.muscle),
              InfoChip(text: exercise.equipment, isHighlighted: false),
            ],
          ),
          const SizedBox(height: 12),

          // ---------- Sets and reps ----------
          Row(
            children: [
              Expanded(
                child: StepperField(
                  label: 'Sets',
                  value: '${exercise.sets}',
                  onMinus: () => viewModel.changeSets(id, -1),
                  onPlus: () => viewModel.changeSets(id, 1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StepperField(
                  label: 'Reps',
                  value: '${exercise.reps}',
                  onMinus: () => viewModel.changeReps(id, -1),
                  onPlus: () => viewModel.changeReps(id, 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ---------- Weight and rest ----------
          Row(
            children: [
              Expanded(
                child: StepperField(
                  label: 'Weight',
                  value: exercise.kg == 0
                      ? 'Bodyweight'
                      : '${formatKg(exercise.kg)} kg',
                  onMinus: () => viewModel.changeKg(id, -2.5),
                  onPlus: () => viewModel.changeKg(id, 2.5),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StepperField(
                  label: 'Rest',
                  value: '${exercise.restSeconds} s',
                  onMinus: () => viewModel.changeRest(id, -15),
                  onPlus: () => viewModel.changeRest(id, 15),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
