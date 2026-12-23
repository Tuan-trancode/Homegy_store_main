import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/ui/core/widgets/otp_field.dart';
import 'package:flutter_test_api/ui/core/widgets/step_bar.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fake_settings_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

typedef _Open = Future<Finder> Function(WidgetTester tester);

void main() {
  late FakeBackend backend;

  setUp(() {
    backend = backendWithMe()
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
        'auth/phone/check',
        (_) => jsonResponse({'needsFullName': true}),
      )
      ..on('POST', 'auth/activate/check', (_) => emptyResponse())
      ..on('GET', 'me/invitations', (_) => jsonResponse({'items': <Object>[]}))
      ..on(
        'GET',
        'me/partner-applications',
        (_) => jsonResponse({'items': <Object>[]}),
      );
  });

  Future<void> pumpLight(WidgetTester tester, {bool signedIn = false}) =>
      tester.pumpApp(
        backend,
        signedIn: signedIn,
        settings: FakeSettingsRepository()..theme = .light,
      );

  Future<void> requestCode(WidgetTester tester, String entry) async {
    await pumpLight(tester);
    await tester.tapText(entry);
  }

  Future<void> sendCode(WidgetTester tester) async {
    await tester.fill('Số điện thoại', '0912345678');
    await tester.tapText('Gửi mã');
  }

  Future<void> enterCode(WidgetTester tester) async {
    await tester.enterText(find.byType(OtpField), '123456');
    await tester.pumpAndSettle();
  }

  Future<void> openActivation(WidgetTester tester) async {
    await pumpLight(tester);
    await tester.tapText('Kích hoạt tài khoản được mời');
  }

  Future<void> checkActivationCode(WidgetTester tester) async {
    await tester.fill('Số điện thoại', '0912345678');
    await enterCode(tester);
    await tester.tapText('Tiếp tục');
  }

  Brightness brightnessAt(WidgetTester tester, Finder finder) =>
      Theme.of(tester.element(finder)).brightness;

  for (final (screen, open) in <(String, _Open)>[
    (
      'splash',
      (tester) async {
        backend.on('GET', 'me', (_) => throw connectionFailure());
        await pumpLight(tester, signedIn: true);
        return find.text('Thử lại');
      },
    ),
    (
      'login',
      (tester) async {
        await pumpLight(tester);
        return find.text('Dành cho đại lý và nhà phân phối');
      },
    ),
    (
      'phone number',
      (tester) async {
        await requestCode(tester, 'Đăng ký tài khoản');
        return find.text('Gửi mã');
      },
    ),
    (
      'code',
      (tester) async {
        await requestCode(tester, 'Đăng ký tài khoản');
        await sendCode(tester);
        return find.byType(OtpField);
      },
    ),
    (
      'account details',
      (tester) async {
        await requestCode(tester, 'Đăng ký tài khoản');
        await sendCode(tester);
        await enterCode(tester);
        return find.text('Mật khẩu mới');
      },
    ),
    (
      'activation',
      (tester) async {
        await openActivation(tester);
        return find.text('Mã trong tin nhắn');
      },
    ),
    (
      'welcome',
      (tester) async {
        backend.on('GET', 'me', (_) => jsonResponse(meJson(memberships: [])));
        await pumpLight(tester, signedIn: true);
        return find.text('Hồ sơ đối tác');
      },
    ),
  ]) {
    testWidgets('the $screen screen stays dark in the light appearance', (
      tester,
    ) async {
      final inside = await open(tester);
      expect(
        brightnessAt(tester, find.byType(Navigator).first),
        Brightness.light,
      );
      expect(brightnessAt(tester, inside), Brightness.dark);
    });
  }

  testWidgets('the store screen follows the light appearance', (tester) async {
    await pumpLight(tester, signedIn: true);
    expect(brightnessAt(tester, find.text('Lối tắt')), Brightness.light);
  });

  void expectStep(WidgetTester tester, int step, int total) {
    final bar = tester.widget<StepBar>(find.byType(StepBar));
    expect((bar.step, bar.total), (step, total));
  }

  for (final entry in ['Đăng ký tài khoản', 'Quên mật khẩu']) {
    testWidgets('$entry counts three steps', (tester) async {
      await requestCode(tester, entry);
      expectStep(tester, 1, 3);
      await sendCode(tester);
      expectStep(tester, 2, 3);
      await enterCode(tester);
      expectStep(tester, 3, 3);
    });
  }

  testWidgets('activation counts two steps', (tester) async {
    await openActivation(tester);
    expectStep(tester, 1, 2);
    await checkActivationCode(tester);
    expectStep(tester, 2, 2);
  });
}
