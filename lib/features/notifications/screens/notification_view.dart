import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/constants/common_strings.dart';
import 'package:flutter_test_api/core/widgets/app_info_bottom_sheet.dart';
import 'package:flutter_test_api/core/widgets/app_placeholder_banner.dart';
import 'package:flutter_test_api/core/widgets/async_body/app_async_body.dart';
import 'package:flutter_test_api/features/notifications/constants/notification_strings.dart';
import 'package:flutter_test_api/features/notifications/models/notification_model.dart';
import 'package:flutter_test_api/features/notifications/viewmodels/notification_viewmodel.dart';
import 'package:flutter_test_api/features/notifications/widgets/notification_card/notification_card.dart';
import 'package:flutter_test_api/features/notifications/widgets/notification_filter_bar.dart';
import 'package:provider/provider.dart';

/// UI của màn hình — chỉ đọc state từ ViewModel đã được cung cấp bởi Screen.
class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(NotificationStrings.title),
        automaticallyImplyLeading: false,
        actions: [
          if (vm.unreadCount > 0)
            TextButton(
              onPressed: vm.markAllAsRead,
              child: const Text(NotificationStrings.markAllRead),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: vm.loadNotifications,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const AppPlaceholderBanner(
              message: NotificationStrings.placeholder,
            ),
            const SizedBox(height: 12),
            NotificationFilterBar(
              selected: vm.selectedCategory,
              onSelected: vm.selectCategory,
            ),
            const SizedBox(height: 12),
            AppAsyncBody(
              isLoading: vm.isLoading,
              errorMessage: vm.errorMessage,
              isEmpty: vm.isEmpty,
              emptyMessage: NotificationStrings.empty,
              onRetry: vm.loadNotifications,
              builder: (_) => Column(
                children: [
                  for (final item in vm.visibleNotifications)
                    NotificationCard(
                      key: ValueKey(item.id),
                      notification: item,
                      onTap: () => _openDetail(context, item),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, NotificationModel item) {
    context.read<NotificationViewModel>().markAsRead(item.id);
    showAppInfoBottomSheet(
      context: context,
      title: item.title,
      description: '${item.body}\n\n${CommonStrings.detailsPendingApi}',
      icon: NotificationCard.iconOf(item.category),
    );
  }
}
