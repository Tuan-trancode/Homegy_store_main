import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/repositories/invitation_repository.dart';
import 'package:flutter_test_api/domain/repositories/partner_application_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

class WelcomeViewModel extends ChangeNotifier {
  WelcomeViewModel(this._invitations, this._applications) {
    _subscriptions = [
      _invitations.changes.listen((_) => invitations.reload()),
      _applications.changes.listen((_) => applications.reload()),
    ];
  }

  final InvitationRepository _invitations;
  final PartnerApplicationRepository _applications;
  late final List<StreamSubscription<void>> _subscriptions;

  late final invitations = Command0(_invitations.list);
  late final applications = Command0(_applications.listMine);

  Future<void> refresh() =>
      Future.wait([invitations.execute(), applications.execute()]);

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    invitations.dispose();
    applications.dispose();
    super.dispose();
  }
}
