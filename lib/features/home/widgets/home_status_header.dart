import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/theme/app_text_styles.dart';
import 'package:flutter_test_api/features/home/constants/home_strings.dart';

/// Card hiển thị trạng thái đăng nhập thành công trên màn hình Home.
class HomeStatusHeader extends StatelessWidget {
  final String phoneText;

  const HomeStatusHeader({super.key, required this.phoneText});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.successBackground(context),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified,
              color: AppColors.success,
              size: 30,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            HomeStrings.loginSuccessTitle,
            style: AppTextStyles.cardTitle.copyWith(
              color: AppColors.text(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            phoneText,
            style: AppTextStyles.subtitle.copyWith(
              color: AppColors.subText(context),
            ),
          ),
        ],
      ),
    );
  }
}
