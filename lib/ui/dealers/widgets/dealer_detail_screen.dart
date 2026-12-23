import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/member.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/ui/core/themes/app_theme.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/async_content.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/hero_card.dart';
import 'package:flutter_test_api/ui/core/widgets/leading_box.dart';
import 'package:flutter_test_api/ui/core/widgets/list_row.dart';
import 'package:flutter_test_api/ui/core/widgets/loading_indicator.dart';
import 'package:flutter_test_api/ui/core/widgets/org_type_label.dart';
import 'package:flutter_test_api/ui/core/widgets/paged_list_view.dart';
import 'package:flutter_test_api/ui/core/widgets/section_title.dart';
import 'package:flutter_test_api/ui/core/widgets/status_chip.dart';
import 'package:flutter_test_api/ui/dealers/view_models/dealer_detail_view_model.dart';
import 'package:flutter_test_api/utils/formatters.dart';
import 'package:flutter_test_api/utils/result.dart';
import 'package:provider/provider.dart';

class DealerDetailScreen extends StatelessWidget {
  const DealerDetailScreen({
    super.key,
    required this.orgId,
    required this.dealerId,
  });

  final String orgId;
  final String dealerId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => DealerDetailViewModel(
      context.read(),
      context.read(),
      orgId: orgId,
      dealerId: dealerId,
    )..load.execute(),
    builder: (context, _) {
      final viewModel = context.read<DealerDetailViewModel>();
      final canViewMembers = context.select<SessionViewModel, bool>(
        (session) => session.can(.memberView),
      );
      final summary = AsyncContent<Organization>(
        command: viewModel.load,
        onRetry: viewModel.load.execute,
        builder: (context, dealer) =>
            _DealerSummary(viewModel: viewModel, dealer: dealer),
      );
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết đại lý')),
        body: canViewMembers
            ? _DealerMembers(viewModel: viewModel, summary: summary)
            : RefreshIndicator(
                onRefresh: viewModel.load.execute,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const .only(bottom: 24),
                  children: [summary],
                ),
              ),
      );
    },
  );
}

class _DealerSummary extends StatelessWidget {
  const _DealerSummary({required this.viewModel, required this.dealer});

  final DealerDetailViewModel viewModel;
  final Organization dealer;

  Future<void> _suspend(BuildContext context) async {
    final reason = await reasonDialog(
      context,
      title: 'Tạm ngưng đại lý',
      message: '${dealer.name} sẽ chỉ xem được cho đến khi được khôi phục.',
      confirmLabel: 'Tạm ngưng',
    );
    if (reason == null || !context.mounted) return;
    final result = await viewModel.suspend.execute(reason);
    if (context.mounted) {
      _report(context, result, 'Đã tạm ngưng ${dealer.name}');
    }
  }

  Future<void> _resume(BuildContext context) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Khôi phục đại lý?',
      message: '${dealer.name} sẽ hoạt động trở lại.',
      confirmLabel: 'Khôi phục',
    );
    if (!confirmed || !context.mounted) return;
    final result = await viewModel.resume.execute();
    if (context.mounted) {
      _report(context, result, 'Đã khôi phục ${dealer.name}');
    }
  }

  void _report(BuildContext context, Result<void>? result, String success) {
    switch (result) {
      case Ok():
        showMessage(context, success);
      case Error(:final failure):
        showMessage(context, failure.message);
      case null:
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSuspend = context.select<SessionViewModel, bool>(
      (session) => session.can(.partnerSuspend),
    );
    final action = switch (dealer.status) {
      .active => OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.error,
        ),
        onPressed: () => _suspend(context),
        child: const Text('Tạm ngưng đại lý'),
      ),
      .suspended => FilledButton(
        onPressed: () => _resume(context),
        child: const Text('Khôi phục đại lý'),
      ),
      .terminated => null,
    };
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        const SizedBox(height: 12),
        Padding(
          padding: const .symmetric(horizontal: 20),
          child: _DealerHero(dealer: dealer),
        ),
        if (canSuspend && action != null)
          ListenableBuilder(
            listenable: Listenable.merge([
              viewModel.load,
              viewModel.suspend,
              viewModel.resume,
            ]),
            builder: (context, _) =>
                viewModel.load.running ||
                    viewModel.suspend.running ||
                    viewModel.resume.running
                ? const LoadingIndicator()
                : Padding(
                    padding: const .fromLTRB(20, 12, 20, 0),
                    child: action,
                  ),
          ),
      ],
    );
  }
}

class _DealerHero extends StatelessWidget {
  const _DealerHero({required this.dealer});

  final Organization dealer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.extension<BrandColors>()!;
    final muted = theme.textTheme.bodySmall?.copyWith(color: brand.onHeroMuted);
    return HeroCard(
      children: [
        Column(
          crossAxisAlignment: .start,
          spacing: 4,
          children: [
            Wrap(
              spacing: 8,
              children: [
                Text(dealer.type.label, style: muted),
                Text(dealer.code, style: muted),
              ],
            ),
            Text(
              dealer.name,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: brand.onHero,
              ),
            ),
          ],
        ),
        StatusChip.organization(dealer.status),
      ],
    );
  }
}

class _DealerMembers extends StatefulWidget {
  const _DealerMembers({required this.viewModel, required this.summary});

  final DealerDetailViewModel viewModel;
  final Widget summary;

  @override
  State<_DealerMembers> createState() => _DealerMembersState();
}

class _DealerMembersState extends State<_DealerMembers> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.viewModel.members.refresh());
  }

  @override
  Widget build(BuildContext context) => PagedListView<Member>(
    list: widget.viewModel.members,
    onRefresh: () => (
      widget.viewModel.load.execute(),
      widget.viewModel.members.refresh(),
    ).wait,
    header: Column(
      crossAxisAlignment: .stretch,
      children: [widget.summary, const SectionTitle('Thành viên')],
    ),
    emptyMessage: 'Đại lý chưa có thành viên nào.',
    itemBuilder: (context, member) => ListRow(
      leading: Avatar(member.account.fullName),
      title: member.account.fullName,
      subtitle:
          '${Formatters.phone(member.account.phone)}\n'
          '${member.roles.map((role) => role.name).join(', ')}',
      status: StatusChip.account(member.status),
    ),
  );
}
