import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/domain/repositories/partner_application_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

class ApplicationReviewViewModel extends ChangeNotifier {
  ApplicationReviewViewModel(this._applications, this._orgId, this.application);

  final PartnerApplicationRepository _applications;
  final String _orgId;
  final PartnerApplication application;

  late final review = Command1<void, String?>(
    (rejectReason) => switch (rejectReason) {
      null => _applications.approve(_orgId, application.id),
      final reason => _applications.reject(_orgId, application.id, reason),
    },
  );

  static bool isClosed(AppFailure failure) => switch (failure.code) {
    'application-not-pending' || 'application-not-found' => true,
    _ => false,
  };

  @override
  void dispose() {
    review.dispose();
    super.dispose();
  }
}
