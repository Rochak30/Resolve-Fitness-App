// Owner: Rochak

import 'package:resolve/model/dashboard_summary.dart';

// What the app can ask for about the dashboard.
abstract class DashboardRepository {
  Future<DashboardSummary> getTodaySummary();
}
