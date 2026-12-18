import 'package:flutter_test_api/features/qr_scan/models/scanned_product_model.dart';

abstract interface class QrScanRepository {
  Future<List<ScannedProductModel>> fetchRecentScans();

  /// Đăng ký serial/QR vào tồn kho đại lý, trả về thông tin thiết bị.
  Future<ScannedProductModel> registerSerial(String serial);
}
