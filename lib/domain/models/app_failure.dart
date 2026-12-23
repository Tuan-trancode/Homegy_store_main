enum FailureKind {
  network,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  server,
}

final class AppFailure implements Exception {
  const AppFailure(this.kind, this.message, {this.code});

  final FailureKind kind;
  final String message;
  final String? code;
}
