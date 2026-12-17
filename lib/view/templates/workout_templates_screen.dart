// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_template.dart';
import 'package:resolve/view/templates/widgets/template_card.dart';
import 'package:resolve/view/templates/workout_builder_screen.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/viewmodel/workout_template_viewmodel.dart';

// Shows the workouts the user saved, and lets them start, change or remove one.
class WorkoutTemplatesScreen extends StatefulWidget {
  const WorkoutTemplatesScreen({super.key});

  @override
  State<WorkoutTemplatesScreen> createState() => _WorkoutTemplatesScreenState();
}

class _WorkoutTemplatesScreenState extends State<WorkoutTemplatesScreen> {
  // ---------- Load the templates ----------
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutTemplateViewModel>().load();
    });
  }

  // ---------- Actions ----------
  Future<void> _openBuilder([WorkoutTemplate? template]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutBuilderScreen(template: template),
      ),
    );
    if (!mounted) return;
    context.read<WorkoutTemplateViewModel>().load();
  }

  void _startTemplate(WorkoutTemplate template) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutSessionScreen(session: template.toSession()),
      ),
    );
  }

  Future<void> _confirmDelete(WorkoutTemplate template) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete template?'),
        content: Text('"${template.name}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final bool deleted = await context
        .read<WorkoutTemplateViewModel>()
        .deleteTemplate(template.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted ? 'Template deleted' : 'Could not delete the template.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final WorkoutTemplateViewModel viewModel = context
        .watch<WorkoutTemplateViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        title: const Text(
          'My workout templates',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: _buildBody(viewModel),
      bottomNavigationBar: _buildCreateButton(),
    );
  }

  // ---------- Page content ----------
  Widget _buildBody(WorkoutTemplateViewModel viewModel) {
    if (viewModel.isLoading && viewModel.templates.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green),
      );
    }

    if (viewModel.errorMessage != null) {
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

    if (viewModel.templates.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.fitness_center, color: AppColors.teal, size: 40),
              SizedBox(height: 12),
              Text(
                'No templates yet',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Build your own workout once, then start it any time.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final WorkoutTemplate template in viewModel.templates)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TemplateCard(
              template: template,
              onStart: () => _startTemplate(template),
              onEdit: () => _openBuilder(template),
              onDelete: () => _confirmDelete(template),
            ),
          ),
      ],
    );
  }

  // ---------- Create button ----------
  Widget _buildCreateButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _openBuilder,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Create template',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
