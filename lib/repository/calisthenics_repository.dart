import 'package:resolve/model/calisthenics_program.dart';

abstract class CalisthenicsRepository {
  /// Returns the full catalog: seeded programs from Firestore
  /// `calisthenics_programs`, merged with the signed-in user's own custom
  /// programs. Falls back to the bundled catalog offline.
  Future<List<CalisthenicsProgram>> fetchAll();

  /// Seeds the default catalog in Firestore `calisthenics_programs` if empty.
  Future<void> seedIfEmpty();

  /// Saves a user-created program to `users/{uid}/calisthenics_programs`
  /// (or the local cache when signed out/offline) and returns it with its id.
  Future<CalisthenicsProgram> createCustomProgram(CalisthenicsProgram program);

  /// Deletes one of the user's own custom programs by id.
  Future<void> deleteCustomProgram(String programId);

  /// Loads locally saved favorite program IDs.
  Future<Set<String>> loadFavoriteIds();

  /// Persists the updated set of favorite program IDs.
  Future<void> saveFavoriteIds(Set<String> ids);

  /// Loads IDs of programs the user has started/enrolled in.
  Future<Set<String>> loadStartedIds();

  /// Persists the updated set of started program IDs.
  Future<void> saveStartedIds(Set<String> ids);

  /// Loads logged sessions (newest first), optionally for one program.
  /// Merges the local cache with Firestore `calisthenics_logs`.
  Future<List<CalisthenicsSessionLog>> loadSessionLogs({String? programId});

  /// Records a logged session locally and syncs it to Firestore
  /// `calisthenics_logs`. Returns the log with its Firestore/local id.
  Future<CalisthenicsSessionLog> logSession(CalisthenicsSessionLog log);
}
