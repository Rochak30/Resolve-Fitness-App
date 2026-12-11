// Owner: Rochak

import 'package:resolve/model/workout_program.dart';

// What the app needs from wherever the programs are kept.
abstract class ProgramRepository {
  Future<List<WorkoutProgram>> getPrograms();
}
