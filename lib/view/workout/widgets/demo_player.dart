// Owner: Nirajan

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';

// Swaps between the start and end photo to show the movement.
class DemoPlayer extends StatefulWidget {
  final String startImage;
  final String endImage;

  const DemoPlayer({
    super.key,
    required this.startImage,
    required this.endImage,
  });

  @override
  State<DemoPlayer> createState() => _DemoPlayerState();
}

class _DemoPlayerState extends State<DemoPlayer> {
  Timer? _timer;
  int _position = 0; // 0 is the start photo, 1 is the end photo.
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (_isPlaying) {
        setState(() {
          _position = _position == 0 ? 1 : 0;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ---------- Photo ----------
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 3 / 2,
            // IndexedStack keeps both photos loaded, so there is no flicker.
            child: IndexedStack(
              index: _position,
              sizing: StackFit.expand,
              children: [
                Image.asset(widget.startImage, fit: BoxFit.cover),
                Image.asset(widget.endImage, fit: BoxFit.cover),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // ---------- Position and pause button ----------
        Row(
          children: [
            Expanded(
              child: Text(
                _position == 0
                    ? '1 of 2 · Start position'
                    : '2 of 2 · End position',
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _isPlaying = !_isPlaying;
                });
              },
              icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 18),
              label: Text(_isPlaying ? 'Pause' : 'Play'),
              style: TextButton.styleFrom(foregroundColor: AppColors.green),
            ),
          ],
        ),
      ],
    );
  }
}
