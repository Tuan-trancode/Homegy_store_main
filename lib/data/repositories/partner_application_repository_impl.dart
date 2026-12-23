import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/data/dtos/paged_dto.dart';
import 'package:flutter_test_api/data/dtos/partner_application_dto.dart';
import 'package:flutter_test_api/data/repositories/change_publisher.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/domain/models/paged.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/domain/repositories/partner_application_repository.dart';
import 'package:flutter_test_api/utils/result.dart';

class PartnerApplicationRepositoryImpl
    with ChangePublisher
    implements PartnerApplicationRepository {
  PartnerApplicationRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<PartnerApplication>>> listMine() => _api.get(
    'me/partner-applications',
    (json) => json.readList(
      'items',
      (item) => PartnerApplicationDto(item).toEntity(),
    ),
  );

  @override
  Future<Result<void>> submit(PartnerApplicationDraft draft) => publishing(
    _api.postVoid(
      'partner-applications',
      body: PartnerApplicationDraftDto.fromEntity(draft).json,
    ),
  );

  @override
  Future<Result<void>> cancel(String id) => publishing(
    _api.postVoid('me/partner-applications/${Uri.encodeComponent(id)}/cancel'),
  );

  @override
  Future<Result<Paged<PartnerApplication>>> listForReview(
    String orgId, {
    String? cursor,
  }) => _api.get(
    _reviewPath(orgId),
    (json) => PagedDto(
      json,
    ).toEntity((item) => PartnerApplicationDto(item).toEntity()),
    query: {'cursor': ?cursor},
  );

  @override
  Future<Result<void>> approve(String orgId, String id) => publishing(
    _api.postVoid('${_reviewPath(orgId)}/${Uri.encodeComponent(id)}/approve'),
  );

  @override
  Future<Result<void>> reject(String orgId, String id, String reason) =>
      publishing(
        _api.postVoid(
          '${_reviewPath(orgId)}/${Uri.encodeComponent(id)}/reject',
          body: {'reason': reason},
        ),
      );

  static String _reviewPath(String orgId) =>
      'orgs/${Uri.encodeComponent(orgId)}/partner-applications';
}
