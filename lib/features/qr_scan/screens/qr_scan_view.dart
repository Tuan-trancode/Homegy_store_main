import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/widgets/app_info_bottom_sheet.dart';
import 'package:flutter_test_api/core/widgets/app_message_banner.dart';
import 'package:flutter_test_api/core/widgets/app_placeholder_banner.dart';
import 'package:flutter_test_api/core/widgets/app_section_title.dart';
import 'package:flutter_test_api/core/widgets/async_body/app_async_body.dart';
import 'package:flutter_test_api/features/qr_scan/constants/qr_scan_strings.dart';
import 'package:flutter_test_api/features/qr_scan/viewmodels/qr_scan_viewmodel.dart';
import 'package:flutter_test_api/features/qr_scan/widgets/manual_serial_input.dart';
import 'package:flutter_test_api/features/qr_scan/widgets/scanned_product_tile.dart';
import 'package:flutter_test_api/features/qr_scan/widgets/scanner_frame/qr_scanner_frame.dart';
import 'package:provider/provider.dart';

/// UI của màn hình — chỉ đọc state từ ViewModel đã được cung cấp bởi Screen.
class QrScanView extends StatelessWidget {
  const QrScanView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QrScanViewModel>();
    final message = vm.errorMessage ?? vm.successMessage;

    return Scaffold(
      appBar: AppBar(
        title: const Text(QrScanStrings.title),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const AppPlaceholderBanner(message: QrScanStrings.placeholder),
          const SizedBox(height: 14),
          QrScannerFrame(
            onScanAreaTap: () => _showInfo(
              context,
              QrScanStrings.cameraSheetTitle,
              QrScanStrings.cameraSheetMessage,
              Icons.qr_code_scanner_rounded,
            ),
            onFlashTap: () => _showInfo(
              context,
              QrScanStrings.flashSheetTitle,
              QrScanStrings.flashSheetMessage,
              Icons.flashlight_on_outlined,
            ),
            onGalleryTap: () => _showInfo(
              context,
              QrScanStrings.gallerySheetTitle,
              QrScanStrings.gallerySheetMessage,
              Icons.photo_library_outlined,
            ),
          ),
          const SizedBox(height: 16),
          ManualSerialInput(
            isSubmitting: vm.isSubmitting,
            onSubmit: vm.submitSerial,
          ),
          if (message != null) ...[
            const SizedBox(height: 12),
            AppMessageBanner(
              message: message,
              isError: vm.errorMessage != null,
            ),
          ],
          const SizedBox(height: 16),
          const AppSectionTitle(QrScanStrings.recentTitle),
          AppAsyncBody(
            isLoading: vm.isLoading,
            isEmpty: vm.recentScans.isEmpty,
            emptyMessage: QrScanStrings.recentEmpty,
            builder: (_) => Column(
              children: [
                for (final product in vm.recentScans)
                  ScannedProductTile(key: ObjectKey(product), product: product),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showInfo(
    BuildContext context,
    String title,
    String description,
    IconData icon,
  ) {
    showAppInfoBottomSheet(
      context: context,
      title: title,
      description: description,
      icon: icon,
    );
  }
}
