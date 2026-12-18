import 'package:flutter/material.dart';
import 'package:flutter_test_api/features/orders/repositories/order_repository.dart';
import 'package:flutter_test_api/features/orders/screens/orders_view.dart';
import 'package:flutter_test_api/features/orders/viewmodels/order_viewmodel.dart';
import 'package:provider/provider.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          OrderViewModel(repository: context.read<OrderRepository>())
            ..loadOrders(),
      child: const OrdersView(),
    );
  }
}
