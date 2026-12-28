import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/invitation.dart';
import 'package:flutter_test_api/domain/repositories/invitation_repository.dart';
import 'package:flutter_test_api/domain/use_cases/accept_invitation.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

class InvitationsViewModel extends ChangeNotifier {
  InvitationsViewModel(this._invitations, this._acceptInvitation) {
    _changes = _invitations.changes.listen((_) => load.reload());
  }

  final InvitationRepository _invitations;
  final AcceptInvitation _acceptInvitation;
  late final StreamSubscription<void> _changes;

  late final load = Command0(_invitations.list);
  late final accept = Command1<void, Invitation>(_acceptInvitation.call);
  late final decline = Command1(_invitations.decline);

  @override
  void dispose() {
    unawaited(_changes.cancel());
    load.dispose();
    accept.dispose();
    decline.dispose();
    super.dispose();
  }
}
