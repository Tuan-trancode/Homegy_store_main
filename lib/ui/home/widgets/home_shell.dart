import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    final branches = [
      0,
      if (session.can(.catalogView)) 1,
      if (session.can(.memberView)) 2,
      if (session.workspace?.organization.type == .distributor) 3,
      4,
    ];
    final selected = branches.indexOf(shell.currentIndex);
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        position: .foreground,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: NavigationBar(
            selectedIndex: selected < 0 ? 0 : selected,
            onDestinationSelected: (index) =>
                shell.goBranch(branches[index], initialLocation: true),
            destinations: [
              for (final branch in branches) _destinations[branch],
            ],
          ),
        ),
      ),
    );
  }
}

const _destinations = [
  NavigationDestination(
    icon: Icon(Icons.storefront_outlined),
    selectedIcon: Icon(Icons.storefront),
    label: 'Cửa hàng',
  ),
  NavigationDestination(
    icon: Icon(Icons.inventory_2_outlined),
    selectedIcon: Icon(Icons.inventory_2),
    label: 'Hàng hóa',
  ),
  NavigationDestination(
    icon: Icon(Icons.people_outline),
    selectedIcon: Icon(Icons.people),
    label: 'Nhân viên',
  ),
  NavigationDestination(
    icon: Icon(Icons.handshake_outlined),
    selectedIcon: Icon(Icons.handshake),
    label: 'Đại lý',
  ),
  NavigationDestination(
    icon: Icon(Icons.person_outline),
    selectedIcon: Icon(Icons.person),
    label: 'Tài khoản',
  ),
];
