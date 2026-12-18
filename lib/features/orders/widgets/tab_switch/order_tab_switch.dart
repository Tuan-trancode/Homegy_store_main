import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/features/orders/constants/order_strings.dart';
import 'package:flutter_test_api/features/orders/models/order_tab.dart';
import 'package:flutter_test_api/features/orders/widgets/tab_switch/order_tab_segment.dart';

/// Segmented control chuyển giữa "Tình trạng đơn" và "Lịch sử đã đặt".
class OrderTabSwitch extends StatelessWidget {
  final OrderTab selected;
  final ValueChanged<OrderTab> onChanged;

  const OrderTabSwitch({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OrderTabSegment(
              label: OrderStrings.tabCurrent,
              selected: selected == OrderTab.current,
              onTap: () => onChanged(OrderTab.current),
            ),
          ),
          Expanded(
            child: OrderTabSegment(
              label: OrderStrings.tabHistory,
              selected: selected == OrderTab.history,
              onTap: () => onChanged(OrderTab.history),
            ),
          ),
        ],
      ),
    );
  }
}
