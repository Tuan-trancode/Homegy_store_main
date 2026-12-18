import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/widgets/app_info_bottom_sheet.dart';
import 'package:flutter_test_api/core/widgets/app_placeholder_banner.dart';
import 'package:flutter_test_api/core/widgets/app_section_title.dart';
import 'package:flutter_test_api/core/widgets/async_body/app_async_body.dart';
import 'package:flutter_test_api/features/cost_estimate/constants/cost_estimate_strings.dart';
import 'package:flutter_test_api/features/cost_estimate/viewmodels/cost_estimate_viewmodel.dart';
import 'package:flutter_test_api/features/cost_estimate/widgets/estimate_checkout_bar.dart';
import 'package:flutter_test_api/features/cost_estimate/widgets/estimate_product_tile.dart';
import 'package:flutter_test_api/features/cost_estimate/widgets/summary_card/estimate_summary_card.dart';
import 'package:provider/provider.dart';

/// UI của màn hình — chỉ đọc state từ ViewModel đã được cung cấp bởi Screen.
class CostEstimateView extends StatelessWidget {
  const CostEstimateView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CostEstimateViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(CostEstimateStrings.title),
        automaticallyImplyLeading: false,
      ),
      body: AppAsyncBody(
        isLoading: vm.isLoading,
        errorMessage: vm.errorMessage,
        isEmpty: vm.isEmpty,
        emptyMessage: CostEstimateStrings.empty,
        onRetry: vm.loadEstimate,
        builder: (_) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const AppPlaceholderBanner(
              message: CostEstimateStrings.placeholder,
            ),
            const SizedBox(height: 12),
            EstimateSummaryCard(
              totalQuantity: vm.totalQuantity,
              subtotal: vm.subtotal,
              discountAmount: vm.discountAmount,
              discountRate: vm.discountRate,
              totalAmount: vm.totalAmount,
            ),
            const SizedBox(height: 16),
            const AppSectionTitle(CostEstimateStrings.productListTitle),
            for (final product in vm.products)
              EstimateProductTile(
                key: ValueKey(product.id),
                product: product,
                onIncrease: () => vm.increase(product.id),
                onDecrease: () => vm.decrease(product.id),
              ),
          ],
        ),
      ),
      bottomNavigationBar: vm.isEmpty
          ? null
          : EstimateCheckoutBar(
              totalAmount: vm.totalAmount,
              enabled: vm.canSubmit,
              isSubmitting: vm.isSubmitting,
              onSubmit: () => _submit(context),
            ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final orderCode = await context.read<CostEstimateViewModel>().submit();
    if (orderCode == null || !context.mounted) return;

    await showAppInfoBottomSheet(
      context: context,
      title: '${CostEstimateStrings.submitSuccessTitle} $orderCode',
      description: CostEstimateStrings.submitSuccessMessage,
      icon: Icons.shopping_cart_checkout_rounded,
    );
  }
}
