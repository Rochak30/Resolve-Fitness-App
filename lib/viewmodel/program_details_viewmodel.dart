// Owner: Nirajan

import 'package:flutter/foundation.dart';
import 'package:resolve/repository/started_program_repository.dart';

// Knows which program the user has started.
class ProgramDetailsViewModel extends ChangeNotifier {
  final StartedProgramRepository _repository;

  ProgramDetailsViewModel({required StartedProgramRepository repository})
    : _repository = repository;

  // ---------- State ----------
  String? _startedProgramId;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  bool isStarted(String programId) => _startedProgramId == programId;

  // ---------- Load the started program ----------
  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      _startedProgramId = await _repository.getStartedProgramId();
    } catch (e) {
      // The weekly plan still shows, and Start can be pressed again.
      _startedProgramId = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------- Start a program ----------
  // Only one program is started at a time. Returns false if it
  // could not be saved.
  Future<bool> startProgram(String programId) async {
    try {
      await _repository.startProgram(programId);
      _startedProgramId = programId;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
