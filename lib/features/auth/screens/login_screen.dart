import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/core/constants/app_routes.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/theme/app_text_styles.dart';
import 'package:flutter_test_api/core/widgets/app_message_banner.dart';
import 'package:flutter_test_api/core/widgets/app_primary_button.dart';
import 'package:flutter_test_api/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/viewmodels/forgot_password_viewmodel.dart';
import 'package:flutter_test_api/features/auth/viewmodels/login_viewmodel.dart';
import 'package:flutter_test_api/features/auth/viewmodels/register_viewmodel.dart';
import 'package:flutter_test_api/features/auth/widgets/auth_brand_header.dart';
import 'package:flutter_test_api/features/auth/widgets/auth_redirect_row.dart';
import 'package:flutter_test_api/features/auth/widgets/password_visibility_button.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                const AuthBrandHeader(
                  title: AuthStrings.loginTitle,
                  subtitle: AuthStrings.loginSubtitle,
                ),
                SizedBox(height: 32),
                AppTextField(
                  controller: vm.phoneController,
                  label: AuthStrings.phoneLabel,
                  hintText: AuthStrings.phonePlaceholder,
                  icon: Icons.phone,
                  errorText: vm.phoneError,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  enabled: !vm.isLoading,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                    LengthLimitingTextInputFormatter(12),
                  ],
                  onChanged: vm.onPhoneChanged,
                ),
                AppTextField(
                  controller: vm.passwordController,
                  label: AuthStrings.passwordLabel,
                  hintText: AuthStrings.passwordLoginPlaceholder,
                  icon: Icons.lock_outline,
                  errorText: vm.passwordError,
                  obscureText: vm.obscurePassword,
                  textInputAction: TextInputAction.done,
                  enabled: !vm.isLoading,
                  onChanged: vm.onPasswordChanged,
                  suffixIcon: PasswordVisibilityButton(
                    obscureText: vm.obscurePassword,
                    onToggle: vm.togglePasswordVisibility,
                  ),
                ),
                Container(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: vm.isLoading
                        ? null
                        : () {
                            vm.clearMessages();
                            context.read<ForgotPasswordViewModel>().reset();
                            context.push(AppRoutes.forgotPassword);
                          },
                    child: Text(
                      AuthStrings.loginForgotPasswordLink,
                      style: AppTextStyles.buttonLink.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                if (vm.errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: AppMessageBanner(
                      message: vm.errorMessage!,
                      isError: true,
                    ),
                  ),
                if (vm.successMessage != null && vm.errorMessage == null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: AppMessageBanner(
                      message: vm.successMessage!,
                      isError: false,
                    ),
                  ),
                const SizedBox(height: 8),
                AppPrimaryButton(
                  label: AuthStrings.loginSubmitButton,
                  isLoading: vm.isLoading,
                  onPressed: () async {
                    final success = await vm.login();
                    if (success && context.mounted) {
                      context.go(AppRoutes.home);
                    }
                  },
                ),
                AuthRedirectRow(
                  prompt: AuthStrings.loginNoAccountPrompt,
                  actionLabel: AuthStrings.loginGoToRegisterLink,
                  onPressed: vm.isLoading
                      ? null
                      : () {
                          vm.clearMessages();
                          context.read<RegisterViewModel>().reset();
                          context.push(AppRoutes.registerPhone);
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
