import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/model/rep_tracker_stats.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/trackers/tracker_theme.dart';
import 'package:resolve/view/trackers/widgets/tracker_common.dart';
import 'package:resolve/view/trackers/widgets/tracker_session_tile.dart';
import 'package:resolve/view/trackers/widgets/tracker_weekly_chart.dart';
import 'package:resolve/viewmodel/rep_tracker_viewmodel.dart';

class RepTrackerDetailScreen extends StatefulWidget {
  final RepExerciseType type;

  const RepTrackerDetailScreen({super.key, required this.type});

  @override
  State<RepTrackerDetailScreen> createState() => _RepTrackerDetailScreenState();
}

class _RepTrackerDetailScreenState extends State<RepTrackerDetailScreen> {
  bool _showAllHistory = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RepTrackerViewModel>().load();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openSession() {
    Navigator.of(context).pushNamed(
      AppRoutes.repTrackerSession,
      arguments: widget.type,
    );
  }

  void _openSessionDetail(RepSession session) {
    Navigator.of(context).pushNamed(
      AppRoutes.repSessionDetail,
      arguments: session,
    );
  }

  Future<void> _openGoalSheet(RepTrackerViewModel vm) async {
    final palette = trackerPalette(widget.type);
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _GoalSheet(
        type: widget.type,
        palette: palette,
        initialGoal: vm.dailyGoalFor(widget.type),
      ),
    );
    if (!mounted || selected == null) return;
    final ok = await vm.updateDailyGoal(widget.type, selected);
    if (!mounted) return;
    if (ok) {
      _showMessage('Daily goal set to $selected reps.');
    } else {
      _showMessage(vm.errorMessage ?? 'Could not update daily goal.');
    }
  }

  Future<void> _openRestSheet(RepTrackerViewModel vm) async {
    final palette = trackerPalette(widget.type);
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RestSheet(
        palette: palette,
        initialSeconds: vm.restSeconds,
      ),
    );
    if (!mounted || selected == null) return;
    final ok = await vm.updateRestSeconds(selected);
    if (!mounted) return;
    if (ok) {
      _showMessage('Rest timer set to $selected seconds.');
    } else {
      _showMessage(vm.errorMessage ?? 'Could not update rest timer.');
    }
  }

  Future<void> _refreshWithFeedback(RepTrackerViewModel vm) async {
    await vm.refresh();
    if (!mounted) return;
    _showMessage(vm.errorMessage ?? 'Rep stats refreshed.');
  }

  void _handleMenu(String value, RepTrackerViewModel vm) {
    if (value == 'goal') {
      _openGoalSheet(vm);
    } else if (value == 'rest') {
      _openRestSheet(vm);
    } else {
      _refreshWithFeedback(vm);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RepTrackerViewModel>();
    final palette = trackerPalette(widget.type);

    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.type.trackerTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.headlineSm.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Tracker options',
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
            onSelected: (value) => _handleMenu(value, vm),
            itemBuilder: (_) => const [
              PopupMenuItem<String>(
                value: 'goal',
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, size: 18),
                    SizedBox(width: 10),
                    Flexible(child: Text('Edit daily goal')),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'rest',
                child: Row(
                  children: [
                    Icon(Icons.timer_outlined, size: 18),
                    SizedBox(width: 10),
                    Flexible(child: Text('Rest timer')),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(Icons.refresh_rounded, size: 18),
                    SizedBox(width: 10),
                    Flexible(child: Text('Refresh')),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(context, vm, palette),
    );
  }

  Widget _buildBody(
    BuildContext context,
    RepTrackerViewModel vm,
    TrackerPalette palette,
  ) {
    if (vm.isLoading && !vm.isLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!vm.isLoaded) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: TrackerErrorView(
          message: vm.errorMessage ??
              'Check your connection and try again in a moment.',
          onRetry: () {
            vm.load(force: true);
          },
        ),
      );
    }

    final stats = vm.statsFor(widget.type);
    final goal = vm.dailyGoalFor(widget.type);
    final sessions = vm.sessionsFor(widget.type);
    final visibleSessions =
        _showAllHistory ? sessions : sessions.take(5).toList();
    final now = stats.now;

    return RefreshIndicator(
      color: palette.primary,
      onRefresh: vm.refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TodayGoalCard(
              type: widget.type,
              stats: stats,
              goal: goal,
              palette: palette,
              onEditGoal: () => _openGoalSheet(vm),
              onStart: _openSession,
            ),
            const SizedBox(height: 18),
            const TrackerSectionTitle(title: 'Personal records'),
            const SizedBox(height: 8),
            _RecordGrid(stats: stats, palette: palette),
            const SizedBox(height: 18),
            const TrackerSectionTitle(title: 'Last 7 days'),
            const SizedBox(height: 8),
            TrackerSurface(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TrackerSectionTitle(
                    title: 'Daily reps',
                    trailing: '${stats.last7DayReps} total',
                  ),
                  const SizedBox(height: 14),
                  TrackerWeeklyChart(
                    days: stats.last7Days,
                    barColor: palette.primary,
                    now: now,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${stats.activeDaysLast7} active '
                    '${stats.activeDaysLast7 == 1 ? 'day' : 'days'} • '
                    'avg ${stats.averagePerActiveDayLast7} reps/active day',
                    style: AppTextStyles.bodySm.copyWith(
                      color: ProfileColors.mid,
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TrackerSectionTitle(
              title: 'History',
              trailing: sessions.isEmpty
                  ? null
                  : '${sessions.length} '
                      '${sessions.length == 1 ? 'session' : 'sessions'}',
            ),
            const SizedBox(height: 8),
            if (sessions.isEmpty)
              _EmptyHistoryCard(type: widget.type, palette: palette)
            else ...[
              for (final session in visibleSessions) ...[
                RepSessionTile(
                  session: session,
                  now: now,
                  onTap: () => _openSessionDetail(session),
                ),
                const SizedBox(height: 8),
              ],
              if (sessions.length > 5)
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _showAllHistory = !_showAllHistory;
                      });
                    },
                    icon: Icon(
                      _showAllHistory
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 18,
                    ),
                    label: Text(
                      _showAllHistory
                          ? 'Show less'
                          : 'Show all ${sessions.length} sessions',
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: palette.primary,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TodayGoalCard extends StatelessWidget {
  final RepExerciseType type;
  final RepTrackerStats stats;
  final int goal;
  final TrackerPalette palette;
  final VoidCallback onEditGoal;
  final VoidCallback onStart;

  const _TodayGoalCard({
    required this.type,
    required this.stats,
    required this.goal,
    required this.palette,
    required this.onEditGoal,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final reached = stats.todayReps >= goal;
    final remaining = goal - stats.todayReps;
    final subtitle = reached
        ? 'Daily goal reached — keep the streak alive.'
        : '$remaining ${remaining == 1 ? 'rep' : 'reps'} to go today.';

    return TrackerSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "TODAY'S PROGRESS",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSm.copyWith(
                        color: ProfileColors.mid,
                        fontSize: 10.5,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${stats.todayReps} of $goal reps',
                        maxLines: 1,
                        style: AppTextStyles.headlineSm.copyWith(
                          color: ProfileColors.dark,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySm.copyWith(
                        color: reached ? palette.primary : ProfileColors.mid,
                        fontWeight:
                            reached ? FontWeight.w700 : FontWeight.w400,
                        fontSize: 11.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _GoalRing(
                progress: stats.goalProgress(goal),
                percent: stats.goalPercent(goal),
                palette: palette,
                reached: reached,
              ),
              const SizedBox(width: 4),
              TrackerCircleButton(
                key: const ValueKey('edit-goal-button'),
                icon: Icons.edit_rounded,
                tooltip: 'Edit daily goal',
                onPressed: onEditGoal,
                background: palette.soft,
                foreground: palette.primary,
                borderColor: palette.border,
                size: 36,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TrackerMiniStat(
                  value: '${stats.todaySets}',
                  label: 'Sets today',
                  valueSize: 17,
                ),
              ),
              const _DetailDivider(),
              Expanded(
                child: TrackerMiniStat(
                  value: '${stats.todaySessions}',
                  label: 'Sessions today',
                  valueSize: 17,
                ),
              ),
              const _DetailDivider(),
              Expanded(
                child: TrackerMiniStat(
                  value: '${stats.totalSets}',
                  label: 'Total sets',
                  valueSize: 17,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TrackerButton(
            key: const ValueKey('detail-start-button'),
            label: 'Start session',
            icon: Icons.play_arrow_rounded,
            background: palette.primary,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}

class _GoalRing extends StatelessWidget {
  final double progress;
  final int percent;
  final TrackerPalette palette;
  final bool reached;

  const _GoalRing({
    required this.progress,
    required this.percent,
    required this.palette,
    required this.reached,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$percent percent of daily goal',
      child: SizedBox(
        width: 68,
        height: 68,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 8,
                strokeCap: StrokeCap.round,
                backgroundColor: palette.soft,
                color: reached ? palette.accent : palette.primary,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$percent%',
                  maxLines: 1,
                  style: AppTextStyles.headlineSm.copyWith(
                    color: palette.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailDivider extends StatelessWidget {
  const _DetailDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: const Color(0xFFE4EAEE),
    );
  }
}

class _RecordGrid extends StatelessWidget {
  final RepTrackerStats stats;
  final TrackerPalette palette;

  const _RecordGrid({required this.stats, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _RecordTile(
                  icon: Icons.workspace_premium_outlined,
                  label: 'Best set',
                  value: '${stats.personalBestSet}',
                  unit: 'reps',
                  caption: 'Most reps in one set',
                  palette: palette,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RecordTile(
                  icon: Icons.emoji_events_outlined,
                  label: 'Best session',
                  value: '${stats.bestSessionReps}',
                  unit: 'reps',
                  caption: 'Most reps in a session',
                  palette: palette,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _RecordTile(
                  icon: Icons.local_fire_department_outlined,
                  label: 'Current streak',
                  value: '${stats.currentStreak}',
                  unit: stats.currentStreak == 1 ? 'day' : 'days',
                  caption: 'Active days in a row',
                  palette: palette,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RecordTile(
                  icon: Icons.military_tech_outlined,
                  label: 'Longest streak',
                  value: '${stats.longestStreak}',
                  unit: stats.longestStreak == 1 ? 'day' : 'days',
                  caption: 'Your best run so far',
                  palette: palette,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecordTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final String caption;
  final TrackerPalette palette;

  const _RecordTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.caption,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return TrackerSurface(
      radius: 16,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.soft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 15, color: palette.primary),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    style: AppTextStyles.labelSm.copyWith(
                      color: ProfileColors.mid,
                      fontSize: 9.5,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: AppTextStyles.headlineLg.copyWith(
                      color: ProfileColors.dark,
                      fontSize: 24,
                      height: 1.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  unit,
                  style: AppTextStyles.bodySm.copyWith(
                    color: ProfileColors.mid,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySm.copyWith(
              color: ProfileColors.mid,
              fontSize: 11,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistoryCard extends StatelessWidget {
  final RepExerciseType type;
  final TrackerPalette palette;

  const _EmptyHistoryCard({required this.type, required this.palette});

  @override
  Widget build(BuildContext context) {
    return TrackerSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.soft,
              shape: BoxShape.circle,
            ),
            child: RepGlyph(type: type, color: palette.primary, size: 26),
          ),
          const SizedBox(height: 10),
          Text(
            'No ${type.pluralLabel.toLowerCase()} logged yet',
            textAlign: TextAlign.center,
            style: AppTextStyles.labelLg.copyWith(color: ProfileColors.dark),
          ),
          const SizedBox(height: 4),
          Text(
            'Finish your first ${type.title.toLowerCase()} session and every '
            'set will be tracked here.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm.copyWith(
              color: ProfileColors.mid,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalSheet extends StatefulWidget {
  final RepExerciseType type;
  final TrackerPalette palette;
  final int initialGoal;

  const _GoalSheet({
    required this.type,
    required this.palette,
    required this.initialGoal,
  });

  @override
  State<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<_GoalSheet> {
  late int _selected;
  late List<int> _options;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialGoal.clamp(
      RepTrackerSettings.minDailyGoal,
      RepTrackerSettings.maxDailyGoal,
    );
    _options = <int>{
      10,
      20,
      30,
      50,
      75,
      100,
      150,
      200,
      _selected,
    }.toList()
      ..sort();
    _options = _options
        .where((value) =>
            value >= RepTrackerSettings.minDailyGoal &&
            value <= RepTrackerSettings.maxDailyGoal)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'Daily goal',
      subtitle: 'How many ${widget.type.pluralLabel.toLowerCase()} do you '
          'want to hit each day?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in _options)
                _ChoiceChipButton(
                  key: ValueKey('goal-chip-$option'),
                  label: '$option',
                  selected: option == _selected,
                  palette: widget.palette,
                  onTap: () {
                    setState(() {
                      _selected = option;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          TrackerButton(
            key: const ValueKey('save-goal-button'),
            label: 'Save goal',
            background: widget.palette.primary,
            onPressed: () => Navigator.of(context).pop(_selected),
          ),
        ],
      ),
    );
  }
}

class _RestSheet extends StatefulWidget {
  final TrackerPalette palette;
  final int initialSeconds;

  const _RestSheet({
    required this.palette,
    required this.initialSeconds,
  });

  @override
  State<_RestSheet> createState() => _RestSheetState();
}

class _RestSheetState extends State<_RestSheet> {
  late int _selected;
  late List<int> _options;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSeconds.clamp(
      RepTrackerSettings.minRestSeconds,
      RepTrackerSettings.maxRestSeconds,
    );
    _options = <int>{30, 45, 60, 90, 120, 180, _selected}.toList()..sort();
    _options = _options
        .where((value) =>
            value >= RepTrackerSettings.minRestSeconds &&
            value <= RepTrackerSettings.maxRestSeconds)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      title: 'Rest timer',
      subtitle: 'How long should the countdown run between sets?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in _options)
                _ChoiceChipButton(
                  key: ValueKey('rest-chip-$option'),
                  label: '${option}s',
                  selected: option == _selected,
                  palette: widget.palette,
                  onTap: () {
                    setState(() {
                      _selected = option;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          TrackerButton(
            key: const ValueKey('save-rest-button'),
            label: 'Save rest timer',
            background: widget.palette.primary,
            onPressed: () => Navigator.of(context).pop(_selected),
          ),
        ],
      ),
    );
  }
}

class _SheetShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _SheetShell({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCFD8DC),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: AppTextStyles.headlineSm.copyWith(
                    color: ProfileColors.dark,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySm.copyWith(
                    color: ProfileColors.mid,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final TrackerPalette palette;
  final VoidCallback onTap;

  const _ChoiceChipButton({
    super.key,
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? palette.primary : palette.soft.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? palette.primary : palette.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            maxLines: 1,
            style: AppTextStyles.labelMd.copyWith(
              color: selected ? Colors.white : ProfileColors.dark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
