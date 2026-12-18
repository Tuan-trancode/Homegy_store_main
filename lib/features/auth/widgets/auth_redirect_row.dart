import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/theme/app_text_styles.dart';

/// Dòng chuyển hướng cuối màn hình.
class AuthRedirectRow extends StatelessWidget {
  final String prompt;
  final String actionLabel;
  final VoidCallback? onPressed;

  const AuthRedirectRow({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              prompt,
              style: AppTextStyles.subtitle.copyWith(
                color: AppColors.subText(context),
              ),
            ),
          ),
          TextButton(
            onPressed: onPressed,
            child: Text(
              actionLabel,
              style: AppTextStyles.buttonLink.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
