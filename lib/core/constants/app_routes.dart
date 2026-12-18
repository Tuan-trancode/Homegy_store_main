class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String registerPhone = '/register';
  static const String registerOtp = '/register/otp';
  static const String registerProfile = '/register/profile';
  static const String forgotPassword = '/forgot-password';

  /// Điểm vào sau đăng nhập — tự chuyển hướng về tab mặc định.
  static const String home = '/home';

  // Các tab trong Home shell (mỗi tab là một route độc lập).
  static const String notifications = '/home/notifications';
  static const String costEstimate = '/home/cost-estimate';
  static const String qrScan = '/home/qr-scan';
  static const String orders = '/home/orders';
  static const String dashboard = '/home/dashboard';
}
