// Owner: Rochak

import 'package:resolve/model/workout_session.dart';

abstract class WorkoutRepository {
  Future<WorkoutSession> getTodayWorkout();
}
