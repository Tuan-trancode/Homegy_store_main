import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/constants/common_strings.dart';

Future<void> showAppMessageDialog({
  required BuildContext context,
  required String title,
  required String message,
  String buttonText = CommonStrings.close,
  VoidCallback? onConfirm,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              if (onConfirm != null) {
                onConfirm();
              }
            },
            child: Text(buttonText),
          ),
        ],
      );
    },
  );
}

Future<bool?> showAppConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmText,
  String cancelText = CommonStrings.cancel,
  bool isDestructive = false,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: isDestructive
                ? TextButton.styleFrom(foregroundColor: Colors.red)
                : null,
            child: Text(confirmText),
          ),
        ],
      );
    },
  );
}
