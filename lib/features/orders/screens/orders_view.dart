import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/constants/common_strings.dart';
import 'package:flutter_test_api/core/utils/currency_formatter.dart';
import 'package:flutter_test_api/core/utils/date_time_formatter.dart';
import 'package:flutter_test_api/core/widgets/app_info_bottom_sheet.dart';
import 'package:flutter_test_api/core/widgets/app_placeholder_banner.dart';
import 'package:flutter_test_api/core/widgets/async_body/app_async_body.dart';
import 'package:flutter_test_api/features/orders/constants/order_strings.dart';
import 'package:flutter_test_api/features/orders/models/order_model.dart';
import 'package:flutter_test_api/features/orders/models/order_tab.dart';
import 'package:flutter_test_api/features/orders/viewmodels/order_viewmodel.dart';
import 'package:flutter_test_api/features/orders/widgets/order_card.dart';
import 'package:flutter_test_api/features/orders/widgets/tab_switch/order_tab_switch.dart';
import 'package:provider/provider.dart';

/// UI của màn hình — chỉ đọc state từ ViewModel đã được cung cấp bởi Screen.
class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrderViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(OrderStrings.title),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: vm.loadOrders,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const AppPlaceholderBanner(message: OrderStrings.placeholder),
            const SizedBox(height: 12),
            OrderTabSwitch(selected: vm.selectedTab, onChanged: vm.selectTab),
            const SizedBox(height: 14),
            AppAsyncBody(
              isLoading: vm.isLoading,
              errorMessage: vm.errorMessage,
              isEmpty: vm.isEmpty,
              emptyMessage: vm.selectedTab == OrderTab.current
                  ? OrderStrings.emptyCurrent
                  : OrderStrings.emptyHistory,
              onRetry: vm.loadOrders,
              builder: (_) => Column(
                children: [
                  for (final order in vm.visibleOrders)
                    OrderCard(
                      key: ValueKey(order.code),
                      order: order,
                      onTap: () => _openDetail(context, order),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, OrderModel order) {
    showAppInfoBottomSheet(
      context: context,
      title: '${OrderStrings.detailTitle} ${order.code}',
      description:
          '${OrderStrings.status}: ${order.status.label}\n'
          '${OrderStrings.orderDate}: ${DateTimeFormatter.date(order.createdAt)}\n'
          '${order.itemCount} sản phẩm • ${order.itemSummary}\n'
          '${OrderStrings.total}: ${CurrencyFormatter.vnd(order.totalAmount)}\n\n'
          '${CommonStrings.detailsPendingApi}',
      icon: Icons.receipt_long_rounded,
    );
  }
}
