import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/utils/currency_formatter.dart';
import 'package:flutter_test_api/core/widgets/app_section_title.dart';
import 'package:flutter_test_api/features/dashboard/constants/dashboard_strings.dart';
import 'package:flutter_test_api/features/dashboard/models/dashboard_summary_model.dart';
import 'package:flutter_test_api/features/dashboard/widgets/dashboard_kpi_card.dart';
import 'package:flutter_test_api/features/dashboard/widgets/inventory_summary_card.dart';

/// Nhóm "Tổng quan kinh doanh": đã bán, đã mua từ hãng, tồn kho.
class BusinessOverviewSection extends StatelessWidget {
  final DashboardSummaryModel summary;
  final VoidCallback onInventoryTap;

  const BusinessOverviewSection({
    super.key,
    required this.summary,
    required this.onInventoryTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionTitle(DashboardStrings.overviewTitle),
        Row(
          children: [
            Expanded(
              child: DashboardKpiCard(
                title: DashboardStrings.totalSales,
                value: CurrencyFormatter.vnd(summary.totalSales),
                icon: Icons.trending_up_rounded,
                accentColor: AppColors.success,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DashboardKpiCard(
                title: DashboardStrings.totalPurchased,
                value: CurrencyFormatter.vnd(summary.totalPurchased),
                icon: Icons.inventory_2_outlined,
                accentColor: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        InventorySummaryCard(
          inventoryCount: summary.inventoryCount,
          productLineCount: summary.productLineCount,
          onTap: onInventoryTap,
        ),
      ],
    );
  }
}
