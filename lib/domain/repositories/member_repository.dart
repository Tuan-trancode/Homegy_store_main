import 'package:flutter_test_api/domain/models/member.dart';
import 'package:flutter_test_api/domain/models/paged.dart';
import 'package:flutter_test_api/utils/result.dart';

abstract interface class MemberRepository {
  Stream<void> get changes;

  Future<Result<Paged<Member>>> list(String orgId, {String? cursor});

  Future<Result<void>> invite(
    String orgId, {
    required String phone,
    required String fullName,
    required List<String> roleIds,
  });

  Future<Result<void>> setRoles(
    String orgId,
    String accountId,
    List<String> roleIds,
  );

  Future<Result<void>> disable(String orgId, String accountId);
}
