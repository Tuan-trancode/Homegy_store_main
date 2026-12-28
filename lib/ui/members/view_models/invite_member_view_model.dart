import 'package:flutter_test_api/domain/repositories/member_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/members/view_models/role_selection_view_model.dart';

typedef InviteForm = ({String phone, String fullName});

class InviteMemberViewModel extends RoleSelectionViewModel {
  InviteMemberViewModel(this._members, super.roles, super.orgId);

  final MemberRepository _members;

  late final invite = Command1<void, InviteForm>(
    (form) => _members.invite(
      orgId,
      phone: form.phone,
      fullName: form.fullName,
      roleIds: [...selectedRoleIds],
    ),
  );

  @override
  void dispose() {
    invite.dispose();
    super.dispose();
  }
}
