// Owner: Prasis

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/view/workout/widgets/interval_timer_ring.dart';

enum IntervalPhase { work, rest }

enum IntervalTimerStatus { idle, running, paused, finished }

// HIIT-style interval timer: alternates work and rest for a set number of rounds.
class IntervalTimerScreen extends StatefulWidget {
  final int initialWorkSeconds;
  final int initialRestSeconds;
  final int initialRounds;

  const IntervalTimerScreen({
    super.key,
    this.initialWorkSeconds = 30,
    this.initialRestSeconds = 15,
    this.initialRounds = 8,
  });

  @override
  State<IntervalTimerScreen> createState() => _IntervalTimerScreenState();
}

class _IntervalTimerScreenState extends State<IntervalTimerScreen> {
  static const List<_IntervalPreset> _presets = [
    _IntervalPreset(label: 'HIIT 30/15', work: 30, rest: 15, rounds: 8),
    _IntervalPreset(label: 'Tabata 20/10', work: 20, rest: 10, rounds: 8),
    _IntervalPreset(label: 'Sprint 40/20', work: 40, rest: 20, rounds: 6),
  ];

  Timer? _timer;

  late int _workSeconds;
  late int _restSeconds;
  late int _rounds;

  IntervalTimerStatus _status = IntervalTimerStatus.idle;
  IntervalPhase _phase = IntervalPhase.work;
  int _currentRound = 1;
  int _secondsLeft = 0;
  int _phaseTotal = 0;

  bool get _isRunning => _status == IntervalTimerStatus.running;

  bool get _isPaused => _status == IntervalTimerStatus.paused;

  bool get _isActive => _isRunning || _isPaused;

  bool get _isFinished => _status == IntervalTimerStatus.finished;

  bool get _canEditConfig => _status == IntervalTimerStatus.idle;

