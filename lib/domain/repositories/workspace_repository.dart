import 'package:flutter_test_api/domain/models/workspace.dart';
import 'package:flutter_test_api/utils/result.dart';

abstract interface class WorkspaceRepository {
  Profile? get profile;

  Workspace? get current;

  Stream<void> get changes;

  Future<Result<void>> load();

  Future<void> select(String orgId);
}
