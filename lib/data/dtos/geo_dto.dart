import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/domain/models/province.dart';

extension type ProvinceDto(Json json) {
  Province toEntity() =>
      Province(code: json['code'] as String, name: json['name'] as String);
}

extension type WardDto(Json json) {
  Ward toEntity() =>
      Ward(code: json['code'] as String, name: json['name'] as String);
}
