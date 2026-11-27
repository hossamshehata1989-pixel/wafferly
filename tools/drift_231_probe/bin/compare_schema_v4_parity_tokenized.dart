import 'dart:io';

import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../lib/schema_v4_database.dart';

void expect(bool condition, String message) {
  if (!condition) throw StateError(message);
  stdout.writeln('PASS: $message');
}

bool isOptionalTableAliasAs(List<String> tokens, int index) {
  if (index < 2 || index + 1 >= tokens.length || tokens[index] != 'I:as') {
    return false;
  }

  // The token following AS must be an identifier.
  if (!tokens[index + 1].startsWith('I:')) {
    return false;
  }

  var tableEnd = index - 1;
  if (!tokens[tableEnd].startsWith('I:')) {
    return false;
  }

  // Walk backwards over schema-qualified table names.
  while (tableEnd >= 2 &&
      tokens[tableEnd - 1] == 'P:.' &&
      tokens[tableEnd - 2].startsWith('I:')) {
    tableEnd -= 2;
  }

  if (tableEnd == 0) {
    return false;
  }

  final introducer = tokens[tableEnd - 1];
  return introducer == 'I:from' ||
      introducer == 'I:join' ||
      introducer == 'I:update';
}

String canonicalSql(String input) {
  // Compare SQLite DDL as a token stream, not as formatted source text.
  // SQLite treats unquoted and quoted identifiers case-insensitively; spacing
  // around punctuation is insignificant. String literals remain byte-for-byte
  // significant because their contents can change CHECK/trigger behavior.
  final tokens = <String>[];
  final numberPattern = RegExp(
    r'(?:0[xX][0-9A-Fa-f]+|(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)(?:[eE][+-]?[0-9]+)?)',
  );
  const multiCharOperators = [
    '->>',
    '->',
    '<=',
    '>=',
    '<>',
    '!=',
    '==',
    '||',
    '<<',
    '>>',
  ];
  var i = 0;

  bool isWordCode(int code) =>
      (code >= 48 && code <= 57) ||
      (code >= 65 && code <= 90) ||
      (code >= 97 && code <= 122) ||
      code == 95 || // _
      code == 36 || // $
      code >= 128; // permit non-ASCII identifier characters

  while (i < input.length) {
    final char = input[i];
    final code = input.codeUnitAt(i);

    // Whitespace is not significant between SQL tokens.
    if (char.trim().isEmpty) {
      i++;
      continue;
    }

    // SQL line comment.
    if (input.startsWith('--', i)) {
      final newline = input.indexOf('\n', i + 2);
      i = newline == -1 ? input.length : newline + 1;
      continue;
    }

    // SQL block comment.
    if (input.startsWith('/*', i)) {
      final close = input.indexOf('*/', i + 2);
      i = close == -1 ? input.length : close + 2;
      continue;
    }

    // Single-quoted string literal: preserve its exact contents and case.
    if (char == "'") {
      final start = i;
      i++;
      while (i < input.length) {
        if (input[i] == "'") {
          if (i + 1 < input.length && input[i + 1] == "'") {
            i += 2; // escaped quote inside the literal
            continue;
          }
          i++;
          break;
        }
        i++;
      }
      tokens.add('S:${input.substring(start, i)}');
      continue;
    }

    // Quoted SQLite identifier: normalize quotes and identifier case.
    if (char == '"' || char == '`' || char == '[') {
      final closeChar = char == '[' ? ']' : char;
      final identifier = StringBuffer();
      i++;
      while (i < input.length) {
        if (input[i] == closeChar) {
          // SQLite permits doubled quote/backtick escapes. Bracket quoting
          // has no corresponding portable escape form.
          if (char != '[' &&
              i + 1 < input.length &&
              input[i + 1] == closeChar) {
            identifier.write(closeChar);
            i += 2;
            continue;
          }
          i++;
          break;
        }
        identifier.write(input[i]);
        i++;
      }
      tokens.add('I:${identifier.toString().toLowerCase()}');
      continue;
    }

    // Numeric literals are scanned before identifiers so 1.25 and 1 . 25
    // cannot collapse to the same token sequence.
    if ((code >= 48 && code <= 57) ||
        (char == '.' &&
            i + 1 < input.length &&
            input.codeUnitAt(i + 1) >= 48 &&
            input.codeUnitAt(i + 1) <= 57)) {
      final match = numberPattern.matchAsPrefix(input, i);
      if (match != null) {
        final number = match.group(0)!;
        tokens.add('N:$number');
        i += number.length;
        continue;
      }
    }

    // Preserve multi-character SQL operators as single tokens.
    String? matchedOperator;
    for (final operator in multiCharOperators) {
      if (input.startsWith(operator, i)) {
        matchedOperator = operator;
        break;
      }
    }
    if (matchedOperator != null) {
      tokens.add('P:$matchedOperator');
      i += matchedOperator.length;
      continue;
    }

    // Unquoted identifier or keyword.
    if (isWordCode(code)) {
      final start = i;
      while (i < input.length && isWordCode(input.codeUnitAt(i))) {
        i++;
      }
      tokens.add('I:${input.substring(start, i).toLowerCase()}');
      continue;
    }

    // Punctuation/operators are retained in order; whitespace around them
    // has already been discarded.
    tokens.add('P:$char');
    i++;
  }

  final normalizedTokens = <String>[];
  for (var index = 0; index < tokens.length; index++) {
    if (isOptionalTableAliasAs(tokens, index)) {
      continue;
    }
    normalizedTokens.add(tokens[index]);
  }

  return normalizedTokens.join('\u001f');
}

