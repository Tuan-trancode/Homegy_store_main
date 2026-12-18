import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/widgets/app_icon_badge.dart';

/// Bottom sheet thông tin chuẩn (tiêu đề + mô tả + nút đóng).
Future<void> showAppInfoBottomSheet({
  required BuildContext context,
  required String title,
  required String description,
  IconData icon = Icons.info_outline_rounded,
  String confirmText = 'Đã hiểu',
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.card(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _AppInfoSheetContent(
      title: title,
      description: description,
      icon: icon,
      confirmText: confirmText,
    ),
  );
}

class _AppInfoSheetContent extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final String confirmText;

  const _AppInfoSheetContent({
    required this.title,
    required this.description,
    required this.icon,
    required this.confirmText,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                AppIconBadge(icon: icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppColors.subText(context),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(confirmText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
