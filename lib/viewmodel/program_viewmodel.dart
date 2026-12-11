// Owner: Rochak

import 'package:flutter/foundation.dart';
import 'package:resolve/model/workout_program.dart';
import 'package:resolve/repository/program_repository.dart';

// Holds the programs and the goal the user has picked.
class ProgramViewModel extends ChangeNotifier {
  final ProgramRepository _repository;

  ProgramViewModel({required ProgramRepository repository})
    : _repository = repository;

  // ---------- State ----------
  List<WorkoutProgram> _programs = [];
  ProgramGoal _selectedGoal = ProgramGoal.fatLoss;
  bool _isLoading = false;
  String? _errorMessage;

  ProgramGoal get selectedGoal => _selectedGoal;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Only the programs made for the picked goal.
  List<WorkoutProgram> get matchingPrograms {
    return _programs.where((program) => program.goal == _selectedGoal).toList();
  }

  // ---------- Load the programs ----------
  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _programs = await _repository.getPrograms();
    } catch (e) {
      _errorMessage = 'Could not load the programs. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------- Pick a goal ----------
  void selectGoal(ProgramGoal goal) {
    _selectedGoal = goal;
    notifyListeners();
  }
}
