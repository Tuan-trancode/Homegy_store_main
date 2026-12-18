import 'package:flutter/material.dart';
import 'package:flutter_test_api/features/home/widgets/bottom_nav/home_bottom_nav_bar.dart';
import 'package:go_router/go_router.dart';

/// Khung chứa các tab sau đăng nhập.
///
/// Shell chỉ chịu trách nhiệm điều hướng giữa các tab; nội dung từng tab
/// là một màn hình độc lập trong feature tương ứng (xem `AppRouter`).
class HomeShellScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const HomeShellScreen({super.key, required this.navigationShell});

  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,
      // Bấm lại tab đang mở -> quay về màn gốc của tab đó.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onTabSelected,
      ),
    );
  }
}
