import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/features/dashboard/models/dealer_utility.dart';

/// Một dòng tiện ích trong [DealerUtilityMenu].
class DealerUtilityTile extends StatelessWidget {
  final DealerUtility item;
  final VoidCallback onTap;

  const DealerUtilityTile({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(item.icon, color: AppColors.primary),
      title: Text(
        item.title,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.text(context),
        ),
      ),
      subtitle: Text(
        item.subtitle,
        style: TextStyle(fontSize: 12, color: AppColors.subText(context)),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: AppColors.subText(context),
      ),
      onTap: onTap,
    );
  }
}
