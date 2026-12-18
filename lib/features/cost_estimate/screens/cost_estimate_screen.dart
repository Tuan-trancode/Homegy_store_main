import 'package:flutter/material.dart';
import 'package:flutter_test_api/features/cost_estimate/repositories/cost_estimate_repository.dart';
import 'package:flutter_test_api/features/cost_estimate/screens/cost_estimate_view.dart';
import 'package:flutter_test_api/features/cost_estimate/viewmodels/cost_estimate_viewmodel.dart';
import 'package:provider/provider.dart';

class CostEstimateScreen extends StatelessWidget {
  const CostEstimateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CostEstimateViewModel(
        repository: context.read<CostEstimateRepository>(),
      )..loadEstimate(),
      child: const CostEstimateView(),
    );
  }
}
