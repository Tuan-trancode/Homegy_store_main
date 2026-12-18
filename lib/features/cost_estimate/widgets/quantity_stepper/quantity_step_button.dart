import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';

/// Nút vuông nhỏ +/- của [QuantityStepper]. `onTap == null` => vô hiệu.
class QuantityStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const QuantityStepButton({super.key, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border(context)),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled
              ? AppColors.text(context)
              : AppColors.subText(context).withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
