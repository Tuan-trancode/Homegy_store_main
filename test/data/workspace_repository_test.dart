import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/data/repositories/invitation_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/workspace_repository_impl.dart';
import 'package:flutter_test_api/domain/models/invitation.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/use_cases/accept_invitation.dart';
import 'package:flutter_test_api/utils/result.dart';

import '../helpers/api_harness.dart';
import '../helpers/fake_backend.dart';
import '../helpers/fake_settings_repository.dart';
import '../helpers/fixtures.dart';

void main() {
  late ApiHarness harness;
  late FakeSettingsRepository settings;
  late WorkspaceRepositoryImpl repository;
  late int changes;

  setUp(() async {
    harness = ApiHarness();
    settings = FakeSettingsRepository();
    repository = WorkspaceRepositoryImpl(
      harness.api,
      harness.session,
      settings,
    );
    changes = 0;
    repository.changes.listen((_) => changes++);
    await harness.signIn();
    harness.backend.on('POST', 'auth/logout', (_) => emptyResponse());
  });

  void answerMe(List<Map<String, Object?>> memberships) => harness.backend.on(
    'GET',
    'me',
    (_) => jsonResponse(meJson(memberships: memberships)),
  );

  Map<String, Object?> dealer(String id) => membershipJson(
    organization: organizationJson(id: id, type: 'DEALER'),
  );

  test('brand memberships are hidden but reported', () async {
    answerMe([
      membershipJson(
        organization: organizationJson(id: 'b', type: 'BRAND'),
      ),
      dealer('d1'),
    ]);
    await repository.load();
    expect(repository.profile?.hasBrandMembership, isTrue);
    expect(repository.profile?.workspaces, hasLength(1));
    expect(repository.current?.organization.id, 'd1');
    expect(changes, 1);
  });

  test('the selected organization survives a reload', () async {
    answerMe([dealer('d1'), dealer('d2')]);
    await repository.load();
    await repository.select('d2');
    await repository.load();
    expect(repository.current?.organization.id, 'd2');
    expect(settings.selectedOrgId, 'd2');
    answerMe([dealer('d1')]);
    await repository.load();
    expect(repository.current?.organization.id, 'd1');
  });

  test('a failed reload keeps the current profile', () async {
    answerMe([dealer('d1')]);
    await repository.load();
    harness.backend.on('GET', 'me', (_) => throw connectionFailure());
    expect(await repository.load(), isA<Error<void>>());
    expect(repository.current?.organization.id, 'd1');
  });

  test('an older response does not replace a newer profile', () async {
    final gate = Completer<void>();
    harness.backend.on('GET', 'me', (_) async {
      await gate.future;
      return jsonResponse(meJson(memberships: [dealer('d1')]));
    });
    final older = repository.load();
    await pumpEventQueue();
    answerMe([dealer('d2')]);
    await repository.load();
    gate.complete();
    await older;
    expect(repository.current?.organization.id, 'd2');
    expect(changes, 1);
  });

  for (final (status, code) in [(403, 'forbidden'), (404, 'org-not-found')]) {
    test('a request refused with $code reloads permissions once', () async {
      answerMe([dealer('d1')]);
      await repository.load();
      answerMe([dealer('d2')]);
      harness.backend.on(
        'GET',
        'denied',
        (_) => problemResponse(status, code, 'Không có quyền'),
      );
      await harness.api.get('denied', (json) => json);
      await pumpEventQueue();
      expect(repository.current?.organization.id, 'd2');
      expect(harness.backend.sent('GET', 'me'), hasLength(2));
    });
  }

  test('a missing item does not reload permissions', () async {
    answerMe([dealer('d1')]);
    await repository.load();
    harness.backend.on(
      'GET',
      'missing',
      (_) => problemResponse(404, 'member-not-found', 'Không tìm thấy'),
    );
    await harness.api.get('missing', (json) => json);
    await pumpEventQueue();
    expect(harness.backend.sent('GET', 'me'), hasLength(1));
  });

  for (final (status, code) in [(403, 'forbidden'), (404, 'org-not-found')]) {
    test('a profile request refused with $code does not loop', () async {
      answerMe([dealer('d1')]);
      await repository.load();
      harness.backend.on(
        'GET',
        'me',
        (_) => problemResponse(status, code, 'Không có quyền'),
      );
      await repository.load();
      await pumpEventQueue();
      expect(harness.backend.sent('GET', 'me'), hasLength(3));
    });
  }

  test('signing out clears the profile', () async {
    answerMe([dealer('d1')]);
    await repository.load();
    await harness.session.close();
    expect(repository.profile, isNull);
    expect(repository.current, isNull);
  });

  test('a response of an earlier session is dropped', () async {
    final gate = Completer<void>();
    harness.backend.on('GET', 'me', (_) async {
      await gate.future;
      return jsonResponse(meJson());
    });
    final pending = repository.load();
    await harness.session.close();
    await harness.signIn();
    gate.complete();
    expect(await pending, isA<Error<void>>());
    expect(repository.profile, isNull);
  });

  group('accepting an invitation', () {
    final invitation = Invitation(
      id: 'i',
      organization: const OrganizationRef(
        id: 'd2',
        type: .dealer,
        code: 'DL02',
        name: 'Cửa hàng Hoa Sen',
      ),
      roles: const [],
      expiresAt: DateTime.utc(2027),
    );

    Future<Result<void>> accept() => AcceptInvitation(
      InvitationRepositoryImpl(harness.api),
      repository,
    )(invitation);

    setUp(
      () => harness.backend.on(
        'POST',
        'me/invitations/i/accept',
        (_) => jsonResponse({}),
      ),
    );

    test('selects the joined organization', () async {
      answerMe([dealer('d1'), dealer('d2')]);
      expect(await accept(), isA<Ok<void>>());
      expect(repository.current?.organization.id, 'd2');
    });

    test('selects nothing when the reload fails', () async {
      harness.backend.on('GET', 'me', (_) => throw connectionFailure());
      expect(await accept(), isA<Error<void>>());
      expect(settings.selectedOrgId, isNull);
    });

    test('does not reload when the invitation is refused', () async {
      harness.backend.on(
        'POST',
        'me/invitations/i/accept',
        (_) => problemResponse(404, 'invitation-not-found', 'Không tìm thấy'),
      );
      expect(await accept(), isA<Error<void>>());
      expect(harness.backend.sent('GET', 'me'), isEmpty);
    });
  });
}
