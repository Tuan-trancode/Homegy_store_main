import 'package:flutter_test_api/data/dtos/geo_dto.dart';
import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/domain/models/province.dart';
import 'package:flutter_test_api/domain/repositories/geo_repository.dart';
import 'package:flutter_test_api/utils/result.dart';

class GeoRepositoryImpl implements GeoRepository {
  GeoRepositoryImpl(this._api);

  final ApiClient _api;
  final _wards = <String, List<Ward>>{};
  List<Province>? _provinces;

  @override
  Future<Result<List<Province>>> provinces() async {
    if (_provinces case final provinces?) return .ok(provinces);
    final result = await _api.get(
      'geo/provinces',
      (json) => json.readList('items', (item) => ProvinceDto(item).toEntity()),
      public: true,
    );
    if (result case Ok(:final value)) _provinces = value;
    return result;
  }

  @override
  Future<Result<List<Ward>>> wards(String provinceCode) async {
    if (_wards[provinceCode] case final wards?) return .ok(wards);
    final result = await _api.get(
      'geo/provinces/${Uri.encodeComponent(provinceCode)}/wards',
      (json) => json.readList('items', (item) => WardDto(item).toEntity()),
      public: true,
    );
    if (result case Ok(:final value)) _wards[provinceCode] = value;
    return result;
  }
}
