import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/app.dart';
import 'package:flutter_test_api/config/dependencies.dart';
import 'package:flutter_test_api/data/services/session_storage.dart';
import 'package:flutter_test_api/domain/repositories/settings_repository.dart';

import 'fake_backend.dart';
import 'fake_settings_repository.dart';
import 'fixtures.dart';

FakeBackend backendWithMe({List<Map<String, Object?>>? memberships}) =>
    FakeBackend()
      ..on('GET', 'me', (_) => jsonResponse(meJson(memberships: memberships)))
      ..on('POST', 'auth/logout', (_) => emptyResponse());

extension AppTester on WidgetTester {
  Future<void> pumpApp(
    FakeBackend backend, {
    bool signedIn = true,
    SettingsRepository? settings,
    double textScale = 1,
  }) async {
    view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
    FlutterSecureStorage.setMockInitialValues({
      if (signedIn) 'session': jsonEncode(tokensJson('1')),
    });
    await pumpWidget(
      App(
        providers: createProviders(
          apiDio: backend.createDio(),
          sessionDio: backend.createDio(),
          sessionStorage: const SessionStorage(FlutterSecureStorage()),
          settings: settings ?? FakeSettingsRepository(),
        ),
      ),
    );
    await pumpAndSettle();
  }

  Finder field(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(TextField));

  bool hasFocus(String label) => widget<EditableText>(
    find.descendant(of: field(label), matching: find.byType(EditableText)),
  ).focusNode.hasFocus;

  Future<void> fill(String label, String value) =>
      enterText(field(label), value);

  Future<void> leaveAndReturn() async {
    for (final state in const <AppLifecycleState>[
      .inactive,
      .hidden,
      .paused,
      .hidden,
      .inactive,
      .resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    await pumpAndSettle();
  }

  Future<void> tapText(String text) => tapOn(find.text(text));

  Future<void> tapOn(Finder finder) async {
    if (!any(finder)) {
      await scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await ensureVisible(finder.last);
    await pumpAndSettle();
    await tap(finder.last);
    await pumpAndSettle();
  }
}
