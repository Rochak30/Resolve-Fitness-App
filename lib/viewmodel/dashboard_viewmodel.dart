// Owner: Rochak

import 'package:flutter/foundation.dart';
import 'package:resolve/model/dashboard_summary.dart';
import 'package:resolve/repository/dashboard_repository.dart';

// Holds the dashboard data between the screen and the repository.
class DashboardViewModel extends ChangeNotifier {
  final DashboardRepository _repository;

  DashboardViewModel({required DashboardRepository repository})
    : _repository = repository;

  // ---------- State ----------
  DashboardSummary? _summary;
  bool _isLoading = false;
  String? _errorMessage;

  DashboardSummary? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ---------- Actions ----------
  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _summary = await _repository.getTodaySummary();
    } catch (e) {
      _errorMessage = 'Could not load your dashboard. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
