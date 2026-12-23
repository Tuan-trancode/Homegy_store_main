import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeHandler = FutureOr<ResponseBody> Function(FakeRequest request);

final class FakeRequest {
  const FakeRequest({
    required this.method,
    required this.path,
    required this.query,
    required this.headers,
    required this.body,
  });

  final String method;
  final String path;
  final Map<String, String> query;
  final Map<String, Object?> headers;
  final Object? body;

  String? get accessToken =>
      (headers['Authorization'] as String?)?.replaceFirst('Bearer ', '');
}

class FakeBackend implements HttpClientAdapter {
  static const baseUrl = 'https://api.test/api/v1/';

  final requests = <FakeRequest>[];
  final _handlers = <String, FakeHandler>{};

  void on(String method, String path, FakeHandler handler) =>
      _handlers['$method $path'] = handler;

  FakeHandler handler(String method, String path) =>
      _handlers['$method $path']!;

  List<FakeRequest> sent(String method, String path) => [
    for (final request in requests)
      if (request.method == method && request.path == path) request,
  ];

  Dio createDio() =>
      Dio(BaseOptions(baseUrl: baseUrl))..httpClientAdapter = this;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = await requestStream?.expand((chunk) => chunk).toList();
    final request = FakeRequest(
      method: options.method,
      path: options.uri.path.replaceFirst('/api/v1/', ''),
      query: options.uri.queryParameters,
      headers: Map.of(options.headers),
      body: bytes == null ? null : jsonDecode(utf8.decode(bytes)),
    );
    requests.add(request);
    final handler = _handlers['${request.method} ${request.path}'];
    if (handler == null) {
      throw StateError('No handler for ${request.method} ${request.path}');
    }
    return handler(request);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(Object? body, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );

ResponseBody problemResponse(
  int status,
  String code,
  String title, {
  String? detail,
  List<String> errors = const [],
}) => ResponseBody.fromString(
  jsonEncode({
    'type': 'urn:homegy:problem:$code',
    'title': title,
    'status': status,
    'code': code,
    'detail': ?detail,
    if (errors.isNotEmpty)
      'errors': [
        for (final message in errors) {'path': '', 'message': message},
      ],
  }),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/problem+json; charset=utf-8'],
  },
);

ResponseBody emptyResponse() => ResponseBody.fromString('', 204);

DioException connectionFailure() => DioException.connectionError(
  requestOptions: RequestOptions(),
  reason: 'offline',
);
