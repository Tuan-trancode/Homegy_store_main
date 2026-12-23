import 'package:flutter_test_api/domain/models/organization.dart';

enum ApplicationStatus { pending, approved, rejected, cancelled }

final class Applicant {
  const Applicant({required this.phone, required this.fullName});

  final String phone;
  final String fullName;
}

final class PartnerApplication {
  const PartnerApplication({
    required this.id,
    required this.orgType,
    required this.name,
    required this.contactName,
    required this.contactPhone,
    required this.address,
    required this.status,
    required this.rejectReason,
    required this.createdAt,
    required this.applicant,
  });

  final String id;
  final OrgType orgType;
  final String name;
  final String contactName;
  final String contactPhone;
  final String address;
  final ApplicationStatus status;
  final String? rejectReason;
  final DateTime createdAt;
  final Applicant? applicant;
}

final class PartnerApplicationDraft {
  const PartnerApplicationDraft({
    required this.orgType,
    required this.name,
    required this.contactName,
    required this.contactPhone,
    required this.provinceCode,
    required this.wardCode,
    required this.streetLine,
    required this.parentOrgCode,
  });

  final OrgType orgType;
  final String name;
  final String contactName;
  final String contactPhone;
  final String provinceCode;
  final String wardCode;
  final String streetLine;
  final String? parentOrgCode;
}
