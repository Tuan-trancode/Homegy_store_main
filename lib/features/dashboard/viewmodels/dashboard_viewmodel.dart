import 'package:flutter_test_api/core/viewmodel/base_viewmodel.dart';
import 'package:flutter_test_api/features/dashboard/models/dashboard_summary_model.dart';
import 'package:flutter_test_api/features/dashboard/repositories/dashboard_repository.dart';

class DashboardViewModel extends BaseViewModel {
  DashboardViewModel({required this._repository});

  final DashboardRepository _repository;

  DashboardSummaryModel? _summary;

  DashboardSummaryModel? get summary => _summary;

  Future<void> loadSummary() async {
    setLoading(true);
    try {
      _summary = await _repository.fetchSummary();
    } catch (error) {
      setError(error);
    } finally {
      setLoading(false);
    }
  }
}
