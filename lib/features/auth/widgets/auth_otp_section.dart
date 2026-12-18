import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/theme/app_text_styles.dart';
import 'package:flutter_test_api/core/widgets/app_otp_input.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/utils/otp_field_controller.dart';

/// Khối nhập OTP 6 số, trạng thái hợp lệ và nút gửi lại mã.
class AuthOtpSection extends StatelessWidget {
  final OtpFieldController controller;
  final bool enabled;
  final String? errorText;
  final bool isValid;
  final String resendText;
  final bool canResend;
  final VoidCallback onResend;

  const AuthOtpSection({
    super.key,
    required this.controller,
    required this.enabled,
    required this.errorText,
    required this.isValid,
    required this.resendText,
    required this.canResend,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppOtpInput(
            controller: controller,
            enabled: enabled,
            hasError: errorText != null,
            isValid: isValid,
          ),
          const SizedBox(height: 8),
          if (errorText != null)
            Text(
              errorText!,
              style: AppTextStyles.helper.copyWith(color: AppColors.error),
            )
          else if (isValid)
            Row(
              children: [
                const Icon(Icons.verified, size: 16, color: AppColors.success),
                const SizedBox(width: 6),
                Text(
                  AuthStrings.otpValidHint,
                  style: AppTextStyles.helper.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          Container(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: canResend ? onResend : null,
              child: Text(
                resendText,
                style: AppTextStyles.buttonLink.copyWith(
                  color: canResend
                      ? AppColors.primary
                      : AppColors.subText(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
