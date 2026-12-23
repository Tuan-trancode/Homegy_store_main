import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/data/repositories/partner_application_repository_impl.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/applications/view_models/applications_view_model.dart';
import 'package:flutter_test_api/ui/applications/widgets/application_form_screen.dart';
import 'package:flutter_test_api/ui/applications/widgets/applications_screen.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/welcome/widgets/welcome_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../helpers/api_harness.dart';
import '../helpers/fake_backend.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  late FakeBackend backend;
  var applications = <Map<String, Object?>>[];

  setUp(() {
    applications = [];
    backend = backendWithMe(memberships: [])
      ..on('GET', 'me/invitations', (_) => jsonResponse({'items': <Object>[]}))
      ..on(
        'GET',
        'me/partner-applications',
        (_) => jsonResponse({'items': applications}),
      )
      ..on(
        'GET',
        'geo/provinces',
        (_) => jsonResponse({
          'items': [
            {'code': '01', 'name': 'Hà Nội'},
            {'code': '48', 'name': 'Đà Nẵng'},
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
            {'code': '00002', 'name': 'Phường Ngọc Hà'},
          ],
        }),
      )
      ..on(
        'GET',
        'geo/provinces/48/wards',
        (_) => jsonResponse({
          'provinceCode': '48',
          'items': [
            {'code': '20194', 'name': 'Phường Hải Châu'},
          ],
        }),
      )
      ..on(
        'POST',
        'partner-applications',
        (_) => jsonResponse({
          'id': 'application-1',
          'status': 'PENDING',
          'createdAt': '2026-12-23T03:00:00Z',
        }, status: 201),
      )
      ..on(
        'POST',
        'me/partner-applications/application-1/cancel',
        (_) => jsonResponse({'id': 'application-1', 'status': 'CANCELLED'}),
      );
  });

  Future<void> open(
    WidgetTester tester,
    String route, {
    double textScale = 1,
  }) async {
    await tester.pumpApp(backend, textScale: textScale);
    tester.element(find.byType(WelcomeScreen)).push<void>(route).ignore();
    await tester.pumpAndSettle();
  }

  Future<void> openPicker(WidgetTester tester, String field) => tester.tapOn(
    find.ancestor(of: find.text(field), matching: find.byType(InkWell)),
  );

  Future<void> choose(WidgetTester tester, String field, String option) async {
    await openPicker(tester, field);
    await tester.tapText(option);
  }

  Future<void> submit(WidgetTester tester) =>
      tester.tapOn(find.widgetWithText(FilledButton, 'Nộp hồ sơ'));

  Future<void> fillForm(WidgetTester tester) async {
    await tester.fill('Tên cửa hàng hoặc công ty', ' Cửa hàng Hoa Sen ');
    await choose(tester, 'Tỉnh/thành phố', 'Hà Nội');
    await choose(tester, 'Xã/phường', 'Phường Ba Đình');
    await tester.fill('Số nhà, đường', '12 Phan Đình Phùng');
  }

  testWidgets('lists applications with status and rejection reason', (
    tester,
  ) async {
    applications = [
      applicationJson(
        id: 'application-0',
        status: 'REJECTED',
        rejectReason: 'Thiếu địa chỉ',
      ),
    ];
    await open(tester, Routes.applications);
    expect(find.text('Cửa hàng Hoa Sen'), findsOneWidget);
    expect(find.text('Bị từ chối'), findsOneWidget);
    expect(find.text('Lý do từ chối: Thiếu địa chỉ'), findsOneWidget);
    expect(
      find.text('12 Phan Đình Phùng, Phường Ba Đình, Hà Nội'),
      findsOneWidget,
    );
    expect(find.text('Hủy hồ sơ'), findsNothing);
    expect(find.text('Nộp hồ sơ'), findsOneWidget);
  });

  testWidgets('cancels a pending application after confirmation', (
    tester,
  ) async {
    applications = [applicationJson()];
    await open(tester, Routes.applications);
    expect(find.text('Nộp hồ sơ'), findsNothing);
    await tester.tapText('Hủy hồ sơ');
    await tester.tapText('Quay lại');
    expect(
      backend.sent('POST', 'me/partner-applications/application-1/cancel'),
      isEmpty,
    );
    await tester.tapText('Hủy hồ sơ');
    applications = [applicationJson(status: 'CANCELLED')];
    await tester.tapText('Hủy hồ sơ');
    final request = backend
        .sent('POST', 'me/partner-applications/application-1/cancel')
        .single;
    expect(request.body, isNull);
    expect(request.headers, contains('Idempotency-Key'));
    expect(find.text('Đã hủy hồ sơ.'), findsOneWidget);
    expect(find.text('Đã hủy'), findsOneWidget);
    expect(find.text('Nộp hồ sơ'), findsOneWidget);
  });

  testWidgets('reloads when the application is no longer pending', (
    tester,
  ) async {
    applications = [applicationJson()];
    backend.on(
      'POST',
      'me/partner-applications/application-1/cancel',
      (_) => problemResponse(
        409,
        'application-not-pending',
        'Hồ sơ không còn ở trạng thái chờ duyệt',
      ),
    );
    await open(tester, Routes.applications);
    await tester.tapText('Hủy hồ sơ');
    applications = [applicationJson(status: 'APPROVED')];
    await tester.tapText('Hủy hồ sơ');
    expect(find.text('Hồ sơ không còn ở trạng thái chờ duyệt'), findsOneWidget);
    expect(find.text('Đã duyệt'), findsOneWidget);
  });

  testWidgets('a cancellation without connection keeps the application', (
    tester,
  ) async {
    applications = [applicationJson()];
    backend.on(
      'POST',
      'me/partner-applications/application-1/cancel',
      (_) => throw connectionFailure(),
    );
    await open(tester, Routes.applications);
    await tester.tapText('Hủy hồ sơ');
    await tester.tapText('Hủy hồ sơ');
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    expect(find.text('Chờ duyệt'), findsOneWidget);
  });

  testWidgets('a list without connection can be retried', (tester) async {
    backend.on(
      'GET',
      'me/partner-applications',
      (_) => throw connectionFailure(),
    );
    await open(tester, Routes.applications);
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    expect(find.text('Nộp hồ sơ'), findsNothing);
    backend.on(
      'GET',
      'me/partner-applications',
      (_) => jsonResponse({'items': <Object>[]}),
    );
    await tester.tapText('Thử lại');
    expect(find.textContaining('Chưa có hồ sơ nào.'), findsOneWidget);
    expect(find.text('Nộp hồ sơ'), findsOneWidget);
  });

  testWidgets('submits a dealer application and reloads the list', (
    tester,
  ) async {
    await open(tester, Routes.applications);
    await tester.tapText('Nộp hồ sơ');
    expect(find.text('Nguyễn Văn A'), findsOneWidget);
    expect(find.text('0912 345 678'), findsOneWidget);
    await fillForm(tester);
    await tester.fill('Mã nhà phân phối cấp trên', 'npp01');
    expect(find.text('NPP01'), findsOneWidget);
    applications = [applicationJson()];
    await submit(tester);
    final request = backend.sent('POST', 'partner-applications').single;
    expect(request.body, {
      'orgType': 'DEALER',
      'name': 'Cửa hàng Hoa Sen',
      'contactName': 'Nguyễn Văn A',
      'contactPhone': '0912 345 678',
      'provinceCode': '01',
      'wardCode': '00001',
      'streetLine': '12 Phan Đình Phùng',
      'parentOrgCode': 'NPP01',
    });
    expect(request.headers, contains('Idempotency-Key'));
    expect(
      backend.sent('GET', 'geo/provinces').single.headers,
      isNot(contains('Authorization')),
    );
    expect(find.byType(ApplicationFormScreen), findsNothing);
    expect(find.byType(ApplicationsScreen), findsOneWidget);
    expect(find.text('Đã nộp hồ sơ.'), findsOneWidget);
    expect(find.text('Chờ duyệt'), findsOneWidget);
  });

  testWidgets('a distributor application has no parent code', (tester) async {
    await open(tester, Routes.newApplication);
    await tester.fill('Mã nhà phân phối cấp trên', 'NPP01');
    await tester.tapText('Nhà phân phối');
    expect(find.text('Mã nhà phân phối cấp trên'), findsNothing);
    await fillForm(tester);
    await submit(tester);
    final body = backend.sent('POST', 'partner-applications').single.body;
    expect(body, containsPair('orgType', 'DISTRIBUTOR'));
    expect(body, isNot(contains('parentOrgCode')));
  });

  testWidgets('searches without diacritics and resets the ward', (
    tester,
  ) async {
    await open(tester, Routes.newApplication);
    await openPicker(tester, 'Xã/phường');
    expect(find.byType(BottomSheet), findsNothing);
    await choose(tester, 'Tỉnh/thành phố', 'Hà Nội');
    await openPicker(tester, 'Xã/phường');
    await tester.fill('Tìm theo tên', 'ngoc ha');
    await tester.pump();
    expect(find.text('Phường Ba Đình'), findsNothing);
    await tester.tapText('Phường Ngọc Hà');
    expect(find.text('Phường Ngọc Hà'), findsOneWidget);
    await openPicker(tester, 'Tỉnh/thành phố');
    await tester.fill('Tìm theo tên', 'xyz');
    await tester.pump();
    expect(find.text('Không có tên nào khớp với "xyz".'), findsOneWidget);
    await tester.fill('Tìm theo tên', 'DA NANG');
    await tester.pump();
    await tester.tapText('Đà Nẵng');
    expect(find.text('Phường Ngọc Hà'), findsNothing);
    await choose(tester, 'Xã/phường', 'Phường Hải Châu');
    expect(find.text('Phường Hải Châu'), findsOneWidget);
  });

  testWidgets('choosing the same province keeps the ward', (tester) async {
    await open(tester, Routes.newApplication);
    await choose(tester, 'Tỉnh/thành phố', 'Hà Nội');
    await choose(tester, 'Xã/phường', 'Phường Ba Đình');
    await openPicker(tester, 'Tỉnh/thành phố');
    await tester.tapOn(find.text('Hà Nội'));
    expect(find.text('Phường Ba Đình'), findsOneWidget);
  });

  testWidgets('wards without connection can be retried', (tester) async {
    backend.on(
      'GET',
      'geo/provinces/01/wards',
      (_) => throw connectionFailure(),
    );
    await open(tester, Routes.newApplication);
    await choose(tester, 'Tỉnh/thành phố', 'Hà Nội');
    await openPicker(tester, 'Xã/phường');
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    backend.on(
      'GET',
      'geo/provinces/01/wards',
      (_) => jsonResponse({
        'provinceCode': '01',
        'items': [
          {'code': '00001', 'name': 'Phường Ba Đình'},
        ],
      }),
    );
    await tester.tapText('Thử lại');
    expect(find.text('Phường Ba Đình'), findsOneWidget);
  });

  testWidgets('an incomplete form is not sent', (tester) async {
    await open(tester, Routes.newApplication);
    await submit(tester);
    for (final message in [
      'Nhập tên cửa hàng hoặc công ty',
      'Chọn tỉnh/thành phố',
      'Chọn xã/phường',
      'Nhập số nhà, đường',
    ]) {
      expect(find.text(message), findsOneWidget);
    }
    expect(backend.sent('POST', 'partner-applications'), isEmpty);
  });

  testWidgets('keeps the form when another application is pending', (
    tester,
  ) async {
    backend.on(
      'POST',
      'partner-applications',
      (_) => problemResponse(
        409,
        'application-pending',
        'Bạn đang có một hồ sơ chờ duyệt',
      ),
    );
    await open(tester, Routes.applications);
    await tester.tapText('Nộp hồ sơ');
    await fillForm(tester);
    applications = [applicationJson()];
    await submit(tester);
    expect(find.byType(ApplicationFormScreen), findsOneWidget);
    expect(find.text('Bạn đang có một hồ sơ chờ duyệt'), findsOneWidget);
    await tester.tapOn(find.byType(BackButton));
    expect(find.text('Chờ duyệt'), findsOneWidget);
  });

  testWidgets('keeps the form when the connection is lost', (tester) async {
    backend.on(
      'POST',
      'partner-applications',
      (_) => throw connectionFailure(),
    );
    await open(tester, Routes.newApplication);
    await fillForm(tester);
    await submit(tester);
    expect(find.byType(ApplicationFormScreen), findsOneWidget);
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
  });

  testWidgets('a submission after a profile reload updates the list', (
    tester,
  ) async {
    await open(tester, Routes.applications);
    await tester.tapText('Nộp hồ sơ');
    tester
        .element(find.byType(ApplicationFormScreen))
        .read<SessionViewModel>()
        .load
        .execute()
        .ignore();
    await tester.pumpAndSettle();
    await fillForm(tester);
    applications = [applicationJson()];
    await submit(tester);
    expect(find.byType(ApplicationsScreen), findsOneWidget);
    expect(find.text('Chờ duyệt'), findsOneWidget);
    expect(find.text('Nộp hồ sơ'), findsNothing);
  });

  test('a cancellation during a refresh is not overwritten', () async {
    final harness = ApiHarness();
    await harness.signIn();
    final gate = Completer<void>();
    var status = 'PENDING';
    harness.backend
      ..on('GET', 'me/partner-applications', (_) async {
        final items = [applicationJson(status: status)];
        await gate.future;
        return jsonResponse({'items': items});
      })
      ..on('POST', 'me/partner-applications/application-1/cancel', (_) {
        status = 'CANCELLED';
        return jsonResponse({});
      });
    final viewModel = ApplicationsViewModel(
      PartnerApplicationRepositoryImpl(harness.api),
    );
    addTearDown(viewModel.dispose);
    final refresh = viewModel.load.execute();
    await pumpEventQueue();
    await viewModel.cancel.execute('application-1');
    gate.complete();
    await refresh;
    await pumpEventQueue();
    expect(viewModel.load.value?.single.status, ApplicationStatus.cancelled);
  });

  testWidgets('leaving while the form is sent closes one screen only', (
    tester,
  ) async {
    final gate = Completer<void>();
    backend.on('POST', 'partner-applications', (_) async {
      await gate.future;
      return jsonResponse({}, status: 201);
    });
    await open(tester, Routes.applications);
    await tester.tapText('Nộp hồ sơ');
    await fillForm(tester);
    final button = find.widgetWithText(FilledButton, 'Nộp hồ sơ');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
    await tester.tap(find.byType(BackButton).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationFormScreen), findsNothing);
    expect(find.byType(ApplicationsScreen), findsOneWidget);
  });

  testWidgets('the address cannot be changed while the form is sent', (
    tester,
  ) async {
    final gate = Completer<void>();
    backend.on('POST', 'partner-applications', (_) async {
      await gate.future;
      return jsonResponse({}, status: 201);
    });
    await open(tester, Routes.applications);
    await tester.tapText('Nộp hồ sơ');
    await fillForm(tester);
    final button = find.widgetWithText(FilledButton, 'Nộp hồ sơ');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
    for (final value in ['Hà Nội', 'Phường Ba Đình']) {
      await tester.ensureVisible(find.text(value));
      await tester.pump();
      await tester.tap(find.text(value));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(BottomSheet), findsNothing);
    }
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationFormScreen), findsNothing);
    expect(find.byType(ApplicationsScreen), findsOneWidget);
  });

  testWidgets('any phone number the server may accept can be sent', (
    tester,
  ) async {
    await open(tester, Routes.newApplication);
    await tester.fill('Số điện thoại liên hệ', '(024) 3825-1234');
    await fillForm(tester);
    await submit(tester);
    expect(
      backend.sent('POST', 'partner-applications').single.body,
      containsPair('contactPhone', '(024) 3825-1234'),
    );
  });

  testWidgets('closing a picker does not bring the keyboard back', (
    tester,
  ) async {
    await open(tester, Routes.newApplication);
    await tester.showKeyboard(tester.field('Tên cửa hàng hoặc công ty'));
    expect(tester.testTextInput.isVisible, isTrue);
    await choose(tester, 'Tỉnh/thành phố', 'Hà Nội');
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('larger text does not break the list', (tester) async {
    applications = [applicationJson()];
    await open(tester, Routes.applications, textScale: 1.3);
    await tester.tapText('Hủy hồ sơ');
    expect(tester.takeException(), isNull);
  });

  testWidgets('larger text does not break the form', (tester) async {
    await open(tester, Routes.newApplication, textScale: 1.3);
    await submit(tester);
    await choose(tester, 'Tỉnh/thành phố', 'Hà Nội');
    await openPicker(tester, 'Xã/phường');
    expect(tester.takeException(), isNull);
  });
}
