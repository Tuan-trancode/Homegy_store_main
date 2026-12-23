import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/ui/core/widgets/async_content.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/form_screen.dart';
import 'package:flutter_test_api/ui/core/widgets/phone_field.dart';
import 'package:flutter_test_api/ui/core/widgets/submit_button.dart';
import 'package:flutter_test_api/ui/members/view_models/invite_member_view_model.dart';
import 'package:flutter_test_api/ui/members/widgets/role_choices.dart';
import 'package:flutter_test_api/utils/validators.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class InviteMemberScreen extends StatelessWidget {
  const InviteMemberScreen({super.key, required this.orgId});

  final String orgId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        InviteMemberViewModel(context.read(), context.read(), orgId)
          ..loadRoles.execute(),
    child: const _InviteForm(),
  );
}

class _InviteForm extends StatefulWidget {
  const _InviteForm();

  @override
  State<_InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends State<_InviteForm> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _fullName = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _fullName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final invite = context.read<InviteMemberViewModel>().invite;
    final fullName = _fullName.text.trim();
    await invite.execute((phone: _phone.text.trim(), fullName: fullName));
    if (!mounted || !invite.completed) return;
    showMessage(context, 'Đã mời $fullName');
    if (ModalRoute.of(context)!.isCurrent) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<InviteMemberViewModel>();
    return FormScreen(
      title: 'Mời nhân viên',
      formKey: _formKey,
      children: [
        PhoneField(controller: _phone),
        AppTextField(
          controller: _fullName,
          label: 'Họ tên',
          validator: Validators.text('họ tên'),
          textInputAction: .done,
          textCapitalization: .words,
        ),
        AsyncContent(
          command: viewModel.loadRoles,
          onRetry: viewModel.loadRoles.execute,
          builder: (context, roles) => Column(
            crossAxisAlignment: .stretch,
            spacing: 16,
            children: [
              Column(
                crossAxisAlignment: .stretch,
                spacing: 8,
                children: [
                  Text(
                    'Vai trò',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  RoleChoices(roles: roles, viewModel: viewModel),
                ],
              ),
              SubmitButton(
                command: viewModel.invite,
                label: 'Mời nhân viên',
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
