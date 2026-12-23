import 'package:flutter_test_api/domain/models/invitation.dart';
import 'package:flutter_test_api/utils/result.dart';

abstract interface class InvitationRepository {
  Stream<void> get changes;

  Future<Result<List<Invitation>>> list();

  Future<Result<void>> accept(String id);

  Future<Result<void>> decline(String id);
}
