class QrScanStrings {
  const QrScanStrings._();

  static const String title = 'Quét QR đại lý';
  static const String placeholder =
      'Khung Quét QR đại lý (chưa gắn camera & API nhập kho).';
  static const String scannerHint = 'Đưa mã QR sản phẩm vào khung quét';
  static const String manualTitle = 'Hoặc nhập mã Serial / QR thủ công';
  static const String manualHint = 'VD: HG-SW3-2026-00999';
  static const String addButton = 'Thêm';
  static const String recentTitle = 'Sản phẩm vừa quét gần đây';
  static const String recentEmpty = 'Chưa quét sản phẩm nào';
  static const String serialRequired = 'Vui lòng nhập mã Serial / QR';
  static const String addSuccess = 'Đã thêm sản phẩm vào kho đại lý';

  static const String cameraSheetTitle = 'Camera quét QR';
  static const String cameraSheetMessage =
      'Sẽ mở camera quét mã QR trên vỏ hộp thiết bị để tự động nhập kho khi tích hợp thư viện camera & API.';
  static const String flashSheetTitle = 'Đèn flash hỗ trợ quét';
  static const String flashSheetMessage =
      'Bật/tắt đèn flash khi tích hợp camera quét QR.';
  static const String gallerySheetTitle = 'Chọn ảnh QR từ thư viện';
  static const String gallerySheetMessage =
      'Cho phép chọn ảnh chứa mã QR thiết bị từ thư viện máy.';
}
