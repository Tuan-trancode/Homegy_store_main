import 'package:flutter_test_api/domain/models/role.dart';
import 'package:flutter_test_api/utils/result.dart';

abstract interface class RoleRepository {
  Stream<void> get changes;

  Future<Result<List<Role>>> list(String orgId);

  Future<Result<void>> create(
    String orgId, {
    required String code,
    required String name,
    required List<String> permissions,
  });

  Future<Result<List<PermissionInfo>>> permissions();
}
