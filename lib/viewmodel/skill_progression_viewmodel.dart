import 'package:flutter/foundation.dart';
import 'package:resolve/model/skill_progression.dart';
import 'package:resolve/repository/skill_progression_repository.dart';

class SkillProgressionViewModel extends ChangeNotifier {
  final SkillProgressionRepository _repository;

  SkillProgressionViewModel({SkillProgressionRepository? repository})
      : _repository = repository ?? SkillProgressionRepository();

  // ── State ──────────────────────────────────────────────────────────────────

  List<SkillProgression> _skills = [];
  Map<String, SkillProgress> _progressBySkill = {};
  bool _isLoading = false;
  String? _errorMessage;
  bool _notSignedIn = false;

  // ── Getters ────────────────────────────────────────────────────────────────

  List<SkillProgression> get skills => List.unmodifiable(_skills);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get notSignedIn => _notSignedIn;

  double get overallProgress {
    int totalSteps = 0;
    int totalCompleted = 0;
    for (final skill in _skills) {
      totalSteps += skill.steps.length;
      totalCompleted += completedCount(skill.id);
    }
    if (totalSteps == 0) return 0.0;
    return (totalCompleted / totalSteps).clamp(0.0, 1.0);
  }

  SkillProgress progressFor(String skillId) {
    return _progressBySkill[skillId] ??
        SkillProgress(skillId: skillId, completedSteps: const []);
  }

  bool isStepCompleted(String skillId, int order) {
    return progressFor(skillId).completedSteps.contains(order);
  }

  bool isStepUnlocked(String skillId, int order) {
    if (order <= 0) return false;
    if (order == 1) return true;
    return isStepCompleted(skillId, order - 1);
  }

  int currentStepOrder(String skillId) {
    final skill = _findSkill(skillId);
    if (skill == null || skill.steps.isEmpty) return 1;

    final sortedSteps = List<SkillStep>.from(skill.steps)
      ..sort((a, b) => a.order.compareTo(b.order));

    for (final step in sortedSteps) {
      if (!isStepCompleted(skillId, step.order)) {
        return step.order;
      }
    }
    return sortedSteps.last.order;
  }

  int completedCount(String skillId) {
    final completed = progressFor(skillId).completedSteps.toSet();
    final skill = _findSkill(skillId);
    if (skill == null) return completed.length;

    final validOrders = skill.steps.map((s) => s.order).toSet();
    return completed.intersection(validOrders).length;
  }

  double progressFraction(String skillId) {
    final skill = _findSkill(skillId);
    if (skill == null || skill.steps.isEmpty) return 0.0;
    return (completedCount(skillId) / skill.steps.length).clamp(0.0, 1.0);
  }

  bool isMastered(String skillId) {
    final skill = _findSkill(skillId);
    if (skill == null || skill.steps.isEmpty) return false;
    return completedCount(skillId) >= skill.steps.length;
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();

    try {
      _skills = await _repository.fetchSkills();
      _progressBySkill = await _repository.fetchAllProgress();
    } catch (e) {
      if (_isNotSignedInError(e)) {
        _progressBySkill = {};
        _notSignedIn = true;
        _errorMessage = 'Please log in to view your skill progressions.';
      } else {
        _errorMessage = _friendlyError('loading', e);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Marks [order] as completed for [skillId] if unlocked, using an
  /// optimistic update with rollback if persistence fails.
  Future<void> completeStep(String skillId, int order) async {
    if (!isStepUnlocked(skillId, order) || isStepCompleted(skillId, order)) {
      return;
    }

    final skill = _findSkill(skillId);
    if (skill != null && !skill.steps.any((step) => step.order == order)) {
      return;
    }

    final previous = _progressBySkill[skillId];
    final current = progressFor(skillId);
    _progressBySkill[skillId] = current.copyWith(
      completedSteps: [...current.completedSteps, order],
      updatedAt: DateTime.now(),
    );
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();

    try {
      await _repository.setStepCompleted(skillId, order, true);
    } catch (e) {
      if (previous == null) {
        _progressBySkill.remove(skillId);
      } else {
        _progressBySkill[skillId] = previous;
      }
      if (_isNotSignedInError(e)) {
        _notSignedIn = true;
        _errorMessage = 'Please log in to save your skill progress.';
      } else {
        _errorMessage = _friendlyError('saving', e);
      }
      notifyListeners();
    }
  }

  /// Undoes only the most recently completed step for [skillId], using an
  /// optimistic update with rollback if persistence fails.
  Future<void> undoLastStep(String skillId) async {
    final current = progressFor(skillId);
    if (current.completedSteps.isEmpty) return;

    final lastOrder = current.completedSteps.last;
    final previous = _progressBySkill[skillId];
    final remaining = List<int>.from(current.completedSteps)..removeLast();

    _progressBySkill[skillId] = current.copyWith(
      completedSteps: remaining,
      updatedAt: DateTime.now(),
    );
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();

    try {
      await _repository.setStepCompleted(skillId, lastOrder, false);
    } catch (e) {
      if (previous == null) {
        _progressBySkill.remove(skillId);
      } else {
        _progressBySkill[skillId] = previous;
      }
      if (_isNotSignedInError(e)) {
        _notSignedIn = true;
        _errorMessage = 'Please log in to update your skill progress.';
      } else {
        _errorMessage = _friendlyError('updating', e);
      }
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null && !_notSignedIn) return;
    _errorMessage = null;
    _notSignedIn = false;
    notifyListeners();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  SkillProgression? _findSkill(String skillId) {
    for (final skill in _skills) {
      if (skill.id == skillId) return skill;
    }
    return null;
  }

  bool _isNotSignedInError(Object error) {
    if (error is SkillNotSignedInException) return true;
    return error.toString().toLowerCase().contains('not signed in');
  }

  String _friendlyError(String operation, Object e) {
    if (kDebugMode) {
      return 'An error occurred while $operation skill progressions: $e';
    }
    return 'Something went wrong while $operation your skill progressions. '
        'Please try again.';
  }
}
