import 'package:flutter_test_api/features/notifications/models/notification_category.dart';
import 'package:flutter_test_api/features/notifications/models/notification_model.dart';
import 'package:flutter_test_api/features/notifications/repositories/notification_repository.dart';

/// Dữ liệu giả lập — dùng tạm khi chưa có API.
class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  late final List<NotificationModel> _store = _seed();

  @override
  Future<List<NotificationModel>> fetchNotifications() async {
    await Future<void>.delayed(latency);
    return List.unmodifiable(_store);
  }

  @override
  Future<void> markAsRead(String id) async {
    final index = _store.indexWhere((item) => item.id == id);
    if (index != -1) {
      _store[index] = _store[index].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllAsRead() async {
    for (var i = 0; i < _store.length; i++) {
      _store[i] = _store[i].copyWith(isRead: true);
    }
  }

  List<NotificationModel> _seed() {
    final now = DateTime.now();
    return [
      NotificationModel(
        id: 'n1',
        category: NotificationCategory.order,
        title: 'Đơn hàng #DH-2026-018 đang giao',
        body: 'Kiện hàng 12 sản phẩm công tắc thông minh đã rời kho hãng.',
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
      NotificationModel(
        id: 'n2',
        category: NotificationCategory.policy,
        title: 'Ưu đãi chiết khấu đại lý tháng 12',
        body: 'Áp dụng mức chiết khấu thêm 3% cho đơn dự kiến từ 50 triệu.',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      NotificationModel(
        id: 'n3',
        category: NotificationCategory.system,
        title: 'Cập nhật firmware thiết bị trung tâm',
        body: 'Phiên bản v2.4.1 tối ưu kết nối Mesh cho dòng công tắc cảm ứng.',
        createdAt: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
      NotificationModel(
        id: 'n4',
        category: NotificationCategory.order,
        title: 'Hoàn tất nhập kho từ mã QR #QR-8821',
        body: 'Đã ghi nhận 5 thiết bị cảm biến cửa vào tồn kho đại lý.',
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
    ];
  }
}
