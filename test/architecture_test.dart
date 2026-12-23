import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _app = 'package:flutter_test_api/';

final _directive = RegExp("^(?:import|export) '([^']+)'", multiLine: true);
final _token = RegExp(
  "r'[^'\\n]*'|r\"[^\"\\n]*\"|'''[\\s\\S]*?'''|\"\"\"[\\s\\S]*?\"\"\""
  "|'(?:\\\\.|[^'\\\\\\n])*'|\"(?:\\\\.|[^\"\\\\\\n])*\""
  '|//[^\\n]*|/\\*[\\s\\S]*?\\*/',
);

Iterable<File> _dartFiles(String root) => Directory(root)
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'));

Iterable<String> _comments(String source) => _token
    .allMatches(source)
    .map((match) => match[0]!)
    .where((token) => token.startsWith('//') || token.startsWith('/*'));

List<String> _violations(
  String folder,
  bool Function(String import) isAllowed, {
  String within = '',
}) => [
  for (final file in _dartFiles('lib/$folder'))
    if (file.path.contains(within))
      for (final match in _directive.allMatches(file.readAsStringSync()))
        if (!isAllowed(match[1]!)) '${file.path}: ${match[1]}',
];

bool _isApp(String import, List<String> folders) =>
    folders.any((folder) => import.startsWith('$_app$folder'));

void main() {
  test('utils only depends on the failure model', () {
    expect(
      _violations(
        'utils',
        (import) =>
            import.startsWith('dart:') ||
            _isApp(import, ['utils/', 'domain/models/app_failure.dart']),
      ),
      isEmpty,
    );
  });

  test('domain is pure Dart', () {
    expect(
      _violations(
        'domain',
        (import) =>
            import.startsWith('dart:') || _isApp(import, ['domain/', 'utils/']),
      ),
      isEmpty,
    );
  });

  test('data does not depend on flutter, ui, routing or config', () {
    expect(
      _violations(
        'data',
        (import) => import.startsWith(_app)
            ? _isApp(import, ['data/', 'domain/', 'utils/'])
            : !import.startsWith('package:flutter/'),
      ),
      isEmpty,
    );
  });

  test('ui does not depend on data, config or infrastructure packages', () {
    const packages = [
      'dart:',
      'package:flutter/',
      'package:go_router/',
      'package:provider/',
    ];
    expect(
      _violations(
        'ui',
        (import) => import.startsWith(_app)
            ? _isApp(import, [
                'ui/',
                'domain/',
                'utils/',
                'routing/routes.dart',
              ])
            : packages.any(import.startsWith),
      ),
      isEmpty,
    );
  });

  test('view models do not know widgets', () {
    expect(
      _violations(
        'ui',
        within: '/view_models/',
        (import) =>
            import.startsWith('dart:') ||
            import == 'package:flutter/foundation.dart' ||
            _isApp(import, ['ui/', 'domain/', 'utils/']) &&
                !import.contains('/widgets/'),
      ),
      isEmpty,
    );
  });

  test('routing does not depend on data or config', () {
    expect(
      _violations('routing', (import) => !_isApp(import, ['data/', 'config/'])),
      isEmpty,
    );
  });

  test('comment scanner ignores urls inside strings', () {
    expect(_comments("final url = 'https://api.test';"), isEmpty);
    expect(_comments('final a = 1; // note'), hasLength(1));
    expect(_comments('/* note */ final a = 1;'), hasLength(1));
  });

  test('source has no comments', () {
    expect([
      for (final root in ['lib', 'test'])
        for (final file in _dartFiles(root))
          for (final comment in _comments(file.readAsStringSync()))
            '${file.path}: $comment',
    ], isEmpty);
  });
}
