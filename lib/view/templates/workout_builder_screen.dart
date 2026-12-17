// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_template.dart';
import 'package:resolve/view/templates/exercise_picker_screen.dart';
import 'package:resolve/view/templates/widgets/builder_exercise_card.dart';
import 'package:resolve/view/widgets/app_text_field.dart';
import 'package:resolve/viewmodel/workout_builder_viewmodel.dart';

// Builds a new workout, or changes a saved one when a template is given.
class WorkoutBuilderScreen extends StatefulWidget {
  final WorkoutTemplate? template;

  const WorkoutBuilderScreen({super.key, this.template});

  @override
  State<WorkoutBuilderScreen> createState() => _WorkoutBuilderScreenState();
}

class _WorkoutBuilderScreenState extends State<WorkoutBuilderScreen> {
  late final TextEditingController _nameController;

  // ---------- Start the draft ----------
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.template?.name ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutBuilderViewModel>().start(widget.template);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // ---------- Actions ----------
  void _openPicker() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ExercisePickerScreen()),
    );
  }

  Future<void> _save() async {
    final WorkoutBuilderViewModel viewModel = context
        .read<WorkoutBuilderViewModel>();
    final bool saved = await viewModel.save();
    if (!mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (saved) {
      messenger.showSnackBar(const SnackBar(content: Text('Template saved')));
      Navigator.pop(context);
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(viewModel.errorMessage ?? 'Could not save.')),
      );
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
        title: Text(
          widget.template == null ? 'Create template' : 'Edit template',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: _buildBody(viewModel),
      bottomNavigationBar: _buildSaveButton(viewModel),
    );
  }

  // ---------- Page content ----------
  Widget _buildBody(WorkoutBuilderViewModel viewModel) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ---------- Name ----------
        const Text(
          'Template name',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        AppTextField(
          hint: 'For example, Push Day',
          controller: _nameController,
          textInputAction: TextInputAction.done,
          onChanged: viewModel.setName,
        ),
        const SizedBox(height: 24),

        // ---------- Exercises ----------
        Row(
          children: [
            const Expanded(
              child: Text(
                'Exercises',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            GestureDetector(
              onTap: _openPicker,
              child: const Row(
                children: [
                  Icon(Icons.add, size: 18, color: AppColors.green),
                  SizedBox(width: 2),
                  Text(
                    'Add exercise',
                    style: TextStyle(
                      color: AppColors.green,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Hold the handle and drag to change the order.',
          style: TextStyle(color: AppColors.grey, fontSize: 13),
        ),
        const SizedBox(height: 12),
        if (viewModel.exercises.isEmpty) _buildEmptyState(),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: viewModel.exercises.length,
          onReorderItem: viewModel.moveExercise,
          itemBuilder: (context, index) {
            final TemplateExercise exercise = viewModel.exercises[index];
            return Padding(
              key: ValueKey(exercise.exerciseId),
              padding: const EdgeInsets.only(bottom: 12),
              child: BuilderExerciseCard(exercise: exercise, index: index),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(Icons.fitness_center, color: AppColors.teal, size: 32),
          SizedBox(height: 8),
          Text(
            'No exercises yet. Tap "Add exercise" to pick some.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ---------- Save button ----------
  Widget _buildSaveButton(WorkoutBuilderViewModel viewModel) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: viewModel.canSave && !viewModel.isSaving ? _save : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.mint,
              disabledForegroundColor: AppColors.green,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              viewModel.isSaving ? 'Saving...' : 'Save template',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
