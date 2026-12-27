import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// Every import and export in [folder], as `file -> uri`, that [isAllowed]
/// rejects. Relative paths become `package:nhap/` ones first.
List<String> _violations(String folder, bool Function(String uri) isAllowed) {
  final found = <String>[];
  for (final file
      in Directory(folder)
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))) {
    final path = file.path.replaceAll(r'\', '/');
    final base = Uri.parse(path.replaceFirst('lib/', 'package:nhap/'));
    for (final match in _directive.allMatches(file.readAsStringSync())) {
      final uri = base.resolve(match.group(1)!).toString();
      if (!isAllowed(uri)) found.add('$path -> $uri');
    }
  }
  return found;
}

void main() {
  test('domain depends only on Dart and itself', () {
    expect(
      _violations(
        'lib/domain',
        (uri) =>
            uri.startsWith('dart:') || uri.startsWith('package:nhap/domain/'),
      ),
      isEmpty,
    );
  });

  test('shared widgets depend only on Flutter and core', () {
    expect(
      _violations(
        'lib/core/widgets',
        (uri) =>
            uri.startsWith('package:flutter/') ||
            uri.startsWith('package:nhap/core/'),
      ),
      isEmpty,
    );
  });

  test('features never import the data layer or a backend package', () {
    const forbidden = [
      'package:nhap/data/',
      'package:cloud_firestore',
      'package:firebase_',
      'package:google_sign_in',
    ];
    expect(
      _violations('lib/features', (uri) => !forbidden.any(uri.startsWith)),
      isEmpty,
    );
  });
}
