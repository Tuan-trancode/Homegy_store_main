import 'package:flutter_test_api/domain/models/organization.dart';

extension OrgTypeLabel on OrgType {
  String get label => switch (this) {
    .brand => 'Hãng',
    .distributor => 'Nhà phân phối',
    .dealer => 'Đại lý',
  };
}
