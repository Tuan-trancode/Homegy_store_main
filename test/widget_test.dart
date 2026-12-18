import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/core/constants/app_routes.dart';
import 'package:flutter_test_api/core/router/app_router.dart';
import 'package:flutter_test_api/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/features/auth/models/auth_token_model.dart';
import 'package:flutter_test_api/features/auth/models/otp_response_model.dart';
import 'package:flutter_test_api/features/auth/services/auth_service.dart';
import 'package:flutter_test_api/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends AuthService {
  String? lastOtpPhone;
  String? lastVerifyPhone;
  String? lastVerifyCode;
  String? lastVerifyPassword;
  String? lastVerifyFullName;
  String? lastLoginPhone;
  String? lastLoginPassword;
  String? lastForgotPhone;
  String? lastResetCode;

  @override
  Future<OtpResponseModel> sendRegisterOtp(String phone) async {
    lastOtpPhone = phone;
    return const OtpResponseModel(
      expiresInSeconds: 300,
      resendAfterSeconds: 60,
    );
  }

  @override
  Future<void> verifyRegisterOtp({
    required String phone,
    required String code,
    required String password,
    required String fullName,
  }) async {
    lastVerifyPhone = phone;
    lastVerifyCode = code;
    lastVerifyPassword = password;
    lastVerifyFullName = fullName;
  }

  @override
  Future<AuthTokenModel> login({
    required String phone,
    required String password,
  }) async {
    lastLoginPhone = phone;
    lastLoginPassword = password;
    return const AuthTokenModel(
      tokenType: 'Bearer',
      accessToken: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.test_access_token',
      expiresIn: 3600,
      refreshToken: 'test_refresh_token',
    );
  }

  @override
  Future<OtpResponseModel> sendForgotPasswordOtp(String phone) async {
    lastForgotPhone = phone;
    return const OtpResponseModel(
      expiresInSeconds: 300,
      resendAfterSeconds: 60,
    );
  }

  @override
  Future<void> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    lastResetCode = code;
  }
}

