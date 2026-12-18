import 'package:flutter_test_api/core/viewmodel/base_viewmodel.dart';
import 'package:flutter_test_api/features/qr_scan/constants/qr_scan_strings.dart';
import 'package:flutter_test_api/features/qr_scan/models/scanned_product_model.dart';
import 'package:flutter_test_api/features/qr_scan/repositories/qr_scan_repository.dart';

class QrScanViewModel extends BaseViewModel {
  QrScanViewModel({required this._repository});

  final QrScanRepository _repository;

  List<ScannedProductModel> _recentScans = const [];
  bool _isSubmitting = false;

  List<ScannedProductModel> get recentScans => _recentScans;
  bool get isSubmitting => _isSubmitting;

  Future<void> loadRecentScans() async {
    setLoading(true);
    try {
      _recentScans = await _repository.fetchRecentScans();
    } catch (error) {
      setError(error);
    } finally {
      setLoading(false);
    }
  }

  /// Trả về `true` nếu thêm thành công (để UI xoá ô nhập).
  Future<bool> submitSerial(String rawSerial) async {
    final serial = rawSerial.trim();
    if (serial.isEmpty) {
      setError(QrScanStrings.serialRequired);
      return false;
    }

    _isSubmitting = true;
    resetMessages();
    notifyListeners();

    try {
      final product = await _repository.registerSerial(serial);
      _recentScans = [product, ..._recentScans];
      setSuccess(QrScanStrings.addSuccess);
      return true;
    } catch (error) {
      setError(error);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
