import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/async_list_view.dart';
import 'package:flutter_test_api/ui/core/widgets/leading_box.dart';
import 'package:flutter_test_api/ui/core/widgets/list_row.dart';
import 'package:flutter_test_api/ui/core/widgets/status_chip.dart';
import 'package:flutter_test_api/ui/core/widgets/tab_app_bar.dart';
import 'package:flutter_test_api/ui/dealers/view_models/dealers_view_model.dart';
import 'package:flutter_test_api/ui/dealers/widgets/pending_applications.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class DealersScreen extends StatelessWidget {
  const DealersScreen({super.key, required this.orgId});

  final String orgId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        DealersViewModel(context.read(), context.read(), orgId)..load.execute(),
    child: const _DealersTabs(),
  );
}

class _DealersTabs extends StatefulWidget {
  const _DealersTabs();

  @override
  State<_DealersTabs> createState() => _DealersTabsState();
}

class _DealersTabsState extends State<_DealersTabs> {
  bool _covered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.isCurrentOf(context) ?? true;
    if (current && _covered) {
      scheduleMicrotask(context.read<DealersViewModel>().load.reload);
    }
    _covered = !current;
  }

  @override
  Widget build(BuildContext context) {
    final canApprove = context.select<SessionViewModel, bool>(
      (session) => session.can(.partnerApprove),
    );
    const title = 'Đại lý';
    if (!canApprove) {
      return Scaffold(
        appBar: TabAppBar(title: title),
        body: const _DealerList(),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: TabAppBar(
          title: title,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Đại lý'),
              Tab(text: 'Chờ duyệt'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const _DealerList(),
            PendingApplications(orgId: context.read<DealersViewModel>().orgId),
          ],
        ),
      ),
    );
  }
}

class _DealerList extends StatelessWidget {
  const _DealerList();

  @override
  Widget build(BuildContext context) => AsyncListView<Organization>(
    command: context.read<DealersViewModel>().load,
    emptyMessage:
        'Chưa có đại lý nào. Đại lý nộp hồ sơ bằng mã nhà phân phối của bạn.',
    itemBuilder: (context, dealer) => ListRow(
      leading: Monogram(dealer.name),
      title: dealer.name,
      subtitle: dealer.code,
      status: StatusChip.organization(dealer.status),
      onTap: () => context.go(Routes.dealer(dealer.id)),
    ),
  );
}
