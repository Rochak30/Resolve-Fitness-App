// Owner: Rochak

import 'package:resolve/model/workout_program.dart';
import 'package:resolve/repository/program_repository.dart';
import 'package:resolve/repository/sample_programs.dart';

// No backend yet, so this returns sample programs.
// A later sprint can read them from Firestore without changing the screen.
class ProgramRepositoryImpl implements ProgramRepository {
  @override
  Future<List<WorkoutProgram>> getPrograms() async {
    return samplePrograms;
  }
}
