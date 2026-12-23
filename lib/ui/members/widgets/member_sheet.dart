import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/member.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/app_sheet.dart';
import 'package:flutter_test_api/ui/core/widgets/async_content.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/info_row.dart';
import 'package:flutter_test_api/ui/core/widgets/message_banner.dart';
import 'package:flutter_test_api/ui/core/widgets/status_chip.dart';
import 'package:flutter_test_api/ui/core/widgets/submit_button.dart';
import 'package:flutter_test_api/ui/members/view_models/member_view_model.dart';
import 'package:flutter_test_api/ui/members/widgets/role_choices.dart';
import 'package:flutter_test_api/utils/formatters.dart';
import 'package:provider/provider.dart';

Future<void> showMemberSheet(
  BuildContext context, {
  required String orgId,
  required Member member,
}) => showAppSheet<void>(
  context,
  title: member.account.fullName,
  builder: (_) => ChangeNotifierProvider(
    create: (context) =>
        MemberViewModel(context.read(), context.read(), orgId, member),
    child: const _MemberDetails(),
  ),
);

class _MemberDetails extends StatefulWidget {
  const _MemberDetails();

  @override
  State<_MemberDetails> createState() => _MemberDetailsState();
}

class _MemberDetailsState extends State<_MemberDetails> {
  final _formKey = GlobalKey<FormState>();
  bool _editingRoles = false;

  void _editRoles() {
    context.read<MemberViewModel>().loadRoles.execute();
    setState(() => _editingRoles = true);
  }

  Future<void> _saveRoles() async {
    if (!_formKey.currentState!.validate()) return;
    final viewModel = context.read<MemberViewModel>();
    await viewModel.saveRoles.execute();
    if (!mounted || !viewModel.saveRoles.completed) return;
    _close('Đã đổi vai trò của ${viewModel.member.account.fullName}');
  }

  Future<void> _disable() async {
    final viewModel = context.read<MemberViewModel>();
    final name = viewModel.member.account.fullName;
    final confirmed = await confirmDialog(
      context,
      title: 'Vô hiệu hóa $name?',
      message: 'Người này sẽ không còn làm việc được ở cửa hàng.',
      confirmLabel: 'Vô hiệu hóa',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await viewModel.disable.execute();
    if (!mounted || !viewModel.disable.completed) return;
    _close('Đã vô hiệu hóa $name');
  }

  void _close(String message) {
    showMessage(context, message);
    if (ModalRoute.of(context)!.isCurrent) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    final viewModel = context.read<MemberViewModel>();
    final member = viewModel.member;
    final manageable =
        member.status != .disabled &&
        member.account.id != session.profile?.account.id;
    final canChangeRoles =
        manageable && session.can(.memberManageRoles) && session.can(.roleView);
    return SingleChildScrollView(
      padding: const .only(bottom: 16),
      child: _editingRoles && canChangeRoles
          ? Form(
              key: _formKey,
              child: AsyncContent(
                command: viewModel.loadRoles,
                onRetry: viewModel.loadRoles.execute,
                builder: (context, roles) => Padding(
                  padding: const .symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: 16,
                    children: [
                      RoleChoices(roles: roles, viewModel: viewModel),
                      SubmitButton(
                        command: viewModel.saveRoles,
                        label: 'Đổi vai trò',
                        onPressed: _saveRoles,
                      ),
                    ],
                  ),
                ),
              ),
            )
          : Column(
              crossAxisAlignment: .stretch,
              children: [
                CardGroup(
                  margin: const .symmetric(horizontal: 20),
                  children: [
                    InfoRow(
                      label: 'Số điện thoại',
                      value: Formatters.phone(member.account.phone),
                    ),
                    InfoRow.custom(
                      label: 'Trạng thái',
                      child: StatusChip.account(member.status),
                    ),
                    InfoRow(
                      label: 'Vai trò',
                      value: member.roles.map((role) => role.name).join(', '),
                    ),
                  ],
                ),
                Padding(
                  padding: const .fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: 8,
                    children: [
                      if (canChangeRoles)
                        OutlinedButton(
                          onPressed: _editRoles,
                          child: const Text('Đổi vai trò'),
                        ),
                      if (manageable && session.can(.memberDisable))
                        _DisableButton(
                          command: viewModel.disable,
                          onPressed: _disable,
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _DisableButton extends StatelessWidget {
  const _DisableButton({required this.command, required this.onPressed});

  final Command<void> command;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: command,
    builder: (context, _) => Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        if (command.failure case final failure?)
          MessageBanner(message: failure.message, tone: .error, margin: .zero),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: command.running ? null : onPressed,
          child: const Text('Vô hiệu hóa'),
        ),
      ],
    ),
  );
}
