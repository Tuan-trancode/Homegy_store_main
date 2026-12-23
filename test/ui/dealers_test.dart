import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/ui/welcome/widgets/welcome_screen.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

const _reviewPath = 'orgs/org-1/partner-applications';
const _suspendPath = 'orgs/org-1/dealers/dealer-1/suspend';
const _resumePath = 'orgs/org-1/dealers/dealer-1/resume';

void main() {
  late String status;
  late List<Map<String, Object?>> applications;

  Map<String, Object?> dealerJson() => organizationJson(
    id: 'dealer-1',
    type: 'DEALER',
    code: 'DL01',
    name: 'Cửa hàng Hoa Sen',
    parentOrgId: 'org-1',
    status: status,
  );

  Map<String, Object?> pendingJson({
    String id = 'application-1',
    String name = 'Cửa hàng Hoa Sen',
  }) => {
    ...applicationJson(
      id: id,
      applicant: {
        'id': 'account-9',
        'phone': '+84987654321',
        'fullName': 'Trần Thị B',
      },
    ),
    'name': name,
  };

  setUp(() {
    status = 'ACTIVE';
    applications = [pendingJson()];
  });

  FakeBackend backend({List<String> permissions = allPermissions}) =>
      backendWithMe(memberships: [membershipJson(permissions: permissions)])
        ..on('GET', 'orgs', (_) => jsonResponse(pageJson([dealerJson()])))
        ..on('GET', 'orgs/dealer-1', (_) => jsonResponse(dealerJson()))
        ..on(
          'GET',
          'orgs/dealer-1/members',
          (_) => jsonResponse(pageJson([memberJson()])),
        )
        ..on('GET', _reviewPath, (_) => jsonResponse(pageJson(applications)));

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  Future<void> openDealers(WidgetTester tester) async {
    await tester.tap(tab('Đại lý'));
    await tester.pumpAndSettle();
  }

  Future<void> openApplication(WidgetTester tester) async {
    await openDealers(tester);
    await tester.tapText('Chờ duyệt');
    await tester.tapText('Cửa hàng Hoa Sen');
  }

  Future<void> openDealer(WidgetTester tester) async {
    await openDealers(tester);
    await tester.tapText('Cửa hàng Hoa Sen');
  }

  testWidgets('without the approval permission there are no tabs', (
    tester,
  ) async {
    final server = backend(permissions: []);
    await tester.pumpApp(server);
    await openDealers(tester);
    expect(find.text('Cửa hàng Hoa Sen'), findsOneWidget);
    expect(find.text('DL01'), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);
    expect(server.sent('GET', _reviewPath), isEmpty);
  });

  testWidgets('a failed dealer list can be retried', (tester) async {
    final server = backend()
      ..on('GET', 'orgs', (_) => throw connectionFailure());
    await tester.pumpApp(server);
    await openDealers(tester);
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    server.on(
      'GET',
      'orgs',
      (_) => jsonResponse(pageJson([organizationJson()])),
    );
    await tester.tapText('Thử lại');
    expect(find.textContaining('Chưa có đại lý nào.'), findsOneWidget);
  });

  testWidgets('someone removed from the store is not told it is empty', (
    tester,
  ) async {
    final server = backend(permissions: const []);
    await tester.pumpApp(server);
    server
      ..on('GET', 'orgs', (_) => jsonResponse(pageJson([])))
      ..on(
        'GET',
        'orgs/org-1',
        (_) => problemResponse(404, 'org-not-found', 'Không tìm thấy tổ chức'),
      )
      ..on('GET', 'me', (_) => jsonResponse(meJson(memberships: [])));
    await openDealers(tester);
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('pending applications are loaded page by page', (tester) async {
    final server = backend()
      ..on(
        'GET',
        _reviewPath,
        (request) => jsonResponse(
          request.query.containsKey('cursor')
              ? pageJson([
                  pendingJson(id: 'application-2', name: 'Điện nước An Bình'),
                ])
              : pageJson(applications, nextCursor: 'next'),
        ),
      );
    await tester.pumpApp(server);
    await openDealers(tester);
    expect(server.sent('GET', _reviewPath), hasLength(1));
    await tester.tapText('Chờ duyệt');
    expect(find.text('Điện nước An Bình'), findsOneWidget);
    expect(server.sent('GET', _reviewPath).map((request) => request.query), [
      isEmpty,
      isEmpty,
      {'cursor': 'next'},
    ]);
    await tester.tap(
      find.descendant(of: find.byType(TabBar), matching: find.text('Đại lý')),
    );
    await tester.pumpAndSettle();
    await tester.tapText('Chờ duyệt');
    expect(server.sent('GET', _reviewPath), hasLength(3));
  });

  testWidgets('approving removes the application and reloads dealers', (
    tester,
  ) async {
    final server = backend()
      ..on('POST', '$_reviewPath/application-1/approve', (_) {
        applications = [];
        return jsonResponse({});
      });
    await tester.pumpApp(server);
    await openApplication(tester);
    for (final text in [
      'Nguyễn Văn A',
      '0912 345 678',
      'Trần Thị B',
      '0987 654 321',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(
      find.text('12 Phan Đình Phùng, Phường Ba Đình, Hà Nội'),
      findsNWidgets(2),
    );
    await tester.tapText('Duyệt hồ sơ');
    await tester.tapText('Duyệt');
    expect(
      server.sent('POST', '$_reviewPath/application-1/approve').single.body,
      isNull,
    );
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Đã duyệt hồ sơ Cửa hàng Hoa Sen'), findsOneWidget);
    expect(find.text('Không có hồ sơ đại lý nào chờ duyệt.'), findsOneWidget);
    expect(server.sent('GET', 'orgs'), hasLength(2));
  });

  testWidgets('rejecting sends the reason', (tester) async {
    final server = backend()
      ..on('POST', '$_reviewPath/application-1/reject', (_) {
        applications = [];
        return jsonResponse({});
      });
    await tester.pumpApp(server);
    await openApplication(tester);
    await tester.tapText('Từ chối hồ sơ');
    expect(find.text('Hồ sơ sẽ được gửi về Hãng xem xét.'), findsOneWidget);
    await tester.fill('Lý do', ' Ngoài khu vực ');
    await tester.tapText('Từ chối');
    expect(
      server.sent('POST', '$_reviewPath/application-1/reject').single.body,
      {'reason': 'Ngoài khu vực'},
    );
    expect(find.text('Đã từ chối hồ sơ Cửa hàng Hoa Sen'), findsOneWidget);
    expect(find.text('Không có hồ sơ đại lý nào chờ duyệt.'), findsOneWidget);
  });

  for (final (code, statusCode, message) in [
    (
      'applicant-has-membership',
      409,
      'Người nộp đang là thành viên của một tổ chức',
    ),
    ('capability-required', 403, 'Hãng chưa cho phép duyệt hồ sơ đại lý'),
  ]) {
    testWidgets('a refused review shows $code and reloads', (tester) async {
      final server = backend()
        ..on(
          'POST',
          '$_reviewPath/application-1/approve',
          (_) => problemResponse(statusCode, code, message),
        );
      await tester.pumpApp(server);
      await openApplication(tester);
      await tester.tapText('Duyệt hồ sơ');
      await tester.tapText('Duyệt');
      expect(find.text(message), findsOneWidget);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(server.sent('GET', _reviewPath), hasLength(4));
      expect(server.sent('GET', 'orgs'), hasLength(2));
    });
  }

  for (final (code, statusCode, message) in [
    ('application-not-pending', 409, 'Hồ sơ không còn ở trạng thái chờ duyệt'),
    ('application-not-found', 404, 'Không tìm thấy hồ sơ'),
  ]) {
    testWidgets('a review refused with $code closes the sheet', (tester) async {
      final server = backend()
        ..on('POST', '$_reviewPath/application-1/reject', (_) {
          applications = [];
          return problemResponse(statusCode, code, message);
        });
      await tester.pumpApp(server);
      await openApplication(tester);
      await tester.tapText('Từ chối hồ sơ');
      await tester.fill('Lý do', 'Ngoài khu vực');
      await tester.tapText('Từ chối');
      expect(find.byType(BottomSheet), findsNothing);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(message),
        ),
        findsOneWidget,
      );
      expect(find.text('Không có hồ sơ đại lý nào chờ duyệt.'), findsOneWidget);
      expect(server.sent('GET', _reviewPath), hasLength(4));
      expect(server.sent('GET', 'orgs'), hasLength(2));
    });
  }

  Future<Completer<void>> approveAndClose(
    WidgetTester tester,
    FakeBackend server,
    FakeHandler answer,
  ) async {
    final gate = Completer<void>();
    server.on('POST', '$_reviewPath/application-1/approve', (request) async {
      await gate.future;
      return answer(request);
    });
    await tester.pumpApp(server);
    await openApplication(tester);
    await tester.tapText('Duyệt hồ sơ');
    await tester.tap(find.widgetWithText(TextButton, 'Duyệt'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(BottomSheet), findsNothing);
    return gate;
  }

  testWidgets('a refusal is not shown on another application', (tester) async {
    const message = 'Người nộp đã bị khóa';
    applications = [
      pendingJson(),
      pendingJson(id: 'application-2', name: 'Điện nước An Bình'),
    ];
    final gate = await approveAndClose(
      tester,
      backend(),
      (_) => problemResponse(409, 'applicant-disabled', message),
    );
    await tester.tap(find.text('Điện nước An Bình'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Duyệt hồ sơ'), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text(message), findsNothing);
  });

  testWidgets('closing the sheet while approving still reloads the lists', (
    tester,
  ) async {
    final server = backend();
    final gate = await approveAndClose(tester, server, (_) {
      applications = [];
      return jsonResponse({});
    });
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Không có hồ sơ đại lý nào chờ duyệt.'), findsOneWidget);
    expect(server.sent('GET', 'orgs'), hasLength(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('suspending updates the detail and the list behind it', (
    tester,
  ) async {
    final server = backend()
      ..on('POST', _suspendPath, (_) {
        status = 'SUSPENDED';
        return jsonResponse({});
      });
    await tester.pumpApp(server);
    await openDealer(tester);
    expect(find.text('Trần Thị B'), findsOneWidget);
    expect(find.textContaining('0987 654 321'), findsOneWidget);
    await tester.tapText('Tạm ngưng đại lý');
    await tester.fill('Lý do', 'Nợ quá hạn');
    await tester.tapText('Tạm ngưng');
    expect(server.sent('POST', _suspendPath).single.body, {
      'reason': 'Nợ quá hạn',
    });
    expect(find.text('Đã tạm ngưng Cửa hàng Hoa Sen'), findsOneWidget);
    expect(find.text('Khôi phục đại lý'), findsOneWidget);
    expect(server.sent('GET', 'orgs'), hasLength(1));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(server.sent('GET', 'orgs'), hasLength(2));
    expect(find.text('Tạm ngưng'), findsOneWidget);
  });

  testWidgets('leaving the detail with the tab bar reloads the list', (
    tester,
  ) async {
    final server = backend();
    await tester.pumpApp(server);
    await openDealer(tester);
    status = 'SUSPENDED';
    await openDealers(tester);
    expect(server.sent('GET', 'orgs'), hasLength(2));
    expect(find.text('Tạm ngưng'), findsOneWidget);
  });

  testWidgets('the reason has room and is checked again while typing', (
    tester,
  ) async {
    await tester.pumpApp(backend());
    await openDealer(tester);
    await tester.tapText('Tạm ngưng đại lý');
    expect(tester.widget<TextField>(tester.field('Lý do')).minLines, 3);
    expect(find.text('Nhập lý do'), findsNothing);
    await tester.tapText('Tạm ngưng');
    expect(find.text('Nhập lý do'), findsOneWidget);
    await tester.fill('Lý do', 'Nợ quá hạn');
    await tester.pump();
    expect(find.text('Nhập lý do'), findsNothing);
  });

  testWidgets('resuming asks first and reports a brand suspension', (
    tester,
  ) async {
    status = 'SUSPENDED';
    const message = 'Đại lý này do Hãng tạm ngưng, chỉ Hãng được khôi phục';
    final server = backend()
      ..on(
        'POST',
        _resumePath,
        (_) => problemResponse(409, 'suspended-by-brand', message),
      );
    await tester.pumpApp(server);
    await openDealer(tester);
    await tester.tapText('Khôi phục đại lý');
    await tester.tapText('Quay lại');
    expect(server.sent('POST', _resumePath), isEmpty);
    await tester.tapText('Khôi phục đại lý');
    await tester.tapText('Khôi phục');
    expect(server.sent('POST', _resumePath).single.body, isNull);
    expect(find.text(message), findsOneWidget);
    expect(server.sent('GET', 'orgs/dealer-1'), hasLength(2));
    server.on('POST', _resumePath, (_) {
      status = 'ACTIVE';
      return jsonResponse({});
    });
    await tester.tapText('Khôi phục đại lý');
    await tester.tapText('Khôi phục');
    expect(find.text('Đã khôi phục Cửa hàng Hoa Sen'), findsOneWidget);
    expect(find.text('Tạm ngưng đại lý'), findsOneWidget);
  });

  testWidgets('an already suspended dealer is reloaded', (tester) async {
    final server = backend()
      ..on('POST', _suspendPath, (_) {
        status = 'SUSPENDED';
        return problemResponse(
          409,
          'already-suspended',
          'Tổ chức đã bị tạm ngưng',
        );
      });
    await tester.pumpApp(server);
    await openDealer(tester);
    await tester.tapText('Tạm ngưng đại lý');
    await tester.fill('Lý do', 'Nợ quá hạn');
    await tester.tapText('Tạm ngưng');
    expect(find.text('Tổ chức đã bị tạm ngưng'), findsOneWidget);
    expect(find.text('Khôi phục đại lý'), findsOneWidget);
  });

  testWidgets('members and suspension follow the permissions', (tester) async {
    final server = backend(permissions: []);
    await tester.pumpApp(server);
    await openDealer(tester);
    expect(find.text('DL01'), findsOneWidget);
    expect(find.text('Thành viên'), findsNothing);
    expect(find.text('Tạm ngưng đại lý'), findsNothing);
    expect(server.sent('GET', 'orgs/dealer-1/members'), isEmpty);
  });

  testWidgets('larger text does not break the dealer screens', (tester) async {
    await tester.pumpApp(backend(), textScale: 1.3);
    await openApplication(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(TabBar), matching: find.text('Đại lý')),
    );
    await tester.pumpAndSettle();
    await tester.tapText('Cửa hàng Hoa Sen');
    expect(find.text('Trần Thị B'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
