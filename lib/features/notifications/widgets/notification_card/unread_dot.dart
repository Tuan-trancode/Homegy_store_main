import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';

/// Chấm tròn đánh dấu thông báo chưa đọc.
class UnreadDot extends StatelessWidget {
  const UnreadDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.only(left: 6),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
    );
  }
}
