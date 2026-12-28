import 'package:flutter_test_api/domain/models/paged.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/utils/result.dart';

abstract interface class PartnerApplicationRepository {
  Stream<void> get changes;

  Future<Result<List<PartnerApplication>>> listMine();

  Future<Result<void>> submit(PartnerApplicationDraft draft);

  Future<Result<void>> cancel(String id);

  Future<Result<Paged<PartnerApplication>>> listForReview(
    String orgId, {
    String? cursor,
  });

  Future<Result<void>> approve(String orgId, String id);

  Future<Result<void>> reject(String orgId, String id, String reason);
}
