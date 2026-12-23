import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/ui/core/widgets/count_badge.dart';
import 'package:flutter_test_api/ui/core/widgets/list_row.dart';
import 'package:flutter_test_api/ui/core/widgets/message_banner.dart';
import 'package:flutter_test_api/ui/dealers/widgets/dealers_screen.dart';
import 'package:flutter_test_api/ui/home/widgets/overview_screen.dart';
import 'package:flutter_test_api/ui/invitations/widgets/invitations_screen.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

const _invitationsPath = 'me/invitations';
const _reviewPath = 'orgs/org-1/partner-applications';
const _heading = 'Cần xử lý';
const _applicationsRow = 'Hồ sơ đại lý chờ duyệt';
const _invitationsRow = 'Lời mời đang chờ bạn';

void main() {
  late List<Map<String, Object?>> applications;
  late List<Map<String, Object?>> invitations;

  Map<String, Object?> pendingJson(int number) => {
    ...applicationJson(id: 'application-$number'),
    'name': 'Hồ sơ số $number',
  };

  Map<String, Object?> secondInvitationJson() => {
    ...invitationJson(orgId: 'org-3'),
    'id': 'invitation-2',
  };

  final withoutApproval = [
    for (final permission in allPermissions)
      if (permission != 'partner.approve') permission,
  ];

  final reviewless = [
    ('a dealer', 'DEALER', allPermissions),
    (
      'a distributor without the approval permission',
      'DISTRIBUTOR',
      withoutApproval,
    ),
  ];

  setUp(() {
    applications = [];
    invitations = [];
  });

  FakeBackend backend({List<Map<String, Object?>>? memberships}) =>
      backendWithMe(memberships: memberships)
        ..on(
          'GET',
          _invitationsPath,
          (_) => jsonResponse({'items': invitations}),
        )
        ..on('GET', _reviewPath, (_) => jsonResponse(pageJson(applications)))
        ..on(
          'GET',
          'orgs',
          (_) => jsonResponse(
            pageJson([organizationJson(id: 'dealer-1', type: 'DEALER')]),
          ),
        );

  Finder row(String title) => find.widgetWithText(ListRow, title);

  Finder count(String title, String text) => find.descendant(
    of: row(title),
    matching: find.widgetWithText(CountBadge, text),
  );

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  Future<void> openOverview(WidgetTester tester) async {
    await tester.tap(tab('Cửa hàng'));
    await tester.pumpAndSettle();
  }

  Future<void> pullToRefresh(WidgetTester tester) async {
    await tester.fling(find.text('NPP01'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
  }

  testWidgets('counts the applications waiting for a review', (tester) async {
    applications = [pendingJson(1), pendingJson(2)];
    final server = backend();
    await tester.pumpApp(server);
    expect(find.text(_heading), findsOneWidget);
    expect(count(_applicationsRow, '2'), findsOneWidget);
    expect(row(_invitationsRow), findsNothing);
    expect(server.sent('GET', _reviewPath), hasLength(1));
  });

  testWidgets('marks a count that continues on the next page', (tester) async {
    final server = backend()
      ..on(
        'GET',
        _reviewPath,
        (_) => jsonResponse(
          pageJson([pendingJson(1), pendingJson(2)], nextCursor: 'next'),
        ),
      );
    await tester.pumpApp(server);
    expect(count(_applicationsRow, '2+'), findsOneWidget);
    expect(server.sent('GET', _reviewPath), hasLength(1));
  });

  testWidgets('counts the invitations waiting for an answer', (tester) async {
    invitations = [invitationJson()];
    await tester.pumpApp(backend());
    expect(find.text(_heading), findsOneWidget);
    expect(count(_invitationsRow, '1'), findsOneWidget);
    expect(row(_applicationsRow), findsNothing);
  });

  testWidgets('hides the section when nothing is waiting', (tester) async {
    final server = backend();
    await tester.pumpApp(server);
    expect(server.sent('GET', _reviewPath), hasLength(1));
    expect(server.sent('GET', _invitationsPath), hasLength(1));
    expect(find.text(_heading), findsNothing);
    expect(row(_applicationsRow), findsNothing);
    expect(row(_invitationsRow), findsNothing);
    expect(find.text('Lối tắt'), findsOneWidget);
  });

  for (final (who, type, permissions) in reviewless) {
    testWidgets('$who never asks for applications to review', (tester) async {
      applications = [pendingJson(1)];
      invitations = [invitationJson()];
      final server = backend(
        memberships: [
          membershipJson(
            organization: organizationJson(type: type),
            permissions: permissions,
          ),
        ],
      );
      await tester.pumpApp(server);
      await pullToRefresh(tester);
      expect(
        server.requests.where((request) => request.path.startsWith('orgs/')),
        isEmpty,
      );
      expect(row(_applicationsRow), findsNothing);
      expect(count(_invitationsRow, '1'), findsOneWidget);
    });
  }

  for (final (failing, path, shown, hidden) in [
    ('applications', _reviewPath, _invitationsRow, _applicationsRow),
    ('invitations', _invitationsPath, _applicationsRow, _invitationsRow),
  ]) {
    for (final (cause, message, answer) in <(String, String, FakeHandler)>[
      (
        'a server error',
        'Máy chủ đang lỗi',
        (_) => problemResponse(500, 'server', 'Máy chủ đang lỗi'),
      ),
      ('no connection', 'Không thể kết nối', (_) => throw connectionFailure()),
    ]) {
      testWidgets('$cause while loading the $failing stays silent', (
        tester,
      ) async {
        applications = [pendingJson(1)];
        invitations = [invitationJson()];
        final server = backend()..on('GET', path, answer);
        await tester.pumpApp(server);
        expect(server.sent('GET', path), hasLength(1));
        expect(count(shown, '1'), findsOneWidget);
        expect(row(hidden), findsNothing);
        expect(find.byType(MessageBanner), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text('Thử lại'), findsNothing);
        expect(find.textContaining(message), findsNothing);
      });
    }
  }

  testWidgets('the application count opens the dealers tab', (tester) async {
    applications = [pendingJson(1)];
    await tester.pumpApp(backend());
    await tester.tapText(_applicationsRow);
    expect(find.byType(DealersScreen), findsOneWidget);
    expect(find.byType(OverviewScreen), findsNothing);
  });

  testWidgets('the invitation count opens the invitations', (tester) async {
    invitations = [invitationJson()];
    await tester.pumpApp(backend());
    await tester.tapText(_invitationsRow);
    expect(find.byType(InvitationsScreen), findsOneWidget);
  });

  Future<void> openApplication(WidgetTester tester, String name) async {
    await tester.tapText(_applicationsRow);
    await tester.tapText('Chờ duyệt');
    await tester.tapText(name);
  }

  testWidgets('approving an application lowers the count', (tester) async {
    applications = [pendingJson(1), pendingJson(2)];
    final server = backend()
      ..on('POST', '$_reviewPath/application-1/approve', (_) {
        applications = [pendingJson(2)];
        return jsonResponse({});
      });
    await tester.pumpApp(server);
    expect(count(_applicationsRow, '2'), findsOneWidget);
    await openApplication(tester, 'Hồ sơ số 1');
    await tester.tapText('Duyệt hồ sơ');
    await tester.tapText('Duyệt');
    await openOverview(tester);
    expect(count(_applicationsRow, '1'), findsOneWidget);
  });

  testWidgets('rejecting the last application hides the section', (
    tester,
  ) async {
    applications = [pendingJson(1)];
    final server = backend()
      ..on('POST', '$_reviewPath/application-1/reject', (_) {
        applications = [];
        return jsonResponse({});
      });
    await tester.pumpApp(server);
    expect(count(_applicationsRow, '1'), findsOneWidget);
    await openApplication(tester, 'Hồ sơ số 1');
    await tester.tapText('Từ chối hồ sơ');
    await tester.fill('Lý do', 'Ngoài khu vực');
    await tester.tapText('Từ chối');
    await openOverview(tester);
    expect(find.text(_heading), findsNothing);
  });

  testWidgets('declining an invitation lowers the count', (tester) async {
    invitations = [invitationJson(), secondInvitationJson()];
    final server = backend()
      ..on('POST', '$_invitationsPath/invitation-1/decline', (_) {
        invitations = [secondInvitationJson()];
        return jsonResponse({'status': 'DECLINED'});
      });
    await tester.pumpApp(server);
    expect(count(_invitationsRow, '2'), findsOneWidget);
    await tester.tapText(_invitationsRow);
    await tester.tapOn(find.text('Từ chối').first);
    await tester.tapText('Từ chối');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(count(_invitationsRow, '1'), findsOneWidget);
  });

  testWidgets('accepting an invitation lowers the count', (tester) async {
    invitations = [invitationJson(orgId: 'org-2'), secondInvitationJson()];
    var memberships = [membershipJson()];
    final server = backend()
      ..on('GET', 'me', (_) => jsonResponse(meJson(memberships: memberships)))
      ..on('POST', '$_invitationsPath/invitation-1/accept', (_) {
        invitations = [secondInvitationJson()];
        memberships = [
          membershipJson(),
          membershipJson(
            organization: organizationJson(
              id: 'org-2',
              type: 'DEALER',
              code: 'DL01',
              name: 'Cửa hàng Hoa Sen',
            ),
            permissions: [],
          ),
        ];
        return jsonResponse({'status': 'ACCEPTED'});
      });
    await tester.pumpApp(server);
    expect(count(_invitationsRow, '2'), findsOneWidget);
    await tester.tapText(_invitationsRow);
    await tester.tap(find.text('Chấp nhận').first);
    await tester.pumpAndSettle();
    expect(find.byType(OverviewScreen), findsOneWidget);
    expect(count(_invitationsRow, '1'), findsOneWidget);
  });

  testWidgets('pulling to refresh reloads both counts', (tester) async {
    applications = [pendingJson(1)];
    final server = backend();
    await tester.pumpApp(server);
    expect(row(_invitationsRow), findsNothing);
    applications = [pendingJson(1), pendingJson(2)];
    invitations = [invitationJson()];
    await pullToRefresh(tester);
    expect(server.sent('GET', _reviewPath), hasLength(2));
    expect(server.sent('GET', _invitationsPath), hasLength(2));
    expect(count(_applicationsRow, '2'), findsOneWidget);
    expect(count(_invitationsRow, '1'), findsOneWidget);
  });

  for (final (cause, answer) in <(String, FakeHandler)>[
    (
      'a server error',
      (_) => problemResponse(500, 'server', 'Máy chủ đang lỗi'),
    ),
    ('no connection', (_) => throw connectionFailure()),
  ]) {
    testWidgets('$cause while reloading keeps the old counts', (tester) async {
      applications = [pendingJson(1), pendingJson(2)];
      invitations = [invitationJson()];
      final server = backend()
        ..on(
          'GET',
          _reviewPath,
          (_) => jsonResponse(pageJson(applications, nextCursor: 'next')),
        );
      await tester.pumpApp(server);
      final loadApplications = server.handler('GET', _reviewPath);
      final loadInvitations = server.handler('GET', _invitationsPath);
      server
        ..on('GET', _reviewPath, answer)
        ..on('GET', _invitationsPath, answer);
      await pullToRefresh(tester);
      expect(server.sent('GET', _reviewPath), hasLength(2));
      expect(server.sent('GET', _invitationsPath), hasLength(2));
      expect(count(_applicationsRow, '2+'), findsOneWidget);
      expect(count(_invitationsRow, '1'), findsOneWidget);
      expect(find.byType(MessageBanner), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Thử lại'), findsNothing);
      applications = [pendingJson(1), pendingJson(2), pendingJson(3)];
      invitations = [invitationJson(), secondInvitationJson()];
      server
        ..on('GET', _reviewPath, loadApplications)
        ..on('GET', _invitationsPath, loadInvitations);
      await pullToRefresh(tester);
      expect(count(_applicationsRow, '3+'), findsOneWidget);
      expect(count(_invitationsRow, '2'), findsOneWidget);
    });
  }

  testWidgets('coming back to the app reloads each count once', (tester) async {
    applications = [pendingJson(1)];
    final server = backend();
    await tester.pumpApp(server);
    expect(row(_invitationsRow), findsNothing);
    applications = [pendingJson(1), pendingJson(2)];
    invitations = [invitationJson()];
    await tester.leaveAndReturn();
    expect(server.sent('GET', _reviewPath), hasLength(2));
    expect(server.sent('GET', _invitationsPath), hasLength(2));
    expect(count(_applicationsRow, '2'), findsOneWidget);
    expect(count(_invitationsRow, '1'), findsOneWidget);
  });

  for (final (who, type, permissions) in reviewless) {
    testWidgets('$who coming back only reloads invitations', (tester) async {
      final server = backend(
        memberships: [
          membershipJson(
            organization: organizationJson(type: type),
            permissions: permissions,
          ),
        ],
      );
      await tester.pumpApp(server);
      invitations = [invitationJson()];
      await tester.leaveAndReturn();
      expect(server.sent('GET', _invitationsPath), hasLength(2));
      expect(
        server.requests.where((request) => request.path.startsWith('orgs/')),
        isEmpty,
      );
      expect(count(_invitationsRow, '1'), findsOneWidget);
    });
  }

  testWidgets('coming back to another store counts its applications', (
    tester,
  ) async {
    const otherPath = 'orgs/org-9/partner-applications';
    applications = [pendingJson(1)];
    final server = backend()
      ..on(
        'GET',
        otherPath,
        (_) => jsonResponse(
          pageJson([pendingJson(2), pendingJson(3), pendingJson(4)]),
        ),
      );
    await tester.pumpApp(server);
    server.on(
      'GET',
      'me',
      (_) => jsonResponse(
        meJson(
          memberships: [
            membershipJson(
              organization: organizationJson(id: 'org-9', code: 'NPP09'),
            ),
          ],
        ),
      ),
    );
    final gate = Completer<ResponseBody>();
    server.on('GET', _reviewPath, (_) => gate.future);
    await tester.leaveAndReturn();
    expect(find.text('NPP09'), findsOneWidget);
    expect(count(_applicationsRow, '3'), findsOneWidget);
    gate.complete(jsonResponse(pageJson(applications)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(count(_applicationsRow, '3'), findsOneWidget);
    final old = server.sent('GET', _reviewPath).length;
    await tester.leaveAndReturn();
    expect(server.sent('GET', _reviewPath), hasLength(old));
    expect(server.sent('GET', otherPath), hasLength(2));
  });

  testWidgets('coming back without the approval permission hides the count', (
    tester,
  ) async {
    applications = [pendingJson(1)];
    invitations = [invitationJson()];
    final server = backend();
    await tester.pumpApp(server);
    expect(count(_applicationsRow, '1'), findsOneWidget);
    server.on(
      'GET',
      'me',
      (_) => jsonResponse(
        meJson(memberships: [membershipJson(permissions: withoutApproval)]),
      ),
    );
    final gate = Completer<ResponseBody>();
    server.on('GET', _reviewPath, (_) => gate.future);
    await tester.leaveAndReturn();
    expect(row(_applicationsRow), findsNothing);
    gate.complete(problemResponse(403, 'forbidden', 'Không có quyền'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(row(_applicationsRow), findsNothing);
    expect(count(_invitationsRow, '1'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    final asked = server.sent('GET', _reviewPath).length;
    await tester.leaveAndReturn();
    expect(server.sent('GET', _reviewPath), hasLength(asked));
  });

  testWidgets('switching the store counts the applications of the new one', (
    tester,
  ) async {
    const otherPath = 'orgs/org-3/partner-applications';
    applications = [pendingJson(1)];
    final server =
        backend(
          memberships: [
            membershipJson(),
            membershipJson(
              organization: organizationJson(
                id: 'org-3',
                code: 'NPP03',
                name: 'Điện máy Bình An',
              ),
            ),
          ],
        )..on(
          'GET',
          otherPath,
          (_) => jsonResponse(
            pageJson([pendingJson(2), pendingJson(3), pendingJson(4)]),
          ),
        );
    await tester.pumpApp(server);
    expect(count(_applicationsRow, '1'), findsOneWidget);
    expect(server.sent('GET', otherPath), isEmpty);
    await tester.tapText('Đổi cửa hàng');
    await tester.tapText('Điện máy Bình An');
    expect(find.text('NPP03'), findsOneWidget);
    expect(count(_applicationsRow, '3'), findsOneWidget);
    expect(server.sent('GET', otherPath), hasLength(1));
    expect(server.sent('GET', _reviewPath), hasLength(1));
  });

  testWidgets('larger text fits the pending work, shortcuts and account', (
    tester,
  ) async {
    applications = [
      for (var number = 1; number <= 20; number++) pendingJson(number),
    ];
    invitations = [invitationJson()];
    final server =
        backend(
          memberships: [
            membershipJson(),
            membershipJson(
              organization: organizationJson(id: 'org-3', name: 'Kho phụ'),
            ),
          ],
        )..on(
          'GET',
          _reviewPath,
          (_) => jsonResponse(pageJson(applications, nextCursor: 'next')),
        );
    await tester.pumpApp(server, textScale: 1.3);
    expect(count(_applicationsRow, '20+'), findsOneWidget);
    expect(count(_invitationsRow, '1'), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (final shortcut in [
      'Mời nhân viên',
      'Vai trò',
      'Lời mời của tôi',
      'Hồ sơ của tôi',
    ]) {
      await tester.scrollUntilVisible(
        find.text(shortcut),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(tab('Tài khoản'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Đăng xuất'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
