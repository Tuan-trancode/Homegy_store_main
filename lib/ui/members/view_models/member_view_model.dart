import 'package:flutter_test_api/domain/models/member.dart';
import 'package:flutter_test_api/domain/repositories/member_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/members/view_models/role_selection_view_model.dart';

class MemberViewModel extends RoleSelectionViewModel {
  MemberViewModel(this._members, super.roles, super.orgId, this.member)
    : super(selected: member.roles.map((role) => role.id));

  final MemberRepository _members;
  final Member member;

  late final saveRoles = Command0(
    () => _members.setRoles(orgId, member.account.id, [...selectedRoleIds]),
  );

  late final disable = Command0(
    () => _members.disable(orgId, member.account.id),
  );

  @override
  void dispose() {
    saveRoles.dispose();
    disable.dispose();
    super.dispose();
  }
}
