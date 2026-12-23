import 'package:flutter_test_api/domain/models/organization.dart';

final class RoleRef {
  const RoleRef({required this.id, required this.code, required this.name});

  final String id;
  final String code;
  final String name;
}

final class Role extends RoleRef {
  const Role({
    required super.id,
    required super.code,
    required super.name,
    required this.isSystem,
    required this.permissions,
  });

  final bool isSystem;
  final List<String> permissions;
}

final class PermissionInfo {
  const PermissionInfo({
    required this.code,
    required this.description,
    required this.orgTypes,
  });

  final String code;
  final String description;
  final List<OrgType> orgTypes;
}
