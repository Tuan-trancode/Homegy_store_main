import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/utils/currency_formatter.dart';
import 'package:flutter_test_api/core/widgets/app_card.dart';
import 'package:flutter_test_api/features/cost_estimate/constants/cost_estimate_strings.dart';
import 'package:flutter_test_api/features/cost_estimate/widgets/summary_card/estimate_summary_row.dart';

class EstimateSummaryCard extends StatelessWidget {
  final int totalQuantity;
  final int subtotal;
  final int discountAmount;
  final double discountRate;
  final int totalAmount;

  const EstimateSummaryCard({
    super.key,
    required this.totalQuantity,
    required this.subtotal,
    required this.discountAmount,
    required this.discountRate,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    final discountPercent = (discountRate * 100).round();

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          EstimateSummaryRow(
            label: CostEstimateStrings.summaryQuantity,
            value: '$totalQuantity ${CostEstimateStrings.devicesUnit}',
          ),
          const SizedBox(height: 8),
          EstimateSummaryRow(
            label: CostEstimateStrings.summarySubtotal,
            value: CurrencyFormatter.vnd(subtotal),
          ),
          const SizedBox(height: 8),
          EstimateSummaryRow(
            label: '${CostEstimateStrings.summaryDiscount} ($discountPercent%)',
            value: CurrencyFormatter.vnd(-discountAmount),
            valueColor: AppColors.success,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.border(context)),
          ),
          EstimateSummaryRow(
            label: CostEstimateStrings.summaryTotal,
            value: CurrencyFormatter.vnd(totalAmount),
            valueColor: AppColors.primary,
            emphasized: true,
          ),
        ],
      ),
    );
  }
}
