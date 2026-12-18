import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/utils/date_time_formatter.dart';
import 'package:flutter_test_api/core/widgets/app_card.dart';
import 'package:flutter_test_api/core/widgets/app_icon_badge.dart';
import 'package:flutter_test_api/features/notifications/models/notification_category.dart';
import 'package:flutter_test_api/features/notifications/models/notification_model.dart';
import 'package:flutter_test_api/features/notifications/widgets/notification_card/unread_dot.dart';

class NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  static IconData iconOf(NotificationCategory category) {
    return switch (category) {
      NotificationCategory.order => Icons.local_shipping_outlined,
      NotificationCategory.policy => Icons.discount_outlined,
      NotificationCategory.system => Icons.system_update_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      borderColor: isUnread ? AppColors.primary.withValues(alpha: 0.45) : null,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconBadge(icon: iconOf(notification.category)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isUnread
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: AppColors.text(context),
                        ),
                      ),
                    ),
                    if (isUnread) const UnreadDot(),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.body,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: AppColors.subText(context),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${notification.category.label} • '
                  '${DateTimeFormatter.relative(notification.createdAt)}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.subText(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
