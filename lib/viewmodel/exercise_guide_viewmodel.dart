// Owner: Nirajan

import 'package:flutter/foundation.dart';
import 'package:resolve/model/exercise_guide.dart';
import 'package:resolve/repository/exercise_guide_repository.dart';

class ExerciseGuideViewModel extends ChangeNotifier {
  final ExerciseGuideRepository _repository;

  ExerciseGuideViewModel({required ExerciseGuideRepository repository})
    : _repository = repository;

  ExerciseGuide? _guide;
  bool _isLoading = false;
  String? _errorMessage;

  ExerciseGuide? get guide => _guide;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load(String exerciseId) async {
    // Clear the last guide so it does not flash on the screen.
    _guide = null;
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    try {
      _guide = await _repository.getGuide(exerciseId);
      if (_guide == null) {
        _errorMessage = 'There is no guide for this exercise yet';
      }
    } catch (e) {
      _errorMessage = 'Could not load the guide';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
