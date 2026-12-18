import 'package:flutter_test_api/core/viewmodel/base_viewmodel.dart';
import 'package:flutter_test_api/features/notifications/models/notification_category.dart';
import 'package:flutter_test_api/features/notifications/models/notification_model.dart';
import 'package:flutter_test_api/features/notifications/repositories/notification_repository.dart';

class NotificationViewModel extends BaseViewModel {
  NotificationViewModel({required this._repository});

  final NotificationRepository _repository;

  List<NotificationModel> _items = const [];
  NotificationCategory? _selectedCategory;

  /// `null` = Tất cả.
  NotificationCategory? get selectedCategory => _selectedCategory;

  bool get isEmpty => visibleNotifications.isEmpty;

  int get unreadCount => _items.where((item) => !item.isRead).length;

  List<NotificationModel> get visibleNotifications {
    final category = _selectedCategory;
    if (category == null) return _items;
    return _items.where((item) => item.category == category).toList();
  }

  Future<void> loadNotifications() async {
    setLoading(true);
    try {
      _items = await _repository.fetchNotifications();
    } catch (error) {
      setError(error);
    } finally {
      setLoading(false);
    }
  }

  void selectCategory(NotificationCategory? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].isRead) return;

    // Optimistic update — cập nhật UI trước, đồng bộ server sau.
    _items = [..._items]..[index] = _items[index].copyWith(isRead: true);
    notifyListeners();

    try {
      await _repository.markAsRead(id);
    } catch (error) {
      setError(error);
    }
  }

  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;
    _items = _items.map((item) => item.copyWith(isRead: true)).toList();
    notifyListeners();

    try {
      await _repository.markAllAsRead();
    } catch (error) {
      setError(error);
    }
  }
}
