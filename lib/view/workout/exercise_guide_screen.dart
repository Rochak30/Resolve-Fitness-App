// Owner: Nirajan

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/exercise_guide.dart';
import 'package:resolve/view/workout/widgets/demo_player.dart';
import 'package:resolve/view/workout/widgets/guide_info_card.dart';
import 'package:resolve/view/workout/widgets/guide_step_list.dart';
import 'package:resolve/viewmodel/exercise_guide_viewmodel.dart';

class ExerciseGuideScreen extends StatefulWidget {
  final String exerciseId;

  const ExerciseGuideScreen({super.key, required this.exerciseId});

  @override
  State<ExerciseGuideScreen> createState() => _ExerciseGuideScreenState();
}

class _ExerciseGuideScreenState extends State<ExerciseGuideScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExerciseGuideViewModel>().load(widget.exerciseId);
    });
  }

  Widget _buildBody(ExerciseGuideViewModel viewModel) {
    if (viewModel.errorMessage != null) {
      return Center(child: Text(viewModel.errorMessage!));
    }

    final ExerciseGuide? guide = viewModel.guide;
    // The id check stops an older guide showing for one frame.
    if (viewModel.isLoading || guide == null || guide.id != widget.exerciseId) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- Name ----------
          Text(
            guide.name,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${guide.muscle} • ${guide.equipment}',
            style: const TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),

          // ---------- Demonstration ----------
          DemoPlayer(startImage: guide.startImage, endImage: guide.endImage),
          const SizedBox(height: 8),

          // ---------- Instructions ----------
          GuideStepList(steps: guide.steps),
          const SizedBox(height: 12),
          GuideInfoCard(
            title: 'Common mistakes',
            icon: Icons.close,
            color: const Color(0xFFB3243F),
            lines: guide.mistakes,
          ),
          const SizedBox(height: 12),
          GuideInfoCard(
            title: 'Breathing and safety',
            icon: Icons.health_and_safety_outlined,
            color: AppColors.green,
            lines: [guide.breathing, guide.safety],
          ),
          const SizedBox(height: 16),

          // ---------- Close ----------
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Got it'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ExerciseGuideViewModel viewModel = context
        .watch<ExerciseGuideViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        title: const Text(
          'How to do it safely',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(child: _buildBody(viewModel)),
    );
  }
}
