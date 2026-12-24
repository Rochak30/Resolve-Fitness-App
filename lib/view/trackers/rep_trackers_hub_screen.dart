import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/model/rep_tracker_stats.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_header_and_nav.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/trackers/tracker_theme.dart';
import 'package:resolve/view/trackers/widgets/tracker_common.dart';
import 'package:resolve/view/trackers/widgets/tracker_session_tile.dart';
import 'package:resolve/viewmodel/profile_viewmodel.dart';
import 'package:resolve/viewmodel/rep_tracker_viewmodel.dart';

class RepTrackersHubScreen extends StatefulWidget {
  const RepTrackersHubScreen({super.key});

  @override
  State<RepTrackersHubScreen> createState() => _RepTrackersHubScreenState();
}

class _RepTrackersHubScreenState extends State<RepTrackersHubScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RepTrackerViewModel>().load();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _resolveInitials(BuildContext context) {
    try {
      final name = context.watch<ProfileViewModel>().profile?.name.trim() ?? '';
      if (name.isEmpty) return 'AS';
      final parts = name
          .split(RegExp(r'\s+'))
          .where((part) => part.isNotEmpty)
          .toList();
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    } on ProviderNotFoundException {
      return 'AS';
    }
  }

  void _goHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
    }
  }

  void _openDetail(RepExerciseType type) {
    Navigator.of(context).pushNamed(
      AppRoutes.repTrackerDetail,
      arguments: type,
    );
  }

  void _openSession(RepExerciseType type) {
    Navigator.of(context).pushNamed(
      AppRoutes.repTrackerSession,
      arguments: type,
    );
  }

  void _openSessionDetail(RepSession session) {
    Navigator.of(context).pushNamed(
      AppRoutes.repSessionDetail,
      arguments: session,
    );
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RepTrackerViewModel>();
    final initials = _resolveInitials(context);

    return Scaffold(
      backgroundColor: ProfileColors.background,
      body: Column(
        children: [
          SelectionTopBar(
            showNotifications: false,
            avatarInitials: initials,
            onNotificationsTap: () {},
            onAvatarTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.profile),
          ),
          Expanded(child: _buildBody(context, vm)),
        ],
      ),
      bottomNavigationBar: DashboardBottomNav.forTab(
        context,
        selectedIndex: 1,
        onCurrentTabTap: _scrollToTop,
      ),
    );
  }

  Widget _buildBody(BuildContext context, RepTrackerViewModel vm) {
    if (vm.isLoading && !vm.isLoaded) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.green),
            const SizedBox(height: 14),
            Text(
              'Loading your reps…',
              style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
            ),
          ],
        ),
      );
    }

    if (!vm.isLoaded) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SelectionContextBar(
              programSubtitle: 'WORKOUT • BODYWEIGHT REPS',
              programTitle: 'REP TRACKERS',
              onBack: _goHome,
            ),
            const SizedBox(height: 16),
            TrackerErrorView(
              message: vm.errorMessage ??
                  'Check your connection and try again in a moment.',
              onRetry: () {
                vm.load(force: true);
              },
            ),
          ],
        ),
      );
    }

    final overview = vm.overview;
    final recent = vm.recentSessions(limit: 5);
    final now = DateTime.now();

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: vm.refresh,
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SelectionContextBar(
              programSubtitle: 'WORKOUT • BODYWEIGHT REPS',
              programTitle: 'REP TRACKERS',
              onBack: _goHome,
              trailing: SelectionCircleButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Refresh rep stats',
                onTap: vm.refresh,
              ),
            ),
            const SizedBox(height: 14),
            _OverviewHero(overview: overview),
            const SizedBox(height: 16),
            for (final type in RepExerciseType.values) ...[
              _TrackerOverviewCard(
                type: type,
                stats: vm.statsFor(type),
                goal: vm.dailyGoalFor(type),
                onStart: () => _openSession(type),
                onOpen: () => _openDetail(type),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 4),
            TrackerSectionTitle(
              title: 'Recent sessions',
              trailing: recent.isEmpty
                  ? null
                  : '${overview.totalSessions} total',
            ),
            const SizedBox(height: 8),
            if (recent.isEmpty)
              const _EmptyRecentCard()
            else
              for (final session in recent) ...[
                RepSessionTile(
                  session: session,
                  showType: true,
                  now: now,
                  onTap: () => _openSessionDetail(session),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _OverviewHero extends StatelessWidget {
  final RepTrackerOverview overview;

  const _OverviewHero({required this.overview});

  String get _streakLine {
    if (overview.currentStreak > 0) {
      final best = overview.longestStreak;
      return '${overview.currentStreak}-day streak • '
          'Best $best ${best == 1 ? 'day' : 'days'}';
    }
    return 'No active streak yet — log a set today to start one.';
  }

  @override
  Widget build(BuildContext context) {
    final muted = Colors.white.withValues(alpha: 0.66);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF263238), Color(0xFF37474F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.fitness_center_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'RESOLVE REP TRACKERS',
                        maxLines: 1,
                        style: AppTextStyles.labelSm.copyWith(
                          color: const Color(0xFF8FE0D2),
                          fontSize: 10.5,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Every rep counts.',
                        maxLines: 1,
                        style: AppTextStyles.headlineSm.copyWith(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TrackerMiniStat(
                  value: '${overview.totalReps}',
                  label: 'Total reps',
                  valueColor: Colors.white,
                  labelColor: muted,
                  valueSize: 22,
                ),
              ),
              const _HeroDivider(),
              Expanded(
                child: TrackerMiniStat(
                  value: '${overview.totalSessions}',
                  label: 'Sessions',
                  valueColor: Colors.white,
                  labelColor: muted,
                  valueSize: 22,
                ),
              ),
              const _HeroDivider(),
              Expanded(
                child: TrackerMiniStat(
                  value: '${overview.thisWeekReps}',
                  label: 'This week',
                  valueColor: Colors.white,
                  labelColor: muted,
                  valueSize: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  overview.currentStreak > 0
                      ? Icons.local_fire_department_rounded
                      : Icons.local_fire_department_outlined,
                  color: const Color(0xFFFFB74D),
                  size: 18,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _streakLine,
                    style: AppTextStyles.bodySm.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 11.5,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroDivider extends StatelessWidget {
  const _HeroDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: Colors.white.withValues(alpha: 0.14),
    );
  }
}

class _LightDivider extends StatelessWidget {
  const _LightDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: const Color(0xFFE4EAEE),
    );
  }
}

class _TrackerOverviewCard extends StatelessWidget {
  final RepExerciseType type;
  final RepTrackerStats stats;
  final int goal;
  final VoidCallback onStart;
  final VoidCallback onOpen;

  const _TrackerOverviewCard({
    required this.type,
    required this.stats,
    required this.goal,
    required this.onStart,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final palette = trackerPalette(type);
    final reached = stats.todayReps >= goal;

    return TrackerSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.soft,
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.border),
                ),
                child: RepGlyph(
                  type: type,
                  color: palette.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineSm.copyWith(
                        color: ProfileColors.dark,
                        fontSize: 19,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      type.muscleFocus,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm.copyWith(
                        color: ProfileColors.mid,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  "TODAY'S REPS",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSm.copyWith(
                    color: ProfileColors.mid,
                    fontSize: 10.5,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              if (reached)
                Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: Tooltip(
                    message: 'Daily goal reached',
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: palette.primary,
                    ),
                  ),
                ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${stats.todayReps} / $goal reps',
                    maxLines: 1,
                    style: AppTextStyles.labelLg.copyWith(
                      color: palette.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          TrackerProgressBar(
            value: stats.goalProgress(goal),
            color: reached ? palette.accent : palette.primary,
            backgroundColor: palette.soft,
            height: 9,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TrackerMiniStat(
                  value: '${stats.personalBestSet}',
                  label: 'Best set',
                  valueSize: 17,
                ),
              ),
              const _LightDivider(),
              Expanded(
                child: TrackerMiniStat(
                  value: '${stats.bestSessionReps}',
                  label: 'Best session',
                  valueSize: 17,
                ),
              ),
              const _LightDivider(),
              Expanded(
                child: TrackerMiniStat(
                  value: '${stats.thisWeekReps}',
                  label: 'This week',
                  valueSize: 17,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TrackerButton(
                  key: ValueKey('tracker-start-${type.name}'),
                  label: 'Start session',
                  icon: Icons.play_arrow_rounded,
                  background: palette.primary,
                  onPressed: onStart,
                ),
              ),
              const SizedBox(width: 8),
              TrackerCircleButton(
                key: ValueKey('tracker-insights-${type.name}'),
                icon: Icons.insights_rounded,
                tooltip: 'Open ${type.title} insights',
                onPressed: onOpen,
                background: palette.soft,
                foreground: palette.primary,
                borderColor: palette.border,
                size: 50,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyRecentCard extends StatelessWidget {
  const _EmptyRecentCard();

  @override
  Widget build(BuildContext context) {
    return TrackerSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFF1F4F6),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.fitness_center_outlined,
              color: ProfileColors.mid,
              size: 22,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'No reps logged yet',
            textAlign: TextAlign.center,
            style: AppTextStyles.labelLg.copyWith(color: ProfileColors.dark),
          ),
          const SizedBox(height: 4),
          Text(
            'Start a set of pull-ups or push-ups and your history will '
            'show up here.',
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
