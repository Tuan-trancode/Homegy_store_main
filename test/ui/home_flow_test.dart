import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/domain/models/theme_preference.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/account/widgets/account_screen.dart';
import 'package:flutter_test_api/ui/catalog/widgets/products_screen.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/dealers/widgets/dealers_screen.dart';
import 'package:flutter_test_api/ui/home/widgets/overview_screen.dart';
import 'package:flutter_test_api/ui/invitations/widgets/invitations_screen.dart';
import 'package:flutter_test_api/ui/members/widgets/members_screen.dart';
import 'package:flutter_test_api/ui/welcome/widgets/welcome_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fake_settings_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  Map<String, Object?> dealer({
    List<String> permissions = const [],
    String status = 'ACTIVE',
  }) => membershipJson(
    organization: organizationJson(
      id: 'org-2',
      type: 'DEALER',
      name: 'Cửa hàng Hoa Sen',
      status: status,
    ),
    permissions: permissions,
  );

  testWidgets('a stored session opens the overview', (tester) async {
    await tester.pumpApp(backendWithMe());
    expect(find.text('Điện máy Minh Phát'), findsOneWidget);
    for (final label in [
      'Cửa hàng',
      'Hàng hóa',
      'Nhân viên',
      'Đại lý',
      'Tài khoản',
    ]) {
      expect(tab(label), findsOneWidget);
    }
    expect(find.text('Đổi cửa hàng'), findsNothing);
  });

  testWidgets('tabs and shortcuts follow the permissions', (tester) async {
    await tester.pumpApp(backendWithMe(memberships: [dealer()]));
    expect(tab('Hàng hóa'), findsNothing);
    expect(tab('Nhân viên'), findsNothing);
    expect(tab('Đại lý'), findsNothing);
    expect(find.text('Mời nhân viên'), findsNothing);
    expect(find.text('Hồ sơ của tôi'), findsOneWidget);
    await tester.tap(tab('Tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('0912 345 678'), findsOneWidget);
  });

  for (final (role, type, permissions, tabs) in [
    (
      'dealer owner',
      'DEALER',
      allPermissions.where((code) => !code.startsWith('partner.')).toList(),
      ['Cửa hàng', 'Hàng hóa', 'Nhân viên', 'Tài khoản'],
    ),
    (
      'dealer salesperson',
      'DEALER',
      ['catalog.view'],
      ['Cửa hàng', 'Hàng hóa', 'Tài khoản'],
    ),
    (
      'dealer storekeeper',
      'DEALER',
      ['inventory.view'],
      ['Cửa hàng', 'Tài khoản'],
    ),
    (
      'distributor salesperson',
      'DISTRIBUTOR',
      ['catalog.view'],
      ['Cửa hàng', 'Hàng hóa', 'Đại lý', 'Tài khoản'],
    ),
  ]) {
    testWidgets('a $role lands on their own store', (tester) async {
      await tester.pumpApp(
        backendWithMe(
          memberships: [
            membershipJson(
              organization: organizationJson(
                id: 'own',
                type: type,
                name: 'Cửa hàng của tôi',
              ),
              permissions: permissions,
            ),
          ],
        ),
      );
      expect(find.text('Cửa hàng của tôi'), findsOneWidget);
      expect(
        tester
            .widgetList<NavigationDestination>(
              find.byType(NavigationDestination),
            )
            .map((destination) => destination.label),
        tabs,
      );
    });
  }

  testWidgets('every tab opens its own screen', (tester) async {
    await tester.pumpApp(backendWithMe());
    for (final (label, screen) in [
      ('Hàng hóa', ProductsScreen),
      ('Nhân viên', MembersScreen),
      ('Đại lý', DealersScreen),
      ('Tài khoản', AccountScreen),
      ('Cửa hàng', OverviewScreen),
    ]) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);
    }
  });

  testWidgets('a suspended organization is announced', (tester) async {
    await tester.pumpApp(
      backendWithMe(memberships: [dealer(status: 'SUSPENDED')]),
    );
    expect(find.text('Cửa hàng đang tạm ngưng, chỉ xem được.'), findsOneWidget);
  });

  testWidgets('switching the organization updates the shell', (tester) async {
    final settings = FakeSettingsRepository();
    await tester.pumpApp(
      backendWithMe(memberships: [membershipJson(), dealer()]),
      settings: settings,
    );
    await tester.tapText('Đổi cửa hàng');
    await tester.tapText('Cửa hàng Hoa Sen');
    expect(settings.selectedOrgId, 'org-2');
    expect(find.text('Điện máy Minh Phát'), findsNothing);
    expect(find.text('Cửa hàng Hoa Sen'), findsOneWidget);
    expect(tab('Đại lý'), findsNothing);
  });

  testWidgets('coming back to the app applies a changed role', (tester) async {
    final backend = backendWithMe(memberships: [dealer()]);
    await tester.pumpApp(backend);
    expect(tab('Nhân viên'), findsNothing);
    backend.on(
      'GET',
      'me',
      (_) => jsonResponse(
        meJson(
          memberships: [
            dealer(permissions: ['member.view']),
          ],
        ),
      ),
    );
    await tester.leaveAndReturn();
    expect(tab('Nhân viên'), findsOneWidget);
    expect(backend.sent('GET', 'me'), hasLength(2));
  });

  testWidgets('coming back without a network keeps the store open', (
    tester,
  ) async {
    final backend = backendWithMe(memberships: [dealer()]);
    await tester.pumpApp(backend);
    backend.on('GET', 'me', (_) => throw connectionFailure());
    await tester.leaveAndReturn();
    expect(find.text('Cửa hàng Hoa Sen'), findsOneWidget);
  });

  testWidgets('coming back while signed out loads nothing', (tester) async {
    final backend = backendWithMe();
    await tester.pumpApp(backend, signedIn: false);
    await tester.leaveAndReturn();
    expect(backend.sent('GET', 'me'), isEmpty);
  });

  testWidgets('a failed start can be retried', (tester) async {
    final backend = backendWithMe()
      ..on('GET', 'me', (_) => throw connectionFailure());
    await tester.pumpApp(backend);
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    backend.on('GET', 'me', (_) => jsonResponse(meJson()));
    await tester.tapText('Thử lại');
    expect(find.text('Điện máy Minh Phát'), findsOneWidget);
  });

  testWidgets('pulling to refresh reports a failure and keeps the content', (
    tester,
  ) async {
    final backend = backendWithMe();
    await tester.pumpApp(backend);
    backend.on('GET', 'me', (_) => throw connectionFailure());
    await tester.fling(find.text('NPP01'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(backend.sent('GET', 'me'), hasLength(2));
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    expect(find.text('Điện máy Minh Phát'), findsOneWidget);
  });

  testWidgets('an account without organization is welcomed', (tester) async {
    await tester.pumpApp(backendWithMe(memberships: []));
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Homegy Store'), findsOneWidget);
  });

  testWidgets('joining an organization leaves a pushed onboarding screen', (
    tester,
  ) async {
    final backend = backendWithMe(memberships: []);
    await tester.pumpApp(backend);
    final context = tester.element(find.byType(WelcomeScreen));
    unawaited(context.push(Routes.invitations));
    await tester.pumpAndSettle();
    expect(find.byType(InvitationsScreen), findsOneWidget);
    backend.on('GET', 'me', (_) => jsonResponse(meJson()));
    unawaited(context.read<SessionViewModel>().load.execute());
    await tester.pumpAndSettle();
    expect(find.text('Điện máy Minh Phát'), findsOneWidget);
    expect(find.byType(InvitationsScreen), findsNothing);
  });

  testWidgets('signs out after confirmation', (tester) async {
    final backend = backendWithMe();
    await tester.pumpApp(backend);
    await tester.tap(tab('Tài khoản'));
    await tester.pumpAndSettle();
    await tester.tapText('Đăng xuất');
    await tester.tapText('Quay lại');
    expect(backend.sent('POST', 'auth/logout'), isEmpty);
    await tester.tapText('Đăng xuất');
    await tester.tapText('Đăng xuất');
    expect(backend.sent('POST', 'auth/logout').single.body, {
      'refreshToken': 'refresh-1',
    });
    expect(find.text('Đăng ký tài khoản'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('an expired session closes an open sheet', (tester) async {
    final backend = backendWithMe(memberships: [membershipJson(), dealer()]);
    await tester.pumpApp(backend);
    await tester.tapText('Đổi cửa hàng');
    for (final (method, path) in [('GET', 'me'), ('POST', 'auth/refresh')]) {
      backend.on(
        method,
        path,
        (_) => problemResponse(401, 'unauthorized', 'Phiên hết hạn'),
      );
    }
    unawaited(
      tester
          .element(find.byType(BottomSheet))
          .read<SessionViewModel>()
          .load
          .execute(),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Đăng ký tài khoản'), findsOneWidget);
  });

  testWidgets('the chosen appearance is applied and kept', (tester) async {
    final settings = FakeSettingsRepository();
    await tester.pumpApp(backendWithMe(), settings: settings);
    await tester.tap(tab('Tài khoản'));
    await tester.pumpAndSettle();
    await tester.tapText('Tối');
    expect(settings.theme, ThemePreference.dark);
    final context = tester.element(find.text('Giao diện'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('larger text does not break the layout', (tester) async {
    await tester.pumpApp(
      backendWithMe(memberships: [membershipJson(), dealer()]),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(tab('Tài khoản'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
