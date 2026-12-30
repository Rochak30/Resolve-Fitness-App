import 'package:resolve/model/running_program.dart';
import 'package:resolve/model/running_progress.dart';

/// Storage boundary for running programs so the repository can be tested
/// with an in-memory backend and backed by Firestore in the app.
abstract class RunningProgramBackend {
  /// UID of the signed-in user, or null when signed out.
  String? get userId;

  Future<List<RunningProgram>> fetchCatalog();

  Future<Map<String, RunningProgress>> fetchAllProgress();

  Future<RunningProgress?> fetchProgress(String programId);

  Future<void> saveProgress(RunningProgress progress);

  Future<String?> fetchActiveProgramId();

  Future<void> saveActiveProgramId(String programId);

  Future<void> clearActiveProgramId();
}
