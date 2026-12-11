// Owner: Nirajan

import 'package:resolve/repository/started_program_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Saves the program's id on the phone, so the program is still
// started after the app is closed and opened again.
class StartedProgramRepositoryImpl implements StartedProgramRepository {
  static const String _key = 'resolve_started_program';

  @override
  Future<String?> getStartedProgramId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  @override
  Future<void> startProgram(String programId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool saved = await prefs.setString(_key, programId);
    if (!saved) {
      throw Exception('Could not save the started program.');
    }
  }
}
