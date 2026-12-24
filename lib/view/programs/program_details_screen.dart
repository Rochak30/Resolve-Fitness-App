// Owner: Nirajan

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/workout_program.dart';
import 'package:resolve/model/workout_session.dart';
import 'package:resolve/view/programs/widgets/program_day_card.dart';
import 'package:resolve/view/programs/widgets/program_facts.dart';
import 'package:resolve/view/programs/widgets/program_header.dart';
import 'package:resolve/view/programs/widgets/program_phases.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/viewmodel/program_details_viewmodel.dart';

class ProgramDetailsScreen extends StatefulWidget {
  // The program picked on the programs screen.
  final WorkoutProgram program;

  const ProgramDetailsScreen({super.key, required this.program});

  @override
  State<ProgramDetailsScreen> createState() => _ProgramDetailsScreenState();
}

class _ProgramDetailsScreenState extends State<ProgramDetailsScreen> {
  // ---------- Load the started program ----------
  @override
  void initState() {
    super.initState();
    // Waits for the first frame, so the screen is ready to be updated.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProgramDetailsViewModel>().load();
    });
  }

  // ---------- Actions ----------
  Future<void> _startProgram() async {
    final bool started = await context
        .read<ProgramDetailsViewModel>()
        .startProgram(widget.program.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          started
              ? 'You have started ${widget.program.name}'
              : 'Could not start the program. Please try again.',
        ),
      ),
    );
  }

  void _openWorkout(WorkoutSession workout) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WorkoutSessionScreen(session: workout)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProgramDetailsViewModel viewModel = context
        .watch<ProgramDetailsViewModel>();
    final bool isStarted = viewModel.isStarted(widget.program.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        title: const Text(
          'Program details',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: _buildBody(isStarted),
      bottomNavigationBar: _buildStartButton(viewModel, isStarted),
    );
  }

  // ---------- Page content ----------
  Widget _buildBody(bool isStarted) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ---------- About the program ----------
        ProgramHeader(program: widget.program),
        const SizedBox(height: 16),
        ProgramFacts(program: widget.program),
        ProgramPhases(program: widget.program),
        const SizedBox(height: 24),

        // ---------- Weekly plan ----------
        const Text(
          'Weekly plan',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isStarted
              ? 'Tap a workout day to open it.'
              : 'Start the program to open its workouts.',
          style: const TextStyle(color: AppColors.grey, fontSize: 13),
        ),
        const SizedBox(height: 12),
        for (final ProgramDay day in widget.program.week)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ProgramDayCard(
              day: day,
              // Only a started program's workout days can be opened.
              onOpen: isStarted && !day.isRestDay
                  ? () => _openWorkout(day.workout!)
                  : null,
            ),
          ),
      ],
    );
  }

  // ---------- Start button ----------
  Widget _buildStartButton(ProgramDetailsViewModel viewModel, bool isStarted) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            // Switched off once this program is started.
            onPressed: isStarted || viewModel.isLoading ? null : _startProgram,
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
              isStarted ? 'You are on this program' : 'Start program',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
