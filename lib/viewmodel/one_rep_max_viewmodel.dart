// Owner: Rochak

import 'package:flutter/foundation.dart';
import 'package:resolve/model/one_rep_max.dart';
import 'package:resolve/repository/one_rep_max_repository.dart';

// Works out a one-rep max and keeps the lifts the user has saved.
class OneRepMaxViewModel extends ChangeNotifier {
  final OneRepMaxRepository _repository;

  OneRepMaxViewModel({required OneRepMaxRepository repository})
    : _repository = repository;

  // ---------- State ----------
  Lift _lift = Lift.squat;
  OneRepMaxRecord? _result; // The estimate on the screen.
  String? _inputError;
  List<OneRepMaxRecord> _records = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  Lift get lift => _lift;
  OneRepMaxRecord? get result => _result;
  String? get inputError => _inputError;
  List<OneRepMaxRecord> get records => _records;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  // True when the estimate on the screen is the one already saved.
  bool get isResultSaved {
    final OneRepMaxRecord? result = _result;
    if (result == null) return false;
    return _records.any(
      (record) =>
          record.lift == result.lift &&
          record.kg == result.kg &&
          record.reps == result.reps,
    );
  }

  // ---------- Open the screen ----------
  // Starts with an empty form and reads the saved lifts.
  Future<void> load() async {
    if (_isLoading) return;

    _lift = Lift.squat;
    _result = null;
    _inputError = null;
    // Cleared first, so another account never sees these.
    _records = [];
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _records = _inOrder(await _repository.getRecords());
    } catch (e) {
      _errorMessage = 'Could not load your saved lifts.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------- The form ----------
  void selectLift(Lift lift) {
    _lift = lift;
    clearResult();
  }

  // The estimate is dropped as soon as the form no longer matches it.
  void clearResult() {
    _result = null;
    _inputError = null;
    notifyListeners();
  }

  // Returns false, and sets inputError, when the set cannot be used.
  bool estimate(String weightText, String repsText) {
    final double? kg = double.tryParse(weightText.trim().replaceAll(',', '.'));
    final int? reps = int.tryParse(repsText.trim());

    _result = null;
    if (kg == null || !(kg > 0) || kg > 1000) {
      _inputError = 'Enter the weight you lifted, in kg.';
    } else if (reps == null || reps < 1 || reps > maxRepsForEstimate) {
      _inputError = 'Enter your reps, from 1 to $maxRepsForEstimate.';
    } else {
      _inputError = null;
      _result = OneRepMaxRecord(lift: _lift, kg: kg, reps: reps);
    }

    notifyListeners();
    return _result != null;
  }

  // Puts a saved lift back on the screen, with its working weights.
  void showRecord(OneRepMaxRecord record) {
    _lift = record.lift;
    _result = record;
    _inputError = null;
    notifyListeners();
  }

  // ---------- Saved lifts ----------
  Future<bool> save() async {
    final OneRepMaxRecord? record = _result;
    if (record == null || _isSaving) return false;

    _isSaving = true;
    notifyListeners();

    try {
      await _repository.saveRecord(record);
      _records = _inOrder([..._without(record.lift), record]);
      return true;
    } catch (e) {
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // Returns false when it fails, so the screen can say so and keep the list.
  Future<bool> delete(Lift lift) async {
    try {
      await _repository.deleteRecord(lift);
      _records = _without(lift);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  List<OneRepMaxRecord> _without(Lift lift) {
    return _records.where((record) => record.lift != lift).toList();
  }

  List<OneRepMaxRecord> _inOrder(List<OneRepMaxRecord> records) {
    return [...records]..sort((a, b) => a.lift.index.compareTo(b.lift.index));
  }
}
