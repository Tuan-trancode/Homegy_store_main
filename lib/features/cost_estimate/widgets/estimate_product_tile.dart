import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/utils/currency_formatter.dart';
import 'package:flutter_test_api/core/widgets/app_card.dart';
import 'package:flutter_test_api/core/widgets/app_icon_badge.dart';
import 'package:flutter_test_api/features/cost_estimate/models/estimate_product_model.dart';
import 'package:flutter_test_api/features/cost_estimate/widgets/quantity_stepper/quantity_stepper.dart';

class EstimateProductTile extends StatelessWidget {
  final EstimateProductModel product;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const EstimateProductTile({
    super.key,
    required this.product,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const AppIconBadge(icon: Icons.devices_other_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${product.sku} • ${CurrencyFormatter.vnd(product.dealerPrice)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.subText(context),
                  ),
                ),
              ],
            ),
          ),
          QuantityStepper(
            value: product.quantity,
            onIncrease: onIncrease,
            onDecrease: onDecrease,
          ),
        ],
      ),
    );
  }
}
