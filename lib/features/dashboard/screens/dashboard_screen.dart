import 'package:flutter/material.dart';
import 'package:flutter_test_api/features/dashboard/repositories/dashboard_repository.dart';
import 'package:flutter_test_api/features/dashboard/screens/dashboard_view.dart';
import 'package:flutter_test_api/features/dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          DashboardViewModel(repository: context.read<DashboardRepository>())
            ..loadSummary(),
      child: const DashboardView(),
    );
  }
}
