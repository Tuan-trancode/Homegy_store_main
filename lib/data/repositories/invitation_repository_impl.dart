import 'package:flutter_test_api/data/dtos/invitation_dto.dart';
import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/data/repositories/change_publisher.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/domain/models/invitation.dart';
import 'package:flutter_test_api/domain/repositories/invitation_repository.dart';
import 'package:flutter_test_api/utils/result.dart';

class InvitationRepositoryImpl
    with ChangePublisher
    implements InvitationRepository {
  InvitationRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<Invitation>>> list() => _api.get(
    'me/invitations',
    (json) => json.readList('items', (item) => InvitationDto(item).toEntity()),
  );

  @override
  Future<Result<void>> accept(String id) => publishing(
    _api.postVoid('me/invitations/${Uri.encodeComponent(id)}/accept'),
  );

  @override
  Future<Result<void>> decline(String id) => publishing(
    _api.postVoid('me/invitations/${Uri.encodeComponent(id)}/decline'),
  );
}
