import 'package:flutter_test_api/data/dtos/member_dto.dart';
import 'package:flutter_test_api/data/dtos/paged_dto.dart';
import 'package:flutter_test_api/data/repositories/change_publisher.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/domain/models/member.dart';
import 'package:flutter_test_api/domain/models/paged.dart';
import 'package:flutter_test_api/domain/repositories/member_repository.dart';
import 'package:flutter_test_api/utils/result.dart';

class MemberRepositoryImpl with ChangePublisher implements MemberRepository {
  MemberRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Result<Paged<Member>>> list(String orgId, {String? cursor}) =>
      _api.get(
        '${_orgPath(orgId)}/members',
        (json) => PagedDto(json).toEntity((item) => MemberDto(item).toEntity()),
        query: {'cursor': ?cursor},
      );

  @override
  Future<Result<void>> invite(
    String orgId, {
    required String phone,
    required String fullName,
    required List<String> roleIds,
  }) => publishing(
    _api.postVoid(
      '${_orgPath(orgId)}/invitations',
      body: {'phone': phone, 'fullName': fullName, 'roleIds': roleIds},
    ),
  );

  @override
  Future<Result<void>> setRoles(
    String orgId,
    String accountId,
    List<String> roleIds,
  ) => publishing(
    _api.putVoid(
      '${_memberPath(orgId, accountId)}/roles',
      body: {'roleIds': roleIds},
    ),
  );

  @override
  Future<Result<void>> disable(String orgId, String accountId) =>
      publishing(_api.postVoid('${_memberPath(orgId, accountId)}/disable'));

  static String _orgPath(String orgId) => 'orgs/${Uri.encodeComponent(orgId)}';

  static String _memberPath(String orgId, String accountId) =>
      '${_orgPath(orgId)}/members/${Uri.encodeComponent(accountId)}';
}
