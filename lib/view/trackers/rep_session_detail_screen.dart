import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/trackers/tracker_formatters.dart';
import 'package:resolve/view/trackers/tracker_theme.dart';
import 'package:resolve/view/trackers/widgets/tracker_common.dart';
import 'package:resolve/viewmodel/rep_tracker_viewmodel.dart';

class RepSessionDetailScreen extends StatefulWidget {
  final RepSession session;

  const RepSessionDetailScreen({super.key, required this.session});

  @override
  State<RepSessionDetailScreen> createState() => _RepSessionDetailScreenState();
}

class _RepSessionDetailScreenState extends State<RepSessionDetailScreen> {
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        context.read<RepTrackerViewModel>().load();
      } on ProviderNotFoundException {
        return;
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmDelete() async {
    if (_isDeleting) return;
    final session = widget.session;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this session?'),
        content: Text(
          'This removes ${session.totalReps} reps from your '
          '${session.type.title} history. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const ValueKey('confirm-delete-session-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    RepTrackerViewModel? vm;
    try {
      vm = context.read<RepTrackerViewModel>();
    } on ProviderNotFoundException {
      vm = null;
    }
    if (vm == null) {
      _showMessage('Could not delete this session. Please try again.');
      return;
    }

    setState(() {
      _isDeleting = true;
    });
    final ok = await vm.deleteSession(session.id);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isDeleting = false;
      });
      _showMessage(
        vm.errorMessage ?? 'Could not delete this session. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final type = session.type;
    final palette = trackerPalette(type);

    RepTrackerViewModel? vm;
    try {
      vm = context.watch<RepTrackerViewModel>();
    } on ProviderNotFoundException {
      vm = null;
    }

    bool isBestSession = false;
    bool isBestSet = false;
    if (vm != null && vm.isLoaded) {
      final stats = vm.statsFor(type);
      final inHistory = stats.sessions.any((item) => item.id == session.id);
      if (inHistory) {
        isBestSession = session.totalReps >= stats.bestSessionReps;
        isBestSet = session.bestSet >= stats.personalBestSet;
      }
    }

    final maxSet = session.bestSet <= 0 ? 1 : session.bestSet;
    final dateLine = '${formatDayLabel(session.completedAt)} • '
        '${formatTimeOfDay(session.completedAt)}';

    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          session.type.sessionTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.headlineSm.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  colors: [palette.deep, palette.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: palette.primary.withValues(alpha: 0.25),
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
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: RepGlyph(
                          type: type,
                          color: Colors.white,
                          size: 24,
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
                                dateLine,
                                maxLines: 1,
                                style: AppTextStyles.bodySm.copyWith(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                type.muscleFocus,
                                maxLines: 1,
                                style: AppTextStyles.bodySm.copyWith(
                                  color: palette.onDark,
                                  fontSize: 11.5,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${session.totalReps}',
                                maxLines: 1,
                                style: AppTextStyles.headlineLg.copyWith(
                                  color: Colors.white,
                                  fontSize: 46,
                                  height: 1.0,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              type.pluralLabel.toUpperCase(),
                              style: AppTextStyles.labelSm.copyWith(
                                color: palette.onDark,
                                fontSize: 10.5,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'BEST SET',
                              style: AppTextStyles.labelSm.copyWith(
                                color: palette.onDark,
                                fontSize: 9,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${session.bestSet} reps',
                              style: AppTextStyles.labelLg.copyWith(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (isBestSet || isBestSession) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (isBestSession)
                          TrackerBadge(
                            icon: Icons.emoji_events_rounded,
                            label: 'Best session record',
                            background: Colors.white.withValues(alpha: 0.16),
                            foreground: Colors.white,
                          ),
                        if (isBestSet)
                          TrackerBadge(
                            icon: Icons.workspace_premium_rounded,
                            label: 'Best set record',
                            background: Colors.white.withValues(alpha: 0.16),
                            foreground: Colors.white,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            TrackerSectionTitle(
              title: 'Sets breakdown',
              trailing: '${session.setCount} '
                  '${session.setCount == 1 ? 'set' : 'sets'}',
            ),
            const SizedBox(height: 8),
            TrackerSurface(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < session.sets.length; index++) ...[
                    _SetBarRow(
                      index: index,
                      reps: session.sets[index].reps,
                      maxReps: maxSet,
                      palette: palette,
                    ),
                    if (index != session.sets.length - 1)
                      const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            const TrackerSectionTitle(title: 'Session stats'),
            const SizedBox(height: 8),
            TrackerSurface(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TrackerMiniStat(
                      value: '${session.setCount}',
                      label: 'Sets',
                      valueSize: 17,
                    ),
                  ),
                  const _SessionDetailDivider(),
                  Expanded(
                    child: TrackerMiniStat(
                      value: '${session.bestSet}',
                      label: 'Best set',
                      valueSize: 17,
                    ),
                  ),
                  const _SessionDetailDivider(),
                  Expanded(
                    child: TrackerMiniStat(
                      value: formatClock(session.durationSeconds),
                      label: 'Duration',
                      valueSize: 17,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TrackerButton(
              key: const ValueKey('delete-session-button'),
              label: _isDeleting ? 'Deleting…' : 'Delete session',
              icon: Icons.delete_outline_rounded,
              background: const Color(0xFFFDECEC),
              foreground: const Color(0xFFB3261E),
              borderColor: const Color(0xFFF3C6C2),
              onPressed: _isDeleting ? null : _confirmDelete,
            ),
            const SizedBox(height: 8),
            Text(
              'Deleting removes this session from your history and stats.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm.copyWith(
                color: ProfileColors.mid,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetBarRow extends StatelessWidget {
  final int index;
  final int reps;
  final int maxReps;
  final TrackerPalette palette;

  const _SetBarRow({
    required this.index,
    required this.reps,
    required this.maxReps,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = maxReps <= 0
        ? 0.0
        : (reps / maxReps).clamp(0.0, 1.0).toDouble();
    final isBest = reps == maxReps;

    return Row(
      children: [
        SizedBox(
          width: 28,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '#${index + 1}',
              maxLines: 1,
              style: AppTextStyles.labelSm.copyWith(
                color: ProfileColors.mid,
                fontSize: 10,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
        Expanded(
          child: TrackerProgressBar(
            value: fraction,
            color: isBest ? palette.accent : palette.primary,
            backgroundColor: palette.soft,
            height: 8,
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 66,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              '$reps reps',
              maxLines: 1,
              style: AppTextStyles.bodySm.copyWith(
                color: ProfileColors.dark,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SessionDetailDivider extends StatelessWidget {
  const _SessionDetailDivider();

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
