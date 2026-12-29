import 'package:flutter/material.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/viewmodel/run_tracker_viewmodel.dart';

class RunControls extends StatelessWidget {
  final RunTrackerState state;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onFinish;
  final VoidCallback onDiscard;

  const RunControls({
    super.key,
    required this.state,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onFinish,
    required this.onDiscard,
  });

  @override
  Widget build(BuildContext context) {
    if (state == RunTrackerState.saving) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: ProfileColors.dark),
            SizedBox(height: 10),
            Text('Saving your run...'),
          ],
        ),
      );
    }

    if (state == RunTrackerState.ready) {
      return SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton.icon(
          onPressed: onStart,
          style: ElevatedButton.styleFrom(
            backgroundColor: ProfileColors.dark,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(
            Icons.play_arrow_rounded,
            size: 26,
            color: ProfileColors.accent,
          ),
          label: Text(
            'Start Run',
            style: AppTextStyles.labelLg.copyWith(color: Colors.white),
          ),
        ),
      );
    }

    if (state == RunTrackerState.tracking) {
      return Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 54,
              child: OutlinedButton.icon(
                onPressed: onPause,
                style: OutlinedButton.styleFrom(
                  foregroundColor: ProfileColors.dark,
                  side: const BorderSide(color: ProfileColors.dark, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.pause_rounded),
                label: Text(
                  'Pause',
                  style: AppTextStyles.labelLg.copyWith(
                    color: ProfileColors.dark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _HoldToFinishButton(onFinish: onFinish),
          ),
        ],
      );
    }

    if (state == RunTrackerState.paused || state == RunTrackerState.error) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: onResume,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ProfileColors.dark,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(
                      Icons.play_arrow_rounded,
                      color: ProfileColors.accent,
                    ),
                    label: Text(
                      'Resume',
                      style: AppTextStyles.labelLg.copyWith(
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HoldToFinishButton(onFinish: onFinish),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onDiscard,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: ProfileColors.mid,
            ),
            label: Text(
              'Discard run',
              style: AppTextStyles.labelMd.copyWith(color: ProfileColors.mid),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

class _HoldToFinishButton extends StatefulWidget {
  final VoidCallback onFinish;

  const _HoldToFinishButton({required this.onFinish});

  @override
  State<_HoldToFinishButton> createState() => _HoldToFinishButtonState();
}

class _HoldToFinishButtonState extends State<_HoldToFinishButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _holdController;
  bool _triggered = false;

  @override
  void initState() {
    super.initState();
    _holdController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && !_triggered) {
          _triggered = true;
          widget.onFinish();
        }
      });
  }

  @override
  void dispose() {
    _holdController.dispose();
    super.dispose();
  }

  void _startHold() {
    _triggered = false;
    _holdController.forward(from: 0);
  }

  void _cancelHold() {
    if (_triggered) return;
    _holdController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return GestureDetector(
      onTapDown: (_) => _startHold(),
      onTapUp: (_) => _cancelHold(),
      onTapCancel: _cancelHold,
      child: AnimatedBuilder(
        animation: _holdController,
        builder: (context, _) {
          final progress = _holdController.value;
          return Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: ProfileColors.accent.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: ProfileColors.dark,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: reduceMotion
                            ? (progress > 0 ? 1.0 : 0.0)
                            : progress,
                        strokeWidth: 3,
                        backgroundColor: ProfileColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          ProfileColors.dark,
                        ),
                      ),
                      const Icon(
                        Icons.stop_rounded,
                        size: 14,
                        color: ProfileColors.dark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    progress > 0 ? 'Keep holding...' : 'Hold to Finish',
                    style: AppTextStyles.labelMd.copyWith(
                      color: ProfileColors.dark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
