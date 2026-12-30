import 'package:resolve/model/running_program.dart';
import 'package:resolve/model/running_progress.dart';

/// Thrown when a running-program operation needs a signed-in user.
class RunningAuthRequiredException implements Exception {
  const RunningAuthRequiredException();

  @override
  String toString() => 'Sign in to use running programs.';
}

/// Thrown when a running-program action is not valid or fails.
class RunningProgramException implements Exception {
  final String message;

  const RunningProgramException(this.message);

  @override
  String toString() => message;
}

/// Catalog plus the signed-in user's active pointer and saved progress.
class RunningProgramsSnapshot {
  final List<RunningProgram> programs;
  final String? activeProgramId;
  final Map<String, RunningProgress> progressByProgram;

  const RunningProgramsSnapshot({
    required this.programs,
    this.activeProgramId,
    this.progressByProgram = const {},
  });
}

abstract class RunningProgramRepository {
  /// UID of the signed-in user, or null when signed out.
  String? get currentUserId;

  /// Loads the catalog, the active program pointer and all saved progress.
  Future<RunningProgramsSnapshot> load();

  /// Makes [programId] the user's single active program. Existing progress
  /// for that program is resumed; progress for other programs is kept.
  Future<void> startProgram(String programId);

  /// Clears the active pointer. Saved progress is kept for resuming later.
  Future<void> leaveProgram();

  /// Marks one session of the active program complete or incomplete.
  Future<RunningProgress> setSessionCompleted({
    required String programId,
    required String sessionKey,
    required bool completed,
  });
}
