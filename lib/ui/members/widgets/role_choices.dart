import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/role.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/checklist_field.dart';
import 'package:flutter_test_api/ui/members/view_models/role_selection_view_model.dart';
import 'package:provider/provider.dart';

class RoleChoices extends StatelessWidget {
  const RoleChoices({super.key, required this.roles, required this.viewModel});

  final List<Role> roles;
  final RoleSelectionViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final workspace = context.watch<SessionViewModel>().workspace;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => ChecklistField(
        options: [
          for (final role in roles)
            _option(role, workspace?.canGrant(role.permissions) ?? false),
        ],
        selected: viewModel.selectedRoleIds,
        onToggle: viewModel.toggleRole,
        requiredMessage: 'Chọn ít nhất một vai trò',
      ),
    );
  }

  ChecklistOption _option(Role role, bool grantable) => (
    id: role.id,
    title: role.name,
    note: grantable ? null : 'Vượt quyền của bạn',
    enabled: grantable || viewModel.selectedRoleIds.contains(role.id),
  );
}
