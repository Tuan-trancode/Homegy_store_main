import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/utils/currency_formatter.dart';
import 'package:flutter_test_api/core/utils/date_time_formatter.dart';
import 'package:flutter_test_api/core/widgets/app_card.dart';
import 'package:flutter_test_api/features/orders/constants/order_strings.dart';
import 'package:flutter_test_api/features/orders/models/order_model.dart';
import 'package:flutter_test_api/features/orders/widgets/order_status_badge.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const OrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order.code,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text(context),
                ),
              ),
              OrderStatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${order.itemCount} sản phẩm • ${order.itemSummary}',
            style: TextStyle(fontSize: 13, color: AppColors.subText(context)),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${OrderStrings.orderDate}: '
                '${DateTimeFormatter.date(order.createdAt)}',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.subText(context),
                ),
              ),
              Text(
                CurrencyFormatter.vnd(order.totalAmount),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
