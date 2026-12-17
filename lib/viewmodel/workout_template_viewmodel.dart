// Owner: Rochak

import 'package:flutter/foundation.dart';
import 'package:resolve/model/workout_template.dart';
import 'package:resolve/repository/workout_template_repository.dart';

// Holds the templates the user has saved.
class WorkoutTemplateViewModel extends ChangeNotifier {
  final WorkoutTemplateRepository _repository;

  WorkoutTemplateViewModel({required WorkoutTemplateRepository repository})
    : _repository = repository;

  // ---------- State ----------
  List<WorkoutTemplate> _templates = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<WorkoutTemplate> get templates => _templates;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ---------- Load the templates ----------
  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _templates = await _repository.getTemplates();
    } catch (e) {
      _errorMessage = 'Could not load your templates. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------- Delete one template ----------
  // Returns false when it fails, so the screen can say so and keep the list.
  Future<bool> deleteTemplate(String id) async {
    try {
      await _repository.deleteTemplate(id);
      _templates = _templates.where((template) => template.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
