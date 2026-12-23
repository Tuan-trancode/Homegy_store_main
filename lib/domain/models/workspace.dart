import 'package:flutter_test_api/domain/models/account.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/models/role.dart';

enum AppPermission {
  catalogView('catalog.view'),
  memberView('member.view'),
  memberInvite('member.invite'),
  memberManageRoles('member.manage_roles'),
  memberDisable('member.disable'),
  roleView('role.view'),
  roleManage('role.manage'),
  partnerApprove('partner.approve'),
  partnerSuspend('partner.suspend');

  const AppPermission(this.code);

  final String code;
}

final class Workspace {
  const Workspace({
    required this.organization,
    required this.roles,
    required this.permissions,
  });

  static final _capabilityBound = {
    AppPermission.memberDisable.code,
    AppPermission.partnerApprove.code,
    AppPermission.partnerSuspend.code,
  };

  final Organization organization;
  final List<RoleRef> roles;
  final Set<String> permissions;

  bool can(AppPermission permission) => permissions.contains(permission.code);

  bool get canInviteMembers =>
      can(.memberInvite) && can(.memberManageRoles) && can(.roleView);

  bool canGrant(Iterable<String> codes) =>
      codes.toSet().difference(_capabilityBound).every(permissions.contains);
}

final class Profile {
  const Profile({
    required this.account,
    required this.workspaces,
    required this.hasBrandMembership,
  });

  final Account account;
  final List<Workspace> workspaces;
  final bool hasBrandMembership;
}
