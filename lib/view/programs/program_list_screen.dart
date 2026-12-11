// Owner: Rochak

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_program.dart';
import 'package:resolve/view/programs/widgets/goal_selector.dart';
import 'package:resolve/view/programs/widgets/program_card.dart';
import 'package:resolve/viewmodel/program_viewmodel.dart';

class ProgramListScreen extends StatefulWidget {
  const ProgramListScreen({super.key});

  @override
  State<ProgramListScreen> createState() => _ProgramListScreenState();
}

class _ProgramListScreenState extends State<ProgramListScreen> {
  // ---------- Load the programs ----------
  @override
  void initState() {
    super.initState();
    // Waits for the first frame, so the screen is ready to be updated.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProgramViewModel>().load();
    });
  }

  // ---------- Actions ----------
  void _openProgram(WorkoutProgram program) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Details for ${program.name} are coming soon')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProgramViewModel viewModel = context.watch<ProgramViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        title: const Text(
          'Workout programs',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: _buildBody(viewModel),
    );
  }

  // ---------- Page content ----------
  Widget _buildBody(ProgramViewModel viewModel) {
    if (viewModel.isLoading) {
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

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ---------- Goal ----------
        const Text(
          'What is your goal?',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pick one to see the programs made for it.',
          style: TextStyle(color: AppColors.grey, fontSize: 13),
        ),
        const SizedBox(height: 16),
        GoalSelector(
          selected: viewModel.selectedGoal,
          onSelected: viewModel.selectGoal,
        ),
        const SizedBox(height: 24),

        // ---------- Matching programs ----------
        Text(
          '${viewModel.selectedGoal.label} programs',
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        if (viewModel.matchingPrograms.isEmpty)
          const Text('There are no programs for this goal yet.'),
        for (final WorkoutProgram program in viewModel.matchingPrograms)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ProgramCard(
              program: program,
              onTap: () => _openProgram(program),
            ),
          ),
      ],
    );
  }
}
