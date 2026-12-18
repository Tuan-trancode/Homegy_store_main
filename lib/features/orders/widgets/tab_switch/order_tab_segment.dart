import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';

/// Một nút trong segmented control của màn Đơn hàng.
class OrderTabSegment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const OrderTabSegment({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.subText(context),
          ),
        ),
      ),
    );
  }
}