Future<Map<String, String>> driftObjects(SchemaV4Database db) async {
  final rows = await db.customSelect('''
    SELECT type, name, sql
    FROM sqlite_master
    WHERE name NOT LIKE 'sqlite_%'
    ORDER BY type, name
  ''').get();
  return {
    for (final row in rows)
      '${row.read<String>('type')}:${row.read<String>('name')}': canonicalSql(
        row.read<String>('sql'),
      ),
  };
}

Map<String, String> rawObjects(sqlite.Database db) {
  final rows = db.select('''
    SELECT type, name, sql
    FROM sqlite_master
    WHERE name NOT LIKE 'sqlite_%'
    ORDER BY type, name
  ''');
  return {
    for (final row in rows)
      '${row['type'] as String}:${row['name'] as String}': canonicalSql(
        row['sql'] as String,
      ),
  };
}

Future<List<List<Object?>>> driftCurrencySeeds(SchemaV4Database db) async {
  final rows = await db.customSelect('''
    SELECT code, minor_unit_scale, input_enabled
    FROM currencies ORDER BY code
  ''').get();
  return [
    for (final row in rows)
      [
        row.read<String>('code'),
        row.read<int>('minor_unit_scale'),
        row.read<int>('input_enabled'),
      ],
  ];
}

List<List<Object?>> rawCurrencySeeds(sqlite.Database db) => [
  for (final row in db.select('''
        SELECT code, minor_unit_scale, input_enabled
        FROM currencies ORDER BY code
      '''))
    [row['code'], row['minor_unit_scale'], row['input_enabled']],
];

Future<List<List<Object?>>> driftChartSeeds(SchemaV4Database db) async {
  final rows = await db.customSelect('''
    SELECT chart_account_id, account_class, normal_side, is_system
    FROM chart_accounts ORDER BY chart_account_id
  ''').get();
  return [
    for (final row in rows)
      [
        row.read<String>('chart_account_id'),
        row.read<String>('account_class'),
        row.read<String>('normal_side'),
        row.read<int>('is_system'),
      ],
  ];
}

List<List<Object?>> rawChartSeeds(sqlite.Database db) => [
  for (final row in db.select('''
        SELECT chart_account_id, account_class, normal_side, is_system
        FROM chart_accounts ORDER BY chart_account_id
      '''))
    [
      row['chart_account_id'],
      row['account_class'],
      row['normal_side'],
      row['is_system'],
    ],
];

