import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/utils/result.dart';

abstract class Command<T> extends ChangeNotifier {
  bool _running = false;
  bool _completed = false;
  bool _disposed = false;
  bool _stale = false;
  AppFailure? _failure;
  T? _value;

  bool get running => _running;

  bool get completed => _completed;

  AppFailure? get failure => _failure;

  T? get value => _value;

  void clear() {
    _completed = false;
    _failure = null;
    _value = null;
    notifyListeners();
  }

  void fail(AppFailure failure) {
    _completed = false;
    _failure = failure;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<Result<T>?> _run(Future<Result<T>> Function() action) async {
    if (_running) return null;
    _running = true;
    _completed = false;
    _failure = null;
    notifyListeners();
    try {
      Result<T> result;
      do {
        _stale = false;
        result = await action();
      } while (_stale && !_disposed);
      switch (result) {
        case Ok(:final value):
          _completed = true;
          _value = value;
        case Error(:final failure):
          _failure = failure;
      }
      return result;
    } finally {
      _running = false;
      if (!_disposed) notifyListeners();
    }
  }
}

final class Command0<T> extends Command<T> {
  Command0(this._action);

  final Future<Result<T>> Function() _action;

  Future<Result<T>?> execute() => _run(_action);

  Future<void> reload() async {
    _stale = true;
    await execute();
  }
}

final class Command1<T, A> extends Command<T> {
  Command1(this._action);

  final Future<Result<T>> Function(A argument) _action;

  Future<Result<T>?> execute(A argument) => _run(() => _action(argument));
}
