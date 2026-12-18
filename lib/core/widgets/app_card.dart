import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';

/// Card nền chuẩn của app (bo góc + viền), hỗ trợ ripple khi có [onTap].
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? borderColor;
  final double radius;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.onTap,
    this.borderColor,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor ?? AppColors.border(context)),
    );

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Material(
        color: AppColors.card(context),
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
