import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';

/// Banner nhỏ đánh dấu khu vực đang dùng dữ liệu mẫu (chưa kết nối API).
///
/// Gỡ bỏ khỏi các màn hình khi đã nối API thật.
class AppPlaceholderBanner extends StatelessWidget {
  final String message;

  const AppPlaceholderBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.infoBackground(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.layers_outlined, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.text(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
