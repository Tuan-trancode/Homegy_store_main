import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/features/home/models/home_tab.dart';

/// Nút tròn nổi ở giữa footer (Quét QR).
class BottomNavCenterButton extends StatelessWidget {
  final HomeTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  const BottomNavCenterButton({
    super.key,
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  static const Color _gradientStart = Color(0xFFFFAB40);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_gradientStart, AppColors.primary],
              ),
              border: Border.all(
                color: isSelected
                    ? AppColors.text(context)
                    : AppColors.card(context),
                width: isSelected ? 2.5 : 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(tab.icon, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 2),
          Text(
            tab.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? AppColors.primary
                  : AppColors.subText(context),
            ),
          ),
        ],
      ),
    );
  }
}
