import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/invitations/widgets/invitations_screen.dart';
import 'package:go_router/go_router.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fake_settings_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  const accept = 'me/invitations/invitation-1/accept';
  const decline = 'me/invitations/invitation-1/decline';
  const joined = 'Đã chấp nhận lời mời của Cửa hàng Hoa Sen.';

  late FakeBackend backend;
  var invitations = <Map<String, Object?>>[];
  var memberships = <Map<String, Object?>>[];

  final newMembership = membershipJson(
    organization: organizationJson(
      id: 'org-2',
      type: 'DEALER',
      code: 'DL01',
      name: 'Cửa hàng Hoa Sen',
    ),
    permissions: [],
  );

  setUp(() {
    invitations = [invitationJson(orgId: 'org-2')];
    memberships = [];
    backend = backendWithMe()
      ..on('GET', 'me', (_) => jsonResponse(meJson(memberships: memberships)))
      ..on('GET', 'me/invitations', (_) => jsonResponse({'items': invitations}))
      ..on(
        'GET',
        'me/partner-applications',
        (_) => jsonResponse({'items': <Object>[]}),
      )
      ..on('POST', accept, (_) {
        invitations = [];
        memberships = [...memberships, newMembership];
        return jsonResponse({'status': 'ACCEPTED'});
      })
      ..on('POST', decline, (_) {
        invitations = [];
        return jsonResponse({'status': 'DECLINED'});
      });
  });

  Future<void> open(
    WidgetTester tester, {
    FakeSettingsRepository? settings,
    double textScale = 1,
  }) async {
    await tester.pumpApp(backend, settings: settings, textScale: textScale);
    tester
        .element(find.byType(Scaffold).first)
        .push<void>(Routes.invitations)
        .ignore();
    await tester.pumpAndSettle();
  }

  testWidgets('shows the organization, roles and expiry', (tester) async {
    await open(tester);
    expect(find.text('Cửa hàng Hoa Sen'), findsOneWidget);
    expect(find.text('Đại lý'), findsOneWidget);
    expect(find.text('Vai trò: Chủ cửa hàng'), findsOneWidget);
    expect(find.textContaining('30/12/2026'), findsOneWidget);
  });

  testWidgets('joining the first organization opens the overview', (
    tester,
  ) async {
    await open(tester);
    await tester.tapText('Chấp nhận');
    final request = backend.sent('POST', accept).single;
    expect(request.body, isNull);
    expect(request.headers, contains('Idempotency-Key'));
    expect(request.headers, isNot(contains(Headers.contentTypeHeader)));
    expect(find.byType(InvitationsScreen), findsNothing);
    expect(find.text('Cửa hàng Hoa Sen'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text(joined), findsOneWidget);
  });

  testWidgets('joining another organization switches to it', (tester) async {
    memberships = [membershipJson()];
    final settings = FakeSettingsRepository();
    await open(tester, settings: settings);
    await tester.tapText('Chấp nhận');
    expect(settings.selectedOrgId, 'org-2');
    expect(find.byType(InvitationsScreen), findsNothing);
    expect(find.text('Cửa hàng Hoa Sen'), findsOneWidget);
    expect(find.text(joined), findsOneWidget);
  });

  testWidgets('reports a profile that cannot be loaded after accepting', (
    tester,
  ) async {
    await open(tester);
    backend.on('GET', 'me', (_) => throw connectionFailure());
    await tester.tapText('Chấp nhận');
    expect(find.byType(InvitationsScreen), findsOneWidget);
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    expect(find.textContaining('Chưa có lời mời nào.'), findsOneWidget);
  });

  testWidgets('reloads an invitation that can no longer be accepted', (
    tester,
  ) async {
    backend.on('POST', accept, (_) {
      invitations = [];
      return problemResponse(
        409,
        'invitation-not-found',
        'Không tìm thấy lời mời',
      );
    });
    await open(tester);
    await tester.tapText('Chấp nhận');
    expect(find.text('Không tìm thấy lời mời'), findsOneWidget);
    expect(find.textContaining('Chưa có lời mời nào.'), findsOneWidget);
  });

  testWidgets('every button is locked while one answer is sent', (
    tester,
  ) async {
    final response = Completer<ResponseBody>();
    invitations = [
      invitationJson(orgId: 'org-2'),
      {...invitationJson(orgId: 'org-3'), 'id': 'invitation-2'},
    ];
    backend.on('POST', accept, (_) => response.future);
    await open(tester);
    await tester.tap(find.text('Chấp nhận').first);
    await tester.pump();
    final buttons = tester.widgetList<ButtonStyleButton>(
      find.descendant(
        of: find.byType(InvitationsScreen),
        matching: find.byWidgetPredicate(
          (widget) => widget is OutlinedButton || widget is TextButton,
        ),
      ),
    );
    expect(buttons.map((button) => button.enabled), List.filled(4, false));
    response.complete(problemResponse(500, 'server', 'Máy chủ đang lỗi'));
    await tester.pumpAndSettle();
    expect(backend.sent('POST', accept), hasLength(1));
    expect(find.text('Máy chủ đang lỗi'), findsOneWidget);
  });

  testWidgets('declines only after confirmation', (tester) async {
    await open(tester);
    await tester.tapText('Từ chối');
    await tester.tapText('Quay lại');
    expect(backend.sent('POST', decline), isEmpty);
    await tester.tapText('Từ chối');
    await tester.tapText('Từ chối');
    final request = backend.sent('POST', decline).single;
    expect(request.body, isNull);
    expect(request.headers, isNot(contains(Headers.contentTypeHeader)));
    expect(
      find.text('Đã từ chối lời mời của Cửa hàng Hoa Sen.'),
      findsOneWidget,
    );
    expect(find.textContaining('Chưa có lời mời nào.'), findsOneWidget);
  });

  testWidgets('keeps the invitation when declining without connection', (
    tester,
  ) async {
    backend.on('POST', decline, (_) => throw connectionFailure());
    await open(tester);
    await tester.tapText('Từ chối');
    await tester.tapText('Từ chối');
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    expect(find.text('Cửa hàng Hoa Sen'), findsOneWidget);
  });

  testWidgets('a list without connection can be retried', (tester) async {
    backend.on('GET', 'me/invitations', (_) => throw connectionFailure());
    memberships = [membershipJson()];
    await open(tester);
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    backend.on(
      'GET',
      'me/invitations',
      (_) => jsonResponse({'items': <Object>[]}),
    );
    await tester.tapText('Thử lại');
    expect(find.textContaining('Chưa có lời mời nào.'), findsOneWidget);
  });

  testWidgets('larger text does not break the layout', (tester) async {
    await open(tester, textScale: 1.3);
    await tester.tapText('Từ chối');
    expect(tester.takeException(), isNull);
  });
}
