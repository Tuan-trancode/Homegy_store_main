import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/theme/app_colors.dart';
import 'package:flutter_test_api/core/widgets/async_body/app_state_message.dart';

/// Bọc nội dung một trang theo 4 trạng thái: loading / lỗi / rỗng / có dữ liệu.
///
/// Giúp các màn hình feature không phải lặp lại logic hiển thị trạng thái.
class AppAsyncBody extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final bool isEmpty;
  final String emptyMessage;
  final VoidCallback? onRetry;
  final WidgetBuilder builder;

  const AppAsyncBody({
    super.key,
    required this.isLoading,
    required this.builder,
    this.errorMessage,
    this.isEmpty = false,
    this.emptyMessage = 'Chưa có dữ liệu',
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (errorMessage != null && isEmpty) {
      return AppStateMessage(
        icon: Icons.cloud_off_rounded,
        message: errorMessage!,
        actionLabel: onRetry == null ? null : 'Thử lại',
        onAction: onRetry,
      );
    }

    if (isEmpty) {
      return AppStateMessage(icon: Icons.inbox_outlined, message: emptyMessage);
    }

    return builder(context);
  }
}
