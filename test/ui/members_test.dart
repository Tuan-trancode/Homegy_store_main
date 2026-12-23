import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

const _members = 'orgs/org-1/members';
const _roles = 'orgs/org-1/roles';
const _invitations = 'orgs/org-1/invitations';
const _disable = '$_members/account-2/disable';
const _setRoles = '$_members/account-2/roles';

FakeBackend _backend({
  List<String> permissions = allPermissions,
  List<Map<String, Object?>>? members,
}) => backendWithMe(memberships: [membershipJson(permissions: permissions)])
  ..on(
    'GET',
    _members,
    (_) => jsonResponse(
      pageJson(
        members ??
            [
              memberJson(id: 'account-1', fullName: 'Nguyễn Văn A'),
              memberJson(),
            ],
      ),
    ),
  )
  ..on(
    'GET',
    _roles,
    (_) => jsonResponse({
      'items': [
        roleJson(),
        roleJson(
          id: 'role-2',
          code: 'sales',
          name: 'Bán hàng',
          permissions: ['member.view'],
        ),
        roleJson(
          id: 'role-3',
          code: 'auditor',
          name: 'Kiểm soát',
          permissions: ['audit.view'],
        ),
      ],
    }),
  );

extension on WidgetTester {
  Future<void> openMembers(FakeBackend backend, {double textScale = 1}) async {
    await pumpApp(backend, textScale: textScale);
    await tapOn(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Nhân viên'),
      ),
    );
  }

  Future<void> openMember() => tapText('Trần Thị B');

  Future<void> openInvite() =>
      tapOn(find.widgetWithText(FloatingActionButton, 'Mời nhân viên'));

  Future<void> submitInvite() =>
      tapOn(find.widgetWithText(FilledButton, 'Mời nhân viên'));

  Future<void> saveRoles() =>
      tapOn(find.widgetWithText(FilledButton, 'Đổi vai trò'));

  CheckboxListTile checkbox(String title) =>
      widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, title));
}

