import 'package:flutter_test_api/features/qr_scan/models/scanned_product_model.dart';
import 'package:flutter_test_api/features/qr_scan/repositories/qr_scan_repository.dart';

/// Dữ liệu giả lập — dùng tạm khi chưa có API.
class MockQrScanRepository implements QrScanRepository {
  MockQrScanRepository({this.latency = const Duration(milliseconds: 300)});

  final Duration latency;

  static const Map<String, String> _productNameBySkuPrefix = {
    'HG-SW3': 'Công tắc cảm ứng 3 nút',
    'HG-HUB': 'Bộ điều khiển trung tâm',
    'HG-DOOR': 'Cảm biến cửa thông minh',
    'HG-SKT': 'Ổ cắm âm tường thông minh',
  };

  late final List<ScannedProductModel> _store = [
    ScannedProductModel(
      serial: 'HG-SW3-2026-00912',
      productName: 'Công tắc cảm ứng 3 nút',
      scannedAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    ScannedProductModel(
      serial: 'HG-HUB-2026-00345',
      productName: 'Bộ điều khiển trung tâm',
      scannedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  @override
  Future<List<ScannedProductModel>> fetchRecentScans() async {
    await Future<void>.delayed(latency);
    return List.unmodifiable(_store);
  }

  @override
  Future<ScannedProductModel> registerSerial(String serial) async {
    await Future<void>.delayed(latency);

    final normalized = serial.trim().toUpperCase();
    final productName = _productNameBySkuPrefix.entries
        .firstWhere(
          (entry) => normalized.startsWith(entry.key),
          orElse: () => const MapEntry('', 'Thiết bị Homegy (Demo)'),
        )
        .value;

    final product = ScannedProductModel(
      serial: normalized,
      productName: productName,
      scannedAt: DateTime.now(),
    );
    _store.insert(0, product);
    return product;
  }
}
