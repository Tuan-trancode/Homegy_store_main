import 'package:flutter_test_api/data/dtos/account_dto.dart';
import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/data/dtos/role_dto.dart';
import 'package:flutter_test_api/domain/models/account.dart';
import 'package:flutter_test_api/domain/models/member.dart';

extension type MemberDto(Json json) {
  Member toEntity() => Member(
    account: AccountDto(json['account'] as Json).toEntity(),
    status: json.readEnum('status', AccountStatus.values),
    roles: json.readList('roles', (item) => RoleRefDto(item).toEntity()),
  );
}
