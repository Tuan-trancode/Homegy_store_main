import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/core/widgets/app_message_banner.dart';
import 'package:flutter_test_api/core/widgets/app_primary_button.dart';
import 'package:flutter_test_api/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/viewmodels/forgot_password_viewmodel.dart';
import 'package:flutter_test_api/features/auth/widgets/auth_brand_header.dart';
import 'package:provider/provider.dart';

/// Bước 1 của luồng Quên mật khẩu: Nhập số điện thoại nhận OTP.
class ForgotPhoneStep extends StatelessWidget {
  const ForgotPhoneStep({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ForgotPasswordViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthBrandHeader(
          title: AuthStrings.forgotPhoneTitle,
          subtitle: AuthStrings.forgotPhoneSubtitle,
        ),
        AppTextField(
          controller: vm.phoneController,
          label: AuthStrings.phoneLabel,
          hintText: AuthStrings.phonePlaceholder,
          icon: Icons.phone,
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
        if (vm.errorMessage != null)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            child: AppMessageBanner(message: vm.errorMessage!, isError: true),
          ),
        const SizedBox(height: 8),
        AppPrimaryButton(
          label: AuthStrings.registerSendOtpButton,
          isLoading: vm.isLoading,
          onPressed: vm.sendOtp,
        ),
      ],
    );
  }
}
