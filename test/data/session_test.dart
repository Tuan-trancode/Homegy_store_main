import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/data/services/session_manager.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/domain/models/session_status.dart';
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
    backend
      ..on('POST', 'auth/refresh', (_) => jsonResponse(tokensJson('2')))
      ..on('POST', 'auth/logout', (_) => emptyResponse());
  });

  void requireToken(String method, String path, String token) => backend.on(
    method,
    path,
    (request) => request.accessToken == token
        ? jsonResponse({'items': <Object?>[]})
        : problemResponse(401, 'unauthorized', 'Phiên hết hạn'),
  );

  Future<Result<int>> getItems() => harness.api.get(
    'items',
    (json) => (json['items'] as List<Object?>).length,
  );

  Future<void> untilSent(String method, String path) async {
    while (backend.sent(method, path).isEmpty) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('five parallel 401 responses refresh exactly once', () async {
    requireToken('GET', 'items', 'access-2');
    final results = await Future.wait([for (var i = 0; i < 5; i++) getItems()]);
    expect(results, everyElement(isA<Ok<int>>()));
    expect(backend.sent('GET', 'items'), hasLength(10));
    expect(backend.sent('POST', 'auth/refresh').single.body, {
      'refreshToken': 'refresh-1',
    });
    expect(await harness.storage.read(), (
      accessToken: 'access-2',
      refreshToken: 'refresh-2',
    ));
  });

  test('a late 401 of the old token does not refresh again', () async {
    final slow = Completer<void>();
    requireToken('GET', 'items', 'access-2');
    backend.on('GET', 'slow', (request) async {
      if (request.accessToken == 'access-2') return jsonResponse({});
      await slow.future;
      return problemResponse(401, 'unauthorized', 'Phiên hết hạn');
    });
    final pending = harness.api.get('slow', (json) => json);
    await untilSent('GET', 'slow');
    await getItems();
    slow.complete();
    expect(await pending, isA<Ok<Object?>>());
    expect(backend.sent('POST', 'auth/refresh'), hasLength(1));
  });

  test('a write keeps its idempotency key when sent again', () async {
    requireToken('POST', 'items', 'access-2');
    await harness.api.postVoid('items', body: {'name': 'a'});
    await harness.api.postVoid('items', body: {'name': 'a'});
    final keys = [
      for (final request in backend.sent('POST', 'items'))
        request.headers['Idempotency-Key'],
    ];
    expect(keys, hasLength(3));
    expect(keys[0], isNotNull);
    expect(keys[1], keys[0]);
    expect(keys[2], isNot(keys[0]));
    expect(backend.sent('POST', 'items')[1].body, {'name': 'a'});
  });

  test('a second 401 is reported without another refresh', () async {
    requireToken('GET', 'items', 'never');
    final result = await getItems();
    expect((result as Error).failure.kind, FailureKind.unauthorized);
    expect(backend.sent('GET', 'items'), hasLength(2));
    expect(backend.sent('POST', 'auth/refresh'), hasLength(1));
  });

  test('a rejected refresh signs out and clears storage', () async {
    final statuses = <SessionStatus>[];
    harness.session.statusChanges.listen(statuses.add);
    requireToken('GET', 'items', 'access-2');
    backend.on(
      'POST',
      'auth/refresh',
      (_) => problemResponse(401, 'unauthorized', 'Phiên hết hạn'),
    );
    final result = await getItems();
    expect((result as Error).failure.kind, FailureKind.unauthorized);
    expect(statuses, [SessionStatus.signedOut]);
    expect(harness.session.accessToken, isNull);
    expect(await harness.storage.read(), isNull);
  });

  test('losing the network while refreshing keeps the session', () async {
    requireToken('GET', 'items', 'access-2');
    backend.on('POST', 'auth/refresh', (_) => throw connectionFailure());
    final result = await getItems();
    expect((result as Error).failure.kind, FailureKind.network);
    expect(harness.session.status, SessionStatus.signedIn);
    backend.on('POST', 'auth/refresh', (_) => jsonResponse(tokensJson('2')));
    expect(await getItems(), isA<Ok<int>>());
  });

  test('closing during a refresh revokes the newest token', () async {
    final gate = Completer<void>();
    requireToken('GET', 'items', 'access-2');
    backend.on('POST', 'auth/refresh', (_) async {
      await gate.future;
      return jsonResponse(tokensJson('2'));
    });
    final pending = getItems();
    await untilSent('POST', 'auth/refresh');
    final closing = harness.session.close();
    gate.complete();
    await closing;
    expect(await pending, isA<Error<int>>());
    await pumpEventQueue();
    expect(backend.sent('GET', 'items'), hasLength(1));
    expect(backend.sent('POST', 'auth/logout').single.body, {
      'refreshToken': 'refresh-2',
    });
    expect(harness.session.status, SessionStatus.signedOut);
    expect(await harness.storage.read(), isNull);
  });

  test('closing does not wait for the server to revoke the session', () async {
    final gate = Completer<void>();
    backend.on('POST', 'auth/logout', (_) async {
      await gate.future;
      return emptyResponse();
    });
    var closed = false;
    final closing = harness.session.close().then((_) => closed = true);
    await pumpEventQueue();
    expect(backend.sent('POST', 'auth/logout'), hasLength(1));
    expect(closed, isTrue);
    gate.complete();
    await closing;
  });

  test('a request of an earlier session is never sent again', () async {
    final gate = Completer<void>();
    backend.on('GET', 'items', (_) async {
      await gate.future;
      return problemResponse(401, 'unauthorized', 'Phiên hết hạn');
    });
    final pending = getItems();
    await untilSent('GET', 'items');
    await harness.session.close();
    await harness.session.open((
      accessToken: 'access-9',
      refreshToken: 'refresh-9',
    ));
    gate.complete();
    expect(await pending, isA<Error<int>>());
    expect(backend.sent('GET', 'items'), hasLength(1));
    expect(backend.sent('POST', 'auth/refresh'), isEmpty);
    expect(harness.session.accessToken, 'access-9');
  });

  test('logout failure still ends the local session', () async {
    backend.on('POST', 'auth/logout', (_) => throw connectionFailure());
    await harness.session.close();
    await pumpEventQueue();
    expect(harness.session.status, SessionStatus.signedOut);
  });

  group('restore', () {
    Future<SessionManager> restored() async {
      final session = SessionManager(backend.createDio(), harness.storage);
      await session.restore();
      return session;
    }

    test('reopens a stored session', () async {
      final session = await restored();
      expect(session.status, SessionStatus.signedIn);
      expect(session.accessToken, 'access-1');
    });

    test('treats unreadable storage as signed out', () async {
      FlutterSecureStorage.setMockInitialValues({'session': '{broken'});
      final session = await restored();
      expect(session.status, SessionStatus.signedOut);
      expect(await harness.storage.read(), isNull);
    });
  });
}
