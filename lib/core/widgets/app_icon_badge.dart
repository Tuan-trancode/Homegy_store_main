import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';

/// Ô icon bo góc với nền nhạt theo màu nhấn (dùng trong list/card).
class AppIconBadge extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double size;
  final double padding;

  const AppIconBadge({
    super.key,
    required this.icon,
    this.color,
    this.size = 22,
    this.padding = 10,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.primary;
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color == null
            ? AppColors.infoBackground(context)
            : accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: accent, size: size),
    );
  }
}
