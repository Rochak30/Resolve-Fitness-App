import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/running_program.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/view/running/widgets/running_program_card.dart';
import 'package:resolve/view/running/widgets/running_state_view.dart';
import 'package:resolve/viewmodel/running_programs_viewmodel.dart';

class RunningProgramsScreen extends StatefulWidget {
  const RunningProgramsScreen({super.key});

  @override
  State<RunningProgramsScreen> createState() => _RunningProgramsScreenState();
}

class _RunningProgramsScreenState extends State<RunningProgramsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RunningProgramsViewModel>().load();
    });
  }

  void _openProgram(RunningProgram program) {
    Navigator.pushNamed(
      context,
      AppRoutes.runningProgramDetail,
      arguments: program,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RunningProgramsViewModel>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        title: Text(
          'Running programs',
          style: AppTextStyles.headlineSm.copyWith(color: AppColors.textDark),
        ),
      ),
      body: SafeArea(top: false, child: _buildBody(vm)),
    );
  }

  Widget _buildBody(RunningProgramsViewModel vm) {
    if (vm.isLoading && !vm.hasLoaded) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.green),
            const SizedBox(height: 14),
            Text(
              'Loading running programs...',
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.grey),
            ),
          ],
        ),
      );
    }

    if (vm.requiresSignIn) {
      return RunningStateView(
        icon: Icons.lock_outline_rounded,
        title: 'Sign in to see running programs',
        message:
            'Your running plans and progress are saved to your account. Sign in to start training.',
        actionLabel: 'Sign in',
        onAction: () => Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (route) => false,
        ),
      );
    }

    if (vm.errorMessage != null && vm.programs.isEmpty) {
      return RunningStateView(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load running programs',
        message: vm.errorMessage!,
        actionLabel: 'Try again',
        onAction: vm.load,
      );
    }

    if (vm.programs.isEmpty) {
      return RunningStateView(
        icon: Icons.directions_run_rounded,
        title: 'No running programs yet',
        message:
            'Running plans will appear here once they are available. Pull down to refresh.',
        actionLabel: 'Refresh',
        onAction: vm.load,
      );
    }

    final filtered = vm.filteredPrograms;
    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: vm.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            'Pick a plan and follow it week by week. Rest days are built in, and your progress is saved per program.',
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.grey),
          ),
          const SizedBox(height: 16),
          Text(
            'Level',
            style: AppTextStyles.labelLg.copyWith(color: AppColors.textDark),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _LevelChip(
                label: 'All levels',
                selected: vm.selectedLevel == null,
                onTap: () => vm.selectLevel(null),
              ),
              for (final level in FitnessLevel.values)
                _LevelChip(
                  label: _levelLabel(level),
                  selected: vm.selectedLevel == level,
                  onTap: () => vm.selectLevel(level),
                ),
            ],
          ),
          if (vm.errorMessage != null) ...[
            const SizedBox(height: 12),
            _InlineError(
              message: vm.errorMessage!,
              onRetry: vm.load,
            ),
          ],
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.filter_alt_off_outlined,
                    size: 32,
                    color: AppColors.green,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No ${_levelLabel(vm.selectedLevel!).toLowerCase()} running programs yet.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelLg.copyWith(
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Try another level to see the full catalog.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => vm.selectLevel(null),
                    child: const Text('Show all levels'),
                  ),
                ],
              ),
            )
          else
            for (final program in filtered) ...[
              RunningProgramCard(
                program: program,
                isActive: vm.isActive(program.id),
                completedCount: vm.completedCount(program.id),
                totalSessions: program.totalSessions,
                onTap: () => _openProgram(program),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

String _levelLabel(FitnessLevel? level) {
  if (level == null) return 'All levels';
  switch (level) {
    case FitnessLevel.beginner:
      return 'Beginner';
    case FitnessLevel.intermediate:
      return 'Intermediate';
    case FitnessLevel.advanced:
      return 'Advanced';
  }
}

class _LevelChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LevelChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Container(
        decoration: BoxDecoration(
          color: selected ? AppColors.green : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.green : AppColors.border,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Text(
                label,
                style: AppTextStyles.labelMd.copyWith(
                  color: selected ? Colors.white : AppColors.textDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InlineError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.green),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.textDark),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
