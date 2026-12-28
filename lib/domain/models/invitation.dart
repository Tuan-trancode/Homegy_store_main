import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/models/role.dart';

final class Invitation {
  const Invitation({
    required this.id,
    required this.organization,
    required this.roles,
    required this.expiresAt,
  });

  final String id;
  final OrganizationRef organization;
  final List<RoleRef> roles;
  final DateTime expiresAt;
}
