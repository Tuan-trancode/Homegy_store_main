abstract final class Formatters {
  static final _vietnamPhone = RegExp(r'^\+84(\d{3})(\d{3})(\d{3,4})$');

  static String phone(String e164) => e164.replaceFirstMapped(
    _vietnamPhone,
    (match) => '0${match[1]} ${match[2]} ${match[3]}',
  );

  static String dateTime(DateTime value) {
    final local = value.toLocal();
    return '${_pad(local.hour)}:${_pad(local.minute)} '
        '${_pad(local.day)}/${_pad(local.month)}/${local.year}';
  }

  static String _pad(int value) => value.toString().padLeft(2, '0');
}
