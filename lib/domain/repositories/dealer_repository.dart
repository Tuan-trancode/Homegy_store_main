import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/utils/result.dart';

abstract interface class DealerRepository {
  Stream<void> get changes;

  Future<Result<List<Organization>>> list(String distributorId);

  Future<Result<Organization>> get(String id);

  Future<Result<void>> suspend(String orgId, String dealerId, String reason);

  Future<Result<void>> resume(String orgId, String dealerId);
}
