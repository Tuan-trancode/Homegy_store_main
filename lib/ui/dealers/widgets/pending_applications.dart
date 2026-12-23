import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/app_sheet.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/info_row.dart';
import 'package:flutter_test_api/ui/core/widgets/list_row.dart';
import 'package:flutter_test_api/ui/core/widgets/loading_indicator.dart';
import 'package:flutter_test_api/ui/core/widgets/message_banner.dart';
import 'package:flutter_test_api/ui/core/widgets/paged_list_view.dart';
import 'package:flutter_test_api/ui/dealers/view_models/application_review_view_model.dart';
import 'package:flutter_test_api/ui/dealers/view_models/pending_applications_view_model.dart';
import 'package:flutter_test_api/utils/formatters.dart';
import 'package:flutter_test_api/utils/result.dart';
import 'package:provider/provider.dart';

class PendingApplications extends StatelessWidget {
  const PendingApplications({super.key, required this.orgId});

  final String orgId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        PendingApplicationsViewModel(context.read(), orgId)
          ..applications.refresh(),
    child: const _PendingList(),
  );
}

class _PendingList extends StatefulWidget {
  const _PendingList();

  @override
  State<_PendingList> createState() => _PendingListState();
}

class _PendingListState extends State<_PendingList>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  Future<void> _open(String orgId, PartnerApplication application) =>
      showAppSheet<void>(
        context,
        title: 'Hồ sơ đại lý',
        builder: (_) => ChangeNotifierProvider(
          create: (context) =>
              ApplicationReviewViewModel(context.read(), orgId, application),
          child: const _ApplicationDetail(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final viewModel = context.read<PendingApplicationsViewModel>();
    return PagedListView<PartnerApplication>(
      list: viewModel.applications,
      emptyMessage: 'Không có hồ sơ đại lý nào chờ duyệt.',
      itemBuilder: (context, application) => ListRow(
        title: application.name,
        subtitle: application.address,
        onTap: () => _open(viewModel.orgId, application),
      ),
    );
  }
}

class _ApplicationDetail extends StatelessWidget {
  const _ApplicationDetail();

  Future<void> _approve(BuildContext context) async {
    final name = context.read<ApplicationReviewViewModel>().application.name;
    final confirmed = await confirmDialog(
      context,
      title: 'Duyệt hồ sơ?',
      message: '$name sẽ trở thành đại lý trực thuộc của bạn.',
      confirmLabel: 'Duyệt',
    );
    if (!confirmed || !context.mounted) return;
    await _review(context, success: 'Đã duyệt hồ sơ $name');
  }

  Future<void> _reject(BuildContext context) async {
    final name = context.read<ApplicationReviewViewModel>().application.name;
    final reason = await reasonDialog(
      context,
      title: 'Từ chối hồ sơ',
      message: 'Hồ sơ sẽ được gửi về Hãng xem xét.',
      confirmLabel: 'Từ chối',
    );
    if (reason == null || !context.mounted) return;
    await _review(
      context,
      rejectReason: reason,
      success: 'Đã từ chối hồ sơ $name',
    );
  }

  Future<void> _review(
    BuildContext context, {
    String? rejectReason,
    required String success,
  }) async {
    final review = context.read<ApplicationReviewViewModel>().review;
    final message = switch (await review.execute(rejectReason)) {
      Ok() => success,
      Error(:final failure) when ApplicationReviewViewModel.isClosed(failure) =>
        failure.message,
      _ => null,
    };
    if (message == null || !context.mounted) return;
    showMessage(context, message);
    if (ModalRoute.of(context)!.isCurrent) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<ApplicationReviewViewModel>();
    final application = viewModel.application;
    return SingleChildScrollView(
      padding: const .only(bottom: 16),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          CardGroup(
            margin: const .symmetric(horizontal: 20),
            children: [
              InfoRow(label: 'Tên đại lý', value: application.name),
              InfoRow(label: 'Người liên hệ', value: application.contactName),
              InfoRow(
                label: 'Số liên hệ',
                value: Formatters.phone(application.contactPhone),
              ),
              InfoRow(label: 'Địa chỉ', value: application.address),
              if (application.applicant case final applicant?) ...[
                InfoRow(label: 'Người nộp', value: applicant.fullName),
                InfoRow(
                  label: 'Số người nộp',
                  value: Formatters.phone(applicant.phone),
                ),
              ],
              InfoRow(
                label: 'Ngày nộp',
                value: Formatters.dateTime(application.createdAt),
              ),
            ],
          ),
          ListenableBuilder(
            listenable: viewModel.review,
            builder: (context, _) => Column(
              crossAxisAlignment: .stretch,
              children: [
                if (viewModel.review.failure case final failure?)
                  MessageBanner(message: failure.message, tone: .error),
                if (viewModel.review.running)
                  const LoadingIndicator()
                else
                  Padding(
                    padding: const .fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: .stretch,
                      spacing: 8,
                      children: [
                        FilledButton(
                          onPressed: () => _approve(context),
                          child: const Text('Duyệt hồ sơ'),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.error,
                          ),
                          onPressed: () => _reject(context),
                          child: const Text('Từ chối hồ sơ'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
