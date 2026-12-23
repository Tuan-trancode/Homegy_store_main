import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';

extension type PartnerApplicationDto(Json json) {
  PartnerApplication toEntity() => PartnerApplication(
    id: json['id'] as String,
    orgType: json.readEnum('orgType', OrgType.values),
    name: json['name'] as String,
    contactName: json['contactName'] as String,
    contactPhone: json['contactPhone'] as String,
    address: PartnerAddressDto(json['address'] as Json).toText(),
    status: json.readEnum('status', ApplicationStatus.values),
    rejectReason: json['rejectReason'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    applicant: switch (json['applicant']) {
      final Json applicant => ApplicantDto(applicant).toEntity(),
      _ => null,
    },
  );
}

extension type PartnerAddressDto(Json json) {
  String toText() =>
      '${json['streetLine']}, ${json['wardName']}, ${json['provinceName']}';
}

extension type ApplicantDto(Json json) {
  Applicant toEntity() => Applicant(
    phone: json['phone'] as String,
    fullName: json['fullName'] as String,
  );
}

extension type PartnerApplicationDraftDto(Json json) {
  PartnerApplicationDraftDto.fromEntity(PartnerApplicationDraft draft)
    : json = {
        'orgType': enumCode(draft.orgType),
        'name': draft.name,
        'contactName': draft.contactName,
        'contactPhone': draft.contactPhone,
        'provinceCode': draft.provinceCode,
        'wardCode': draft.wardCode,
        'streetLine': draft.streetLine,
        'parentOrgCode': ?draft.parentOrgCode,
      };
}
