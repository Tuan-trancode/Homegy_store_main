import 'package:flutter_test_api/data/dtos/organization_dto.dart';
import 'package:flutter_test_api/data/dtos/paged_dto.dart';
import 'package:flutter_test_api/data/repositories/change_publisher.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/repositories/dealer_repository.dart';
import 'package:flutter_test_api/utils/result.dart';

class DealerRepositoryImpl with ChangePublisher implements DealerRepository {
  DealerRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<Organization>>> list(String distributorId) async {
    final dealers = <Organization>[];
    var hasAccess = false;
    String? cursor;
    do {
      final page = await _api.get(
        'orgs',
        (json) =>
            PagedDto(json).toEntity((item) => OrganizationDto(item).toEntity()),
        query: {'limit': 100, 'cursor': ?cursor},
      );
      switch (page) {
        case Ok(:final value):
          hasAccess |= value.items.any((org) => org.id == distributorId);
          dealers.addAll(
            value.items.where(
              (org) => org.type == .dealer && org.parentOrgId == distributorId,
            ),
          );
          cursor = value.nextCursor;
        case Error(:final failure):
          return .error(failure);
      }
    } while (cursor != null);
    if (dealers.isEmpty && !hasAccess) {
      if (await get(distributorId) case Error(:final failure)) {
        return .error(failure);
      }
    }
    return .ok(dealers);
  }

  @override
  Future<Result<Organization>> get(String id) => _api.get(
    'orgs/${Uri.encodeComponent(id)}',
    (json) => OrganizationDto(json).toEntity(),
  );

  @override
  Future<Result<void>> suspend(String orgId, String dealerId, String reason) =>
      publishing(
        _api.postVoid(
          '${_dealerPath(orgId, dealerId)}/suspend',
          body: {'reason': reason},
        ),
      );

  @override
  Future<Result<void>> resume(String orgId, String dealerId) =>
      publishing(_api.postVoid('${_dealerPath(orgId, dealerId)}/resume'));

  static String _dealerPath(String orgId, String dealerId) =>
      'orgs/${Uri.encodeComponent(orgId)}'
      '/dealers/${Uri.encodeComponent(dealerId)}';
}
