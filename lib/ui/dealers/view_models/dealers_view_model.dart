import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/repositories/dealer_repository.dart';
import 'package:flutter_test_api/domain/repositories/partner_application_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

class DealersViewModel extends ChangeNotifier {
  DealersViewModel(
    this._dealers,
    PartnerApplicationRepository applications,
    this.orgId,
  ) {
    _changes = applications.changes.listen((_) => load.reload());
  }

  final DealerRepository _dealers;
  final String orgId;
  late final StreamSubscription<void> _changes;

  late final load = Command0(() => _dealers.list(orgId));

  @override
  void dispose() {
    unawaited(_changes.cancel());
    load.dispose();
    super.dispose();
  }
}
