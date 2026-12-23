import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/province.dart';
import 'package:flutter_test_api/domain/repositories/geo_repository.dart';
import 'package:flutter_test_api/domain/repositories/partner_application_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';

class ApplicationFormViewModel extends ChangeNotifier {
  ApplicationFormViewModel(this._applications, this._geo);

  final PartnerApplicationRepository _applications;
  final GeoRepository _geo;

  late final provinces = Command0(_geo.provinces);
  late final submit = Command1(_applications.submit);

  Province? _province;
  Ward? _ward;
  Command0<List<Ward>>? _wards;

  Province? get province => _province;

  Ward? get ward => _ward;

  Command0<List<Ward>>? get wards => _wards;

  void selectProvince(Province province) {
    if (province.code == _province?.code) return;
    _province = province;
    _ward = null;
    _wards?.dispose();
    _wards = Command0(() => _geo.wards(province.code))..execute();
    notifyListeners();
  }

  void selectWard(Ward ward) {
    _ward = ward;
    notifyListeners();
  }

  @override
  void dispose() {
    provinces.dispose();
    submit.dispose();
    _wards?.dispose();
    super.dispose();
  }
}
