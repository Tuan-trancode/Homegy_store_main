import 'package:flutter_test_api/domain/models/app_failure.dart';

final class VerifiedCode {
  const VerifiedCode({
    required this.phone,
    required this.code,
    required this.needsFullName,
  });

  final String phone;
  final String code;
  final bool needsFullName;
}

extension CodeRejection on AppFailure {
  bool get rejectsCode => switch (code) {
    'invalid-code' || 'invalid-activation' => true,
    _ => false,
  };
}
