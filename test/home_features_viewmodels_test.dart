import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/features/cost_estimate/repositories/mock_cost_estimate_repository.dart';
import 'package:flutter_test_api/features/cost_estimate/viewmodels/cost_estimate_viewmodel.dart';
import 'package:flutter_test_api/features/dashboard/repositories/mock_dashboard_repository.dart';
import 'package:flutter_test_api/features/dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:flutter_test_api/features/notifications/models/notification_category.dart';
import 'package:flutter_test_api/features/notifications/repositories/mock_notification_repository.dart';
import 'package:flutter_test_api/features/notifications/viewmodels/notification_viewmodel.dart';
import 'package:flutter_test_api/features/orders/models/order_status.dart';
import 'package:flutter_test_api/features/orders/models/order_tab.dart';
import 'package:flutter_test_api/features/orders/repositories/mock_order_repository.dart';
import 'package:flutter_test_api/features/orders/viewmodels/order_viewmodel.dart';
import 'package:flutter_test_api/features/qr_scan/constants/qr_scan_strings.dart';
import 'package:flutter_test_api/features/qr_scan/repositories/mock_qr_scan_repository.dart';
import 'package:flutter_test_api/features/qr_scan/viewmodels/qr_scan_viewmodel.dart';

void main() {
  const noLatency = Duration.zero;

  group('NotificationViewModel', () {
    test('loads, filters by category and marks as read', () async {
      final vm = NotificationViewModel(
        repository: MockNotificationRepository(latency: noLatency),
      );
      await vm.loadNotifications();

      expect(vm.visibleNotifications, hasLength(4));
      expect(vm.unreadCount, 2);

      vm.selectCategory(NotificationCategory.order);
      expect(
        vm.visibleNotifications.every(
          (n) => n.category == NotificationCategory.order,
        ),
        isTrue,
      );

      await vm.markAsRead('n1');
      expect(vm.unreadCount, 1);

      await vm.markAllAsRead();
      expect(vm.unreadCount, 0);
    });
  });

  group('CostEstimateViewModel', () {
    test('computes totals and updates quantities', () async {
      final vm = CostEstimateViewModel(
        repository: MockCostEstimateRepository(latency: noLatency),
      );
      await vm.loadEstimate();

      // 4*450k + 1*1.25M + 2*220k = 3.49M
      expect(vm.subtotal, 3490000);
      expect(vm.discountAmount, 349000);
      expect(vm.totalAmount, 3141000);

      vm.increase('p4');
      expect(vm.totalQuantity, 8);

      vm.decrease('p4');
      vm.decrease('p4'); // không xuống dưới 0
      expect(vm.products.firstWhere((p) => p.id == 'p4').quantity, 0);

      final code = await vm.submit();
      expect(code, isNotNull);
    });
  });

  group('QrScanViewModel', () {
    test('rejects empty serial and registers valid serial', () async {
      final vm = QrScanViewModel(
        repository: MockQrScanRepository(latency: noLatency),
      );
      await vm.loadRecentScans();
      final initialCount = vm.recentScans.length;

      expect(await vm.submitSerial('   '), isFalse);
      expect(vm.errorMessage, QrScanStrings.serialRequired);

      expect(await vm.submitSerial('hg-door-2026-001'), isTrue);
      expect(vm.recentScans, hasLength(initialCount + 1));
      expect(vm.recentScans.first.productName, 'Cảm biến cửa thông minh');
      expect(vm.successMessage, QrScanStrings.addSuccess);
    });
  });

  group('OrderViewModel', () {
    test('splits active orders and history', () async {
      final vm = OrderViewModel(
        repository: MockOrderRepository(latency: noLatency),
      );
      await vm.loadOrders();

      expect(vm.visibleOrders.every((o) => o.status.isActive), isTrue);

      vm.selectTab(OrderTab.history);
      expect(
        vm.visibleOrders.every((o) => o.status == OrderStatus.completed),
        isTrue,
      );
    });
  });

  group('DashboardViewModel', () {
    test('loads summary with inventory aggregates', () async {
      final vm = DashboardViewModel(
        repository: MockDashboardRepository(latency: noLatency),
      );
      await vm.loadSummary();

      expect(vm.summary, isNotNull);
      expect(vm.summary!.inventoryCount, 38);
      expect(vm.summary!.productLineCount, 4);
    });
  });
}
