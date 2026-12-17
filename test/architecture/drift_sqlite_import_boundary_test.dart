import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Phase 2.6 storage boundary (scope: lib/ only).
///
/// 1. Only lib/infrastructure/database/ may import or export package:drift*
///    or package:sqlite3* (prefix match: also drift_dev, sqlite3_flutter_libs).
/// 2. wafferly_database.dart and wafferly_database_holder.dart may be imported
///    or exported only by lib/main.dart and by lib/infrastructure/database/.
const _databaseDirectory = 'lib/infrastructure/database/';
const _restrictedTargets = <String>{
  'lib/infrastructure/database/wafferly_database.dart',
  'lib/infrastructure/database/wafferly_database_holder.dart',
};
const _restrictedImporters = <String>{'lib/main.dart'};

final _directive = RegExp(r'^\s*(?:import|export)\b[^;]*;', multiLine: true);
final _uriLiteral = RegExp(r'''['"]([^'"]+)['"]''');

void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();

  Iterable<({String file, String uri})> directiveUris() sync* {
    for (final file in files) {
      final path = file.path.replaceAll('\\', '/');
      final source = file.readAsStringSync();
      for (final directive in _directive.allMatches(source)) {
        for (final literal in _uriLiteral.allMatches(directive.group(0)!)) {
          yield (file: path, uri: literal.group(1)!);
        }
      }
    }
  }

  test('only lib/infrastructure/database/ imports drift or sqlite3', () {
    final allowedHits = <String>[];
    final violations = <String>[];

    for (final hit in directiveUris()) {
      final isStorageLibrary =
          hit.uri.startsWith('package:drift') ||
          hit.uri.startsWith('package:sqlite3');
      if (!isStorageLibrary) continue;
      if (hit.file.startsWith(_databaseDirectory)) {
        allowedHits.add('${hit.file} -> ${hit.uri}');
      } else {
        violations.add('${hit.file} -> ${hit.uri}');
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'package:drift / package:sqlite3 may only be imported or exported '
          'inside $_databaseDirectory',
    );
    expect(
      allowedHits,
      contains(
        'lib/infrastructure/database/wafferly_database.dart -> '
        'package:drift/drift.dart',
      ),
      reason: 'The scan must see the known allowed import (non-vacuous).',
    );
  });

  test('database and holder are reachable only from main.dart', () {
    final importers = <String>[];
    final violations = <String>[];

    for (final hit in directiveUris()) {
      final target = _resolveToLibPath(hit.file, hit.uri);
      if (target == null || !_restrictedTargets.contains(target)) continue;
      importers.add('${hit.file} -> $target');
      final allowed =
          _restrictedImporters.contains(hit.file) ||
          hit.file.startsWith(_databaseDirectory);
      if (!allowed) violations.add('${hit.file} -> $target');
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Only lib/main.dart and $_databaseDirectory may import or export '
          'the Drift database or its holder.',
    );
    expect(
      importers,
      contains(
        'lib/main.dart -> '
        'lib/infrastructure/database/wafferly_database_holder.dart',
      ),
      reason: 'The scan must see main.dart importing the holder.',
    );
  });
}

/// Maps a directive URI to a repository path under lib/, or null when the
/// URI points outside this package.
String? _resolveToLibPath(String importer, String uri) {
  if (uri.startsWith('package:wafferly/')) {
    return 'lib/${uri.substring('package:wafferly/'.length)}';
  }
  if (uri.contains(':')) return null;

  final segments = importer.split('/')..removeLast();
  for (final part in uri.split('/')) {
    if (part == '..') {
      if (segments.isNotEmpty) segments.removeLast();
    } else if (part != '.' && part.isNotEmpty) {
      segments.add(part);
    }
  }
  return segments.join('/');
}
