import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/constants/app_routes.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/theme/app_text_styles.dart';
import 'package:flutter_test_api/core/widgets/app_dialog.dart';
import 'package:flutter_test_api/core/widgets/app_message_banner.dart';
import 'package:flutter_test_api/core/widgets/app_primary_button.dart';
import 'package:flutter_test_api/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/viewmodels/forgot_password_viewmodel.dart';
import 'package:flutter_test_api/features/auth/widgets/auth_otp_section.dart';
import 'package:flutter_test_api/features/auth/widgets/password_visibility_button.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Bước 2 của luồng Quên mật khẩu: Nhập OTP và đặt mật khẩu mới.
class ForgotResetStep extends StatelessWidget {
  const ForgotResetStep({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ForgotPasswordViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AuthStrings.forgotResetHeading,
          style: AppTextStyles.sectionHeading.copyWith(
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          vm.resetSubtitleText,
          style: AppTextStyles.subtitle.copyWith(
            color: AppColors.subText(context),
          ),
        ),
        const SizedBox(height: 18),
        AuthOtpSection(
          controller: vm.otpController,
          enabled: !vm.isLoading,
          errorText: vm.otpInlineError,
          isValid: vm.isOtpValid,
          resendText: vm.resendButtonText,
          canResend: vm.canResendOtp,
          onResend: vm.resendOtp,
        ),
        AppTextField(
          controller: vm.newPasswordController,
          label: AuthStrings.newPasswordLabel,
          hintText: AuthStrings.newPasswordPlaceholder,
          icon: Icons.lock_outline,
          errorText: vm.newPasswordError,
          obscureText: vm.obscurePassword,
          textInputAction: TextInputAction.next,
          enabled: !vm.isLoading,
          onChanged: vm.onNewPasswordChanged,
          suffixIcon: PasswordVisibilityButton(
            obscureText: vm.obscurePassword,
            onToggle: vm.togglePasswordVisibility,
          ),
        ),
        AppTextField(
          controller: vm.confirmPasswordController,
          label: AuthStrings.confirmNewPasswordLabel,
          hintText: AuthStrings.confirmNewPasswordPlaceholder,
          icon: Icons.lock_reset,
          errorText: vm.confirmPasswordError,
          obscureText: vm.obscureConfirmPassword,
          textInputAction: TextInputAction.done,
          enabled: !vm.isLoading,
          onChanged: vm.onConfirmPasswordChanged,
          suffixIcon: PasswordVisibilityButton(
            obscureText: vm.obscureConfirmPassword,
            onToggle: vm.toggleConfirmPasswordVisibility,
          ),
        ),
        if (vm.errorMessage != null)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            child: AppMessageBanner(message: vm.errorMessage!, isError: true),
          ),
        const SizedBox(height: 8),
        AppPrimaryButton(
          label: AuthStrings.forgotSubmitButton,
          isLoading: vm.isLoading,
          onPressed: vm.canSubmitReset
              ? () async {
                  final success = await vm.resetPassword();
                  if (success && context.mounted) {
                    await showAppMessageDialog(
                      context: context,
                      title: AuthStrings.forgotSuccessDialogTitle,
                      message: vm.successMessage ?? '',
                      buttonText: AuthStrings.forgotSuccessDialogAction,
                      onConfirm: () {
                        vm.reset();
                        context.go(AppRoutes.login);
                      },
                    );
                  }
                }
              : null,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: vm.isLoading ? null : vm.backToPhoneStep,
          child: Text(
            AuthStrings.forgotChangePhoneButton,
            style: AppTextStyles.buttonLink.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}