Future<void> main() async {
  // Guard the canonicalizer against the exact formatting differences found
  // in the initial audit, while ensuring string-literal changes stay visible.
  expect(
    canonicalSql('CREATE TABLE currencies (code TEXT PRIMARY KEY NOT NULL)') ==
        canonicalSql(
          'CREATE TABLE "currencies" ("code" TEXT PRIMARY KEY NOT NULL)',
        ),
    'DDL comparison ignores identifier quoting and formatting differences',
  );

  expect(
    canonicalSql("CHECK (state = 'Posted')") !=
        canonicalSql("CHECK (state = 'posted')"),
    'DDL comparison preserves case-sensitive string literal differences',
  );

  expect(
    canonicalSql(
          'SELECT e.book_id FROM ledger_entries e '
          'JOIN journals j ON j.book_id=e.book_id',
        ) ==
        canonicalSql(
          'SELECT e.book_id FROM ledger_entries AS e '
          'JOIN journals AS j ON j.book_id=e.book_id',
        ),
    'optional AS in FROM/JOIN table aliases is normalized',
  );

  expect(
    canonicalSql('SELECT CAST(amount AS TEXT)') !=
        canonicalSql('SELECT CAST(amount TEXT)'),
    'CAST AS syntax is preserved by table-alias normalization',
  );

  expect(
    canonicalSql('SELECT amount AS label') !=
        canonicalSql('SELECT amount label'),
    'column alias AS syntax is not silently normalized',
  );

  expect(
    canonicalSql('SELECT CAST(value AS TEXT) AS label FROM currencies c') ==
        canonicalSql(
          'SELECT CAST(value AS TEXT) AS label FROM currencies AS c',
        ),
    'table alias AS normalization preserves CAST and SELECT AS syntax',
  );

  expect(
    canonicalSql('UPDATE ledger_entries e SET amount_minor=1') ==
        canonicalSql('UPDATE ledger_entries AS e SET amount_minor=1'),
    'optional AS in UPDATE table aliases is normalized',
  );

  final cwd = Directory.current;
  final candidateSql = File(
    '${cwd.path}${Platform.pathSeparator}..${Platform.pathSeparator}docs'
    '${Platform.pathSeparator}implementation${Platform.pathSeparator}'
    'schema_v4_core_d2_candidate.sql',
  );
  if (!candidateSql.existsSync()) {
    throw StateError(
      'Cannot find ${candidateSql.path}. Run this command from D:\\wafferly\\tools.',
    );
  }

  final tempDir = Directory.systemTemp.createTempSync('wafferly_d2_parity_');
  final raw = sqlite.sqlite3.open(
    '${tempDir.path}${Platform.pathSeparator}sql_candidate.sqlite',
  );
  final drift = SchemaV4Database(
    NativeDatabase.memory(
      setup: (database) => database.execute('PRAGMA foreign_keys = ON'),
    ),
  );

  try {
    raw.execute('PRAGMA foreign_keys = ON');
    raw.execute(candidateSql.readAsStringSync());

    final rawFk =
        raw.select('PRAGMA foreign_keys').single['foreign_keys'] as int;
    final driftFk =
        (await drift.customSelect('PRAGMA foreign_keys').getSingle()).read<int>(
          'foreign_keys',
        );
    expect(
      rawFk == 1 && driftFk == 1,
      'foreign-key enforcement is enabled in both databases',
    );

    final rawSchema = rawObjects(raw);
    final driftSchema = await driftObjects(drift);
    final rawKeys = rawSchema.keys.toSet();
    final driftKeys = driftSchema.keys.toSet();
    final missingInDrift = (rawKeys.difference(driftKeys)).toList()..sort();
    final extraInDrift = (driftKeys.difference(rawKeys)).toList()..sort();
    expect(
      missingInDrift.isEmpty && extraInDrift.isEmpty,
      'SQL and Drift have the same ${rawSchema.length} schema objects',
    );

    final definitionMismatches = <String>[];
    for (final key in rawKeys.intersection(driftKeys)) {
      if (rawSchema[key] != driftSchema[key]) {
        definitionMismatches.add(key);
      }
    }
    definitionMismatches.sort();
    if (definitionMismatches.isNotEmpty) {
      stderr.writeln('DDL token mismatches:');
      for (final key in definitionMismatches) {
        stderr.writeln(' - $key');
      }
    }
    expect(
      definitionMismatches.isEmpty,
      'all SQL/Drift DDL token sequences match after formatting normalization',
    );

    final sqlCurrencies = rawCurrencySeeds(raw);
    final driftCurrencies = await driftCurrencySeeds(drift);
    expect(
      sqlCurrencies.toString() == driftCurrencies.toString() &&
          sqlCurrencies.length == 6,
      'all six currency seed rows exactly match',
    );

    final sqlChart = rawChartSeeds(raw);
    final driftChart = await driftChartSeeds(drift);
    expect(
      sqlChart.toString() == driftChart.toString() && sqlChart.length == 7,
      'all seven Chart Account seed rows exactly match',
    );

    final rawFkViolations = raw.select('PRAGMA foreign_key_check');
    final driftFkViolations = await drift
        .customSelect('PRAGMA foreign_key_check')
        .get();
    expect(
      rawFkViolations.isEmpty && driftFkViolations.isEmpty,
      'foreign_key_check is clean in both databases',
    );

    stdout.writeln('PASS: Gate D2 SQL ↔ Drift schema parity audit completed');
  } finally {
    raw.dispose();
    await drift.close();
    tempDir.deleteSync(recursive: true);
  }
}
