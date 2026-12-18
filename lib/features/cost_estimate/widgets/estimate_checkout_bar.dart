import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/utils/currency_formatter.dart';
import 'package:flutter_test_api/features/cost_estimate/constants/cost_estimate_strings.dart';

/// Thanh hành động cố định đáy trang để gửi đơn dự kiến.
class EstimateCheckoutBar extends StatelessWidget {
  final int totalAmount;
  final bool enabled;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const EstimateCheckoutBar({
    super.key,
    required this.totalAmount,
    required this.enabled,
    required this.isSubmitting,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        border: Border(top: BorderSide(color: AppColors.border(context))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton.icon(
          onPressed: enabled ? onSubmit : null,
          icon: isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.send_rounded, size: 18),
          label: Text(
            '${CostEstimateStrings.submitButton} '
            '(${CurrencyFormatter.vnd(totalAmount)})',
          ),
        ),
      ),
    );
  }
}
