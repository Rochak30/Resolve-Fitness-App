// Owner: Nirajan

// Remembers which program the user has started.
abstract class StartedProgramRepository {
  // Returns null when no program has been started yet.
  Future<String?> getStartedProgramId();

  Future<void> startProgram(String programId);
}
