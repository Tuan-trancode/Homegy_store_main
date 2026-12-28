import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/repositories/partner_application_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/paged_list.dart';

class PendingApplicationsViewModel extends ChangeNotifier {
  PendingApplicationsViewModel(this._applications, this.orgId) {
    _changes = _applications.changes.listen((_) => applications.refresh());
  }

  final PartnerApplicationRepository _applications;
  final String orgId;
  late final StreamSubscription<void> _changes;

  late final applications = PagedList(
    (cursor) => _applications.listForReview(orgId, cursor: cursor),
  );

  @override
  void dispose() {
    unawaited(_changes.cancel());
    applications.dispose();
    super.dispose();
  }
}
