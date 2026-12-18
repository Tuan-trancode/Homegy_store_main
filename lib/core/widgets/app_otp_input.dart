import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/theme/app_text_styles.dart';
import 'package:flutter_test_api/features/auth/utils/otp_field_controller.dart';

/// Ô nhập mã OTP 6 chữ số dạng StatelessWidget, toàn bộ state do ViewModel giữ qua [OtpFieldController].
class AppOtpInput extends StatelessWidget {
  final OtpFieldController controller;
  final bool enabled;
  final bool hasError;
  final bool isValid;

  const AppOtpInput({
    super.key,
    required this.controller,
    this.enabled = true,
    this.hasError = false,
    this.isValid = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(OtpFieldController.length, (index) {
        final hasDigit = controller.controllers[index].text.isNotEmpty;
        final Color borderColor;
        if (hasError) {
          borderColor = AppColors.error;
        } else if (isValid) {
          borderColor = AppColors.success;
        } else if (hasDigit) {
          borderColor = AppColors.primary;
        } else {
          borderColor = AppColors.border(context);
        }

        return Expanded(
          child: Container(
            height: 52,
            margin: EdgeInsets.only(
              left: index == 0 ? 0 : 4,
              right: index == OtpFieldController.length - 1 ? 0 : 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.card(context),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            alignment: Alignment.center,
            child: KeyboardListener(
              focusNode: controller.listenerFocusNodes[index],
              onKeyEvent: (event) => controller.handleKeyEvent(index, event),
              child: TextField(
                key: ValueKey('otp_box_$index'),
                controller: controller.controllers[index],
                focusNode: controller.focusNodes[index],
                enabled: enabled,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: AppTextStyles.otpDigit.copyWith(
                  color: AppColors.text(context),
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) =>
                    controller.handleTextChanged(index, value),
              ),
            ),
          ),
        );
      }),
    );
  }
}
