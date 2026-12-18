enum NotificationCategory {
  order('order', 'Đơn hàng'),
  policy('policy', 'Chính sách'),
  system('system', 'Hệ thống');

  final String value;
  final String label;

  const NotificationCategory(this.value, this.label);

  static NotificationCategory fromValue(String? value) {
    return NotificationCategory.values.firstWhere(
      (category) => category.value == value,
      orElse: () => NotificationCategory.system,
    );
  }
}
