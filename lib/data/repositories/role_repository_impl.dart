import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/data/dtos/role_dto.dart';
import 'package:flutter_test_api/data/repositories/change_publisher.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/domain/models/role.dart';
import 'package:flutter_test_api/domain/repositories/role_repository.dart';
import 'package:flutter_test_api/utils/result.dart';

class RoleRepositoryImpl with ChangePublisher implements RoleRepository {
  RoleRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<Role>>> list(String orgId) => _api.get(
    _path(orgId),
    (json) => json.readList('items', (item) => RoleDto(item).toEntity()),
  );

  @override
  Future<Result<void>> create(
    String orgId, {
    required String code,
    required String name,
    required List<String> permissions,
  }) => publishing(
    _api.postVoid(
      _path(orgId),
      body: {'code': code, 'name': name, 'permissions': permissions},
    ),
  );

  @override
  Future<Result<List<PermissionInfo>>> permissions() => _api.get(
    'permissions',
    (json) =>
        json.readList('items', (item) => PermissionInfoDto(item).toEntity()),
  );

  static String _path(String orgId) =>
      'orgs/${Uri.encodeComponent(orgId)}/roles';
}
