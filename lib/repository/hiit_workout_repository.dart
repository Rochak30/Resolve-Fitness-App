import 'package:resolve/model/hiit_workout.dart';

abstract class HiitWorkoutRepository {
  /// Returns the full catalog: seeded HIIT/functional/calisthenics/CrossFit
  /// workouts from Firestore `hiit_workouts`, merged with the signed-in
  /// user's own custom workouts. Falls back to the bundled catalog offline.
  Future<List<HiitWorkout>> fetchAll();

  /// Seeds the default catalog in Firestore `hiit_workouts` if empty.
  Future<void> seedIfEmpty();

  /// Saves a user-created workout to `users/{uid}/hiit_workouts`
  /// (or the local cache when signed out/offline) and returns it with its id.
  Future<HiitWorkout> createCustomWorkout(HiitWorkout workout);

  /// Deletes one of the user's own custom workouts by id.
  Future<void> deleteCustomWorkout(String workoutId);

  /// Loads locally saved favorite workout IDs.
  Future<Set<String>> loadFavoriteIds();

  /// Persists the updated set of favorite workout IDs.
  Future<void> saveFavoriteIds(Set<String> ids);

  /// Loads IDs of HIIT workouts completed by the user.
  Future<Set<String>> loadCompletedIds();

  /// Loads the user's recent completion log (newest first).
  Future<List<HiitWorkoutCompletionLog>> loadCompletionLogs();

  /// Records a completed session locally and syncs it to Firestore.
  Future<void> logCompletion(HiitWorkoutCompletionLog log);
}
