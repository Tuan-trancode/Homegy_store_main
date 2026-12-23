import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

const _roles = 'orgs/org-1/roles';

Map<String, Object?> _permission(
  String code,
  String description, [
  List<String> orgTypes = const ['DISTRIBUTOR', 'DEALER'],
]) => {
  'code': code,
  'description': description,
  'orgTypes': orgTypes,
  'access': 'READ',
};

FakeBackend _backend({
  List<String> permissions = const [
    'member.view',
    'role.view',
    'role.manage',
    'brand.only',
  ],
}) => backendWithMe(memberships: [membershipJson(permissions: permissions)])
  ..on(
    'GET',
    _roles,
    (_) => jsonResponse({
      'items': [
        roleJson(permissions: ['member.view', 'role.view']),
      ],
    }),
  )
  ..on(
    'GET',
    'permissions',
    (_) => jsonResponse({
      'items': [
        _permission('member.view', 'Xem nhân viên'),
        _permission('role.view', 'Xem vai trò'),
        _permission('member.invite', 'Mời nhân viên mới'),
        _permission('brand.only', 'Việc của Hãng', ['BRAND']),
      ],
    }),
  );

extension on WidgetTester {
  Future<void> openRoles(FakeBackend backend, {double textScale = 1}) async {
    await pumpApp(backend, textScale: textScale);
    await tapOn(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Tài khoản'),
      ),
    );
    await tapText('Vai trò');
  }

  Future<void> openForm() =>
      tapOn(find.widgetWithText(FloatingActionButton, 'Tạo vai trò'));

  Future<void> submit() =>
      tapOn(find.widgetWithText(FilledButton, 'Tạo vai trò'));
}

void main() {
  testWidgets('a role expands to its described permissions', (tester) async {
    await tester.openRoles(_backend());
    expect(find.text('Vai trò mặc định'), findsOneWidget);
    expect(find.text('Xem nhân viên'), findsNothing);
    await tester.tapText('Chủ cửa hàng');
    expect(find.text('Xem nhân viên'), findsOneWidget);
    expect(find.text('Xem vai trò'), findsOneWidget);
  });

  testWidgets('creating needs the permission', (tester) async {
    await tester.openRoles(_backend(permissions: ['role.view']));
    expect(find.text('Chủ cửa hàng'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('a failed list can be retried', (tester) async {
    final backend = _backend()
      ..on('GET', _roles, (_) => throw connectionFailure());
    await tester.openRoles(backend);
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    backend.on('GET', _roles, (_) => jsonResponse({'items': <Object>[]}));
    await tester.tapText('Thử lại');
    expect(find.text('Chưa có vai trò nào.'), findsOneWidget);
  });

  testWidgets('creates a role from the permissions one holds', (tester) async {
    final backend = _backend()
      ..on('POST', _roles, (_) => jsonResponse(roleJson(), status: 201));
    await tester.openRoles(backend);
    await tester.openForm();
    expect(find.text('Mời nhân viên mới'), findsNothing);
    expect(find.text('Việc của Hãng'), findsNothing);
    await tester.submit();
    expect(find.text('Nhập tên vai trò'), findsOneWidget);
    expect(find.text('Chọn ít nhất một quyền'), findsOneWidget);
    await tester.fill('Tên vai trò', ' Bán hàng ');
    await tester.tapText('Xem nhân viên');
    await tester.submit();
    expect(backend.sent('POST', _roles).single.body, {
      'code': 'ban_hang',
      'name': 'Bán hàng',
      'permissions': ['member.view'],
    });
    expect(find.text('Đã tạo vai trò Bán hàng'), findsOneWidget);
    expect(find.text('Chủ cửa hàng'), findsOneWidget);
    expect(backend.sent('GET', _roles), hasLength(2));
  });

  testWidgets('a taken code is reported and the list is reloaded', (
    tester,
  ) async {
    final backend = _backend()
      ..on(
        'POST',
        _roles,
        (_) =>
            problemResponse(409, 'role-code-exists', 'Mã vai trò đã tồn tại'),
      );
    await tester.openRoles(backend);
    await tester.openForm();
    await tester.fill('Tên vai trò', 'Chủ mới');
    await tester.tapText('Xem vai trò');
    await tester.submit();
    expect(
      find.text('Đã có vai trò tên tương tự. Hãy đặt tên khác.'),
      findsOneWidget,
    );
    await tester.tapOn(find.byType(BackButton));
    expect(backend.sent('GET', _roles), hasLength(2));
  });

  testWidgets('permissions that failed to load can be retried', (tester) async {
    final backend = _backend();
    await tester.openRoles(backend);
    backend.on(
      'GET',
      'permissions',
      (_) => problemResponse(403, 'forbidden', 'Bạn không có quyền'),
    );
    await tester.openForm();
    expect(find.text('Bạn không có quyền'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    backend.on(
      'GET',
      'permissions',
      (_) => jsonResponse({
        'items': [_permission('member.view', 'Xem nhân viên')],
      }),
    );
    await tester.tapText('Thử lại');
    expect(find.text('Xem nhân viên'), findsOneWidget);
  });

  testWidgets('a role created after a refusal is listed', (tester) async {
    final backend = _backend()
      ..on(
        'POST',
        _roles,
        (_) => problemResponse(
          403,
          'cannot-grant-unowned-permission',
          'Chỉ được gán quyền bạn đang có',
        ),
      );
    await tester.openRoles(backend);
    await tester.openForm();
    await tester.fill('Tên vai trò', 'Bán hàng');
    await tester.tapText('Xem nhân viên');
    await tester.submit();
    expect(find.text('Chỉ được gán quyền bạn đang có'), findsOneWidget);
    backend
      ..on('POST', _roles, (_) => jsonResponse(roleJson(), status: 201))
      ..on(
        'GET',
        _roles,
        (_) => jsonResponse({
          'items': [roleJson(id: 'role-2', name: 'Bán hàng')],
        }),
      );
    await tester.submit();
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Bán hàng'), findsOneWidget);
  });

  testWidgets('the form opens after the member list was visited', (
    tester,
  ) async {
    final backend = _backend(permissions: allPermissions)
      ..on(
        'GET',
        'orgs/org-1/members',
        (_) => jsonResponse(pageJson([memberJson()])),
      );
    await tester.pumpApp(backend);
    for (final label in ['Nhân viên', 'Tài khoản']) {
      await tester.tapOn(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
    }
    await tester.tapText('Vai trò');
    await tester.openForm();
    expect(tester.takeException(), isNull);
    expect(find.text('Tên vai trò'), findsOneWidget);
  });

  testWidgets('larger text does not break the role screens', (tester) async {
    await tester.openRoles(_backend(), textScale: 1.3);
    await tester.tapText('Chủ cửa hàng');
    expect(tester.takeException(), isNull);
    await tester.openForm();
    await tester.submit();
    expect(tester.takeException(), isNull);
  });
}
