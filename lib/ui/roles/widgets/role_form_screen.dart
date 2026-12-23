import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/role.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/ui/core/widgets/async_content.dart';
import 'package:flutter_test_api/ui/core/widgets/checklist_field.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/form_screen.dart';
import 'package:flutter_test_api/ui/core/widgets/submit_button.dart';
import 'package:flutter_test_api/ui/roles/view_models/role_form_view_model.dart';
import 'package:flutter_test_api/utils/validators.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class RoleFormScreen extends StatelessWidget {
  const RoleFormScreen({super.key, required this.orgId});

  final String orgId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        RoleFormViewModel(context.read(), orgId)..loadPermissions.execute(),
    child: const _RoleFields(),
  );
}

class _RoleFields extends StatefulWidget {
  const _RoleFields();

  @override
  State<_RoleFields> createState() => _RoleFieldsState();
}

class _RoleFieldsState extends State<_RoleFields> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final create = context.read<RoleFormViewModel>().create;
    final name = _name.text.trim();
    await create.execute(name);
    if (!mounted || !create.completed) return;
    showMessage(context, 'Đã tạo vai trò $name');
    if (ModalRoute.of(context)!.isCurrent) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<RoleFormViewModel>();
    return FormScreen(
      title: 'Tạo vai trò',
      formKey: _formKey,
      children: [
        AppTextField(
          controller: _name,
          label: 'Tên vai trò',
          validator: Validators.text('tên vai trò', max: 100),
          textInputAction: .done,
          textCapitalization: .sentences,
        ),
        AsyncContent(
          command: viewModel.loadPermissions,
          onRetry: viewModel.loadPermissions.execute,
          builder: (context, permissions) => Column(
            crossAxisAlignment: .stretch,
            spacing: 16,
            children: [
              Column(
                crossAxisAlignment: .stretch,
                spacing: 8,
                children: [
                  Text('Quyền', style: Theme.of(context).textTheme.titleMedium),
                  _PermissionChoices(permissions: permissions),
                ],
              ),
              SubmitButton(
                command: viewModel.create,
                label: 'Tạo vai trò',
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PermissionChoices extends StatelessWidget {
  const _PermissionChoices({required this.permissions});

  final List<PermissionInfo> permissions;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RoleFormViewModel>();
    final workspace = context.watch<SessionViewModel>().workspace;
    return ChecklistField(
      options: [
        for (final permission in permissions)
          if (permission.orgTypes.contains(workspace?.organization.type) &&
              (workspace?.permissions.contains(permission.code) ?? false))
            (
              id: permission.code,
              title: permission.description,
              note: null,
              enabled: true,
            ),
      ],
      selected: viewModel.selectedPermissions,
      onToggle: viewModel.togglePermission,
      requiredMessage: 'Chọn ít nhất một quyền',
    );
  }
}
