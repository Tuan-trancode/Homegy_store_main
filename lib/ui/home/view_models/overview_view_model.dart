import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/repositories/invitation_repository.dart';
import 'package:flutter_test_api/domain/repositories/partner_application_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/view_models/paged_list.dart';

class OverviewViewModel extends ChangeNotifier {
  OverviewViewModel(
    this._invitations,
    this._applications, {
    required this.orgId,
    required this.reviewsApplications,
  }) {
    _subscriptions = [
      _invitations.changes.listen((_) => invitations.reload()),
      _applications.changes.listen((_) => _refreshPending()),
    ];
  }

  final InvitationRepository _invitations;
  final PartnerApplicationRepository _applications;
  final String orgId;
  final bool reviewsApplications;
  late final List<StreamSubscription<void>> _subscriptions;

  late final invitations = Command0(_invitations.list);
  late final pending = PagedList(
    (cursor) => _applications.listForReview(orgId, cursor: cursor),
  );

  Future<void> refresh() =>
      Future.wait([invitations.execute(), _refreshPending()]);

  Future<void> _refreshPending() async {
    if (reviewsApplications) await pending.refresh();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    invitations.dispose();
    pending.dispose();
    super.dispose();
  }
}
