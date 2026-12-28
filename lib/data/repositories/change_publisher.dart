import 'dart:async';

import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/utils/result.dart';

mixin ChangePublisher {
  final _changes = StreamController<void>.broadcast(sync: true);

  Stream<void> get changes => _changes.stream;

  Future<Result<void>> publishing(Future<Result<void>> command) async {
    final result = await command;
    if (result
        case Ok() ||
            Error(
              failure: AppFailure(kind: .conflict || .forbidden || .notFound),
            )) {
      _changes.add(null);
    }
    return result;
  }
}
