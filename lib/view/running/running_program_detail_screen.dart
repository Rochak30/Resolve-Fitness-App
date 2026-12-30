import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/running_program.dart';
import 'package:resolve/view/running/running_tracking_placeholder.dart';
import 'package:resolve/view/running/widgets/running_state_view.dart';
import 'package:resolve/viewmodel/running_programs_viewmodel.dart';

class RunningProgramDetailScreen extends StatefulWidget {
  final RunningProgram program;

  const RunningProgramDetailScreen({super.key, required this.program});

  @override
  State<RunningProgramDetailScreen> createState() =>
      _RunningProgramDetailScreenState();
}

class _RunningProgramDetailScreenState
    extends State<RunningProgramDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<RunningProgramsViewModel>();
      if (!vm.isLoading) vm.load();
    });
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleStart(RunningProgramsViewModel vm) async {
    final program = widget.program;
    final active = vm.activeProgram;

    if (active != null && active.id != program.id) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          scrollable: true,
          title: const Text('Switch program?'),
          content: Text(
            '"${active.title}" will be paused, not deleted. Your completed '
            'sessions stay saved and you can resume it later.\n\n'
            'Start "${program.title}" instead?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Switch'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    } else if (active == null && vm.completedCount(program.id) > 0) {
      final saved = vm.completedCount(program.id);
      final total = program.totalSessions;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          scrollable: true,
          title: Text('Resume ${program.title}?'),
          content: Text(
            'You have completed $saved of $total sessions. Your saved '
            'progress will be kept and you can pick up where you left off.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Resume'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    if (!mounted) return;
    final switched = active != null && active.id != program.id;
    final switchedFromTitle = active?.title;
    final ok = await vm.startProgram(program.id);
    if (!mounted) return;
    if (ok) {
      if (switched) {
        _showSnack(
          'Switched to ${program.title}. $switchedFromTitle is paused and '
          'your progress is saved.',
        );
      } else if (vm.completedCount(program.id) > 0) {
        _showSnack('Resumed ${program.title}.');
      } else {
        _showSnack('Started ${program.title}.');
      }
    } else if (vm.requiresSignIn) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    } else {
      final error =
          vm.actionError ?? 'Could not start the program. Please try again.';
      vm.clearActionError();
      _showSnack(error);
    }
  }

  Future<void> _handleLeave(RunningProgramsViewModel vm) async {
    final program = widget.program;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text('Leave ${program.title}?'),
        content: const Text(
          'This program will stop being active. Your progress is saved and '
          'nothing is deleted — you can resume it whenever you come back.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    if (!mounted) return;
    final ok = await vm.leaveProgram();
    if (!mounted) return;
    if (ok) {
      _showSnack('Left ${program.title}. Your progress is saved.');
    } else if (vm.requiresSignIn) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    } else {
      final error =
          vm.actionError ?? 'Could not leave the program. Please try again.';
      vm.clearActionError();
      _showSnack(error);
    }
  }

  Future<void> _toggleSession(
    RunningProgramsViewModel vm,
    int weekNumber,
    RunningDay day,
  ) async {
    final key = RunningProgram.sessionKey(weekNumber, day.dayOfWeek);
    final wasCompleted = vm.isCompleted(widget.program.id, key);
    final ok = await vm.setSessionCompleted(
      programId: widget.program.id,
      sessionKey: key,
      completed: !wasCompleted,
    );
    if (!ok && mounted) {
      if (vm.requiresSignIn) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (route) => false,
        );
        return;
      }
      final error =
          vm.actionError ?? 'Could not save your progress. Please try again.';
      vm.clearActionError();
      _showSnack(error);
    }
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
          'Running program',
          style: AppTextStyles.headlineSm.copyWith(color: AppColors.textDark),
        ),
      ),
      body: SafeArea(top: false, child: _buildBody(vm)),
      bottomNavigationBar: _buildActionBar(vm),
    );
  }

  Widget _buildBody(RunningProgramsViewModel vm) {
    if (vm.isLoading && !vm.hasLoaded) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green),
      );
    }

    if (vm.requiresSignIn) {
      return RunningStateView(
        icon: Icons.lock_outline_rounded,
        title: 'Sign in to follow this program',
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
        title: 'Could not load this program',
        message: vm.errorMessage!,
        actionLabel: 'Try again',
        onAction: vm.load,
      );
    }

    final program = widget.program;
    final isActive = vm.isActive(program.id);
    final completed = vm.completedCount(program.id);
    final nextKey = isActive ? vm.nextSessionKey(program) : null;
    final nextDay = nextKey == null ? null : program.findDayByKey(nextKey);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        _HeaderCard(program: program, isActive: isActive),
        const SizedBox(height: 12),
        _ProgressCard(
          program: program,
          isActive: isActive,
          completedCount: completed,
          nextDay: nextDay,
          nextWeekNumber: nextDay == null
              ? null
              : vm.currentWeekNumber(program),
        ),
        const SizedBox(height: 20),
        Text(
          'Week-by-week schedule',
          style: AppTextStyles.labelLg.copyWith(
            color: AppColors.textDark,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap a week to see all seven days, including rest days.',
          style: AppTextStyles.bodySm.copyWith(color: AppColors.grey),
        ),
        const SizedBox(height: 10),
        for (final week in program.schedule) ...[
          _WeekSection(
            program: program,
            week: week,
            isActive: isActive,
            vm: vm,
            initiallyExpanded: week.weekNumber == vm.currentWeekNumber(program),
            onToggleDay: (day) => _toggleSession(vm, week.weekNumber, day),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        RunningTrackingPlaceholder(
          userId: vm.currentUserId,
          programId: program.id,
          sessionId: nextKey,
        ),
      ],
    );
  }

  Widget? _buildActionBar(RunningProgramsViewModel vm) {
    if (vm.requiresSignIn) return null;
    if (vm.isLoading && !vm.hasLoaded) return null;

    final program = widget.program;
    final isActive = vm.isActive(program.id);
    final saved = vm.completedCount(program.id);
    final busy = vm.isActionBusy;

    final buttonLabel = isActive
        ? (busy ? 'Please wait...' : 'Leave program')
        : (busy
              ? 'Please wait...'
              : (saved > 0 ? 'Resume program' : 'Start program'));

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: isActive
              ? OutlinedButton(
                  key: const Key('leave-program-button'),
                  onPressed: busy ? null : () => _handleLeave(vm),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textDark,
                    side: const BorderSide(color: AppColors.border),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    buttonLabel,
                    style: AppTextStyles.labelLg.copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : ElevatedButton(
                  key: const Key('start-program-button'),
                  onPressed: busy ? null : () => _handleStart(vm),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.green.withValues(
                      alpha: 0.5,
                    ),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    buttonLabel,
                    style: AppTextStyles.labelLg.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final RunningProgram program;
  final bool isActive;

  const _HeaderCard({required this.program, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? AppColors.green : AppColors.border,
          width: isActive ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            program.title,
            softWrap: true,
            style: AppTextStyles.headlineLg.copyWith(
              color: AppColors.textDark,
              fontSize: 22,
              height: 1.25,
            ),
          ),
          if (program.subtitle.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              program.subtitle,
              softWrap: true,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.grey),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(label: program.level.label),
              _InfoChip(label: '${program.weeks} weeks'),
              _InfoChip(label: '${program.daysPerWeek} days/week'),
              if (program.distanceLabel.isNotEmpty)
                _InfoChip(label: program.distanceLabel),
            ],
          ),
          if (program.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              program.description,
              softWrap: true,
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.textDark,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;

  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        softWrap: true,
        style: AppTextStyles.bodySm.copyWith(
          color: AppColors.green,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final RunningProgram program;
  final bool isActive;
  final int completedCount;
  final RunningDay? nextDay;
  final int? nextWeekNumber;

  const _ProgressCard({
    required this.program,
    required this.isActive,
    required this.completedCount,
    required this.nextDay,
    required this.nextWeekNumber,
  });

  @override
  Widget build(BuildContext context) {
    final total = program.totalSessions;
    final ratio = total == 0 ? 0.0 : completedCount / total;
    final status = isActive
        ? 'Active'
        : (completedCount > 0 ? 'Paused' : 'Not started');

    String note;
    if (isActive && nextDay != null) {
      note =
          'Next up: Week $nextWeekNumber · ${nextDay!.dayLabel} — '
          '${nextDay!.title}';
    } else if (isActive && completedCount >= total && total > 0) {
      note = 'All sessions complete. Great work!';
    } else if (!isActive && completedCount > 0) {
      note = 'Paused — your progress is saved. Resume any time.';
    } else {
      note = 'Start this program to track each session.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Your progress',
                  softWrap: true,
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.mint : AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  status,
                  style: AppTextStyles.bodySm.copyWith(
                    color: isActive ? AppColors.green : AppColors.slate,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$completedCount of $total sessions completed',
            softWrap: true,
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.grey),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.border,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            note,
            softWrap: true,
            style: AppTextStyles.bodySm.copyWith(color: AppColors.slate),
          ),
        ],
      ),
    );
  }
}

