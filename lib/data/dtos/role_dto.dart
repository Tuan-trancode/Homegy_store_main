import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/models/role.dart';

extension type RoleRefDto(Json json) {
  RoleRef toEntity() => RoleRef(
    id: json['id'] as String,
    code: json['code'] as String,
    name: json['name'] as String,
  );
}

extension type RoleDto(Json json) {
  Role toEntity() => Role(
    id: json['id'] as String,
    code: json['code'] as String,
    name: json['name'] as String,
    isSystem: json['isSystem'] as bool,
    permissions: List.from(json['permissions'] as List<dynamic>),
  );
}

extension type PermissionInfoDto(Json json) {
  PermissionInfo toEntity() => PermissionInfo(
    code: json['code'] as String,
    description: json['description'] as String,
    orgTypes: [
      for (final type in json['orgTypes'] as List<dynamic>)
        parseEnum(OrgType.values, type),
    ],
  );
}
