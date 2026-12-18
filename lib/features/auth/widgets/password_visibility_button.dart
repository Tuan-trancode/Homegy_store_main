import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';

/// Nút bật/tắt hiển thị mật khẩu.
class PasswordVisibilityButton extends StatelessWidget {
  final bool obscureText;
  final VoidCallback onToggle;

  const PasswordVisibilityButton({
    super.key,
    required this.obscureText,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onToggle,
      icon: Icon(
        obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        size: 20,
        color: AppColors.subText(context),
      ),
    );
  }
}
