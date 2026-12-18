import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/features/cost_estimate/widgets/quantity_stepper/quantity_step_button.dart';

/// Bộ tăng/giảm số lượng gọn nhẹ.
class QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;

  const QuantityStepper({
    super.key,
    required this.value,
    this.onIncrease,
    this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        QuantityStepButton(
          icon: Icons.remove,
          onTap: value > 0 ? onDecrease : null,
        ),
        SizedBox(
          width: 30,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.text(context),
            ),
          ),
        ),
        QuantityStepButton(icon: Icons.add, onTap: onIncrease),
      ],
    );
  }
}
