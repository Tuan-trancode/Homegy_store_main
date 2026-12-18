import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/core/constants/app_routes.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/widgets/app_message_banner.dart';
import 'package:flutter_test_api/core/widgets/app_primary_button.dart';
import 'package:flutter_test_api/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/viewmodels/register_viewmodel.dart';
import 'package:flutter_test_api/features/auth/widgets/auth_brand_header.dart';
import 'package:flutter_test_api/features/auth/widgets/auth_redirect_row.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class RegisterPhoneScreen extends StatelessWidget {
  const RegisterPhoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegisterViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(title: const Text(AuthStrings.registerNavTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 40),
                const AuthBrandHeader(
                  title: AuthStrings.registerPhoneTitle,
                  subtitle: AuthStrings.registerPhoneSubtitle,
                ),
                SizedBox(height: 16),
                AppTextField(
                  controller: vm.phoneController,
                  label: AuthStrings.mobilePhoneLabel,
                  hintText: AuthStrings.mobilePhonePlaceholder,
                  icon: Icons.phone_android,
                  errorText: vm.phoneError,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  enabled: !vm.isLoading,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                    LengthLimitingTextInputFormatter(12),
                  ],
                  onChanged: vm.onPhoneChanged,
                ),
                /* Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.infoBackground(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AuthStrings.registerDevOtpNotice,
                          style: AppTextStyles.helper.copyWith(
                            color: AppColors.text(context),
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),*/
                if (vm.errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: AppMessageBanner(
                      message: vm.errorMessage!,
                      isError: true,
                    ),
                  ),
                SizedBox(height: 80),
                AppPrimaryButton(
                  label: AuthStrings.registerSendOtpButton,
                  isLoading: vm.isLoading,
                  onPressed: () async {
                    final success = await vm.sendOtp();
                    if (success && context.mounted) {
                      context.push(AppRoutes.registerOtp);
                    }
                  },
                ),
                AuthRedirectRow(
                  prompt: AuthStrings.registerHasAccountPrompt,
                  actionLabel: AuthStrings.registerGoToLoginLink,
                  onPressed: vm.isLoading
                      ? null
                      : () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.login);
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
