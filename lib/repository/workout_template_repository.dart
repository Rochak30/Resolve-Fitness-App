// Owner: Rochak

import 'package:resolve/model/workout_template.dart';

// What the app needs from wherever the user's templates are kept.
abstract class WorkoutTemplateRepository {
  Future<List<WorkoutTemplate>> getTemplates();

  // Saves a new template, or updates it when the id is not empty.
  Future<void> saveTemplate(WorkoutTemplate template);

  Future<void> deleteTemplate(String id);
}
