import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/domain/repositories/partner_application_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

extension PendingApplications on List<PartnerApplication> {
  bool get hasPending => any((application) => application.status == .pending);
}

class ApplicationsViewModel extends ChangeNotifier {
  ApplicationsViewModel(this._applications) {
    _changes = _applications.changes.listen((_) => load.reload());
  }

  final PartnerApplicationRepository _applications;
  late final StreamSubscription<void> _changes;

  late final load = Command0(_applications.listMine);
  late final cancel = Command1(_applications.cancel);

  @override
  void dispose() {
    unawaited(_changes.cancel());
    load.dispose();
    cancel.dispose();
    super.dispose();
  }
}
