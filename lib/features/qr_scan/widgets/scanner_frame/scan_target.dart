import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/features/qr_scan/constants/qr_scan_strings.dart';

/// Ô ngắm QR ở giữa khung quét + dòng hướng dẫn.
class ScanTarget extends StatelessWidget {
  const ScanTarget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary, width: 2),
          ),
          child: const Icon(
            Icons.qr_code_2_rounded,
            size: 82,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          QrScanStrings.scannerHint,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
