import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/account.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/ui/core/themes/app_theme.dart';

enum StatusTone {
  neutral,
  success,
  warning,
  error;

  Color of(BuildContext context) {
    final theme = Theme.of(context);
    return switch (this) {
      .neutral => theme.colorScheme.onSurfaceVariant,
      .success => theme.extension<StatusColors>()!.success,
      .warning => theme.extension<StatusColors>()!.warning,
      .error => theme.colorScheme.error,
    };
  }

  Color tint(BuildContext context) {
    final theme = Theme.of(context);
    return switch (this) {
      .neutral => theme.colorScheme.surfaceContainer,
      .success => theme.extension<StatusColors>()!.successTint,
      .warning => theme.extension<StatusColors>()!.warningTint,
      .error => theme.extension<StatusColors>()!.errorTint,
    };
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.tone});

  StatusChip.organization(OrgStatus status, {Key? key})
    : this(
        key: key,
        label: switch (status) {
          .active => 'Đang hoạt động',
          .suspended => 'Tạm ngưng',
          .terminated => 'Đã chấm dứt',
        },
        tone: switch (status) {
          .active => .success,
          .suspended => .warning,
          .terminated => .error,
        },
      );

  StatusChip.account(AccountStatus status, {Key? key})
    : this(
        key: key,
        label: switch (status) {
          .invited => 'Chờ nhận lời mời',
          .active => 'Đang làm việc',
          .disabled => 'Đã vô hiệu hóa',
        },
        tone: switch (status) {
          .invited => .warning,
          .active => .success,
          .disabled => .neutral,
        },
      );

  StatusChip.application(ApplicationStatus status, {Key? key})
    : this(
        key: key,
        label: switch (status) {
          .pending => 'Chờ duyệt',
          .approved => 'Đã duyệt',
          .rejected => 'Bị từ chối',
          .cancelled => 'Đã hủy',
        },
        tone: switch (status) {
          .pending => .warning,
          .approved => .success,
          .rejected => .error,
          .cancelled => .neutral,
        },
      );

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    heightFactor: 1,
    child: Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const .symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: tone.tint(context),
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: tone.of(context)),
      ),
    ),
  );
}
