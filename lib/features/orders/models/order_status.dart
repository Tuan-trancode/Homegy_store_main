enum OrderStatus {
  pending('pending', 'Chờ hãng xác nhận', isActive: true),
  shipping('shipping', 'Đang giao hàng', isActive: true),
  completed('completed', 'Đã hoàn thành', isActive: false),
  cancelled('cancelled', 'Đã huỷ', isActive: false);

  final String value;
  final String label;

  /// Đơn còn đang xử lý (hiển thị ở tab "Tình trạng đơn").
  final bool isActive;

  const OrderStatus(this.value, this.label, {required this.isActive});

  static OrderStatus fromValue(String? value) {
    return OrderStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => OrderStatus.pending,
    );
  }
}
