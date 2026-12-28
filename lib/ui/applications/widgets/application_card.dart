import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/ui/applications/widgets/detail_line.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/message_banner.dart';
import 'package:flutter_test_api/ui/core/widgets/org_type_label.dart';
import 'package:flutter_test_api/ui/core/widgets/status_chip.dart';
import 'package:flutter_test_api/utils/formatters.dart';

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({super.key, required this.application, this.action});

  final PartnerApplication application;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      child: AppCard(
        margin: const .symmetric(horizontal: 20, vertical: 6),
        child: Column(
          crossAxisAlignment: .start,
          spacing: 12,
          children: [
            Row(
              crossAxisAlignment: .start,
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    spacing: 4,
                    children: [
                      Text(
                        application.name,
                        style: theme.textTheme.headlineSmall,
                      ),
                      Text(
                        application.orgType.label,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                StatusChip.application(application.status),
              ],
            ),
            Column(
              spacing: 8,
              children: [
                DetailLine(
                  icon: Icons.location_on_outlined,
                  text: application.address,
                ),
                DetailLine(
                  icon: Icons.person_outline,
                  text:
                      'Liên hệ: ${application.contactName}, '
                      '${Formatters.phone(application.contactPhone)}',
                ),
                DetailLine(
                  icon: Icons.schedule,
                  text: 'Nộp lúc ${Formatters.dateTime(application.createdAt)}',
                ),
              ],
            ),
            if (application.rejectReason case final reason?)
              MessageBanner(
                message: 'Lý do từ chối: $reason',
                tone: .error,
                margin: .zero,
                liveRegion: false,
              ),
            ?action,
          ],
        ),
      ),
    );
  }
}
