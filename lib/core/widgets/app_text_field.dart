import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/theme/app_text_styles.dart';

/// Ô nhập liệu đơn giản bằng Container (StatelessWidget, logic validate ở ViewModel).
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData icon;
  final String? errorText;
  final bool obscureText;
  final bool enabled;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final Widget? suffixIcon;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hintText,
    required this.icon,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.onChanged,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.fieldLabel.copyWith(
              color: AppColors.subText(context),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasError ? AppColors.error : AppColors.border(context),
              ),
            ),
            child: TextField(
              controller: controller,
              enabled: enabled,
              obscureText: obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              inputFormatters: inputFormatters,
              onChanged: onChanged,
              style: AppTextStyles.fieldValue.copyWith(
                color: AppColors.text(context),
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: AppTextStyles.fieldValue.copyWith(
                  color: AppColors.subText(context),
                  fontWeight: FontWeight.normal,
                ),
                prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
                suffixIcon: suffixIcon,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
              ),
            ),
          ),
          if (hasError)
            Container(
              margin: const EdgeInsets.only(top: 6, left: 4),
              child: Text(
                errorText!,
                style: AppTextStyles.helper.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }
}
