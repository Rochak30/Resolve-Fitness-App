import 'package:resolve/model/running_program.dart';
import 'package:resolve/model/running_progress.dart';
import 'package:resolve/repository/firestore_running_program_backend.dart';
import 'package:resolve/repository/running_program_backend.dart';
import 'package:resolve/repository/running_program_repository.dart';

class RunningProgramRepositoryImpl implements RunningProgramRepository {
  final RunningProgramBackend _backend;

  RunningProgramRepositoryImpl({RunningProgramBackend? backend})
    : _backend = backend ?? FirestoreRunningProgramBackend();

  @override
  String? get currentUserId => _backend.userId;

  String _requireUid() {
    final uid = _backend.userId;
    if (uid == null || uid.isEmpty) {
      throw const RunningAuthRequiredException();
    }
    return uid;
  }

  @override
  Future<RunningProgramsSnapshot> load() async {
    _requireUid();
    final programs = await _backend.fetchCatalog();
    final activeProgramId = await _backend.fetchActiveProgramId();
    final progress = await _backend.fetchAllProgress();
    return RunningProgramsSnapshot(
      programs: programs,
      activeProgramId: activeProgramId,
      progressByProgram: progress,
    );
  }

  @override
  Future<void> startProgram(String programId) async {
    _requireUid();
    final programs = await _backend.fetchCatalog();
    final exists = programs.any((program) => program.id == programId);
    if (!exists) {
      throw const RunningProgramException(
        'This running program is no longer available.',
      );
    }

    final active = await _backend.fetchActiveProgramId();
    if (active == programId) return;

    // Make sure the program has a progress document so startedAt is kept.
    // Any existing progress for this program is resumed untouched.
    final existing = await _backend.fetchProgress(programId);
    if (existing == null) {
      await _backend.saveProgress(
        RunningProgress(
          programId: programId,
          startedAt: DateTime.now(),
          completedSessions: const {},
        ),
      );
    }
    // Switching only moves the active pointer; other programs' progress stays.
    await _backend.saveActiveProgramId(programId);
  }

  @override
  Future<void> leaveProgram() async {
    _requireUid();
    // Only the active pointer is removed; progress documents are kept.
    await _backend.clearActiveProgramId();
  }

  @override
  Future<RunningProgress> setSessionCompleted({
    required String programId,
    required String sessionKey,
    required bool completed,
  }) async {
    _requireUid();
    final programs = await _backend.fetchCatalog();
    RunningProgram? program;
    for (final item in programs) {
      if (item.id == programId) {
        program = item;
        break;
      }
    }
    if (program == null) {
      throw const RunningProgramException(
        'This running program is no longer available.',
      );
    }
    final day = program.findDayByKey(sessionKey);
    if (day == null) {
      throw const RunningProgramException(
        'That session is not part of this program.',
      );
    }
    if (day.isRestDay) {
      throw const RunningProgramException(
        'Rest days do not need to be marked complete.',
      );
    }

    final active = await _backend.fetchActiveProgramId();
    if (active != programId) {
      throw const RunningProgramException(
        'Start this program before marking sessions complete.',
      );
    }

    final existing =
        await _backend.fetchProgress(programId) ??
        RunningProgress(
          programId: programId,
          startedAt: DateTime.now(),
          completedSessions: const {},
        );
    final updated = existing.withSession(sessionKey, completed);
    await _backend.saveProgress(updated);
    return updated;
  }
}
