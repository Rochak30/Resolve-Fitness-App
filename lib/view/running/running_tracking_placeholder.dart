import 'package:flutter/material.dart';

/// Where live GPS run tracking will plug in.
///
/// TODO(gps-tracking): Replace this placeholder with the real tracker.
/// The tracking flow receives:
/// - [userId]: the signed-in user's id (the owner of the progress document).
/// - [programId]: the running program being followed, e.g. "run_10k".
/// - [sessionId]: the scheduled session key, e.g. "w2d3".
///
/// It should return a [RunningTrackedSessionResult] with the measured
/// distance in km, duration in seconds and the recorded GPS route, or null
/// if the user cancelled before finishing. The rest of the Running Programs
/// section works without this function.
Future<RunningTrackedSessionResult?> trackRunningSession({
  required String userId,
  required String programId,
  required String sessionId,
}) async {
  return null;
}

/// Result of one tracked run. TODO(gps-tracking): fill from live tracking.
class RunningTrackedSessionResult {
  final double distanceKm;
  final int durationSeconds;
  final List<RunningRoutePoint> route;

  const RunningTrackedSessionResult({
    required this.distanceKm,
    required this.durationSeconds,
    required this.route,
  });
}

/// One recorded point on a tracked run route.
class RunningRoutePoint {
  final double latitude;
  final double longitude;
  final DateTime recordedAt;

  const RunningRoutePoint({
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
  });
}

/// Visible placeholder card for the future live tracking feature.
///
/// TODO(gps-tracking): Wire the button to [trackRunningSession] once the
/// tracker is implemented (using [userId], [programId] and [sessionId]).
class RunningTrackingPlaceholder extends StatelessWidget {
  final String? userId;
  final String programId;
  final String? sessionId;

  const RunningTrackingPlaceholder({
    super.key,
    required this.userId,
    required this.programId,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context) {
    const caption =
        'GPS and live run tracking are coming soon. You can still follow the '
        'plan and mark sessions complete without it.';

    return Container(
      key: const Key('running-tracking-placeholder'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD5DBE1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFDDEFEA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  size: 20,
                  color: Color(0xFF2E6B5E),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Live run tracking',
                  softWrap: true,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2A30),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            caption,
            softWrap: true,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.route_outlined, size: 18),
              label: const Text('Track run (coming soon)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF263238),
                disabledForegroundColor: const Color(0xFF6B7280),
                side: const BorderSide(color: Color(0xFFD5DBE1)),
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
