import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/repositories/role_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

abstract class RoleSelectionViewModel extends ChangeNotifier {
  RoleSelectionViewModel(
    this._roles,
    this.orgId, {
    Iterable<String> selected = const [],
  }) : _selectedRoleIds = {...selected};

  final RoleRepository _roles;
  final String orgId;
  final Set<String> _selectedRoleIds;

  late final loadRoles = Command0(() => _roles.list(orgId));

  Set<String> get selectedRoleIds => _selectedRoleIds;

  void toggleRole(String roleId) {
    if (!_selectedRoleIds.remove(roleId)) _selectedRoleIds.add(roleId);
    notifyListeners();
  }

  @override
  void dispose() {
    loadRoles.dispose();
    super.dispose();
  }
}
