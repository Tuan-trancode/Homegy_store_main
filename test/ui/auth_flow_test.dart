import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/ui/core/widgets/otp_field.dart';
import 'package:go_router/go_router.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

const _wrongCode = 'Mã xác minh không đúng hoặc đã hết hạn';
const _wrongActivation = 'Mã kích hoạt không đúng hoặc đã hết hạn';
const _signedUp = 'Số này đã có tài khoản. Đặt mật khẩu mới để đăng nhập.';
const _incomplete = 'Tài khoản chưa hoàn tất đăng ký. Nhập họ tên để tiếp tục.';

void main() {
  late FakeBackend backend;
  late bool needsFullName;

  ResponseBody checkCode(
    FakeRequest request,
    ResponseBody Function() accept,
    ResponseBody refusal,
  ) => (request.body! as Map)['code'] == '123456' ? accept() : refusal;

  setUp(() {
    needsFullName = true;
    backend = backendWithMe()
      ..on(
        'POST',
        'auth/phone/check',
        (request) => checkCode(
          request,
          () => jsonResponse({'needsFullName': needsFullName}),
          problemResponse(400, 'invalid-code', _wrongCode),
        ),
      )
      ..on(
        'POST',
        'auth/activate/check',
        (request) => checkCode(
          request,
          emptyResponse,
          problemResponse(400, 'invalid-activation', _wrongActivation),
        ),
      )
      ..on('POST', 'auth/login', (_) => jsonResponse(tokensJson('1')))
      ..on(
        'POST',
        'auth/phone/otp',
        (_) => jsonResponse({
          'expiresInSeconds': 300,
          'resendAfterSeconds': 60,
        }, status: 202),
      )
      ..on(
        'POST',
        'auth/phone/verify',
        (_) => jsonResponse({'accountId': 'account-1'}),
      )
      ..on(
        'POST',
        'auth/activate',
        (_) => jsonResponse({'accountId': 'account-1'}),
      );
  });

  Future<void> requestCode(WidgetTester tester, String entry) async {
    await tester.pumpApp(backend, signedIn: false);
    await tester.tapText(entry);
    await tester.fill('Số điện thoại', '0912345678');
    await tester.tapText('Gửi mã');
    expect(backend.sent('POST', 'auth/phone/otp').single.body, {
      'phone': '0912345678',
    });
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(OtpField), code);
    await tester.pumpAndSettle();
  }

  Future<void> openActivation(WidgetTester tester) async {
    await tester.pumpApp(backend, signedIn: false);
    await tester.tapText('Kích hoạt tài khoản được mời');
    await tester.fill('Số điện thoại', '0912345678');
  }

  Future<void> openDetails(WidgetTester tester, String entry) async {
    if (entry.startsWith('Kích hoạt')) {
      await openActivation(tester);
      await enterCode(tester, '123456');
      await tester.tapText('Tiếp tục');
    } else {
      await requestCode(tester, entry);
      await enterCode(tester, '123456');
    }
    expect(find.text('Mật khẩu mới'), findsOneWidget);
  }

  Future<void> fillPasswords(WidgetTester tester, String password) async {
    await tester.fill('Mật khẩu mới', password);
    await tester.fill('Nhập lại mật khẩu', password);
  }

  testWidgets('registers, then signs in with the prefilled phone', (
    tester,
  ) async {
    await requestCode(tester, 'Đăng ký tài khoản');
    expect(find.text('Đã gửi mã đến 0912345678.'), findsOneWidget);
    expect(find.text('Họ tên'), findsNothing);
    expect(find.text('Mật khẩu mới'), findsNothing);
    await enterCode(tester, '123456');
    expect(backend.sent('POST', 'auth/phone/check').single.body, {
      'phone': '0912345678',
      'code': '123456',
    });
    expect(find.byType(OtpField), findsNothing);
    await tester.fill('Họ tên', 'Nguyễn Văn A');
    await fillPasswords(tester, 'matkhau123');
    await tester.tapText('Đăng ký');
    expect(backend.sent('POST', 'auth/phone/verify').single.body, {
      'phone': '0912345678',
      'code': '123456',
      'password': 'matkhau123',
      'fullName': 'Nguyễn Văn A',
    });
    expect(
      find.text('Đã đăng ký tài khoản. Đăng nhập để tiếp tục.'),
      findsOneWidget,
    );
    expect(find.text('0912345678'), findsOneWidget);
    await tester.fill('Mật khẩu', 'matkhau123');
    await tester.tapText('Đăng nhập');
    expect(backend.sent('POST', 'auth/login').single.body, {
      'phone': '0912345678',
      'password': 'matkhau123',
    });
    expect(find.text('Điện máy Minh Phát'), findsOneWidget);
  });

  testWidgets('counts down before another code can be sent', (tester) async {
    await requestCode(tester, 'Đăng ký tài khoản');
    expect(find.textContaining('Gửi lại mã sau'), findsOneWidget);
    await tester.tapText('Đổi số điện thoại');
    expect(find.text('Gửi mã'), findsOneWidget);
    await tester.tapText('Gửi mã');
    await tester.pump(const Duration(seconds: 61));
    await tester.tapText('Gửi lại mã');
    expect(backend.sent('POST', 'auth/phone/otp'), hasLength(3));
    expect(find.text('Đã gửi lại mã.'), findsOneWidget);
  });

  testWidgets('changing the phone clears a failed resend', (tester) async {
    await requestCode(tester, 'Đăng ký tài khoản');
    await tester.pump(const Duration(seconds: 61));
    backend.on(
      'POST',
      'auth/phone/otp',
      (_) => problemResponse(429, 'too-many-requests', 'Quá nhiều lần'),
    );
    await tester.tapText('Gửi lại mã');
    expect(find.text('Quá nhiều lần'), findsOneWidget);
    await tester.tapText('Đổi số điện thoại');
    expect(find.text('Gửi mã'), findsOneWidget);
    expect(find.text('Quá nhiều lần'), findsNothing);
  });

  testWidgets('only a mobile number can receive a code', (tester) async {
    await tester.pumpApp(backend, signedIn: false);
    await tester.tapText('Đăng ký tài khoản');
    await tester.fill('Số điện thoại', '(024) 3825-1234');
    await tester.tapText('Gửi mã');
    expect(find.text('Nhập số di động Việt Nam'), findsOneWidget);
    expect(backend.sent('POST', 'auth/phone/otp'), isEmpty);
  });

  testWidgets('any phone number the server may accept can sign in', (
    tester,
  ) async {
    await tester.pumpApp(backend, signedIn: false);
    await tester.fill('Số điện thoại', '+1 (202) 555-0123');
    await tester.fill('Mật khẩu', 'matkhau123');
    await tester.tapText('Đăng nhập');
    expect(
      backend.sent('POST', 'auth/login').single.body,
      containsPair('phone', '+1 (202) 555-0123'),
    );
  });

  testWidgets('a slow revocation does not block the next logout', (
    tester,
  ) async {
    final gate = Completer<void>();
    backend.on('POST', 'auth/logout', (_) async {
      await gate.future;
      return emptyResponse();
    });
    Future<void> logout() async {
      await tester.tapOn(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Tài khoản'),
        ),
      );
      await tester.tapText('Đăng xuất');
      await tester.tapText('Đăng xuất');
      expect(find.byType(NavigationBar), findsNothing);
    }

    await tester.pumpApp(backend);
    await logout();
    await tester.fill('Số điện thoại', '0912345678');
    await tester.fill('Mật khẩu', 'matkhau123');
    await tester.tapText('Đăng nhập');
    await logout();
    gate.complete();
    await tester.pumpAndSettle();
    expect(backend.sent('POST', 'auth/logout'), hasLength(2));
  });

  testWidgets('leaving while the code is requested is safe', (tester) async {
    final gate = Completer<void>();
    backend.on('POST', 'auth/phone/otp', (_) async {
      await gate.future;
      return jsonResponse({'resendAfterSeconds': 60});
    });
    await tester.pumpApp(backend, signedIn: false);
    await tester.tapText('Quên mật khẩu');
    await tester.fill('Số điện thoại', '0912345678');
    await tester.tap(find.text('Gửi mã'));
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập'), findsOneWidget);
    expect(find.byType(OtpField), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a wrong code never opens the account details', (tester) async {
    await requestCode(tester, 'Đăng ký tài khoản');
    expect(tester.testTextInput.isVisible, isTrue);
    await enterCode(tester, '000000');
    expect(find.text(_wrongCode), findsOneWidget);
    expect(find.text('Họ tên'), findsNothing);
    expect(find.text('Mật khẩu mới'), findsNothing);
    expect(find.text('0'), findsNothing);
    expect(backend.sent('POST', 'auth/phone/check'), hasLength(1));
    expect(backend.sent('POST', 'auth/phone/verify'), isEmpty);
    await enterCode(tester, '1');
    expect(find.text(_wrongCode), findsNothing);
    await tester.tapText('Tiếp tục');
    expect(find.text('Nhập đủ 6 chữ số'), findsOneWidget);
    expect(backend.sent('POST', 'auth/phone/check'), hasLength(1));
    await enterCode(tester, '123456');
    expect(find.text('Họ tên'), findsOneWidget);
  });

  testWidgets('six digits are checked exactly once', (tester) async {
    final gate = Completer<void>();
    backend.on('POST', 'auth/phone/check', (_) async {
      await gate.future;
      return jsonResponse({'needsFullName': true});
    });
    await requestCode(tester, 'Đăng ký tài khoản');
    await tester.enterText(find.byType(OtpField), '12345');
    await tester.pump();
    expect(backend.sent('POST', 'auth/phone/check'), isEmpty);
    await tester.enterText(find.byType(OtpField), '123456');
    await tester.pump();
    await tester.testTextInput.receiveAction(.done);
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();
    expect(backend.sent('POST', 'auth/phone/check'), hasLength(1));
    expect(find.text('Họ tên'), findsOneWidget);
  });

  for (final (reason, answer, message) in [
    ('no connection', () => throw connectionFailure(), 'Không thể kết nối'),
    (
      'too many requests',
      () => problemResponse(429, 'too-many-requests', 'Quá nhiều lần'),
      'Quá nhiều lần',
    ),
  ]) {
    testWidgets('$reason keeps the code for another try', (tester) async {
      await requestCode(tester, 'Quên mật khẩu');
      final accept = backend.handler('POST', 'auth/phone/check');
      backend.on('POST', 'auth/phone/check', (_) => answer());
      await enterCode(tester, '123456');
      expect(find.textContaining(message), findsOneWidget);
      backend.on('POST', 'auth/phone/check', accept);
      await tester.tapText('Tiếp tục');
      expect(find.text('Mật khẩu mới'), findsOneWidget);
      expect(
        backend.sent('POST', 'auth/phone/check').last.body,
        containsPair('code', '123456'),
      );
    });
  }

  testWidgets('sending another code clears the one being typed', (
    tester,
  ) async {
    await requestCode(tester, 'Đăng ký tài khoản');
    await enterCode(tester, '789');
    expect(find.text('7'), findsOneWidget);
    await tester.pump(const Duration(seconds: 61));
    await tester.tapText('Gửi lại mã');
    expect(find.text('Đã gửi lại mã.'), findsOneWidget);
    expect(find.textContaining('Gửi lại mã sau'), findsOneWidget);
    expect(find.text('7'), findsNothing);
  });

  testWidgets('reading the message in another app keeps every step', (
    tester,
  ) async {
    await tester.pumpApp(backend);
    await tester.tapOn(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Tài khoản'),
      ),
    );
    await tester.tapText('Đăng xuất');
    await tester.tapText('Đăng xuất');
    await tester.tapText('Đăng ký tài khoản');
    await tester.fill('Số điện thoại', '0912345678');
    await tester.tapText('Gửi mã');
    await enterCode(tester, '12');
    await tester.leaveAndReturn();
    expect(find.text('Đã gửi mã đến 0912345678.'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    await enterCode(tester, '123456');
    await tester.fill('Họ tên', 'Nguyễn Văn A');
    await tester.leaveAndReturn();
    expect(find.text('Nguyễn Văn A'), findsOneWidget);
    await tester.tapOn(find.byType(BackButton));
    expect(find.byType(OtpField), findsOneWidget);
    await tester.tapText('Tiếp tục');
    expect(find.text('Họ tên'), findsOneWidget);
  });

  testWidgets('leaving while the code is checked is safe', (tester) async {
    final gate = Completer<void>();
    backend.on('POST', 'auth/phone/check', (_) async {
      await gate.future;
      return jsonResponse({'needsFullName': true});
    });
    await requestCode(tester, 'Đăng ký tài khoản');
    await tester.enterText(find.byType(OtpField), '123456');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Gửi mã'), findsOneWidget);
    expect(find.text('Mật khẩu mới'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the details stay open until the password is saved', (
    tester,
  ) async {
    final gate = Completer<void>();
    backend.on('POST', 'auth/phone/verify', (_) async {
      await gate.future;
      return jsonResponse({'accountId': 'account-1'});
    });
    needsFullName = false;
    await openDetails(tester, 'Quên mật khẩu');
    await fillPasswords(tester, 'matkhau123');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Mật khẩu mới'), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(
      find.text('Đã đặt lại mật khẩu. Đăng nhập để tiếp tục.'),
      findsOneWidget,
    );
  });

  testWidgets('resets a password without asking for a name', (tester) async {
    needsFullName = false;
    await openDetails(tester, 'Quên mật khẩu');
    expect(find.text('Họ tên'), findsNothing);
    expect(find.text(_signedUp), findsNothing);
    await fillPasswords(tester, 'matkhau123');
    await tester.tapText('Đặt lại mật khẩu');
    expect(backend.sent('POST', 'auth/phone/verify').single.body, {
      'phone': '0912345678',
      'code': '123456',
      'password': 'matkhau123',
    });
    expect(
      find.text('Đã đặt lại mật khẩu. Đăng nhập để tiếp tục.'),
      findsOneWidget,
    );
  });

  testWidgets('registering a known phone resets its password', (tester) async {
    needsFullName = false;
    await openDetails(tester, 'Đăng ký tài khoản');
    expect(find.text(_signedUp), findsOneWidget);
    expect(find.text('Họ tên'), findsNothing);
    expect(find.text('Đăng ký'), findsNothing);
    await fillPasswords(tester, 'matkhau123');
    await tester.tapText('Đặt lại mật khẩu');
    expect(
      backend.sent('POST', 'auth/phone/verify').single.body,
      isNot(contains('fullName')),
    );
    expect(
      find.text('Đã đặt lại mật khẩu. Đăng nhập để tiếp tục.'),
      findsOneWidget,
    );
  });

  testWidgets('resetting an unfinished account asks for a name', (
    tester,
  ) async {
    await openDetails(tester, 'Quên mật khẩu');
    expect(find.text(_incomplete), findsOneWidget);
    await fillPasswords(tester, 'matkhau123');
    await tester.tapText('Đặt lại mật khẩu');
    expect(find.text('Nhập họ tên'), findsOneWidget);
    expect(backend.sent('POST', 'auth/phone/verify'), isEmpty);
    await tester.fill('Họ tên', ' Nguyễn Văn A ');
    await tester.tapText('Đặt lại mật khẩu');
    expect(
      backend.sent('POST', 'auth/phone/verify').single.body,
      containsPair('fullName', 'Nguyễn Văn A'),
    );
    expect(find.text('Đăng nhập'), findsOneWidget);
  });

  testWidgets('a name requested at the last step can be added', (tester) async {
    needsFullName = false;
    backend.on(
      'POST',
      'auth/phone/verify',
      (request) => (request.body! as Map).containsKey('fullName')
          ? jsonResponse({'accountId': 'account-1'})
          : problemResponse(422, 'full-name-required', 'Cần nhập họ tên'),
    );
    await openDetails(tester, 'Quên mật khẩu');
    await fillPasswords(tester, 'matkhau123');
    await tester.tapText('Đặt lại mật khẩu');
    expect(find.text(_incomplete), findsOneWidget);
    await tester.fill('Họ tên', 'Nguyễn Văn A');
    await tester.tapText('Đặt lại mật khẩu');
    expect(backend.sent('POST', 'auth/phone/verify').last.body, {
      'phone': '0912345678',
      'code': '123456',
      'password': 'matkhau123',
      'fullName': 'Nguyễn Văn A',
    });
    expect(find.text('Đăng nhập'), findsOneWidget);
  });

  testWidgets('activates an invited account in two steps', (tester) async {
    await openActivation(tester);
    expect(find.text('Họ tên'), findsNothing);
    expect(find.text('Mật khẩu mới'), findsNothing);
    await enterCode(tester, '000000');
    await tester.tapText('Tiếp tục');
    expect(find.text(_wrongActivation), findsOneWidget);
    expect(find.text('Họ tên'), findsNothing);
    expect(find.text('0'), findsNothing);
    await enterCode(tester, '123456');
    expect(find.text(_wrongActivation), findsNothing);
    await tester.tapText('Tiếp tục');
    expect(backend.sent('POST', 'auth/activate/check').last.body, {
      'phone': '0912345678',
      'code': '123456',
    });
    await fillPasswords(tester, 'matkhau123');
    await tester.tapOn(find.byType(FilledButton));
    expect(find.text('Nhập họ tên'), findsOneWidget);
    expect(backend.sent('POST', 'auth/activate'), isEmpty);
    await tester.fill('Họ tên', 'Nguyễn Văn A');
    await tester.tapOn(
      find.widgetWithText(FilledButton, 'Kích hoạt tài khoản'),
    );
    expect(backend.sent('POST', 'auth/activate').single.body, {
      'phone': '0912345678',
      'code': '123456',
      'password': 'matkhau123',
      'fullName': 'Nguyễn Văn A',
    });
    expect(
      find.text('Đã kích hoạt tài khoản. Đăng nhập để tiếp tục.'),
      findsOneWidget,
    );
    expect(find.text('0912345678'), findsOneWidget);
  });

  for (final (entry, path, code, message) in [
    ('Đăng ký tài khoản', 'auth/phone/verify', 'invalid-code', _wrongCode),
    ('Quên mật khẩu', 'auth/phone/verify', 'invalid-code', _wrongCode),
    (
      'Kích hoạt tài khoản được mời',
      'auth/activate',
      'invalid-activation',
      _wrongActivation,
    ),
  ]) {
    testWidgets('a code expired at the last step is asked again: $entry', (
      tester,
    ) async {
      backend.on('POST', path, (_) => problemResponse(400, code, message));
      await openDetails(tester, entry);
      await tester.fill('Họ tên', 'Nguyễn Văn A');
      await fillPasswords(tester, 'matkhau123');
      await tester.tapOn(find.byType(FilledButton));
      expect(find.text('Mật khẩu mới'), findsNothing);
      expect(find.byType(OtpField), findsOneWidget);
      expect(find.text(message), findsOneWidget);
      expect(find.text('1'), findsNothing);
      await enterCode(tester, '1');
      expect(find.text(message), findsNothing);
    });

    testWidgets('another failure keeps the details: $entry', (tester) async {
      backend.on('POST', path, (_) => throw connectionFailure());
      await openDetails(tester, entry);
      await tester.fill('Họ tên', 'Nguyễn Văn A');
      await fillPasswords(tester, 'matkhau123');
      await tester.tapOn(find.byType(FilledButton));
      expect(find.textContaining('Không thể kết nối'), findsOneWidget);
      expect(find.text('Nguyễn Văn A'), findsOneWidget);
      expect(find.text('matkhau123'), findsNWidgets(2));
    });

    testWidgets('larger text does not break the steps: $entry', (tester) async {
      await tester.pumpApp(backend, signedIn: false, textScale: 1.3);
      await tester.tapText(entry);
      await tester.fill('Số điện thoại', '0912345678');
      if (path == 'auth/phone/verify') await tester.tapText('Gửi mã');
      await enterCode(tester, '000000');
      if (path == 'auth/activate') await tester.tapText('Tiếp tục');
      expect(find.text(message), findsOneWidget);
      expect(tester.takeException(), isNull);
      await enterCode(tester, '123456');
      if (path == 'auth/activate') await tester.tapText('Tiếp tục');
      await tester.tapOn(find.byType(FilledButton));
      expect(find.text('Nhập họ tên'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final route in [
    '/register/code',
    '/register/details',
    '/forgot-password/code',
    '/forgot-password/details',
    '/activate/details',
  ]) {
    testWidgets('$route without its data leads to the login', (tester) async {
      await tester.pumpApp(backend, signedIn: false);
      for (final open in <void Function(BuildContext)>[
        (context) => context.go(route),
        (context) => context.push(route).ignore(),
      ]) {
        open(tester.element(find.byType(Scaffold)));
        await tester.pumpAndSettle();
        expect(find.text('Đăng nhập'), findsOneWidget);
        expect(find.byType(BackButton), findsNothing);
        expect(tester.takeException(), isNull);
      }
    });
  }

  for (final entry in [
    'Kích hoạt tài khoản được mời',
    'Đăng ký tài khoản',
    'Quên mật khẩu',
  ]) {
    testWidgets('next leaves the new password for its confirmation: $entry', (
      tester,
    ) async {
      await openDetails(tester, entry);
      await tester.ensureVisible(tester.field('Mật khẩu mới'));
      await tester.pumpAndSettle();
      await tester.showKeyboard(tester.field('Mật khẩu mới'));
      await tester.testTextInput.receiveAction(.next);
      await tester.pumpAndSettle();
      expect(tester.hasFocus('Nhập lại mật khẩu'), isTrue);
    });
  }

  testWidgets('next leaves the phone for the password', (tester) async {
    await tester.pumpApp(backend, signedIn: false);
    await tester.showKeyboard(tester.field('Số điện thoại'));
    await tester.testTextInput.receiveAction(.next);
    await tester.pumpAndSettle();
    expect(tester.hasFocus('Mật khẩu'), isTrue);
  });

  testWidgets('a failed login is forgotten after leaving the screen', (
    tester,
  ) async {
    const message = 'Số điện thoại hoặc mật khẩu không đúng';
    backend.on(
      'POST',
      'auth/login',
      (_) => problemResponse(401, 'invalid-credentials', message),
    );
    needsFullName = false;
    await tester.pumpApp(backend, signedIn: false);
    await tester.fill('Số điện thoại', '0912345678');
    await tester.fill('Mật khẩu', 'sai');
    await tester.tapText('Đăng nhập');
    expect(find.text(message), findsOneWidget);
    await tester.tapText('Quên mật khẩu');
    await tester.tapText('Gửi mã');
    await enterCode(tester, '123456');
    await fillPasswords(tester, 'matkhau123');
    await tester.tapText('Đặt lại mật khẩu');
    expect(
      find.text('Đã đặt lại mật khẩu. Đăng nhập để tiếp tục.'),
      findsOneWidget,
    );
    expect(find.text(message), findsNothing);
  });

  testWidgets('a login that fails after leaving the screen stays silent', (
    tester,
  ) async {
    const message = 'Số điện thoại hoặc mật khẩu không đúng';
    final gate = Completer<void>();
    backend.on('POST', 'auth/login', (_) async {
      await gate.future;
      return problemResponse(401, 'invalid-credentials', message);
    });
    await tester.pumpApp(backend, signedIn: false);
    await tester.fill('Số điện thoại', '0912345678');
    await tester.fill('Mật khẩu', 'sai');
    await tester.tap(find.text('Đăng nhập'));
    await tester.pump();
    await tester.tap(find.text('Quên mật khẩu'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    gate.complete();
    await tester.pumpAndSettle();
    await tester.tapOn(find.byType(BackButton));
    expect(find.text('Đăng nhập'), findsOneWidget);
    expect(find.text(message), findsNothing);
  });

  for (final entry in [
    'Đăng ký tài khoản',
    'Quên mật khẩu',
    'Kích hoạt tài khoản được mời',
  ]) {
    testWidgets('the phone typed for signing in is kept: $entry', (
      tester,
    ) async {
      await tester.pumpApp(backend, signedIn: false);
      await tester.fill('Số điện thoại', '0912345678');
      await tester.tapText(entry);
      expect(find.widgetWithText(TextField, '0912345678'), findsOneWidget);
    });
  }

  testWidgets('errors appear on submit and disappear once corrected', (
    tester,
  ) async {
    Future<void> expectErrors(List<String> errors, Matcher matcher) async {
      await tester.pumpAndSettle();
      for (final error in errors) {
        expect(find.text(error), matcher);
      }
    }

    await tester.pumpApp(backend, signedIn: false);
    await tester.tapText('Kích hoạt tài khoản được mời');
    await tester.fill('Số điện thoại', '09');
    await enterCode(tester, '12');
    const codeErrors = ['Số điện thoại không đúng', 'Nhập đủ 6 chữ số'];
    await expectErrors(codeErrors, findsNothing);
    await tester.tapText('Tiếp tục');
    await expectErrors(codeErrors, findsOneWidget);
    expect(backend.sent('POST', 'auth/activate/check'), isEmpty);
    await tester.fill('Số điện thoại', '0912345678');
    await enterCode(tester, '123456');
    await expectErrors(codeErrors, findsNothing);
    await tester.tapText('Tiếp tục');
    expect(find.text('Ít nhất 8 ký tự'), findsOneWidget);
    await tester.fill('Mật khẩu mới', 'matkhau');
    await tester.fill('Nhập lại mật khẩu', 'matkhau123');
    const passwordErrors = [
      'Mật khẩu cần ít nhất 8 ký tự',
      'Mật khẩu nhập lại chưa khớp',
    ];
    await expectErrors(passwordErrors, findsNothing);
    await tester.tapOn(find.byType(FilledButton));
    await expectErrors(passwordErrors, findsOneWidget);
    await tester.fill('Mật khẩu mới', 'matkhau123');
    await expectErrors(passwordErrors, findsNothing);
    expect(backend.sent('POST', 'auth/activate'), isEmpty);
  });

  testWidgets('shows why signing in failed', (tester) async {
    backend.on(
      'POST',
      'auth/login',
      (_) => problemResponse(
        401,
        'invalid-credentials',
        'Số điện thoại hoặc mật khẩu không đúng',
      ),
    );
    await tester.pumpApp(backend, signedIn: false);
    await tester.fill('Số điện thoại', '0912345678');
    await tester.fill('Mật khẩu', 'sai');
    await tester.tapText('Đăng nhập');
    expect(find.text('Số điện thoại hoặc mật khẩu không đúng'), findsOneWidget);
    expect(backend.sent('POST', 'auth/refresh'), isEmpty);
  });
}
