import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/features/auth/constants/auth_strings.dart';
import 'package:flutter_test_api/features/auth/viewmodels/forgot_password_viewmodel.dart';
import 'package:flutter_test_api/features/auth/widgets/forgot_phone_step.dart';
import 'package:flutter_test_api/features/auth/widgets/forgot_reset_step.dart';
import 'package:provider/provider.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isOtpSent = context.select<ForgotPasswordViewModel, bool>(
      (vm) => vm.isOtpSent,
    );

    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(title: const Text(AuthStrings.forgotNavTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: isOtpSent
                ? const ForgotResetStep()
                : const ForgotPhoneStep(),
          ),
        ),
      ),
    );
  }
}
