enum OrgType { brand, distributor, dealer }

enum OrgStatus { active, suspended, terminated }

final class OrganizationRef {
  const OrganizationRef({
    required this.id,
    required this.type,
    required this.code,
    required this.name,
  });

  final String id;
  final OrgType type;
  final String code;
  final String name;
}

final class Organization extends OrganizationRef {
  const Organization({
    required super.id,
    required super.type,
    required super.code,
    required super.name,
    required this.parentOrgId,
    required this.status,
  });

  final String? parentOrgId;
  final OrgStatus status;
}
