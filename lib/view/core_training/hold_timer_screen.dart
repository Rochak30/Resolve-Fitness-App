// Owner: Aayusha

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:resolve/model/core_exercise.dart';
import 'package:resolve/view/core_training/core_theme.dart';

class HoldTimerScreen extends StatefulWidget {
  final CoreExercise exercise;

  const HoldTimerScreen({super.key, required this.exercise});

  @override
  State<HoldTimerScreen> createState() => _HoldTimerScreenState();
}

class _HoldTimerScreenState extends State<HoldTimerScreen> {
  static const List<int> _options = [20, 30, 45, 60, 90];

  late int _total;
  late int _remaining;
  Timer? _timer;
  bool _running = false;
  int _completed = 0;

  bool get _done => _remaining == 0;

  @override
  void initState() {
    super.initState();
    _total = widget.exercise.seconds;
    _remaining = _total;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    if (_done) _remaining = _total;
    _timer?.cancel();
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) {
        t.cancel();
        setState(() {
          _remaining = 0;
          _running = false;
          _completed++;
        });
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remaining = _total;
    });
  }

  void _setDuration(int seconds) {
    _timer?.cancel();
    setState(() {
      _total = seconds;
      _remaining = seconds;
      _running = false;
    });
  }

  String get _clock {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String get _status {
    if (_done) return 'Hold complete!';
    if (_running) return 'Hold steady';
    if (_remaining == _total) return 'Ready';
    return 'Paused';
  }

  Widget _ring() {
    final progress = (_total - _remaining) / _total;
    return SizedBox(
      height: 250,
      width: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: 250,
            width: 250,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.linear,
              builder: (context, value, _) => CircularProgressIndicator(
                value: value,
                strokeWidth: 16,
                strokeCap: StrokeCap.round,
                backgroundColor: CoreTheme.soft,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  CoreTheme.primary,
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _done ? Icons.check_circle : Icons.timer_outlined,
                size: 32,
                color: CoreTheme.primary,
              ),
              const SizedBox(height: 4),
              Text(
                _clock,
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: CoreTheme.text,
                ),
              ),
              Text(
                _status,
                style: const TextStyle(fontSize: 14, color: CoreTheme.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _durationChip(int seconds) {
    final selected = _total == seconds;
    return GestureDetector(
      onTap: _running ? null : () => _setDuration(seconds),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? CoreTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? CoreTheme.primary : CoreTheme.border,
          ),
        ),
        child: Text(
          '${seconds}s',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : CoreTheme.text,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoreTheme.background,
      appBar: AppBar(
        backgroundColor: CoreTheme.background,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: CoreTheme.text),
        title: Text(
          widget.exercise.name,
          style: const TextStyle(
            color: CoreTheme.text,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              widget.exercise.description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: CoreTheme.muted),
            ),
            const SizedBox(height: 24),
            _ring(),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _options.map(_durationChip).toList(),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: CoreTheme.soft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline,
                      color: CoreTheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.exercise.tip,
                      style: const TextStyle(color: CoreTheme.text),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Holds completed: $_completed',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: CoreTheme.text,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CoreTheme.primary,
                      side: const BorderSide(color: CoreTheme.primary),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CoreTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _running ? _pause : _start,
                    icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                    label: Text(
                      _running ? 'Pause' : (_done ? 'Hold again' : 'Start'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}