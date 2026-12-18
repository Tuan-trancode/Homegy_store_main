import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/features/home/constants/home_strings.dart';
import 'package:flutter_test_api/features/home/widgets/session_card/session_info_row.dart';

/// Card hiển thị thông tin phiên và accessToken từ ViewModel.
class HomeSessionCard extends StatelessWidget {
  final String statusText;
  final bool hasToken;
  final String maskedToken;

  const HomeSessionCard({
    super.key,
    required this.statusText,
    required this.hasToken,
    required this.maskedToken,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        children: [
          SessionInfoRow(
            label: HomeStrings.sessionStatusLabel,
            value: statusText,
            valueColor: hasToken ? AppColors.success : AppColors.error,
          ),
          Divider(height: 20, color: AppColors.border(context)),
          SessionInfoRow(
            label: HomeStrings.accessTokenLabel,
            value: maskedToken,
          ),
        ],
      ),
    );
  }
}
