import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/features/notifications/constants/notification_strings.dart';
import 'package:flutter_test_api/features/notifications/models/notification_category.dart';

/// Thanh lọc thông báo theo danh mục (null = Tất cả).
class NotificationFilterBar extends StatelessWidget {
  final NotificationCategory? selected;
  final ValueChanged<NotificationCategory?> onSelected;

  const NotificationFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final options = <NotificationCategory?>[
      null,
      ...NotificationCategory.values,
    ];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          final isSelected = option == selected;

          return ChoiceChip(
            label: Text(option?.label ?? NotificationStrings.filterAll),
            selected: isSelected,
            showCheckmark: false,
            selectedColor: AppColors.primary.withValues(alpha: 0.18),
            labelStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? AppColors.primary : AppColors.text(context),
            ),
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.border(context),
            ),
            onSelected: (_) => onSelected(option),
          );
        },
      ),
    );
  }
}
