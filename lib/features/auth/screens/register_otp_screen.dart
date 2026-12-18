import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/constants/app_routes.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/theme/app_text_styles.dart';
import 'package:flutter_test_api/core/widgets/app_message_banner.dart';
import 'package:flutter_test_api/core/widgets/app_primary_button.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/viewmodels/register_viewmodel.dart';
import 'package:flutter_test_api/features/auth/widgets/auth_otp_section.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Màn hình Đăng ký - Bước 2: Nhập mã OTP (phải đúng 888888 mới cho qua).
class RegisterOtpScreen extends StatelessWidget {
  const RegisterOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegisterViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(title: const Text(AuthStrings.registerOtpNavTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AuthStrings.registerOtpHeading,
                  style: AppTextStyles.sectionHeading.copyWith(
                    color: AppColors.text(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  vm.otpSubtitleText,
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.subText(context),
                  ),
                ),
                const SizedBox(height: 24),
                AuthOtpSection(
                  controller: vm.otpController,
                  enabled: !vm.isLoading,
                  errorText: vm.otpInlineError,
                  isValid: vm.isOtpValid,
                  resendText: vm.resendButtonText,
                  canResend: vm.canResendOtp,
                  onResend: vm.resendOtp,
                ),
                if (vm.errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: AppMessageBanner(
                      message: vm.errorMessage!,
                      isError: true,
                    ),
                  ),
                const SizedBox(height: 12),
                AppPrimaryButton(
                  label: AuthStrings.registerOtpContinueButton,
                  isLoading: vm.isLoading,
                  onPressed: vm.canContinueOtp
                      ? () {
                          if (vm.verifyOtpStep()) {
                            context.push(AppRoutes.registerProfile);
                          }
                        }
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
