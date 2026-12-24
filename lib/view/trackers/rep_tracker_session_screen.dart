import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/trackers/tracker_formatters.dart';
import 'package:resolve/view/trackers/tracker_theme.dart';
import 'package:resolve/view/trackers/widgets/tracker_common.dart';
import 'package:resolve/viewmodel/rep_tracker_viewmodel.dart';

class RepTrackerSessionScreen extends StatefulWidget {
  final RepExerciseType type;

  const RepTrackerSessionScreen({super.key, required this.type});

  @override
  State<RepTrackerSessionScreen> createState() =>
      _RepTrackerSessionScreenState();
}

class _RepTrackerSessionScreenState extends State<RepTrackerSessionScreen> {
  static const int _defaultReps = 8;
  static const int _maxReps = RepSession.maxRepsPerSet;

  final ScrollController _scrollController = ScrollController();
  final List<int> _sets = [];

  Timer? _elapsedTimer;
  int _elapsedSeconds = 0;
  int _currentReps = _defaultReps;
  int _restLength = RepTrackerSettings.defaultRestSeconds;
  int _restTotal = RepTrackerSettings.defaultRestSeconds;
  int _restRemaining = 0;
  bool _restActive = false;
  bool _isSaving = false;
  bool _finished = false;
  bool _allowPop = false;
  bool _promptOpen = false;
  RepSessionOutcome? _outcome;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    try {
      final vm = context.read<RepTrackerViewModel>();
      final rest = vm.restSeconds.clamp(
        RepTrackerSettings.minRestSeconds,
        RepTrackerSettings.maxRestSeconds,
      );
      _restLength = rest;
      _restTotal = rest;
    } catch (_) {
      _restLength = RepTrackerSettings.defaultRestSeconds;
      _restTotal = RepTrackerSettings.defaultRestSeconds;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RepTrackerViewModel>().load();
    });
    _startTimer();
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished) return;
      setState(() {
        _elapsedSeconds++;
        if (_restActive) {
          _restRemaining--;
          if (_restRemaining <= 0) {
            _restRemaining = 0;
            _restActive = false;
          }
        }
      });
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _incrementReps() {
    if (_isSaving || _finished || _currentReps >= _maxReps) return;
    setState(() {
      _currentReps++;
    });
  }

  void _decrementReps() {
    if (_isSaving || _finished || _currentReps <= 1) return;
    setState(() {
      _currentReps--;
    });
  }

  void _logSet() {
    if (_isSaving || _finished) return;
    if (_sets.length >= RepSession.maxSetsPerSession) {
      _showMessage(
        'You have reached the ${RepSession.maxSetsPerSession}-set limit '
        'for one session.',
      );
      return;
    }
    setState(() {
      _sets.add(_currentReps);
      _restTotal = _restLength;
      _restRemaining = _restLength;
      _restActive = true;
      _saveError = null;
    });
  }

  void _undoLastSet() {
    if (_isSaving || _finished || _sets.isEmpty) return;
    setState(() {
      _sets.removeLast();
      _restActive = false;
      _restRemaining = 0;
    });
  }

  void _addRest() {
    if (!_restActive) return;
    setState(() {
      _restRemaining += 15;
      if (_restRemaining > _restTotal) _restTotal = _restRemaining;
    });
  }

  void _skipRest() {
    if (!_restActive) return;
    setState(() {
      _restActive = false;
      _restRemaining = 0;
    });
  }

  Future<void> _finishSession() async {
    if (_isSaving || _finished || _promptOpen) return;
    if (_sets.isEmpty) {
      _showMessage('Log at least one set before finishing.');
      return;
    }

    final setCount = _sets.length;
    final totalReps = _sets.fold<int>(0, (total, reps) => total + reps);
    _promptOpen = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Finish session?'),
        content: Text(
          'Save $setCount ${setCount == 1 ? 'set' : 'sets'} '
          '($totalReps reps) to your ${widget.type.title} history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep going'),
          ),
          TextButton(
            key: const ValueKey('confirm-finish-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Finish'),
          ),
        ],
      ),
    );
    _promptOpen = false;
    if (confirmed != true || !mounted) return;

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    final vm = context.read<RepTrackerViewModel>();
    final outcome = await vm.saveSession(
      type: widget.type,
      sets: _sets.map((reps) => RepSet(reps: reps)).toList(),
      durationSeconds: _elapsedSeconds,
    );
    if (!mounted) return;

    if (outcome == null) {
      final message = vm.errorMessage ??
          'Could not save this session. Please try again.';
      setState(() {
        _isSaving = false;
        _saveError = message;
      });
      _showMessage(message);
      return;
    }

    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    setState(() {
      _isSaving = false;
      _finished = true;
      _restActive = false;
      _restRemaining = 0;
      _outcome = outcome;
    });
  }

  Future<void> _confirmDiscard() async {
    if (_promptOpen) return;
    _promptOpen = true;
    final setCount = _sets.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard session?'),
        content: Text(
          'Your $setCount logged ${setCount == 1 ? 'set' : 'sets'} '
          'will not be saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep going'),
          ),
          TextButton(
            key: const ValueKey('confirm-discard-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    _promptOpen = false;
    if (confirmed == true && mounted) {
      setState(() {
        _allowPop = true;
      });
      Navigator.of(context).pop();
    }
  }

  void _handleDone() {
    Navigator.of(context).maybePop();
  }

  void _logAnother() {
    setState(() {
      _sets.clear();
      _elapsedSeconds = 0;
      _currentReps = _defaultReps;
      _restTotal = _restLength;
      _restRemaining = 0;
      _restActive = false;
      _isSaving = false;
      _finished = false;
      _allowPop = false;
      _promptOpen = false;
      _outcome = null;
      _saveError = null;
    });
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = trackerPalette(widget.type);
    final showSummary = _finished && _outcome != null;

    final Widget? bottomBar;
    if (showSummary) {
      bottomBar = _SummaryActions(
        palette: palette,
        onDone: _handleDone,
        onAnother: _logAnother,
      );
    } else if (_restActive) {
      bottomBar = _RestBar(
        palette: palette,
        remaining: _restRemaining,
        total: _restTotal,
        nextSet: _sets.length + 1,
        onAdd: _addRest,
        onSkip: _skipRest,
      );
    } else {
      bottomBar = null;
    }

    return PopScope(
      canPop: _allowPop || _finished || _sets.isEmpty,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _confirmDiscard();
      },
      child: Scaffold(
        backgroundColor: ProfileColors.background,
        appBar: AppBar(
          backgroundColor: ProfileColors.dark,
          foregroundColor: Colors.white,
          elevation: 0,
          title: Text(
            showSummary
                ? '${widget.type.title} summary'
                : widget.type.sessionTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.headlineSm.copyWith(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        body: showSummary
            ? _SummaryView(
                type: widget.type,
                outcome: _outcome!,
                palette: palette,
              )
            : _buildActiveBody(palette),
        bottomNavigationBar: bottomBar,
      ),
    );
  }

  Widget _buildActiveBody(TrackerPalette palette) {
    final totalLogged = _sets.fold<int>(0, (total, reps) => total + reps);

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TrackerSurface(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.soft,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.border),
                  ),
                  child: RepGlyph(
                    type: widget.type,
                    color: palette.primary,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          widget.type.title,
                          maxLines: 1,
                          style: AppTextStyles.headlineSm.copyWith(
                            color: ProfileColors.dark,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.type.muscleFocus,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm.copyWith(
                          color: ProfileColors.mid,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'ELAPSED',
                      style: AppTextStyles.labelSm.copyWith(
                        color: ProfileColors.mid,
                        fontSize: 9.5,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatClock(_elapsedSeconds),
                        maxLines: 1,
                        style: AppTextStyles.headlineSm.copyWith(
                          color: palette.primary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TrackerSurface(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            child: Column(
              children: [
                Text(
                  'CURRENT SET',
                  style: AppTextStyles.labelSm.copyWith(
                    color: ProfileColors.mid,
                    fontSize: 10.5,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _CounterButton(
                      key: const ValueKey('rep-minus-button'),
                      icon: Icons.remove_rounded,
                      tooltip: 'Decrease reps',
                      palette: palette,
                      onPressed: _currentReps > 1 && !_isSaving
                          ? _decrementReps
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$_currentReps',
                              maxLines: 1,
                              style: AppTextStyles.headlineLg.copyWith(
                                color: palette.primary,
                                fontSize: 64,
                                height: 1.0,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'reps in this set',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySm.copyWith(
                              color: ProfileColors.mid,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _CounterButton(
                      key: const ValueKey('rep-plus-button'),
                      icon: Icons.add_rounded,
                      tooltip: 'Increase reps',
                      palette: palette,
                      onPressed:
                          _currentReps < _maxReps && !_isSaving
                              ? _incrementReps
                              : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TrackerButton(
                  key: const ValueKey('rep-log-set-button'),
                  label: 'Log set',
                  icon: Icons.add_task_rounded,
                  background: palette.primary,
                  onPressed: _isSaving ? null : _logSet,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_sets.isEmpty)
            TrackerSurface(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.soft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.playlist_add_check_rounded,
                      color: palette.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Nothing logged yet. Finish a set and tap Log set.',
                      style: AppTextStyles.bodySm.copyWith(
                        color: ProfileColors.mid,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            _LoggedSetsCard(
              sets: _sets,
              totalReps: totalLogged,
              palette: palette,
              onUndo: _isSaving ? null : _undoLastSet,
            ),
          const SizedBox(height: 14),
          TrackerFormCue(
            cue: widget.type.formCue,
            tint: palette.soft.withValues(alpha: 0.55),
            iconColor: palette.primary,
          ),
          const SizedBox(height: 14),
          TrackerButton(
            key: const ValueKey('rep-finish-button'),
            label: _isSaving ? 'Saving…' : 'Finish session',
            icon: Icons.flag_rounded,
            background: palette.soft,
            foreground: palette.primary,
            borderColor: palette.border,
            onPressed:
                _isSaving || _sets.isEmpty ? null : _finishSession,
          ),
          if (_saveError != null) ...[
            const SizedBox(height: 8),
            Text(
              _saveError!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm.copyWith(
                color: const Color(0xFFB3261E),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final TrackerPalette palette;

  const _CounterButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.soft,
        shape: CircleBorder(side: BorderSide(color: palette.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(
              icon,
              size: 26,
              color: enabled
                  ? palette.primary
                  : palette.primary.withValues(alpha: 0.35),
            ),
          ),
        ),
      ),
    );
  }
}

class _RepSetPill extends StatelessWidget {
  final int index;
  final int reps;
  final TrackerPalette palette;

  const _RepSetPill({
    required this.index,
    required this.reps,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: palette.soft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '#$index',
            style: AppTextStyles.labelSm.copyWith(
              color: ProfileColors.mid,
              fontSize: 9.5,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            '$reps',
            style: AppTextStyles.labelLg.copyWith(
              color: palette.primary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoggedSetsCard extends StatelessWidget {
  final List<int> sets;
  final int totalReps;
  final TrackerPalette palette;
  final VoidCallback? onUndo;

  const _LoggedSetsCard({
    required this.sets,
    required this.totalReps,
    required this.palette,
    required this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    return TrackerSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TrackerSectionTitle(
            title: 'Logged sets',
            trailing: '${sets.length} '
                '${sets.length == 1 ? 'set' : 'sets'} • $totalReps reps',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var index = 0; index < sets.length; index++)
                _RepSetPill(
                  index: index + 1,
                  reps: sets[index],
                  palette: palette,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const ValueKey('rep-undo-set-button'),
              onPressed: onUndo,
              icon: const Icon(Icons.undo_rounded, size: 16),
              label: const Text('Undo last'),
              style: TextButton.styleFrom(
                foregroundColor: palette.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: AppTextStyles.labelSm.copyWith(
                  fontSize: 11,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RestBar extends StatelessWidget {
  final TrackerPalette palette;
  final int remaining;
  final int total;
  final int nextSet;
  final VoidCallback onAdd;
  final VoidCallback onSkip;

  const _RestBar({
    required this.palette,
    required this.remaining,
    required this.total,
    required this.nextSet,
    required this.onAdd,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total <= 0
        ? 0.0
        : (remaining / total).clamp(0.0, 1.0).toDouble();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.soft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.timer_outlined,
                      color: palette.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Rest • ${remaining}s',
                            maxLines: 1,
                            style: AppTextStyles.labelLg.copyWith(
                              color: ProfileColors.dark,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          'Next up: set $nextSet',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySm.copyWith(
                            color: ProfileColors.mid,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 62,
                    child: TrackerButton(
                      key: const ValueKey('rep-add-rest-button'),
                      label: '+15s',
                      compact: true,
                      background: palette.soft,
                      foreground: palette.primary,
                      borderColor: palette.border,
                      onPressed: onAdd,
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 62,
                    child: TrackerButton(
                      key: const ValueKey('rep-skip-rest-button'),
                      label: 'Skip',
                      compact: true,
                      background: palette.primary,
                      foreground: Colors.white,
                      onPressed: onSkip,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TrackerProgressBar(
                value: progress,
                color: palette.primary,
                backgroundColor: palette.soft,
                height: 6,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryView extends StatelessWidget {
  final RepExerciseType type;
  final RepSessionOutcome outcome;
  final TrackerPalette palette;

  const _SummaryView({
    required this.type,
    required this.outcome,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final session = outcome.session;
    final goal = outcome.dailyGoal;
    final progress = goal <= 0
        ? 0.0
        : (outcome.todayReps / goal).clamp(0.0, 1.0).toDouble();
    final remaining = goal - outcome.todayReps;

    final badges = <Widget>[
      if (outcome.isNewBestSet)
        TrackerBadge(
          icon: Icons.workspace_premium_rounded,
          label: 'New best set',
          background: Colors.white.withValues(alpha: 0.16),
          foreground: Colors.white,
        ),
      if (outcome.isNewBestSession)
        TrackerBadge(
          icon: Icons.emoji_events_rounded,
          label: 'New best session',
          background: Colors.white.withValues(alpha: 0.16),
          foreground: Colors.white,
        ),
      if (outcome.isGoalReached)
        TrackerBadge(
          icon: Icons.check_circle_rounded,
          label: 'Daily goal hit',
          background: Colors.white.withValues(alpha: 0.16),
          foreground: Colors.white,
        ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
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
                              'SESSION COMPLETE',
                              maxLines: 1,
                              style: AppTextStyles.labelSm.copyWith(
                                color: palette.onDark,
                                fontSize: 10.5,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              type.sessionTitle,
                              maxLines: 1,
                              style: AppTextStyles.headlineSm.copyWith(
                                color: Colors.white,
                                fontSize: 19,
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
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: badges,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          TrackerSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Daily goal progress',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelMd.copyWith(
                              color: ProfileColors.mid,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${outcome.todayReps} / $goal reps',
                              maxLines: 1,
                              style: AppTextStyles.headlineSm.copyWith(
                                color: palette.primary,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (outcome.isGoalReached) ...[
                      const SizedBox(width: 8),
                      TrackerBadge(
                        icon: Icons.check_circle_rounded,
                        label: 'Goal hit',
                        background: palette.soft,
                        foreground: palette.primary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                TrackerProgressBar(
                  value: progress,
                  color: palette.primary,
                  backgroundColor: palette.soft,
                  height: 10,
                ),
                const SizedBox(height: 8),
                Text(
                  outcome.isGoalReached
                      ? 'Daily goal reached — ${outcome.todayReps} '
                          '${type.pluralLabel.toLowerCase()} today.'
                      : '$remaining more '
                          '${remaining == 1 ? 'rep' : 'reps'} to hit today\'s '
                          'goal of $goal.',
                  style: AppTextStyles.bodySm.copyWith(
                    color: ProfileColors.mid,
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TrackerSurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TrackerSectionTitle(
                  title: 'Sets',
                  trailing: '${session.setCount} '
                      '${session.setCount == 1 ? 'set' : 'sets'} • '
                      '${session.totalReps} reps',
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var index = 0; index < session.sets.length; index++)
                      _RepSetPill(
                        index: index + 1,
                        reps: session.sets[index].reps,
                        palette: palette,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TrackerMiniStat(
                        value: formatClock(session.durationSeconds),
                        label: 'Duration',
                        valueSize: 16,
                      ),
                    ),
                    const _SessionDivider(),
                    Expanded(
                      child: TrackerMiniStat(
                        value: '${session.bestSet}',
                        label: 'Best set',
                        valueSize: 16,
                      ),
                    ),
                    const _SessionDivider(),
                    Expanded(
                      child: TrackerMiniStat(
                        value: '${session.setCount}',
                        label: 'Sets',
                        valueSize: 16,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TrackerFormCue(
            cue: type.formCue,
            tint: palette.soft.withValues(alpha: 0.55),
            iconColor: palette.primary,
          ),
        ],
      ),
    );
  }
}

class _SessionDivider extends StatelessWidget {
  const _SessionDivider();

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

class _SummaryActions extends StatelessWidget {
  final TrackerPalette palette;
  final VoidCallback onDone;
  final VoidCallback onAnother;

  const _SummaryActions({
    required this.palette,
    required this.onDone,
    required this.onAnother,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE3E8EC))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: TrackerButton(
                  key: const ValueKey('rep-done-button'),
                  label: 'Done',
                  background: palette.soft,
                  foreground: palette.primary,
                  borderColor: palette.border,
                  onPressed: onDone,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: TrackerButton(
                  key: const ValueKey('rep-another-button'),
                  label: 'Log another',
                  icon: Icons.add_rounded,
                  background: palette.primary,
                  onPressed: onAnother,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
