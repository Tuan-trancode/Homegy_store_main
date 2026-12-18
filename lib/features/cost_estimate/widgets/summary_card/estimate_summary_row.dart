import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';

/// Một dòng nhãn - giá trị trong [EstimateSummaryCard].
class EstimateSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasized;

  const EstimateSummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: emphasized ? 14.5 : 13,
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            color: emphasized
                ? AppColors.text(context)
                : AppColors.subText(context),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasized ? 16 : 13.5,
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
            color: valueColor ?? AppColors.text(context),
          ),
        ),
      ],
    );
  }
}
