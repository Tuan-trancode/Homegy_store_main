const allPermissions = [
  'catalog.view',
  'member.view',
  'member.invite',
  'member.manage_roles',
  'member.disable',
  'role.view',
  'role.manage',
  'partner.approve',
  'partner.suspend',
];

Map<String, Object?> tokensJson(String suffix) => {
  'tokenType': 'Bearer',
  'accessToken': 'access-$suffix',
  'expiresIn': 900,
  'refreshToken': 'refresh-$suffix',
};

Map<String, Object?> accountJson({
  String id = 'account-1',
  String phone = '+84912345678',
  String fullName = 'Nguyễn Văn A',
  String status = 'ACTIVE',
}) => {'id': id, 'phone': phone, 'fullName': fullName, 'status': status};

Map<String, Object?> organizationJson({
  String id = 'org-1',
  String type = 'DISTRIBUTOR',
  String code = 'NPP01',
  String name = 'Điện máy Minh Phát',
  String? parentOrgId,
  String status = 'ACTIVE',
}) => {
  'id': id,
  'type': type,
  'code': code,
  'name': name,
  'parentOrgId': parentOrgId,
  'status': status,
};

Map<String, Object?> roleRefJson({
  String id = 'role-1',
  String code = 'owner',
  String name = 'Chủ cửa hàng',
}) => {'id': id, 'code': code, 'name': name};

Map<String, Object?> roleJson({
  String id = 'role-1',
  String code = 'owner',
  String name = 'Chủ cửa hàng',
  bool isSystem = true,
  List<String> permissions = allPermissions,
}) => {
  ...roleRefJson(id: id, code: code, name: name),
  'orgType': 'DISTRIBUTOR',
  'isSystem': isSystem,
  'permissions': permissions,
};

Map<String, Object?> membershipJson({
  Map<String, Object?>? organization,
  List<String> permissions = allPermissions,
}) => {
  'organization': organization ?? organizationJson(),
  'roles': [roleRefJson()],
  'permissions': permissions,
};

Map<String, Object?> meJson({List<Map<String, Object?>>? memberships}) => {
  'account': accountJson(),
  'organizations': memberships ?? [membershipJson()],
};

Map<String, Object?> memberJson({
  String id = 'account-2',
  String fullName = 'Trần Thị B',
  String status = 'ACTIVE',
}) => {
  'account': accountJson(id: id, phone: '+84987654321', fullName: fullName),
  'status': status,
  'roles': [roleRefJson()],
};

Map<String, Object?> invitationJson({String orgId = 'org-1'}) => {
  'id': 'invitation-1',
  'organization': {
    'id': orgId,
    'type': 'DEALER',
    'code': 'DL01',
    'name': 'Cửa hàng Hoa Sen',
  },
  'roles': [roleRefJson()],
  'expiresAt': '2026-12-30T03:00:00Z',
};

Map<String, Object?> applicationJson({
  String id = 'application-1',
  String status = 'PENDING',
  String? rejectReason,
  Map<String, Object?>? applicant,
}) => {
  'id': id,
  'orgType': 'DEALER',
  'name': 'Cửa hàng Hoa Sen',
  'contactName': 'Nguyễn Văn A',
  'contactPhone': '+84912345678',
  'address': {
    'provinceCode': '01',
    'provinceName': 'Hà Nội',
    'wardCode': '00001',
    'wardName': 'Phường Ba Đình',
    'streetLine': '12 Phan Đình Phùng',
  },
  'parentOrgId': null,
  'status': status,
  'rejectReason': rejectReason,
  'createdOrgId': null,
  'createdAt': '2026-12-20T03:00:00Z',
  'reviewedAt': null,
  'applicant': ?applicant,
};

Map<String, Object?> categoryJson({
  String id = 'category-1',
  String? parentId,
  String name = 'Công tắc',
}) => {
  'id': id,
  'parentId': parentId,
  'name': name,
  'sortOrder': 0,
  'status': 'ACTIVE',
};

Map<String, Object?> skuJson({
  String id = 'sku-1',
  String code = 'CT-01-TR',
  Map<String, String> attributes = const {'Màu': 'Trắng'},
  String? barcode = '8930000000011',
  int? caseQuantity = 20,
  String trackingMode = 'SERIAL_QR',
}) => {
  'id': id,
  'productId': 'product-1',
  'code': code,
  'attributes': attributes,
  'barcode': barcode,
  'caseQuantity': caseQuantity,
  'trackingMode': trackingMode,
  'status': 'ACTIVE',
  'createdAt': '2026-12-20T03:00:00Z',
  'updatedAt': '2026-12-20T03:00:00Z',
};

Map<String, Object?> productJson({
  String id = 'product-1',
  String categoryId = 'category-1',
  String name = 'Công tắc cảm ứng 1 nút',
  String? description = 'Công tắc cảm ứng mặt kính',
  List<Map<String, Object?>> specs = const [
    {'name': 'Điện áp', 'value': '220 V'},
  ],
  String? installationGuide = 'Ngắt điện trước khi lắp.',
  int warrantyMonths = 24,
  List<Map<String, Object?>>? skus,
}) => {
  'id': id,
  'categoryId': categoryId,
  'name': name,
  'description': description,
  'specs': specs,
  'installationGuide': installationGuide,
  'warrantyMonths': warrantyMonths,
  'vatRate': '8.00',
  'deviceModelCode': null,
  'status': 'ACTIVE',
  'createdAt': '2026-12-20T03:00:00Z',
  'updatedAt': '2026-12-20T03:00:00Z',
  'skus': skus ?? [skuJson()],
};

Map<String, Object?> pageJson(
  List<Map<String, Object?>> items, {
  String? nextCursor,
}) => {'items': items, 'nextCursor': nextCursor};
