/// Định dạng tiền tệ VNĐ dùng chung (không phụ thuộc package `intl`).
class CurrencyFormatter {
  const CurrencyFormatter._();

  /// `1250000` -> `1.250.000 đ`
  static String vnd(num value) {
    final isNegative = value < 0;
    final digits = value.abs().round().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }

    return '${isNegative ? '-' : ''}${buffer.toString()} đ';
  }
}
