import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';

/// Nền thanh footer (màu card + viền trên + đổ bóng).
class BottomNavBackground extends StatelessWidget {
  final double height;
  final double bottomInset;
  final Widget child;

  const BottomNavBackground({
    super.key,
    required this.height,
    required this.bottomInset,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        border: Border(top: BorderSide(color: AppColors.border(context))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: AppColors.isDark(context) ? 0.28 : 0.06,
            ),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: child,
    );
  }
}
