import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/session_status.dart';
import 'package:flutter_test_api/domain/models/workspace.dart';
import 'package:flutter_test_api/domain/repositories/auth_repository.dart';
import 'package:flutter_test_api/domain/repositories/workspace_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

class SessionViewModel extends ChangeNotifier {
  SessionViewModel(this._auth, this._workspaces) {
    _subscriptions = [
      _auth.statusChanges.listen((_) => notifyListeners()),
      _workspaces.changes.listen((_) => notifyListeners()),
    ];
  }

  final AuthRepository _auth;
  final WorkspaceRepository _workspaces;
  late final List<StreamSubscription<void>> _subscriptions;

  late final load = Command0(_workspaces.load);
  late final select = Command1<void, String>((orgId) async {
    await _workspaces.select(orgId);
    return const .ok(null);
  });
  late final logout = Command0<void>(() async {
    await _auth.logout();
    return const .ok(null);
  });

  SessionStatus get status => _auth.status;

  Profile? get profile => _workspaces.profile;

  Workspace? get workspace => _workspaces.current;

  Future<void> refresh() async {
    if (profile != null) await _workspaces.load();
  }

  bool can(AppPermission permission) => workspace?.can(permission) ?? false;

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    load.dispose();
    select.dispose();
    logout.dispose();
    super.dispose();
  }
}
