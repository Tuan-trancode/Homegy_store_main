import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/domain/models/organization.dart';

extension type OrganizationRefDto(Json json) {
  OrganizationRef toEntity() => OrganizationRef(
    id: json['id'] as String,
    type: json.readEnum('type', OrgType.values),
    code: json['code'] as String,
    name: json['name'] as String,
  );
}

extension type OrganizationDto(Json json) {
  Organization toEntity() => Organization(
    id: json['id'] as String,
    type: json.readEnum('type', OrgType.values),
    code: json['code'] as String,
    name: json['name'] as String,
    parentOrgId: json['parentOrgId'] as String?,
    status: json.readEnum('status', OrgStatus.values),
  );
}
