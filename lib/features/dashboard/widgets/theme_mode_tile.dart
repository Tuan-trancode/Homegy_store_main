import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/widgets/app_card.dart';
import 'package:flutter_test_api/core/widgets/app_icon_badge.dart';
import 'package:flutter_test_api/features/dashboard/constants/dashboard_strings.dart';

class ThemeModeTile extends StatelessWidget {
  final bool isDark;
  final ValueChanged<bool> onChanged;

  const ThemeModeTile({
    super.key,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          AppIconBadge(
            icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            size: 20,
            padding: 9,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DashboardStrings.themeTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text(context),
                  ),
                ),
                Text(
                  isDark
                      ? DashboardStrings.themeDark
                      : DashboardStrings.themeLight,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.subText(context),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            key: const ValueKey('theme_mode_switch'),
            value: isDark,
            activeThumbColor: AppColors.primary,
            activeTrackColor: AppColors.primary.withValues(alpha: 0.45),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
