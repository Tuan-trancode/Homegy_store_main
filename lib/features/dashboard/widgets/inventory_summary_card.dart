import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/widgets/app_card.dart';
import 'package:flutter_test_api/core/widgets/app_icon_badge.dart';
import 'package:flutter_test_api/features/dashboard/constants/dashboard_strings.dart';

class InventorySummaryCard extends StatelessWidget {
  final int inventoryCount;
  final int productLineCount;
  final VoidCallback onTap;

  const InventorySummaryCard({
    super.key,
    required this.inventoryCount,
    required this.productLineCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          const AppIconBadge(icon: Icons.warehouse_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DashboardStrings.inventoryTitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.subText(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$inventoryCount ${DashboardStrings.devicesUnit} • '
                  '$productLineCount ${DashboardStrings.productLinesUnit}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text(context),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: AppColors.subText(context)),
        ],
      ),
    );
  }
}
