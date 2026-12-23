import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/domain/models/account.dart';

extension type AccountDto(Json json) {
  Account toEntity() => Account(
    id: json['id'] as String,
    phone: json['phone'] as String,
    fullName: json['fullName'] as String,
    status: json.readEnum('status', AccountStatus.values),
  );
}
