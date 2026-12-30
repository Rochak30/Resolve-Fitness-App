/// Per-user progress for one running program.
///
/// Stored at `users/{uid}/running_progress/{programId}`. Progress is kept
/// even after leaving or switching programs so it can be resumed later.
class RunningProgress {
  final String programId;
  final DateTime startedAt;
  final Map<String, DateTime> completedSessions;
  final DateTime? updatedAt;

  const RunningProgress({
    required this.programId,
    required this.startedAt,
    this.completedSessions = const {},
    this.updatedAt,
  });

  int get completedCount => completedSessions.length;

  bool isCompleted(String sessionKey) =>
      completedSessions.containsKey(sessionKey);

  /// Returns a copy with [sessionKey] marked complete or incomplete.
  RunningProgress withSession(
    String sessionKey,
    bool completed, {
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final next = Map<String, DateTime>.from(completedSessions);
    if (completed) {
      next[sessionKey] = timestamp;
    } else {
      next.remove(sessionKey);
    }
    return RunningProgress(
      programId: programId,
      startedAt: startedAt,
      completedSessions: Map.unmodifiable(next),
      updatedAt: timestamp,
    );
  }
}
