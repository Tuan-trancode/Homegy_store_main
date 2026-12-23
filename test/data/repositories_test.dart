import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/data/repositories/auth_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/catalog_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/dealer_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/geo_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/invitation_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/member_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/partner_application_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/role_repository_impl.dart';
import 'package:flutter_test_api/domain/models/account.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/domain/models/product.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/utils/result.dart';

import '../helpers/api_harness.dart';
import '../helpers/fake_backend.dart';
import '../helpers/fixtures.dart';

void main() {
  late ApiHarness harness;
  late FakeBackend backend;

  setUp(() async {
    harness = ApiHarness();
    backend = harness.backend;
    await harness.signIn();
  });

  T valueOf<T>(Result<T> result) => (result as Ok<T>).value;

  group('codes are checked before anything else', () {
    late AuthRepositoryImpl auth;

    setUp(() => auth = AuthRepositoryImpl(harness.api, harness.session));

    test('a requested code belongs to its phone', () async {
      backend.on(
        'POST',
        'auth/phone/otp',
        (_) =>
            jsonResponse({'expiresInSeconds': 300, 'resendAfterSeconds': 60}),
      );
      final ticket = valueOf(await auth.requestOtp('0912345678'));
      expect(ticket.phone, '0912345678');
      expect(ticket.resendAfter, const Duration(minutes: 1));
    });

    for (final needsFullName in [true, false]) {
      test('a phone code reports needsFullName $needsFullName', () async {
        backend.on(
          'POST',
          'auth/phone/check',
          (_) => jsonResponse({'needsFullName': needsFullName}),
        );
        final verified = valueOf(
          await auth.checkPhoneCode(phone: '0912345678', code: '123456'),
        );
        expect(verified.phone, '0912345678');
        expect(verified.code, '123456');
        expect(verified.needsFullName, needsFullName);
        final request = backend.sent('POST', 'auth/phone/check').single;
        expect(request.body, {'phone': '0912345678', 'code': '123456'});
        expect(request.accessToken, isNull);
      });
    }

    test('an activation code always needs a name', () async {
      backend.on('POST', 'auth/activate/check', (_) => emptyResponse());
      final verified = valueOf(
        await auth.checkActivationCode(phone: '0912345678', code: '123456'),
      );
      expect(verified.needsFullName, isTrue);
      final request = backend.sent('POST', 'auth/activate/check').single;
      expect(request.body, {'phone': '0912345678', 'code': '123456'});
      expect(request.accessToken, isNull);
    });

    for (final code in ['invalid-code', 'invalid-activation']) {
      test('$code rejects the code', () async {
        backend.on(
          'POST',
          'auth/activate/check',
          (_) => problemResponse(400, code, 'Mã không đúng'),
        );
        final result = await auth.checkActivationCode(phone: '', code: '');
        expect((result as Error).failure.rejectsCode, isTrue);
      });
    }
  });

  test('commands without body send neither body nor content type', () async {
    final api = harness.api;
    final commands = {
      'orgs/o/members/a/disable': () =>
          MemberRepositoryImpl(api).disable('o', 'a'),
      'me/invitations/i/accept': () =>
          InvitationRepositoryImpl(api).accept('i'),
      'me/invitations/i/decline': () =>
          InvitationRepositoryImpl(api).decline('i'),
      'me/partner-applications/p/cancel': () =>
          PartnerApplicationRepositoryImpl(api).cancel('p'),
      'orgs/o/partner-applications/p/approve': () =>
          PartnerApplicationRepositoryImpl(api).approve('o', 'p'),
      'orgs/o/dealers/d/resume': () =>
          DealerRepositoryImpl(api).resume('o', 'd'),
    };
    for (final MapEntry(key: path, value: run) in commands.entries) {
      backend.on('POST', path, (_) => jsonResponse({}));
      expect(await run(), isA<Ok<void>>(), reason: path);
      final request = backend.sent('POST', path).single;
      expect(request.body, isNull, reason: path);
      expect(
        request.headers.keys.map((key) => key.toLowerCase()),
        isNot(contains(Headers.contentTypeHeader)),
        reason: path,
      );
      expect(request.headers['Idempotency-Key'], isNotNull, reason: path);
    }
  });

  group('members', () {
    test('are paged with the cursor', () async {
      backend.on(
        'GET',
        'orgs/org-1/members',
        (_) => jsonResponse(pageJson([memberJson()], nextCursor: 'next')),
      );
      final repository = MemberRepositoryImpl(harness.api);
      final page = valueOf(await repository.list('org-1', cursor: 'start'));
      expect(page.nextCursor, 'next');
      expect(page.items.single.account.fullName, 'Trần Thị B');
      expect(page.items.single.status, AccountStatus.active);
      expect(backend.requests.single.query, {'cursor': 'start'});
    });

    test('announce changes after success and conflict only', () async {
      final repository = MemberRepositoryImpl(harness.api);
      var changes = 0;
      repository.changes.listen((_) => changes++);
      Future<void> inviteWith(FakeHandler handler) {
        backend.on('POST', 'orgs/org-1/invitations', handler);
        return repository.invite(
          'org-1',
          phone: '0987654321',
          fullName: 'Trần Thị B',
          roleIds: ['role-1'],
        );
      }

      await inviteWith((_) => jsonResponse({}, status: 201));
      expect(changes, 1);
      await inviteWith((_) => problemResponse(409, 'already-member', 'Đã có'));
      expect(changes, 2);
      await inviteWith((_) => problemResponse(422, 'validation', 'Sai'));
      expect(changes, 2);
      expect(backend.requests.first.body, {
        'phone': '0987654321',
        'fullName': 'Trần Thị B',
        'roleIds': ['role-1'],
      });
    });

    test('replace roles with PUT', () async {
      backend.on(
        'PUT',
        'orgs/org-1/members/account-2/roles',
        (_) => jsonResponse({'roles': <Object?>[]}),
      );
      await MemberRepositoryImpl(
        harness.api,
      ).setRoles('org-1', 'account-2', ['role-2']);
      expect(backend.requests.single.body, {
        'roleIds': ['role-2'],
      });
    });
  });

  group('dealers', () {
    test('follow every page and keep only own dealers', () async {
      backend.on(
        'GET',
        'orgs',
        (request) => jsonResponse(
          request.query.containsKey('cursor')
              ? pageJson([
                  organizationJson(
                    id: 'd2',
                    type: 'DEALER',
                    parentOrgId: 'org-1',
                  ),
                  organizationJson(
                    id: 'd3',
                    type: 'DEALER',
                    parentOrgId: 'other',
                  ),
                ])
              : pageJson([
                  organizationJson(),
                  organizationJson(
                    id: 'd1',
                    type: 'DEALER',
                    parentOrgId: 'org-1',
                  ),
                ], nextCursor: 'next'),
        ),
      );
      final dealers = valueOf(
        await DealerRepositoryImpl(harness.api).list('org-1'),
      );
      expect(dealers.map((dealer) => dealer.id), ['d1', 'd2']);
      expect(backend.requests.map((request) => request.query), [
        {'limit': '100'},
        {'limit': '100', 'cursor': 'next'},
      ]);
    });

    test('fail as a whole when a later page fails', () async {
      backend.on(
        'GET',
        'orgs',
        (request) => request.query.containsKey('cursor')
            ? problemResponse(500, 'internal-error', 'Lỗi hệ thống')
            : jsonResponse(pageJson([], nextCursor: 'next')),
      );
      expect(
        await DealerRepositoryImpl(harness.api).list('org-1'),
        isA<Error<List<Organization>>>(),
      );
    });

    test('are suspended with a reason', () async {
      backend.on('POST', 'orgs/o/dealers/d/suspend', (_) => jsonResponse({}));
      await DealerRepositoryImpl(harness.api).suspend('o', 'd', 'Nợ quá hạn');
      expect(backend.requests.single.body, {'reason': 'Nợ quá hạn'});
    });
  });

  group('partner applications', () {
    test('are submitted without an empty parent code', () async {
      backend.on(
        'POST',
        'partner-applications',
        (_) => jsonResponse({}, status: 201),
      );
      await PartnerApplicationRepositoryImpl(harness.api).submit(
        const PartnerApplicationDraft(
          orgType: .dealer,
          name: 'Cửa hàng Hoa Sen',
          contactName: 'Nguyễn Văn A',
          contactPhone: '0912345678',
          provinceCode: '01',
          wardCode: '00001',
          streetLine: '12 Phan Đình Phùng',
          parentOrgCode: null,
        ),
      );
      expect(backend.requests.single.body, {
        'orgType': 'DEALER',
        'name': 'Cửa hàng Hoa Sen',
        'contactName': 'Nguyễn Văn A',
        'contactPhone': '0912345678',
        'provinceCode': '01',
        'wardCode': '00001',
        'streetLine': '12 Phan Đình Phùng',
      });
    });

    test('decode address, status and reason', () async {
      backend.on(
        'GET',
        'me/partner-applications',
        (_) => jsonResponse({
          'items': [
            applicationJson(status: 'REJECTED', rejectReason: 'Thiếu giấy tờ'),
          ],
        }),
      );
      final application = valueOf(
        await PartnerApplicationRepositoryImpl(harness.api).listMine(),
      ).single;
      expect(application.status, ApplicationStatus.rejected);
      expect(application.rejectReason, 'Thiếu giấy tờ');
      expect(application.address, '12 Phan Đình Phùng, Phường Ba Đình, Hà Nội');
      expect(application.applicant, isNull);
    });

    test('under review carry the applicant and accept a reason', () async {
      backend
        ..on(
          'GET',
          'orgs/o/partner-applications',
          (_) => jsonResponse(
            pageJson([
              applicationJson(
                applicant: {
                  'id': 'account-3',
                  'phone': '+84911111111',
                  'fullName': 'Lê Văn C',
                },
              ),
            ]),
          ),
        )
        ..on(
          'POST',
          'orgs/o/partner-applications/p/reject',
          (_) => jsonResponse({}),
        );
      final repository = PartnerApplicationRepositoryImpl(harness.api);
      final page = valueOf(await repository.listForReview('o'));
      expect(page.items.single.applicant?.fullName, 'Lê Văn C');
      await repository.reject('o', 'p', 'Sai địa bàn');
      expect(backend.requests.last.body, {'reason': 'Sai địa bàn'});
    });
  });

  group('catalog', () {
    test('products are filtered without sending a status', () async {
      backend.on(
        'GET',
        'orgs/o/catalog/products',
        (_) => jsonResponse(pageJson([productJson()], nextCursor: 'next')),
      );
      final repository = CatalogRepositoryImpl(harness.api);
      final page = valueOf(
        await repository.products(
          'o',
          query: 'công tắc',
          categoryId: 'category-1',
          cursor: 'start',
        ),
      );
      await repository.products('o');
      expect(page.nextCursor, 'next');
      expect(backend.requests.map((request) => request.query), [
        {'q': 'công tắc', 'categoryId': 'category-1', 'cursor': 'start'},
        <String, String>{},
      ]);
    });

    test('a product is decoded with its codes', () async {
      backend.on(
        'GET',
        'orgs/o/catalog/products/product-1',
        (_) => jsonResponse(
          productJson(
            description: null,
            skus: [
              skuJson(),
              skuJson(
                id: 'sku-2',
                barcode: null,
                caseQuantity: null,
                trackingMode: 'QUANTITY',
              ),
            ],
          ),
        ),
      );
      final product = valueOf(
        await CatalogRepositoryImpl(harness.api).product('o', 'product-1'),
      );
      expect(product.description, isNull);
      expect(product.vatRate, '8.00');
      expect(product.specs.single.value, '220 V');
      expect(product.skus.first.attributes, {'Màu': 'Trắng'});
      expect(product.skus.map((sku) => sku.trackingMode), [
        TrackingMode.serialQr,
        TrackingMode.quantity,
      ]);
      expect(product.skus.last.caseQuantity, isNull);
    });

    test('categories keep their parent', () async {
      backend.on(
        'GET',
        'orgs/o/catalog/categories',
        (_) => jsonResponse({
          'items': [
            categoryJson(),
            categoryJson(id: 'category-2', parentId: 'category-1'),
          ],
        }),
      );
      final categories = valueOf(
        await CatalogRepositoryImpl(harness.api).categories('o'),
      );
      expect(categories.map((category) => category.parentId), [
        null,
        'category-1',
      ]);
    });
  });

  test('invitations are decoded', () async {
    backend.on(
      'GET',
      'me/invitations',
      (_) => jsonResponse({
        'items': [invitationJson()],
      }),
    );
    final invitation = valueOf(
      await InvitationRepositoryImpl(harness.api).list(),
    ).single;
    expect(invitation.organization.type, OrgType.dealer);
    expect(invitation.roles.single.name, 'Chủ cửa hàng');
    expect(invitation.expiresAt, DateTime.utc(2026, 12, 30, 3));
  });

  test('roles and permissions are decoded and created', () async {
    backend
      ..on(
        'GET',
        'orgs/o/roles',
        (_) => jsonResponse({
          'items': [
            roleJson(permissions: ['member.view']),
          ],
        }),
      )
      ..on(
        'GET',
        'permissions',
        (_) => jsonResponse({
          'items': [
            {
              'code': 'member.view',
              'description': 'Xem thành viên',
              'orgTypes': ['DISTRIBUTOR', 'DEALER'],
              'access': 'READ',
            },
          ],
        }),
      )
      ..on('POST', 'orgs/o/roles', (_) => jsonResponse({}, status: 201));
    final repository = RoleRepositoryImpl(harness.api);
    expect(valueOf(await repository.list('o')).single.permissions, [
      'member.view',
    ]);
    expect(valueOf(await repository.permissions()).single.orgTypes, [
      OrgType.distributor,
      OrgType.dealer,
    ]);
    await repository.create(
      'o',
      code: 'thu_kho',
      name: 'Thủ kho',
      permissions: ['member.view'],
    );
    expect(backend.requests.last.body, {
      'code': 'thu_kho',
      'name': 'Thủ kho',
      'permissions': ['member.view'],
    });
  });

  test('geography is cached only after success', () async {
    final repository = GeoRepositoryImpl(harness.api);
    backend.on('GET', 'geo/provinces', (_) => throw connectionFailure());
    expect(await repository.provinces(), isA<Error<Object?>>());
    backend
      ..on(
        'GET',
        'geo/provinces',
        (_) => jsonResponse({
          'items': [
            {'code': '01', 'name': 'Hà Nội'},
          ],
        }),
      )
      ..on(
        'GET',
        'geo/provinces/01/wards',
        (_) => jsonResponse({
          'provinceCode': '01',
          'items': [
            {'code': '00001', 'name': 'Phường Ba Đình'},
          ],
        }),
      );
    for (var i = 0; i < 2; i++) {
      expect(valueOf(await repository.provinces()).single.name, 'Hà Nội');
      expect(valueOf(await repository.wards('01')).single.code, '00001');
    }
    expect(backend.sent('GET', 'geo/provinces'), hasLength(2));
    expect(backend.sent('GET', 'geo/provinces/01/wards'), hasLength(1));
  });
}