Finder _appTextFields() {
  return find.descendant(
    of: find.byType(AppTextField),
    matching: find.byType(TextField),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Full register -> strict 888888 OTP -> return to login -> login -> home -> logout flow',
    (WidgetTester tester) async {
      final fakeService = _FakeAuthService();

      await tester.pumpWidget(MyApp(authService: fakeService));
      await tester.pumpAndSettle();

      // 1. Màn hình đăng nhập hiển thị đủ các thành phần
      expect(find.text('Homegy Store'), findsOneWidget);
      expect(find.text('Đăng nhập'), findsNWidgets(2));
      expect(find.text('Quên mật khẩu?'), findsOneWidget);
      expect(find.text('Đăng ký ngay'), findsOneWidget);

      // 2. Chuyển sang màn hình Đăng ký (nhập số điện thoại)
      await tester.ensureVisible(find.text('Đăng ký ngay'));
      await tester.tap(find.text('Đăng ký ngay'));
      await tester.pumpAndSettle();

      expect(find.text('Nhập số điện thoại'), findsOneWidget);

      await tester.enterText(_appTextFields(), '0912345678');
      await tester.tap(find.text('Gửi mã OTP'));
      await tester.pumpAndSettle();

      expect(fakeService.lastOtpPhone, '0912345678');
      expect(find.text('Nhập mã OTP'), findsOneWidget);
      expect(find.text('Họ và tên'), findsNothing);

      // 3. Nhập OTP sai (không phải 6 số 8) -> báo lỗi & không cho qua
      await tester.enterText(find.byKey(const ValueKey('otp_box_0')), '123456');
      await tester.pump();
      expect(
        find.text('Mã OTP phải chuẩn là 6 số 8 (888888) mới có thể tiếp tục'),
        findsOneWidget,
      );

      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      expect(find.text('Nhập mã OTP'), findsOneWidget);
      expect(find.text('Hoàn tất hồ sơ'), findsNothing);

      // Nhập lại đúng 888888 -> bấm Tiếp tục sang màn nhập Tên & Mật khẩu
      await tester.enterText(find.byKey(const ValueKey('otp_box_0')), '888888');
      await tester.pump();
      expect(find.text('Mã OTP hợp lệ (888888)'), findsOneWidget);

      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();

      // 4. Màn hình nhập Họ và tên & Mật khẩu
      expect(find.text('Hoàn tất hồ sơ'), findsOneWidget);
      expect(
        find.text('Số điện thoại đã xác thực OTP: 0912345678'),
        findsOneWidget,
      );

      final profileFields = _appTextFields();
      await tester.enterText(profileFields.at(0), 'Nguyen Van A');
      await tester.enterText(profileFields.at(1), 'Secret123');
      await tester.enterText(profileFields.at(2), 'Secret123');
      await tester.pump();

      await tester.ensureVisible(find.text('Hoàn tất đăng ký'));
      await tester.tap(find.text('Hoàn tất đăng ký'));
      await tester.pumpAndSettle();

      expect(fakeService.lastVerifyPhone, '0912345678');
      expect(fakeService.lastVerifyCode, '888888');
      expect(fakeService.lastVerifyFullName, 'Nguyen Van A');
      expect(fakeService.lastVerifyPassword, 'Secret123');

      // 5. Dialog thành công -> quay lại màn Đăng nhập với SĐT đã điền sẵn
      expect(find.text('Đăng ký thành công'), findsOneWidget);
      await tester.tap(find.text('Đăng nhập ngay'));
      await tester.pumpAndSettle();

      expect(find.text('0912345678'), findsOneWidget);

      // 6. Nhập mật khẩu và đăng nhập -> chuyển sang Home
      final loginFields = _appTextFields();
      await tester.enterText(loginFields.at(1), 'Secret123');
      await tester.ensureVisible(find.text('Đăng nhập').last);
      await tester.tap(find.text('Đăng nhập').last);
      await tester.pumpAndSettle();

      expect(fakeService.lastLoginPhone, '0912345678');
      expect(fakeService.lastLoginPassword, 'Secret123');

      // Mặc định vào Home ở tab Thông báo (tab 0)
      expect(find.text('Thông báo'), findsWidgets);

      // Chuyển sang tab Dashboard (tab 4) để kiểm tra phiên & đăng xuất
      await tester.tap(find.byKey(const ValueKey('home_tab_4')));
      await tester.pumpAndSettle();

      expect(find.text('Đăng nhập thành công'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Đã lưu Access Token'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Đã lưu Access Token'), findsOneWidget);

      // 7. Đăng xuất từ màn Home -> quay lại màn Đăng nhập
      await tester.scrollUntilVisible(
        find.text('Đăng xuất'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -100));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đăng xuất'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đăng xuất').last);
      await tester.pumpAndSettle();

      expect(find.text('Quên mật khẩu?'), findsOneWidget);
    },
  );

  testWidgets('Forgot password screen flow validates 888888 OTP', (
    WidgetTester tester,
  ) async {
    final fakeService = _FakeAuthService();

    await tester.pumpWidget(MyApp(authService: fakeService));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quên mật khẩu?'));
    await tester.pumpAndSettle();

    expect(find.text('Khôi phục mật khẩu'), findsOneWidget);

    await tester.enterText(_appTextFields(), '+84912345678');
    await tester.tap(find.text('Gửi mã OTP'));
    await tester.pumpAndSettle();

    expect(fakeService.lastForgotPhone, '+84912345678');
    expect(find.text('Đặt lại mật khẩu'), findsNWidgets(2));

    await tester.enterText(find.byKey(const ValueKey('otp_box_0')), '888888');
    await tester.pump();

    final fields = _appTextFields();
    await tester.enterText(fields.at(0), 'NewPass123');
    await tester.enterText(fields.at(1), 'NewPass123');
    await tester.pump();

    await tester.ensureVisible(find.text('Đặt lại mật khẩu').last);
    await tester.tap(find.text('Đặt lại mật khẩu').last);
    await tester.pumpAndSettle();

    expect(fakeService.lastResetCode, '888888');
    expect(find.text('Đặt lại mật khẩu thành công'), findsOneWidget);
  });

  testWidgets('LoginScreen validates empty inputs via LoginViewModel', (
    WidgetTester tester,
  ) async {
    final fakeService = _FakeAuthService();

    await tester.pumpWidget(MyApp(authService: fakeService));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Đăng nhập').last);
    await tester.tap(find.text('Đăng nhập').last);
    await tester.pump();

    expect(find.text('Vui lòng nhập số điện thoại'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
    expect(fakeService.lastLoginPhone, isNull);
  });

  testWidgets('Dark mode renders LoginScreen cleanly', (
    WidgetTester tester,
  ) async {
    final fakeService = _FakeAuthService();

    await tester.pumpWidget(
      MyApp(authService: fakeService, themeMode: ThemeMode.dark),
    );
    await tester.pumpAndSettle();

    expect(find.text('Homegy Store'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsNWidgets(2));
  });

  testWidgets('HomeScreen switches 5 footer tabs and toggles Light/Dark mode', (
    WidgetTester tester,
  ) async {
    final fakeService = _FakeAuthService();
    final router = AppRouter.createRouter(initialLocation: AppRoutes.home);

    await tester.pumpWidget(
      MyApp(
        authService: fakeService,
        router: router,
        themeMode: ThemeMode.light,
      ),
    );
    await tester.pumpAndSettle();

    // Mặc định tab 0: Thông báo
    expect(find.text('Đơn hàng #DH-2026-018 đang giao'), findsOneWidget);

    // Tab 1: Dự kiến chi phí
    await tester.tap(find.byKey(const ValueKey('home_tab_1')));
    await tester.pumpAndSettle();
    expect(find.text('Dự kiến chi phí'), findsOneWidget);
    expect(find.text('Danh sách sản phẩm dự kiến'), findsOneWidget);

    // Tab 2: Quét QR (nút tròn giữa)
    await tester.tap(find.byKey(const ValueKey('home_tab_2')));
    await tester.pumpAndSettle();
    expect(find.text('Quét QR đại lý'), findsOneWidget);
    expect(find.text('Đưa mã QR sản phẩm vào khung quét'), findsOneWidget);

    // Tab 3: Đơn hàng
    await tester.tap(find.byKey(const ValueKey('home_tab_3')));
    await tester.pumpAndSettle();
    expect(find.text('Quản lý đơn hàng'), findsOneWidget);
    expect(find.text('Tình trạng đơn'), findsOneWidget);

    // Tab 4: Dashboard & Đổi màu Sáng/Tối
    await tester.tap(find.byKey(const ValueKey('home_tab_4')));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard & Cài đặt'), findsOneWidget);
    expect(find.text('Số tiền đã bán'), findsOneWidget);
    expect(find.text('Đã mua từ hãng'), findsOneWidget);
    expect(find.text('Sản phẩm hiện tại đang còn'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('theme_mode_switch')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const ValueKey('theme_mode_switch')));
    await tester.pumpAndSettle();
    expect(find.text('Đang dùng chế độ tối'), findsOneWidget);
  });
}
