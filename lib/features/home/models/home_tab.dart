import 'package:flutter/material.dart';
import 'package:flutter_test_api/features/home/constants/home_strings.dart';

/// Cấu hình một tab ở footer. Thứ tự phải khớp branch trong `AppRouter`.
enum HomeTab {
  notifications(
    label: HomeStrings.tabNotifications,
    icon: Icons.notifications_outlined,
    activeIcon: Icons.notifications_rounded,
  ),
  costEstimate(
    label: HomeStrings.tabCostEstimate,
    icon: Icons.calculate_outlined,
    activeIcon: Icons.calculate_rounded,
  ),
  qrScan(
    label: HomeStrings.tabQrScan,
    icon: Icons.qr_code_scanner_rounded,
    activeIcon: Icons.qr_code_scanner_rounded,
  ),
  orders(
    label: HomeStrings.tabOrders,
    icon: Icons.receipt_long_outlined,
    activeIcon: Icons.receipt_long_rounded,
  ),
  dashboard(
    label: HomeStrings.tabDashboard,
    icon: Icons.dashboard_outlined,
    activeIcon: Icons.dashboard_rounded,
  );

  final String label;
  final IconData icon;
  final IconData activeIcon;

  const HomeTab({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  /// Tab nổi bật ở giữa thanh điều hướng.
  static const HomeTab centerTab = HomeTab.qrScan;
}