void main() {
  testWidgets('loads the next page while scrolling', (tester) async {
    final backend = _backend()
      ..on(
        'GET',
        _members,
        (request) => jsonResponse(
          request.query['cursor'] == null
              ? pageJson([memberJson()], nextCursor: 'next-1')
              : pageJson([memberJson(id: 'account-3', fullName: 'Lê Văn C')]),
        ),
      );
    await tester.openMembers(backend);
    expect(find.text('Trần Thị B'), findsOneWidget);
    expect(find.text('Lê Văn C'), findsOneWidget);
    expect(backend.sent('GET', _members).last.query, {'cursor': 'next-1'});
  });

  testWidgets('an empty list says what to do', (tester) async {
    await tester.openMembers(_backend(members: []));
    expect(
      find.text(
        'Chưa có nhân viên nào. Mời người đầu tiên bằng số điện thoại.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a lost connection can be retried', (tester) async {
    final backend = _backend()
      ..on('GET', _members, (_) => throw connectionFailure());
    await tester.openMembers(backend);
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    backend.on('GET', _members, (_) => jsonResponse(pageJson([memberJson()])));
    await tester.tapText('Thử lại');
    expect(find.text('Trần Thị B'), findsOneWidget);
  });

  testWidgets('own account and disabled members have no actions', (
    tester,
  ) async {
    await tester.openMembers(
      _backend(
        members: [
          memberJson(id: 'account-1', fullName: 'Nguyễn Văn A'),
          memberJson(status: 'DISABLED'),
        ],
      ),
    );
    for (final name in ['Nguyễn Văn A', 'Trần Thị B']) {
      await tester.tapText(name);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Đổi vai trò'), findsNothing);
      expect(find.text('Vô hiệu hóa'), findsNothing);
      await tester.tapOn(find.byTooltip('Đóng'));
    }
  });

  testWidgets('actions follow the permissions', (tester) async {
    await tester.openMembers(
      _backend(
        permissions: ['member.view', 'member.invite', 'member.manage_roles'],
      ),
    );
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.openMember();
    expect(find.text('0987 654 321'), findsOneWidget);
    expect(find.text('Đổi vai trò'), findsNothing);
    expect(find.text('Vô hiệu hóa'), findsNothing);
  });

  testWidgets('changing roles starts from the current ones', (tester) async {
    final backend = _backend()..on('PUT', _setRoles, (_) => emptyResponse());
    await tester.openMembers(backend);
    await tester.openMember();
    await tester.tapText('Đổi vai trò');
    expect(tester.checkbox('Chủ cửa hàng').value, isTrue);
    expect(tester.checkbox('Bán hàng').value, isFalse);
    expect(tester.checkbox('Kiểm soát').onChanged, isNull);
    expect(find.text('Vượt quyền của bạn'), findsOneWidget);
    await tester.tapText('Bán hàng');
    await tester.saveRoles();
    expect(backend.sent('PUT', _setRoles).single.body, {
      'roleIds': ['role-1', 'role-2'],
    });
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Đã đổi vai trò của Trần Thị B'), findsOneWidget);
    expect(backend.sent('GET', _members), hasLength(2));
  });

  testWidgets('a member keeps at least one role', (tester) async {
    final backend = _backend();
    await tester.openMembers(backend);
    await tester.openMember();
    await tester.tapText('Đổi vai trò');
    await tester.tapOn(find.widgetWithText(CheckboxListTile, 'Chủ cửa hàng'));
    await tester.saveRoles();
    expect(find.text('Chọn ít nhất một vai trò'), findsOneWidget);
    expect(backend.sent('PUT', _setRoles), isEmpty);
  });

  for (final (code, message) in [
    (
      'capability-required',
      'Hãng chưa cho phép tổ chức này gỡ vai trò của thành viên',
    ),
    (
      'cannot-grant-unowned-permission',
      'Chỉ được gán vai trò mà toàn bộ quyền của nó bạn đang có',
    ),
  ]) {
    testWidgets('$code is shown in the sheet and keeps the choice', (
      tester,
    ) async {
      final backend = _backend()
        ..on('PUT', _setRoles, (_) => problemResponse(403, code, message));
      await tester.openMembers(backend);
      await tester.openMember();
      await tester.tapText('Đổi vai trò');
      await tester.tapText('Bán hàng');
      await tester.saveRoles();
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(message),
        ),
        findsOneWidget,
      );
      expect(tester.checkbox('Bán hàng').value, isTrue);
    });
  }

  testWidgets('disables a member after confirmation', (tester) async {
    final backend = _backend()..on('POST', _disable, (_) => emptyResponse());
    await tester.openMembers(backend);
    await tester.openMember();
    await tester.tapText('Vô hiệu hóa');
    await tester.tapText('Quay lại');
    expect(backend.sent('POST', _disable), isEmpty);
    await tester.tapText('Vô hiệu hóa');
    await tester.tapText('Vô hiệu hóa');
    final request = backend.sent('POST', _disable).single;
    expect(request.body, isNull);
    expect(request.headers, contains('Idempotency-Key'));
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Đã vô hiệu hóa Trần Thị B'), findsOneWidget);
    expect(backend.sent('GET', _members), hasLength(2));
  });

  testWidgets('a disable conflict stays in the sheet and reloads', (
    tester,
  ) async {
    final backend = _backend()
      ..on(
        'POST',
        _disable,
        (_) => problemResponse(409, 'conflict', 'Thành viên vừa được cập nhật'),
      );
    await tester.openMembers(backend);
    await tester.openMember();
    await tester.tapText('Vô hiệu hóa');
    await tester.tapText('Vô hiệu hóa');
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Thành viên vừa được cập nhật'), findsOneWidget);
    expect(backend.sent('GET', _members), hasLength(2));
  });

  testWidgets('closing the sheet while disabling keeps the list', (
    tester,
  ) async {
    final response = Completer<ResponseBody>();
    final backend = _backend()..on('POST', _disable, (_) => response.future);
    await tester.openMembers(backend);
    await tester.openMember();
    await tester.tapText('Vô hiệu hóa');
    await tester.tap(find.text('Vô hiệu hóa').last);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pump();
    response.complete(emptyResponse());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Trần Thị B'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('invites a member with the chosen roles', (tester) async {
    final backend = _backend()
      ..on(
        'POST',
        _invitations,
        (_) => jsonResponse({
          'invitationId': 'invitation-1',
          'expiresAt': '2026-12-30T03:00:00Z',
        }, status: 201),
      );
    await tester.openMembers(backend);
    await tester.openInvite();
    await tester.submitInvite();
    expect(find.text('Nhập số điện thoại'), findsOneWidget);
    expect(find.text('Nhập họ tên'), findsOneWidget);
    expect(find.text('Chọn ít nhất một vai trò'), findsOneWidget);
    expect(tester.checkbox('Kiểm soát').onChanged, isNull);
    await tester.fill('Số điện thoại', ' 0987654321 ');
    await tester.fill('Họ tên', ' Phạm Văn D ');
    await tester.tapText('Bán hàng');
    await tester.submitInvite();
    expect(backend.sent('POST', _invitations).single.body, {
      'phone': '0987654321',
      'fullName': 'Phạm Văn D',
      'roleIds': ['role-2'],
    });
    expect(find.text('Đã mời Phạm Văn D'), findsOneWidget);
    expect(find.text('Trần Thị B'), findsOneWidget);
    expect(backend.sent('GET', _members), hasLength(2));
  });

  testWidgets('a rejected invitation keeps the form', (tester) async {
    final backend = _backend()
      ..on(
        'POST',
        _invitations,
        (_) => problemResponse(
          409,
          'already-member',
          'Người này đã là thành viên của tổ chức',
        ),
      );
    await tester.openMembers(backend);
    await tester.openInvite();
    await tester.fill('Số điện thoại', '0987654321');
    await tester.fill('Họ tên', 'Phạm Văn D');
    await tester.tapText('Bán hàng');
    await tester.submitInvite();
    expect(find.text('Người này đã là thành viên của tổ chức'), findsOneWidget);
    expect(find.text('Phạm Văn D'), findsOneWidget);
    expect(tester.checkbox('Bán hàng').value, isTrue);
  });

  testWidgets('roles that failed to load can be retried', (tester) async {
    final backend = _backend()
      ..on(
        'GET',
        _roles,
        (_) => problemResponse(403, 'forbidden', 'Bạn không có quyền'),
      );
    await tester.openMembers(backend);
    await tester.openInvite();
    expect(find.text('Bạn không có quyền'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    backend.on(
      'GET',
      _roles,
      (_) => jsonResponse({
        'items': [roleJson()],
      }),
    );
    await tester.tapText('Thử lại');
    expect(find.text('Chủ cửa hàng'), findsOneWidget);
  });

  testWidgets('an expired session closes the member sheet', (tester) async {
    final backend = _backend();
    await tester.openMembers(backend);
    await tester.openMember();
    for (final (method, path) in [('GET', _roles), ('POST', 'auth/refresh')]) {
      backend.on(
        method,
        path,
        (_) => problemResponse(401, 'unauthorized', 'Phiên hết hạn'),
      );
    }
    await tester.tapText('Đổi vai trò');
    expect(backend.sent('POST', 'auth/refresh'), hasLength(1));
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Đăng ký tài khoản'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('larger text does not break the member screens', (tester) async {
    await tester.openMembers(_backend(), textScale: 1.3);
    await tester.openMember();
    await tester.tapText('Đổi vai trò');
    expect(tester.takeException(), isNull);
    await tester.tapOn(find.byTooltip('Đóng'));
    await tester.openInvite();
    await tester.submitInvite();
    expect(tester.takeException(), isNull);
  });
}
