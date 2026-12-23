import 'package:flutter_test_api/data/dtos/account_dto.dart';
import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/data/dtos/organization_dto.dart';
import 'package:flutter_test_api/data/dtos/role_dto.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/models/workspace.dart';

extension type ProfileDto(Json json) {
  Profile toEntity() {
    final memberships = json.readList(
      'organizations',
      (item) => WorkspaceDto(item).toEntity(),
    );
    final workspaces = [
      for (final membership in memberships)
        if (membership.organization.type != OrgType.brand) membership,
    ];
    return Profile(
      account: AccountDto(json['account'] as Json).toEntity(),
      workspaces: workspaces,
      hasBrandMembership: workspaces.length < memberships.length,
    );
  }
}

extension type WorkspaceDto(Json json) {
  Workspace toEntity() => Workspace(
    organization: OrganizationDto(json['organization'] as Json).toEntity(),
    roles: json.readList('roles', (item) => RoleRefDto(item).toEntity()),
    permissions: Set.from(json['permissions'] as List<dynamic>),
  );
}
