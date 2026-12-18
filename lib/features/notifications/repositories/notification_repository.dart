import 'package:flutter_test_api/features/notifications/models/notification_model.dart';

/// Hợp đồng dữ liệu cho tính năng Thông báo.
///
/// Khi có API: tạo `ApiNotificationRepository implements NotificationRepository`
/// và thay thế đăng ký trong `app_providers.dart`, UI/ViewModel không cần sửa.
abstract interface class NotificationRepository {
  Future<List<NotificationModel>> fetchNotifications();

  Future<void> markAsRead(String id);

  Future<void> markAllAsRead();
}
