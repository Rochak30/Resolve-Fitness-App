import 'package:resolve/model/home_workout.dart';

abstract class HomeWorkoutRepository {
  /// Returns all available bodyweight home workout sessions.
  Future<List<HomeWorkout>> fetchAll();

  /// Seeds default home workout sessions in the remote backend if empty.
  Future<void> seedIfEmpty();

  /// Loads locally saved favorite workout IDs.
  Future<Set<String>> loadFavoriteIds();

  /// Persists the updated set of favorite workout IDs.
  Future<void> saveFavoriteIds(Set<String> ids);

  /// Loads IDs of home workouts completed by the user.
  Future<Set<String>> loadCompletedIds();

  /// Records a completed home workout session locally and syncs if available.
  Future<void> logCompletion(HomeWorkoutCompletionLog log);
}
