// Owner: Nirajan

import 'package:resolve/model/exercise_guide.dart';

abstract class ExerciseGuideRepository {
  // Returns null when there is no guide for this exercise.
  Future<ExerciseGuide?> getGuide(String exerciseId);
}
