import 'package:flutter_test_api/domain/models/province.dart';
import 'package:flutter_test_api/utils/result.dart';

abstract interface class GeoRepository {
  Future<Result<List<Province>>> provinces();

  Future<Result<List<Ward>>> wards(String provinceCode);
}
