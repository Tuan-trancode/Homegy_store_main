import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/utils/date_time_formatter.dart';
import 'package:flutter_test_api/core/widgets/app_card.dart';
import 'package:flutter_test_api/features/qr_scan/models/scanned_product_model.dart';

class ScannedProductTile extends StatelessWidget {
  final ScannedProductModel product;

  const ScannedProductTile({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 12,
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: AppColors.success,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.productName,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  product.serial,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.subText(context),
                  ),
                ),
              ],
            ),
          ),
          Text(
            DateTimeFormatter.relative(product.scannedAt),
            style: TextStyle(fontSize: 11.5, color: AppColors.subText(context)),
          ),
        ],
      ),
    );
  }
}
