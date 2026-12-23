abstract final class Validators {
  static final _phoneSeparators = RegExp(r'[\s.-]');
  static final _phone = RegExp(r'^[\d\s+.()-]{8,20}$');
  static final _mobile = RegExp(r'^(0|\+?84)\d{9}$');
  static final _otp = RegExp(r'^\d{6}$');
  static final _orgCode = RegExp(r'^[A-Z0-9_-]{2,32}$');

  static String? phone(String? value) => switch (value?.trim() ?? '') {
    '' => 'Nhập số điện thoại',
    final phone when _phone.hasMatch(phone) => null,
    _ => 'Số điện thoại không đúng',
  };

  static String? otpPhone(String? value) {
    final error = phone(value);
    if (error != null) return error;
    return _mobile.hasMatch(value!.replaceAll(_phoneSeparators, ''))
        ? null
        : 'Nhập số di động Việt Nam';
  }

  static String? otp(String? value) =>
      _otp.hasMatch(value ?? '') ? null : 'Nhập đủ 6 chữ số';

  static String? currentPassword(String? value) =>
      (value ?? '').isEmpty ? 'Nhập mật khẩu' : null;

  static String? newPassword(String? value) => switch ((value ?? '').length) {
    < 8 => 'Mật khẩu cần ít nhất 8 ký tự',
    > 128 => 'Mật khẩu tối đa 128 ký tự',
    _ => null,
  };

  static String? confirmPassword(String? value, String password) =>
      value == password ? null : 'Mật khẩu nhập lại chưa khớp';

  static String? Function(String?) text(String label, {int max = 200}) =>
      (value) => switch (value?.trim() ?? '') {
        '' => 'Nhập $label',
        final text when text.length > max => 'Tối đa $max ký tự',
        _ => null,
      };

  static String? optionalOrgCode(String? value) {
    final code = value?.trim() ?? '';
    return code.isEmpty || _orgCode.hasMatch(code)
        ? null
        : 'Mã gồm chữ in hoa, số, "_" hoặc "-", dài 2 đến 32 ký tự';
  }
}
