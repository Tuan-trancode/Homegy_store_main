import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/role.dart';
import 'package:flutter_test_api/domain/repositories/role_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/utils/result.dart';

typedef RoleSummary = ({Role role, List<String> permissions});

class RolesViewModel extends ChangeNotifier {
  RolesViewModel(this._roles, this._orgId) {
    _changes = _roles.changes.listen((_) => load.reload());
  }

  final RoleRepository _roles;
  final String _orgId;
  late final StreamSubscription<void> _changes;

  late final load = Command0(_load);

  Future<Result<List<RoleSummary>>> _load() async {
    final results = await (_roles.list(_orgId), _roles.permissions()).wait;
    return switch (results) {
      (Ok(value: final roles), Ok(value: final permissions)) => .ok(
        _describe(roles, permissions),
      ),
      (Error(:final failure), _) ||
      (_, Error(:final failure)) => .error(failure),
    };
  }

  static List<RoleSummary> _describe(
    List<Role> roles,
    List<PermissionInfo> permissions,
  ) {
    final descriptions = {
      for (final permission in permissions)
        permission.code: permission.description,
    };
    return [
      for (final role in roles)
        (
          role: role,
          permissions: [
            for (final code in role.permissions) descriptions[code] ?? code,
          ],
        ),
    ];
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    load.dispose();
    super.dispose();
  }
}
