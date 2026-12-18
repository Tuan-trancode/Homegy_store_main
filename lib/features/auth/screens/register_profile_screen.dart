import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/constants/app_routes.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/theme/app_text_styles.dart';
import 'package:flutter_test_api/core/widgets/app_dialog.dart';
import 'package:flutter_test_api/core/widgets/app_message_banner.dart';
import 'package:flutter_test_api/core/widgets/app_primary_button.dart';
import 'package:flutter_test_api/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/viewmodels/register_viewmodel.dart';
import 'package:flutter_test_api/features/auth/widgets/password_visibility_button.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Màn hình Đăng ký - Bước 3: Nhập Họ tên & Mật khẩu sau khi OTP hợp lệ.
class RegisterProfileScreen extends StatelessWidget {
  const RegisterProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegisterViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(title: const Text(AuthStrings.registerProfileNavTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AuthStrings.registerProfileHeading,
                  style: AppTextStyles.sectionHeading.copyWith(
                    color: AppColors.text(context),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AuthStrings.registerProfileSubtitle,
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.subText(context),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: AppColors.successBackground(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.success),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified,
                        size: 18,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          vm.verifiedPhoneText,
                          style: AppTextStyles.helper.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AppTextField(
                  controller: vm.fullNameController,
                  label: AuthStrings.fullNameLabel,
                  hintText: AuthStrings.fullNamePlaceholder,
                  icon: Icons.person_outline,
                  errorText: vm.fullNameError,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  enabled: !vm.isLoading,
                  onChanged: vm.onFullNameChanged,
                ),
                AppTextField(
                  controller: vm.passwordController,
                  label: AuthStrings.passwordLengthLabel,
                  hintText: AuthStrings.passwordRegisterPlaceholder,
                  icon: Icons.lock_outline,
                  errorText: vm.passwordError,
                  obscureText: vm.obscurePassword,
                  textInputAction: TextInputAction.next,
                  enabled: !vm.isLoading,
                  onChanged: vm.onPasswordChanged,
                  suffixIcon: PasswordVisibilityButton(
                    obscureText: vm.obscurePassword,
                    onToggle: vm.togglePasswordVisibility,
                  ),
                ),
                AppTextField(
                  controller: vm.confirmPasswordController,
                  label: AuthStrings.confirmPasswordLabel,
                  hintText: AuthStrings.confirmPasswordPlaceholder,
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
                    child: AppMessageBanner(
                      message: vm.errorMessage!,
                      isError: true,
                    ),
                  ),
                const SizedBox(height: 8),
                AppPrimaryButton(
                  label: AuthStrings.registerSubmitButton,
                  isLoading: vm.isLoading,
                  onPressed: () async {
                    final success = await vm.submitProfile();
                    if (success && context.mounted) {
                      await showAppMessageDialog(
                        context: context,
                        title: AuthStrings.registerSuccessDialogTitle,
                        message: vm.successMessage ?? '',
                        buttonText: AuthStrings.registerSuccessDialogAction,
                        onConfirm: () {
                          vm.reset();
                          context.go(AppRoutes.login);
                        },
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
