import 'package:flutter_test_api/features/cost_estimate/repositories/cost_estimate_repository.dart';
import 'package:flutter_test_api/features/cost_estimate/repositories/mock_cost_estimate_repository.dart';
import 'package:flutter_test_api/features/dashboard/repositories/dashboard_repository.dart';
import 'package:flutter_test_api/features/dashboard/repositories/mock_dashboard_repository.dart';
import 'package:flutter_test_api/features/notifications/repositories/mock_notification_repository.dart';
import 'package:flutter_test_api/features/notifications/repositories/notification_repository.dart';
import 'package:flutter_test_api/features/orders/repositories/mock_order_repository.dart';
import 'package:flutter_test_api/features/orders/repositories/order_repository.dart';
import 'package:flutter_test_api/features/qr_scan/repositories/mock_qr_scan_repository.dart';
import 'package:flutter_test_api/features/qr_scan/repositories/qr_scan_repository.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// Đăng ký repository cho các tab trong Home.
///
/// Hiện tại dùng bản Mock (chưa có API). Khi backend sẵn sàng, chỉ cần
/// thay `MockXxxRepository()` bằng `ApiXxxRepository(dio: ...)` tại đây.
List<SingleChildWidget> buildFeatureRepositoryProviders() {
  return [
    Provider<NotificationRepository>(
      create: (_) => MockNotificationRepository(),
    ),
    Provider<CostEstimateRepository>(
      create: (_) => MockCostEstimateRepository(),
    ),
    Provider<QrScanRepository>(create: (_) => MockQrScanRepository()),
    Provider<OrderRepository>(create: (_) => MockOrderRepository()),
    Provider<DashboardRepository>(create: (_) => MockDashboardRepository()),
  ];
}
