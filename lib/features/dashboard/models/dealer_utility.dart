import 'package:flutter/material.dart';

/// Các mục tiện ích đại lý (tham khảo app Hunonic).
///
/// Khi có màn hình thật, bổ sung `route` để điều hướng bằng go_router.
enum DealerUtility {
  membership(
    icon: Icons.workspace_premium_outlined,
    title: 'Thông tin đại lý & Hạng thành viên',
    subtitle: 'Hạng đại lý, mức chiết khấu, thông tin cửa hàng',
  ),
  warranty(
    icon: Icons.verified_user_outlined,
    title: 'Quản lý & Kích hoạt bảo hành',
    subtitle: 'Tra cứu serial bảo hành điện tử cho khách',
  ),
  support(
    icon: Icons.menu_book_outlined,
    title: 'Hướng dẫn sử dụng & Hỗ trợ kỹ thuật',
    subtitle: 'Tài liệu đấu nối thiết bị, sơ đồ kỹ thuật',
  ),
  security(
    icon: Icons.security_outlined,
    title: 'Cài đặt thông báo & Bảo mật',
    subtitle: 'Đổi mật khẩu, tuỳ chọn nhận thông báo',
  );

  final IconData icon;
  final String title;
  final String subtitle;

  const DealerUtility({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}
