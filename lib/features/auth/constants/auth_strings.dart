class AuthStrings {
  const AuthStrings._();

  // Màn hình Đăng nhập
  static const String loginTitle = 'Đăng nhập';
  static const String loginSubtitle = 'Chào mừng bạn quay lại với Homegy Store';
  static const String loginSubmitButton = 'Đăng nhập';
  static const String loginForgotPasswordLink = 'Quên mật khẩu?';
  static const String loginNoAccountPrompt = 'Chưa có tài khoản?';
  static const String loginGoToRegisterLink = 'Đăng ký ngay';
  static const String loginSuccessMessage = 'Đăng nhập thành công';

  // Màn hình Đăng ký - Bước 1 (Nhập số điện thoại)
  static const String registerNavTitle = 'Đăng ký tài khoản';
  static const String registerPhoneTitle = 'Nhập số điện thoại';
  static const String registerPhoneSubtitle =
      'Homegy Store sẽ gửi mã OTP xác thực đến số di động Việt Nam của bạn.';
  static const String registerDevOtpNotice =
      'Môi trường Dev: mã OTP mặc định là 888888.\nGiới hạn tối đa 1 mã/60 giây và 5 mã/24 giờ.';
  static const String registerSendOtpButton = 'Gửi mã OTP';
  static const String registerHasAccountPrompt = 'Đã có tài khoản?';
  static const String registerGoToLoginLink = 'Đăng nhập';

  // Màn hình Đăng ký - Bước 2 (Nhập OTP riêng)
  static const String registerOtpNavTitle = 'Xác thực OTP';
  static const String registerOtpPreviousTitle = 'Số điện thoại';
  static const String registerOtpHeading = 'Nhập mã OTP';
  static const String registerOtpContinueButton = 'Tiếp tục';

  // Màn hình Đăng ký - Bước 3 (Nhập Họ tên & Mật khẩu sau khi có OTP hợp lệ)
  static const String registerProfileNavTitle = 'Thông tin tài khoản';
  static const String registerProfilePreviousTitle = 'Mã OTP';
  static const String registerProfileHeading = 'Hoàn tất hồ sơ';
  static const String registerProfileSubtitle =
      'Mã OTP đã được xác nhận. Vui lòng nhập họ tên và mật khẩu mới cho tài khoản.';
  static const String registerVerifyAccountSection = 'THÔNG TIN TÀI KHOẢN';
  static const String registerSubmitButton = 'Hoàn tất đăng ký';
  static const String registerSuccessDialogTitle = 'Đăng ký thành công';
  static const String registerSuccessDialogAction = 'Đăng nhập ngay';

  static String registerSuccessDialogBody(String phone) =>
      'Tài khoản cho số $phone đã được tạo. Vui lòng đăng nhập bằng số điện thoại và mật khẩu vừa đặt.';

  // Màn hình Quên mật khẩu
  static const String forgotNavTitle = 'Quên mật khẩu';
  static const String forgotPhoneTitle = 'Khôi phục mật khẩu';
  static const String forgotPhoneSubtitle =
      'Nhập số điện thoại đã đăng ký tại Homegy Store để nhận mã OTP xác thực.';
  static const String forgotResetHeading = 'Đặt lại mật khẩu';

  static String forgotResetSubtitle(String phone) =>
      'Nhập mã OTP đã gửi tới $phone (Dev OTP: 888888) và tạo mật khẩu mới.';
  static const String forgotSubmitButton = 'Đặt lại mật khẩu';
  static const String forgotChangePhoneButton = 'Đổi số điện thoại khác';
  static const String forgotSuccessDialogTitle = 'Đặt lại mật khẩu thành công';
  static const String forgotSuccessDialogAction = 'Quay lại đăng nhập';

  static String forgotSuccessDialogBody(String phone) =>
      'Mật khẩu mới cho số $phone đã được cập nhật. Vui lòng đăng nhập lại.';

  // Nhãn & Placeholder các trường nhập
  static const String phoneLabel = 'Số điện thoại';
  static const String mobilePhoneLabel = 'Số điện thoại di động';
  static const String phonePlaceholder = 'Nhập số điện thoại ';
  static const String mobilePhonePlaceholder =
      'Ví dụ: 0912345678 hoặc +84912345678';
  static const String fullNameLabel = 'Họ và tên';
  static const String fullNamePlaceholder = 'Ví dụ: Nguyễn Văn A';
  static const String passwordLabel = 'Mật khẩu';
  static const String passwordLoginPlaceholder = 'Nhập mật khẩu ';
  static const String passwordLengthLabel = 'Mật khẩu (8 - 128 ký tự)';
  static const String passwordRegisterPlaceholder = 'Nhập mật khẩu';
  static const String newPasswordLabel = 'Mật khẩu mới (8 - 128 ký tự)';
  static const String newPasswordPlaceholder = 'Nhập mật khẩu mới';
  static const String confirmPasswordLabel = 'Xác nhận mật khẩu';
  static const String confirmPasswordPlaceholder = 'Nhập lại mật khẩu';
  static const String confirmNewPasswordLabel = 'Xác nhận mật khẩu mới';
  static const String confirmNewPasswordPlaceholder = 'Nhập lại mật khẩu mới';

  // OTP & Đếm ngược
  static const String otpPromptPrefix = 'Nhập mã OTP 6 chữ số đã gửi tới ';
  static const String otpDevSuffix = ' (Dev OTP: 888888)';
  static const String otpValidHint = 'Mã OTP hợp lệ (888888)';
  static const String otpResendAction = 'Gửi lại mã OTP';

  static String otpResendCountdown(int seconds) => 'Gửi lại mã sau ${seconds}s';

  // Thông báo Validate & API
  static const String phoneEmptyError = 'Vui lòng nhập số điện thoại';
  static const String phoneInvalidError =
      'Số điện thoại Việt Nam không hợp lệ (vd: 0912345678 hoặc +84912345678)';
  static const String otpIncompleteError =
      'Vui lòng nhập đủ 6 chữ số OTP (888888)';
  static const String otpNotEightError =
      'Mã OTP phải chuẩn là 6 số 8 (888888) mới có thể tiếp tục';
  static const String fullNameEmptyError = 'Vui lòng nhập họ và tên';
  static const String fullNameShortError = 'Họ và tên phải có ít nhất 2 ký tự';
  static const String passwordEmptyError = 'Vui lòng nhập mật khẩu';
  static const String passwordLengthError = 'Mật khẩu phải từ 8 đến 128 ký tự';
  static const String confirmPasswordEmptyError = 'Vui lòng xác nhận mật khẩu';
  static const String confirmNewPasswordEmptyError =
      'Vui lòng xác nhận mật khẩu mới';
  static const String passwordMismatchError = 'Mật khẩu xác nhận không khớp';
  static const String loginMissingTokenError =
      'Phản hồi đăng nhập không chứa accessToken hợp lệ.';
  static const String loginInvalidFormatError =
      'Định dạng phản hồi đăng nhập không hợp lệ.';
}
