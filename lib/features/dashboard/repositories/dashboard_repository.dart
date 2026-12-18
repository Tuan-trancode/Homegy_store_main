import 'package:flutter_test_api/features/dashboard/models/dashboard_summary_model.dart';

abstract interface class DashboardRepository {
  Future<DashboardSummaryModel> fetchSummary();
}
