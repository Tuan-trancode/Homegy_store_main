import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/utils/result.dart';

import '../helpers/api_harness.dart';
import '../helpers/fake_backend.dart';

void main() {
  late ApiHarness harness;

  setUp(() async {
    harness = ApiHarness();
    await harness.signIn();
  });

  Future<AppFailure> failureFor(FakeHandler handler) async {
    harness.backend.on('GET', 'items', handler);
    final result = await harness.api.get(
      'items',
      (json) => json['name'] as String,
    );
    return (result as Error<String>).failure;
  }

  test('a write with body is sent as JSON', () async {
    harness.backend.on('PUT', 'items', (_) => jsonResponse({}));
    await harness.api.putVoid('items', body: {'name': 'a'});
    final request = harness.backend.requests.single;
    expect(request.body, {'name': 'a'});
    expect(request.headers[Headers.contentTypeHeader], 'application/json');
  });

  test('public requests carry no token and no idempotency key', () async {
    harness.backend.on('POST', 'items', (_) => jsonResponse({}));
    await harness.api.postVoid('items', body: {'a': 1}, public: true);
    final headers = harness.backend.requests.single.headers;
    expect(headers, isNot(contains('Authorization')));
    expect(headers, isNot(contains('Idempotency-Key')));
  });

  test('a public 401 is reported without refreshing', () async {
    harness.backend.on(
      'POST',
      'items',
      (_) => problemResponse(401, 'invalid-credentials', 'Sai mật khẩu'),
    );
    final result = await harness.api.postVoid('items', public: true);
    expect((result as Error).failure.message, 'Sai mật khẩu');
    expect(harness.backend.requests, hasLength(1));
  });

  test('problem details become a failure', () async {
    final failure = await failureFor(
      (_) => problemResponse(409, 'conflict', 'Đã tồn tại', detail: 'Mã NPP01'),
    );
    expect(failure.kind, FailureKind.conflict);
    expect(failure.code, 'conflict');
    expect(failure.message, 'Đã tồn tại\nMã NPP01');
  });

  test('the first field error wins over the title', () async {
    final failure = await failureFor(
      (_) => problemResponse(
        422,
        'validation',
        'Không hợp lệ',
        errors: ['Mã gồm 6 chữ số', 'Lỗi khác'],
      ),
    );
    expect(failure.kind, FailureKind.validation);
    expect(failure.message, 'Mã gồm 6 chữ số');
  });

  test('statuses map to failure kinds', () async {
    for (final (status, kind) in [
      (403, FailureKind.forbidden),
      (404, FailureKind.notFound),
      (400, FailureKind.validation),
      (429, FailureKind.server),
      (500, FailureKind.server),
    ]) {
      final failure = await failureFor(
        (_) => problemResponse(status, 'code', 'title'),
      );
      expect(failure.kind, kind);
    }
  });

  test('connection errors ask to check the network', () async {
    final failure = await failureFor((_) => throw connectionFailure());
    expect(failure.kind, FailureKind.network);
    expect(failure.message, startsWith('Không thể kết nối đến máy chủ'));
  });

  test('a non JSON error falls back to a generic message', () async {
    final failure = await failureFor(
      (_) => ResponseBody.fromString('<html>', 502),
    );
    expect(failure.message, 'Có lỗi xảy ra, vui lòng thử lại.');
  });

  test('an unexpected shape is reported as invalid data', () async {
    final failure = await failureFor((_) => jsonResponse({'name': 1}));
    expect(failure.message, 'Dữ liệu máy chủ không hợp lệ');
  });
}
