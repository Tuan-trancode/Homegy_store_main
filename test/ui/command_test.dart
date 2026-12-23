import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/utils/result.dart';

void main() {
  const failure = AppFailure(.server, 'Lỗi');

  test('reports running, then the value', () async {
    final gate = Completer<Result<int>>();
    final command = Command0(() => gate.future);
    final states = <bool>[];
    command.addListener(() => states.add(command.running));
    final pending = command.execute();
    expect(command.running, isTrue);
    gate.complete(const .ok(1));
    await pending;
    expect(states, [true, false]);
    expect(command.completed, isTrue);
    expect(command.value, 1);
  });

  test('ignores a call while running', () async {
    final gate = Completer<Result<int>>();
    var calls = 0;
    final command = Command1((int value) {
      calls++;
      return gate.future;
    });
    final first = command.execute(1);
    expect(await command.execute(2), isNull);
    gate.complete(const .ok(1));
    await first;
    expect(calls, 1);
  });

  test('a reload while running runs the action once more', () async {
    final gates = [Completer<Result<int>>(), Completer<Result<int>>()];
    var calls = 0;
    final command = Command0(() => gates[calls++].future);
    final states = <bool>[];
    command.addListener(() => states.add(command.running));
    final pending = command.execute();
    await command.reload();
    await command.reload();
    expect(calls, 1);
    gates[0].complete(const .ok(1));
    await pumpEventQueue();
    expect(calls, 2);
    expect(command.running, isTrue);
    expect(command.value, isNull);
    gates[1].complete(const .ok(2));
    expect(await pending, isA<Ok<int>>());
    expect(calls, 2);
    expect(command.value, 2);
    expect(states, [true, false]);
  });

  test('a reload while idle runs the action once', () async {
    var calls = 0;
    final command = Command0(() async => Result.ok(++calls));
    await command.reload();
    expect(calls, 1);
    expect(command.value, 1);
  });

  test('keeps the last value next to a later failure', () async {
    var result = const Result.ok(1);
    final command = Command0(() async => result);
    await command.execute();
    result = const .error(failure);
    await command.execute();
    expect(command.completed, isFalse);
    expect(command.failure, failure);
    expect(command.value, 1);
    command.clear();
    expect(command.failure, isNull);
    expect(command.value, isNull);
  });

  test('stays silent once disposed', () async {
    final gate = Completer<Result<int>>();
    final command = Command0(() => gate.future);
    var notifications = 0;
    command.addListener(() => notifications++);
    final pending = command.execute();
    command.dispose();
    gate.complete(const .ok(1));
    expect(await pending, isA<Ok<int>>());
    expect(notifications, 1);
  });
}
