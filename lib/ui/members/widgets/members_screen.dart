import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/member.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/leading_box.dart';
import 'package:flutter_test_api/ui/core/widgets/list_row.dart';
import 'package:flutter_test_api/ui/core/widgets/paged_list_view.dart';
import 'package:flutter_test_api/ui/core/widgets/status_chip.dart';
import 'package:flutter_test_api/ui/core/widgets/tab_app_bar.dart';
import 'package:flutter_test_api/ui/members/view_models/members_view_model.dart';
import 'package:flutter_test_api/ui/members/widgets/member_sheet.dart';
import 'package:flutter_test_api/utils/formatters.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key, required this.orgId});

  final String orgId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        MembersViewModel(context.read(), orgId)..members.refresh(),
    child: const _MemberList(),
  );
}

class _MemberList extends StatelessWidget {
  const _MemberList();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<MembersViewModel>();
    final canInvite =
        context.watch<SessionViewModel>().workspace?.canInviteMembers ?? false;
    return Scaffold(
      appBar: TabAppBar(title: 'Nhân viên'),
      floatingActionButton: canInvite
          ? FloatingActionButton.extended(
              heroTag: null,
              onPressed: () => context.push(Routes.inviteMember),
              label: const Text('Mời nhân viên'),
            )
          : null,
      body: PagedListView<Member>(
        list: viewModel.members,
        itemBuilder: (context, member) => ListRow(
          leading: Avatar(member.account.fullName),
          title: member.account.fullName,
          subtitle: [
            Formatters.phone(member.account.phone),
            member.roles.map((role) => role.name).join(', '),
          ].join('\n'),
          status: StatusChip.account(member.status),
          onTap: () =>
              showMemberSheet(context, orgId: viewModel.orgId, member: member),
        ),
        emptyMessage:
            'Chưa có nhân viên nào. Mời người đầu tiên bằng số điện thoại.',
      ),
    );
  }
}
