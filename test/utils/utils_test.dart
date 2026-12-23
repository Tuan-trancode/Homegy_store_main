import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/utils/formatters.dart';
import 'package:flutter_test_api/utils/role_code.dart';
import 'package:flutter_test_api/utils/text_folding.dart';
import 'package:flutter_test_api/utils/validators.dart';

void main() {
  test('only the shape of a phone number is checked', () {
    for (final phone in [
      '0912345678',
      ' 0912 345 678 ',
      '+84 24 3825 1234',
      '(024) 3825-1234',
      '+1.202.555.0123',
    ]) {
      expect(Validators.phone(phone), isNull, reason: phone);
    }
    expect(Validators.phone('  '), 'Nhập số điện thoại');
    for (final phone in ['1234567', '1' * 21, '0912345abc']) {
      expect(Validators.phone(phone), isNotNull, reason: phone);
    }
  });

  test('codes are only sent to Vietnamese mobile notations', () {
    for (final phone in ['0912345678', '+84912345678', '0912 345 678']) {
      expect(Validators.otpPhone(phone), isNull, reason: phone);
    }
    for (final phone in ['', '12345', '09123456789', '+12025550123']) {
      expect(Validators.otpPhone(phone), isNotNull, reason: phone);
    }
  });

  test('new passwords have a length limit', () {
    expect(Validators.newPassword('1234567'), isNotNull);
    expect(Validators.newPassword('12345678'), isNull);
    expect(Validators.newPassword('1' * 129), isNotNull);
    expect(Validators.confirmPassword('a', 'b'), isNotNull);
  });

  test('text is required unless optional and limited', () {
    expect(Validators.text('họ tên')('  '), 'Nhập họ tên');
    expect(Validators.text('họ tên', max: 3)('abcd'), 'Tối đa 3 ký tự');
  });

  test('codes follow the API format', () {
    expect(Validators.otp('12345'), isNotNull);
    expect(Validators.otp('123456'), isNull);
    expect(Validators.optionalOrgCode(''), isNull);
    expect(Validators.optionalOrgCode('NPP-01'), isNull);
    expect(Validators.optionalOrgCode('npp'), isNotNull);
  });

  test('role codes are derived from names', () {
    final long = 'Quản lý ' * 12;
    for (final (name, code) in [
      ('Bán hàng', 'ban_hang'),
      (' Kế toán - Thu ngân (ca 2) ', 'ke_toan_thu_ngan_ca_2'),
      ('ĐIỀU PHỐI', 'dieu_phoi'),
      ('2 kho', 'vai_tro_2_kho'),
      ('A', 'vai_tro_a'),
      ('店長', 'vai_tro_'),
      (long, foldDiacritics(long).replaceAll(' ', '_').substring(0, 50)),
    ]) {
      expect(roleCodeFrom(name), code, reason: name);
      expect(roleCodeFrom(name), matches(r'^[a-z][a-z0-9_]{1,49}$'));
    }
  });

  test('diacritics are folded in both unicode forms', () {
    expect(foldDiacritics('Đà Nẵng'), 'da nang');
    expect(foldDiacritics('a\u0300 e\u0302\u0301'), 'a e');
  });

  test('values are formatted for reading', () {
    expect(Formatters.phone('+84912345678'), '0912 345 678');
    expect(Formatters.phone('+842438251234'), '0243 825 1234');
    expect(Formatters.phone('+12025550123'), '+12025550123');
    expect(
      Formatters.dateTime(DateTime(2026, 12, 3, 9, 5)),
      '09:05 03/12/2026',
    );
  });
}