class _WeekSection extends StatelessWidget {
  final RunningProgram program;
  final RunningWeek week;
  final bool isActive;
  final RunningProgramsViewModel vm;
  final bool initiallyExpanded;
  final ValueChanged<RunningDay> onToggleDay;

  const _WeekSection({
    required this.program,
    required this.week,
    required this.isActive,
    required this.vm,
    required this.initiallyExpanded,
    required this.onToggleDay,
  });

  @override
  Widget build(BuildContext context) {
    final sessionLabel = week.sessionCount == 1
        ? '1 session'
        : '${week.sessionCount} sessions';
    final subtitle = week.focus.isEmpty
        ? sessionLabel
        : '${week.focus} · $sessionLabel';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: PageStorageKey<String>('${program.id}-week-${week.weekNumber}'),
          initiallyExpanded: initiallyExpanded,
          maintainState: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            'Week ${week.weekNumber}',
            softWrap: true,
            style: AppTextStyles.labelLg.copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle,
              softWrap: true,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.grey),
            ),
          ),
          children: [
            for (var i = 0; i < week.days.length; i++) ...[
              _DayRow(
                day: week.days[i],
                weekNumber: week.weekNumber,
                isActive: isActive,
                completed: vm.isCompleted(
                  program.id,
                  RunningProgram.sessionKey(
                    week.weekNumber,
                    week.days[i].dayOfWeek,
                  ),
                ),
                busy: vm.isSessionBusy(
                  program.id,
                  RunningProgram.sessionKey(
                    week.weekNumber,
                    week.days[i].dayOfWeek,
                  ),
                ),
                onToggle: () => onToggleDay(week.days[i]),
              ),
              if (i < week.days.length - 1)
                const Divider(height: 1, color: AppColors.border),
            ],
          ],
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  final RunningDay day;
  final int weekNumber;
  final bool isActive;
  final bool completed;
  final bool busy;
  final VoidCallback onToggle;

  const _DayRow({
    required this.day,
    required this.weekNumber,
    required this.isActive,
    required this.completed,
    required this.busy,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isRest = day.isRestDay;
    final meta = day.targetLabel.isEmpty
        ? day.type.label
        : '${day.type.label} · ${day.targetLabel}';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: isRest ? AppColors.fieldFill : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 38,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                day.dayLabel,
                softWrap: true,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.grey,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day.title,
                  softWrap: true,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: isRest ? AppColors.grey : AppColors.textDark,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                if (!isRest) ...[
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    softWrap: true,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (day.details.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    day.details,
                    softWrap: true,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.grey,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          if (isRest)
            const Padding(
              padding: EdgeInsets.only(top: 3, right: 6),
              child: Icon(
                Icons.bedtime_outlined,
                size: 20,
                color: AppColors.grey,
              ),
            )
          else if (isActive)
            IconButton(
              key: ValueKey('running-toggle-w$weekNumber-d${day.dayOfWeek}'),
              onPressed: busy ? null : onToggle,
              tooltip: completed ? 'Mark incomplete' : 'Mark complete',
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              icon: Icon(
                completed
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 26,
                color: completed ? AppColors.green : AppColors.grey,
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 8),
              child: Icon(
                completed
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 24,
                color: completed ? AppColors.green : AppColors.border,
              ),
            ),
        ],
      ),
    );
  }
}
