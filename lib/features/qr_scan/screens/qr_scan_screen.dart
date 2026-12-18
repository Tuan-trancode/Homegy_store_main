import 'package:flutter/material.dart';
import 'package:flutter_test_api/features/qr_scan/repositories/qr_scan_repository.dart';
import 'package:flutter_test_api/features/qr_scan/screens/qr_scan_view.dart';
import 'package:flutter_test_api/features/qr_scan/viewmodels/qr_scan_viewmodel.dart';
import 'package:provider/provider.dart';

class QrScanScreen extends StatelessWidget {
  const QrScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          QrScanViewModel(repository: context.read<QrScanRepository>())
            ..loadRecentScans(),
      child: const QrScanView(),
    );
  }
}
