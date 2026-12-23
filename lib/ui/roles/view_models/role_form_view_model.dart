import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/domain/repositories/role_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/utils/result.dart';
import 'package:flutter_test_api/utils/role_code.dart';

class RoleFormViewModel extends ChangeNotifier {
  RoleFormViewModel(this._roles, this.orgId);

  final RoleRepository _roles;
  final String orgId;
  final _selectedPermissions = <String>{};

  late final loadPermissions = Command0(_roles.permissions);

  late final create = Command1(_create);

  Set<String> get selectedPermissions => _selectedPermissions;

  void togglePermission(String code) {
    if (!_selectedPermissions.remove(code)) _selectedPermissions.add(code);
    notifyListeners();
  }

  Future<Result<void>> _create(String name) async {
    final result = await _roles.create(
      orgId,
      code: roleCodeFrom(name),
      name: name,
      permissions: [..._selectedPermissions],
    );
    if (result case Error(failure: AppFailure(code: 'role-code-exists'))) {
      return const .error(
        AppFailure(.conflict, 'Đã có vai trò tên tương tự. Hãy đặt tên khác.'),
      );
    }
    return result;
  }

  @override
  void dispose() {
    loadPermissions.dispose();
    create.dispose();
    super.dispose();
  }
}
