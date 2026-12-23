import 'dart:async';

import 'package:flutter_test_api/data/dtos/profile_dto.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/data/services/session_manager.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/domain/models/session_status.dart';
import 'package:flutter_test_api/domain/models/workspace.dart';
import 'package:flutter_test_api/domain/repositories/settings_repository.dart';
import 'package:flutter_test_api/domain/repositories/workspace_repository.dart';
import 'package:flutter_test_api/utils/result.dart';

class WorkspaceRepositoryImpl implements WorkspaceRepository {
  WorkspaceRepositoryImpl(this._api, this._session, this._settings) {
    _session.statusChanges.listen((status) {
      if (status == SessionStatus.signedOut) _publish(null);
    });
    _api.denials.listen((_) => unawaited(_reloadPermissions()));
  }

  final ApiClient _api;
  final SessionManager _session;
  final SettingsRepository _settings;
  final _changes = StreamController<void>.broadcast(sync: true);

  Profile? _profile;
  int _latestLoad = 0;
  bool _reloadingPermissions = false;

  @override
  Profile? get profile => _profile;

  @override
  Workspace? get current {
    final workspaces = _profile?.workspaces ?? const [];
    final selectedOrgId = _settings.selectedOrgId;
    for (final workspace in workspaces) {
      if (workspace.organization.id == selectedOrgId) return workspace;
    }
    return workspaces.firstOrNull;
  }

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Result<void>> load() async {
    final epoch = _session.epoch;
    final load = ++_latestLoad;
    final result = await _api.get('me', (json) => ProfileDto(json).toEntity());
    if (epoch != _session.epoch) {
      return const .error(
        AppFailure(.unauthorized, 'Phiên đăng nhập đã kết thúc.'),
      );
    }
    if (result case Ok(value: final profile) when load == _latestLoad) {
      _publish(profile);
    }
    return result;
  }

  @override
  Future<void> select(String orgId) async {
    await _settings.saveSelectedOrgId(orgId);
    _changes.add(null);
  }

  Future<void> _reloadPermissions() async {
    if (_reloadingPermissions || _profile == null) return;
    _reloadingPermissions = true;
    await load();
    _reloadingPermissions = false;
  }

  void _publish(Profile? profile) {
    _profile = profile;
    _changes.add(null);
  }
}
