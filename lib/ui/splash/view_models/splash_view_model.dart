import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/repositories/auth_repository.dart';
import 'package:flutter_test_api/domain/repositories/workspace_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/utils/result.dart';

class SplashViewModel extends ChangeNotifier {
  SplashViewModel(this._auth, this._workspaces);

  final AuthRepository _auth;
  final WorkspaceRepository _workspaces;

  late final start = Command0(_start);

  Future<Result<void>> _start() async {
    if (_auth.status == .unknown) await _auth.restore();
    return _auth.status == .signedIn
        ? _workspaces.load()
        : const Result.ok(null);
  }

  @override
  void dispose() {
    start.dispose();
    super.dispose();
  }
}
