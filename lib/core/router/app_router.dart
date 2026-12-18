import 'package:flutter/widgets.dart';
import 'package:flutter_test_api/core/constants/app_routes.dart';
import 'package:flutter_test_api/features/auth/screens/forgot_password_screen.dart';
import 'package:flutter_test_api/features/auth/screens/login_screen.dart';
import 'package:flutter_test_api/features/auth/screens/register_otp_screen.dart';
import 'package:flutter_test_api/features/auth/screens/register_phone_screen.dart';
import 'package:flutter_test_api/features/auth/screens/register_profile_screen.dart';
import 'package:flutter_test_api/features/cost_estimate/screens/cost_estimate_screen.dart';
import 'package:flutter_test_api/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_test_api/features/home/screens/home_shell_screen.dart';
import 'package:flutter_test_api/features/notifications/screens/notification_screen.dart';
import 'package:flutter_test_api/features/orders/screens/orders_screen.dart';
import 'package:flutter_test_api/features/qr_scan/screens/qr_scan_screen.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  const AppRouter._();

  static GoRouter createRouter({String initialLocation = AppRoutes.login}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.registerPhone,
          builder: (context, state) => const RegisterPhoneScreen(),
        ),
        GoRoute(
          path: AppRoutes.registerOtp,
          builder: (context, state) => const RegisterOtpScreen(),
        ),
        GoRoute(
          path: AppRoutes.registerProfile,
          builder: (context, state) => const RegisterProfileScreen(),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: AppRoutes.home,
          redirect: (context, state) => AppRoutes.notifications,
        ),
        _buildHomeShellRoute(),
      ],
    );
  }

  /// Home shell: mỗi tab là một nhánh điều hướng riêng, giữ nguyên state khi chuyển tab.
  /// Thứ tự branch phải khớp với thứ tự item trong `HomeBottomNavBar`.
  static StatefulShellRoute _buildHomeShellRoute() {
    return StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          HomeShellScreen(navigationShell: navigationShell),
      branches: [
        _branch(AppRoutes.notifications, const NotificationScreen()),
        _branch(AppRoutes.costEstimate, const CostEstimateScreen()),
        _branch(AppRoutes.qrScan, const QrScanScreen()),
        _branch(AppRoutes.orders, const OrdersScreen()),
        _branch(AppRoutes.dashboard, const DashboardScreen()),
      ],
    );
  }

  static StatefulShellBranch _branch(String path, Widget screen) {
    return StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => screen)],
    );
  }
}
