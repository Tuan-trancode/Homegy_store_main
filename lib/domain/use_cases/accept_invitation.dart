import 'package:flutter_test_api/domain/models/invitation.dart';
import 'package:flutter_test_api/domain/repositories/invitation_repository.dart';
import 'package:flutter_test_api/domain/repositories/workspace_repository.dart';
import 'package:flutter_test_api/utils/result.dart';

final class AcceptInvitation {
  const AcceptInvitation(this._invitations, this._workspaces);

  final InvitationRepository _invitations;
  final WorkspaceRepository _workspaces;

  Future<Result<void>> call(Invitation invitation) async {
    final accepted = await _invitations.accept(invitation.id);
    if (accepted is Error) return accepted;
    final loaded = await _workspaces.load();
    if (loaded is Ok) await _workspaces.select(invitation.organization.id);
    return loaded;
  }
}
