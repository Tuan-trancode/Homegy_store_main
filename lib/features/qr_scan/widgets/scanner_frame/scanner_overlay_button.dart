import 'package:flutter/material.dart';

/// Nút tròn mờ đặt chồng lên khung quét (flash, thư viện ảnh...).
class ScannerOverlayButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const ScannerOverlayButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}
