import 'package:flutter_test_api/domain/models/account.dart';
import 'package:flutter_test_api/domain/models/role.dart';

final class Member {
  const Member({
    required this.account,
    required this.status,
    required this.roles,
  });

  final Account account;
  final AccountStatus status;
  final List<RoleRef> roles;
}
