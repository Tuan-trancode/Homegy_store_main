import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/features/qr_scan/widgets/scanner_frame/scan_target.dart';
import 'package:flutter_test_api/features/qr_scan/widgets/scanner_frame/scanner_overlay_button.dart';

/// Khung camera quét QR (placeholder — sẽ thay bằng camera preview thật).
class QrScannerFrame extends StatelessWidget {
  final VoidCallback onScanAreaTap;
  final VoidCallback onFlashTap;
  final VoidCallback onGalleryTap;

  const QrScannerFrame({
    super.key,
    required this.onScanAreaTap,
    required this.onFlashTap,
    required this.onGalleryTap,
  });

  static const Color _scannerBackground = Color(0xFF171A21);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onScanAreaTap,
      child: Container(
        height: 230,
        decoration: BoxDecoration(
          color: _scannerBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const ScanTarget(),
            Positioned(
              bottom: 12,
              right: 12,
              child: Row(
                children: [
                  ScannerOverlayButton(
                    icon: Icons.flashlight_on_outlined,
                    onTap: onFlashTap,
                  ),
                  const SizedBox(width: 8),
                  ScannerOverlayButton(
                    icon: Icons.photo_library_outlined,
                    onTap: onGalleryTap,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
