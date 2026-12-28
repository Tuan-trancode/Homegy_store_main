import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/ui/applications/widgets/application_form_screen.dart';
import 'package:flutter_test_api/ui/applications/widgets/applications_screen.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/invitations/widgets/invitations_screen.dart';
import 'package:flutter_test_api/ui/welcome/widgets/welcome_screen.dart';
import 'package:provider/provider.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  late FakeBackend backend;
  var invitations = <Map<String, Object?>>[];
  var applications = <Map<String, Object?>>[];

  setUp(() {
    invitations = [];
    applications = [];
    backend = backendWithMe(memberships: [])
      ..on('GET', 'me/invitations', (_) => jsonResponse({'items': invitations}))
      ..on(
        'GET',
        'me/partner-applications',
        (_) => jsonResponse({'items': applications}),
      )
      ..on('GET', 'geo/provinces', (_) => jsonResponse({'items': <Object>[]}));
  });

  testWidgets('invites a new account to submit an application', (tester) async {
    await tester.pumpApp(backend);
    expect(find.text('Chào Nguyễn Văn A'), findsOneWidget);
    expect(find.text('Chưa có lời mời nào'), findsOneWidget);
    expect(
      find.text('Nộp hồ sơ để trở thành đại lý hoặc nhà phân phối của Homegy.'),
      findsOneWidget,
    );
    expect(find.text('Hồ sơ của tôi'), findsNothing);
    await tester.tapText('Nộp hồ sơ');
    expect(find.byType(ApplicationFormScreen), findsOneWidget);
  });

  testWidgets('shows the latest application and hides the submit button', (
    tester,
  ) async {
    invitations = [invitationJson()];
    applications = [
      applicationJson(),
      applicationJson(
        id: 'application-0',
        status: 'REJECTED',
        rejectReason: 'Thiếu địa chỉ',
      ),
    ];
    await tester.pumpApp(backend);
    expect(find.text('1 lời mời đang chờ bạn'), findsOneWidget);
    expect(find.text('Chờ duyệt'), findsOneWidget);
    expect(find.text('Bị từ chối'), findsNothing);
    expect(find.text('Nộp hồ sơ'), findsNothing);
  });

  testWidgets('a rejected application can be submitted again', (tester) async {
    applications = [
      applicationJson(status: 'REJECTED', rejectReason: 'Thiếu địa chỉ'),
    ];
    await tester.pumpApp(backend);
    expect(find.text('Lý do từ chối: Thiếu địa chỉ'), findsOneWidget);
    expect(find.text('Nộp hồ sơ'), findsOneWidget);
  });

  testWidgets('tells brand staff to use the web console', (tester) async {
    backend.on(
      'GET',
      'me',
      (_) => jsonResponse(
        meJson(
          memberships: [
            membershipJson(organization: organizationJson(type: 'BRAND')),
          ],
        ),
      ),
    );
    await tester.pumpApp(backend);
    expect(
      find.text('Tài khoản nhân viên Hãng vui lòng dùng web quản trị.'),
      findsOneWidget,
    );
  });

  testWidgets('each part can be retried after losing the connection', (
    tester,
  ) async {
    backend
      ..on('GET', 'me/invitations', (_) => throw connectionFailure())
      ..on('GET', 'me/partner-applications', (_) => throw connectionFailure());
    await tester.pumpApp(backend);
    expect(find.textContaining('Không thể kết nối'), findsNWidgets(2));
    expect(find.text('Nộp hồ sơ'), findsNothing);
    backend
      ..on('GET', 'me/invitations', (_) => jsonResponse({'items': <Object>[]}))
      ..on(
        'GET',
        'me/partner-applications',
        (_) => jsonResponse({'items': <Object>[]}),
      );
    await tester.tapOn(find.text('Thử lại').first);
    await tester.tapText('Thử lại');
    expect(find.textContaining('Không thể kết nối'), findsNothing);
    expect(find.text('Nộp hồ sơ'), findsOneWidget);
  });

  testWidgets('pulling to refresh reloads the profile and both parts', (
    tester,
  ) async {
    await tester.pumpApp(backend);
    backend.on('GET', 'me', (_) => throw connectionFailure());
    await tester.fling(find.text('Lời mời'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(backend.sent('GET', 'me'), hasLength(2));
    expect(backend.sent('GET', 'me/invitations'), hasLength(2));
    expect(backend.sent('GET', 'me/partner-applications'), hasLength(2));
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    backend.on('GET', 'me', (_) => jsonResponse(meJson()));
    await tester.fling(find.text('Lời mời'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.text('Điện máy Minh Phát'), findsOneWidget);
  });

  testWidgets('signs out after confirmation', (tester) async {
    await tester.pumpApp(backend);
    await tester.tapText('Đăng xuất');
    await tester.tapText('Quay lại');
    expect(backend.sent('POST', 'auth/logout'), isEmpty);
    await tester.tapText('Đăng xuất');
    await tester.tapText('Đăng xuất');
    expect(backend.sent('POST', 'auth/logout'), hasLength(1));
    expect(find.text('Đăng ký tài khoản'), findsOneWidget);
  });

  group('follows changes made while the profile is reloaded', () {
    setUp(() {
      backend
        ..on(
          'GET',
          'geo/provinces',
          (_) => jsonResponse({
            'items': [
              {'code': '01', 'name': 'Hà Nội'},
            ],
          }),
        )
        ..on(
          'GET',
          'geo/provinces/01/wards',
          (_) => jsonResponse({
            'provinceCode': '01',
            'items': [
              {'code': '00001', 'name': 'Phường Ba Đình'},
            ],
          }),
        )
        ..on('POST', 'partner-applications', (_) {
          applications = [applicationJson()];
          return jsonResponse({}, status: 201);
        })
        ..on('POST', 'me/partner-applications/application-1/cancel', (_) {
          applications = [applicationJson(status: 'CANCELLED')];
          return jsonResponse({});
        })
        ..on('POST', 'me/invitations/invitation-1/decline', (_) {
          invitations = [];
          return jsonResponse({});
        });
    });

    Future<void> reloadProfile(WidgetTester tester, Type screen) async {
      tester
          .element(find.byType(screen))
          .read<SessionViewModel>()
          .load
          .execute()
          .ignore();
      await tester.pumpAndSettle();
    }

    testWidgets('a submitted application', (tester) async {
      await tester.pumpApp(backend);
      await tester.tapText('Nộp hồ sơ');
      await reloadProfile(tester, ApplicationFormScreen);
      await tester.fill('Tên cửa hàng hoặc công ty', 'Cửa hàng Hoa Sen');
      await tester.tapText('Tỉnh/thành phố');
      await tester.tapText('Hà Nội');
      await tester.tapText('Xã/phường');
      await tester.tapText('Phường Ba Đình');
      await tester.fill('Số nhà, đường', '12 Phan Đình Phùng');
      await tester.tapOn(find.widgetWithText(FilledButton, 'Nộp hồ sơ'));
      expect(find.byType(ApplicationFormScreen), findsNothing);
      expect(find.text('Chờ duyệt'), findsOneWidget);
      expect(find.text('Nộp hồ sơ'), findsNothing);
    });

    testWidgets('a cancelled application', (tester) async {
      applications = [applicationJson()];
      await tester.pumpApp(backend);
      await tester.tapText('Hồ sơ của tôi');
      await reloadProfile(tester, ApplicationsScreen);
      await tester.tapText('Hủy hồ sơ');
      await tester.tapText('Hủy hồ sơ');
      await tester.tapOn(find.byType(BackButton));
      expect(find.text('Đã hủy'), findsOneWidget);
      expect(find.text('Nộp hồ sơ'), findsOneWidget);
    });

    testWidgets('a declined invitation', (tester) async {
      invitations = [invitationJson()];
      await tester.pumpApp(backend);
      await tester.tapText('Lời mời');
      await reloadProfile(tester, InvitationsScreen);
      await tester.tapText('Từ chối');
      await tester.tapText('Từ chối');
      await tester.tapOn(find.byType(BackButton));
      expect(find.text('Chưa có lời mời nào'), findsOneWidget);
    });
  });

  testWidgets('a screen reader reads each part on its own', (tester) async {
    final semantics = tester.ensureSemantics();
    applications = [applicationJson()];
    await tester.pumpApp(backend);
    expect(
      tester.getSemantics(find.text('Hồ sơ của tôi')),
      isSemantics(label: 'Hồ sơ của tôi', isButton: true, hasTapAction: true),
    );
    final card = tester.getSemantics(find.text('Cửa hàng Hoa Sen'));
    expect(card, isSemantics(isButton: false, hasTapAction: false));
    expect(card.label, contains('Chờ duyệt'));
    expect(card.label, isNot(contains('Hồ sơ của tôi')));
    semantics.dispose();
  });

  testWidgets('larger text does not break the layout', (tester) async {
    invitations = [invitationJson()];
    applications = [
      applicationJson(status: 'REJECTED', rejectReason: 'Thiếu địa chỉ'),
    ];
    await tester.pumpApp(backend, textScale: 1.3);
    await tester.tapText('Đăng xuất');
    expect(tester.takeException(), isNull);
  });
}
