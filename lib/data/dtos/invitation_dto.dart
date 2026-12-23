import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/data/dtos/organization_dto.dart';
import 'package:flutter_test_api/data/dtos/role_dto.dart';
import 'package:flutter_test_api/domain/models/invitation.dart';

extension type InvitationDto(Json json) {
  Invitation toEntity() => Invitation(
    id: json['id'] as String,
    organization: OrganizationRefDto(json['organization'] as Json).toEntity(),
    roles: json.readList('roles', (item) => RoleRefDto(item).toEntity()),
    expiresAt: DateTime.parse(json['expiresAt'] as String),
  );
}