  // ---------- Setup ----------
  @override
  void initState() {
    super.initState();
    _workSeconds = widget.initialWorkSeconds.clamp(5, 300);
    _restSeconds = widget.initialRestSeconds.clamp(0, 300);
    _rounds = widget.initialRounds.clamp(1, 30);
    _secondsLeft = _workSeconds;
    _phaseTotal = _workSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ---------- Timer ----------
  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted || !_isRunning) return;
    setState(() {
      if (_secondsLeft > 1) {
        _secondsLeft--;
      } else {
        _advance();
      }
    });
  }

  // Moves from work to rest, from rest to the next round, or finishes the session.
  void _advance() {
    if (_phase == IntervalPhase.work) {
      if (_currentRound >= _rounds) {
        _finish();
        return;
      }
      if (_restSeconds > 0) {
        _phase = IntervalPhase.rest;
        _secondsLeft = _restSeconds;
        _phaseTotal = _restSeconds;
      } else {
        _currentRound++;
        _phase = IntervalPhase.work;
        _secondsLeft = _workSeconds;
        _phaseTotal = _workSeconds;
      }
    } else {
      _currentRound++;
      _phase = IntervalPhase.work;
      _secondsLeft = _workSeconds;
      _phaseTotal = _workSeconds;
    }
  }

  void _finish() {
    _timer?.cancel();
    _timer = null;
    _status = IntervalTimerStatus.finished;
    _secondsLeft = 0;
    _phaseTotal = 0;
  }

  // ---------- Actions ----------
  void _start() {
    if (_isRunning) return;
    setState(() {
      if (_isFinished) {
        _phase = IntervalPhase.work;
        _currentRound = 1;
        _secondsLeft = _workSeconds;
        _phaseTotal = _workSeconds;
      }
      _status = IntervalTimerStatus.running;
    });
    _startTicker();
  }

  void _pause() {
    if (!_isRunning) return;
    _timer?.cancel();
    _timer = null;
    setState(() => _status = IntervalTimerStatus.paused);
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;
    setState(() {
      _status = IntervalTimerStatus.idle;
      _phase = IntervalPhase.work;
      _currentRound = 1;
      _secondsLeft = _workSeconds;
      _phaseTotal = _workSeconds;
    });
  }

  void _skipPhase() {
    if (!_isActive) return;
    setState(_advance);
  }

  void _addTime() {
    if (!_isActive) return;
    setState(() {
      _secondsLeft += 15;
      _phaseTotal += 15;
    });
  }

  void _changeWork(int delta) {
    if (!_canEditConfig) return;
    setState(() {
      _workSeconds = (_workSeconds + delta).clamp(5, 300);
      _secondsLeft = _workSeconds;
      _phaseTotal = _workSeconds;
    });
  }

  void _changeRest(int delta) {
    if (!_canEditConfig) return;
    setState(() {
      _restSeconds = (_restSeconds + delta).clamp(0, 300);
    });
  }

  void _changeRounds(int delta) {
    if (!_canEditConfig) return;
    setState(() {
      _rounds = (_rounds + delta).clamp(1, 30);
      if (_currentRound > _rounds) _currentRound = _rounds;
    });
  }

  void _applyPreset(_IntervalPreset preset) {
    if (_isActive) return;
    _timer?.cancel();
    _timer = null;
    setState(() {
      _workSeconds = preset.work;
      _restSeconds = preset.rest;
      _rounds = preset.rounds;
      _status = IntervalTimerStatus.idle;
      _phase = IntervalPhase.work;
      _currentRound = 1;
      _secondsLeft = _workSeconds;
      _phaseTotal = _workSeconds;
    });
  }

  // ---------- Texts ----------
  double get _progress {
    if (_isFinished) return 1;
    if (_phaseTotal <= 0) return 0;
    return ((_phaseTotal - _secondsLeft) / _phaseTotal).clamp(0.0, 1.0);
  }

  String get _phaseLabel {
    if (_isFinished) return 'COMPLETE';
    return _phase == IntervalPhase.work ? 'WORK' : 'REST';
  }

  String get _statusHint {
    if (_isFinished) return 'Interval session complete. Great work!';
    if (_isPaused) return 'Paused. Resume when you are ready.';
    if (_isRunning) {
      return _phase == IntervalPhase.work
          ? 'Push through the work interval.'
          : 'Recover before the next round.';
    }
    return 'Set your intervals and start when ready.';
  }

  String get _nextLabel {
    if (_isFinished) return 'All $_rounds rounds done';
    if (_phase == IntervalPhase.work) {
      if (_currentRound >= _rounds) return 'Finish after this round';
      if (_restSeconds > 0) {
        return 'Next: ${_restSeconds}s rest, then round ${_currentRound + 1}';
      }
      return 'Next: round ${_currentRound + 1} of $_rounds';
    }
    return 'Next: ${_workSeconds}s work, round ${_currentRound + 1}';
  }

  String get _primaryLabel {
    switch (_status) {
      case IntervalTimerStatus.idle:
        return 'START TIMER';
      case IntervalTimerStatus.running:
        return 'PAUSE';
      case IntervalTimerStatus.paused:
        return 'RESUME';
      case IntervalTimerStatus.finished:
        return 'RESTART TIMER';
    }
  }

  bool _isPresetSelected(_IntervalPreset preset) {
    return _workSeconds == preset.work &&
        _restSeconds == preset.rest &&
        _rounds == preset.rounds;
  }

  // ---------- Page ----------
  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).width < 360;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        title: const Text(
          'Interval Timer',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- Intro ----------
              const Text(
                'WORK / REST INTERVALS',
                style: TextStyle(
                  color: AppColors.green,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _statusHint,
                style: const TextStyle(color: AppColors.grey, fontSize: 13),
              ),
              const SizedBox(height: 14),

              // ---------- Countdown ----------
              Center(
                child: IntervalTimerRing(
                  secondsLeft: _secondsLeft,
                  progress: _progress,
                  phaseLabel: _phaseLabel,
                  roundLabel: _isFinished
                      ? 'FINISHED'
                      : 'ROUND $_currentRound OF $_rounds',
                  isRest: _phase == IntervalPhase.rest,
                  isFinished: _isFinished,
                  size: compact ? 186 : 220,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isFinished
                          ? Icons.check_circle
                          : _phase == IntervalPhase.rest
                          ? Icons.self_improvement
                          : Icons.bolt,
                      size: 18,
                      color: _isFinished || _phase == IntervalPhase.work
                          ? AppColors.green
                          : AppColors.slate,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _nextLabel,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ---------- Presets ----------
              const Text(
                'QUICK PRESETS',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final preset in _presets) ...[
                      _PresetChip(
                        label: preset.label,
                        selected: _isPresetSelected(preset),
                        onTap: _isActive ? null : () => _applyPreset(preset),
                      ),
                      if (preset != _presets.last) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ---------- Setup ----------
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _SettingRow(
                      label: 'WORK TIME',
                      value: '${_workSeconds}s',
                      enabled: _canEditConfig,
                      onDecrease: () => _changeWork(-5),
                      onIncrease: () => _changeWork(5),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _SettingRow(
                      label: 'REST TIME',
                      value: '${_restSeconds}s',
                      enabled: _canEditConfig,
                      onDecrease: () => _changeRest(-5),
                      onIncrease: () => _changeRest(5),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _SettingRow(
                      label: 'ROUNDS',
                      value: '$_rounds',
                      enabled: _canEditConfig,
                      onDecrease: () => _changeRounds(-1),
                      onIncrease: () => _changeRounds(1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ---------- Main control ----------
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isRunning ? _pause : _start,
                  icon: Icon(
                    _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    _primaryLabel,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRunning
                        ? AppColors.slate
                        : AppColors.green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ---------- Secondary controls ----------
              Row(
                children: [
                  Expanded(
                    child: _SecondaryButton(
                      label: '+15s',
                      onPressed: _isActive ? _addTime : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SecondaryButton(
                      label: 'Skip phase',
                      onPressed: _isActive ? _skipPhase : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SecondaryButton(
                      label: 'Reset',
                      onPressed: _status == IntervalTimerStatus.idle
                          ? null
                          : _reset,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Small pieces ----------

class _IntervalPreset {
  final String label;
  final int work;
  final int rest;
  final int rounds;

  const _IntervalPreset({
    required this.label,
    required this.work,
    required this.rest,
    required this.rounds,
  });
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? AppColors.mint : Colors.white,
        foregroundColor: selected ? AppColors.green : AppColors.textDark,
        side: BorderSide(color: selected ? AppColors.teal : AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        minimumSize: const Size(0, 38),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? AppColors.green : AppColors.textDark,
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String label;
  final String value;
  final bool enabled;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _SettingRow({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: enabled ? AppColors.textDark : AppColors.grey,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
          _StepButton(
            tooltip: 'Decrease $label',
            icon: Icons.remove,
            onPressed: enabled ? onDecrease : null,
          ),
          SizedBox(
            width: 62,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  color: enabled ? AppColors.textDark : AppColors.grey,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          _StepButton(
            tooltip: 'Increase $label',
            icon: Icons.add,
            onPressed: enabled ? onIncrease : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  const _StepButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 18),
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        foregroundColor: AppColors.green,
        backgroundColor: AppColors.mint,
        disabledForegroundColor: AppColors.grey,
        disabledBackgroundColor: AppColors.background,
        minimumSize: const Size(36, 36),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const _SecondaryButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textDark,
        side: const BorderSide(color: AppColors.border),
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
