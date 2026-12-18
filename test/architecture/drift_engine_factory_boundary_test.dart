import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Phase 3 Step 4a factory boundary (scope: lib/ only).
///
/// 1. FinancialOperationEngine is constructed only by the Hive bootstrap and
///    by the single Drift factory.
/// 2. Only the Drift factory uses OperationNamespacePolicy.d13FirstSlice(),
///    and it never uses unrestricted() or any Hive/Memory idempotency store.
/// 3. The Drift executor, coordinator, idempotency store, Opening Balance
///    expectations and account-opening service (Step 4b) are constructed
///    only by the Drift factory, with a dedicated IdempotencyGuard.
/// 4. Nothing outside lib/infrastructure/database/ imports the Drift path
///    (no main.dart, bootstrap, UI or caller wiring in this step).
/// 5. lib/financial_engine/ imports no infrastructure, drift, sqlite3 or
///    wafferly_storage code.
/// 6. The owner-only Book access policy (D-4) is constructed only by the
///    Drift factory and the account-opening service, and
///    DriftFinancialEngine.execute checks it before the Engine.
const _factoryFile = 'lib/infrastructure/database/drift_financial_engine_factory.dart';
const _bootstrapFile = 'lib/bootstrap/financial_engine_bootstrap.dart';
const _engineFile = 'lib/financial_engine/engine/financial_operation_engine.dart';
const _policyFile = 'lib/financial_engine/policies/operation_namespace_policy.dart';
const _databaseDirectory = 'lib/infrastructure/database/';
const _bookAccessFile = 'lib/infrastructure/database/drift_book_access_policy.dart';
const _accountOpeningFile =
    'lib/infrastructure/database/drift_account_opening_service.dart';

/// Drift-path types → the file that declares them (its declaration is not a
/// construction).
const _driftConstructions = <String, String>{
  'DriftFinancialExecutor':
      'lib/infrastructure/database/drift_operation_persistence_coordinator.dart',
  'DriftOperationPersistenceCoordinator':
      'lib/infrastructure/database/drift_operation_persistence_coordinator.dart',
  'DriftIdempotencyStore':
      'lib/infrastructure/database/drift_idempotency_store.dart',
  'DriftOpeningBalanceExpectations':
      'lib/infrastructure/database/drift_operation_persistence_coordinator.dart',
  'DriftAccountOpeningService':
      'lib/infrastructure/database/drift_account_opening_service.dart',
};

const _driftPathFiles = <String>{
  _factoryFile,
  _bookAccessFile,
  'lib/infrastructure/database/drift_operation_persistence_coordinator.dart',
  'lib/infrastructure/database/drift_account_opening_service.dart',
  'lib/infrastructure/database/drift_idempotency_store.dart',
  'lib/infrastructure/database/drift_persistence_mappers.dart',
  'lib/infrastructure/database/drift_time_zone_resolver.dart',
};

final _directive = RegExp(r'^\s*(?:import|export)\b[^;]*;', multiLine: true);
final _uriLiteral = RegExp(r'''['"]([^'"]+)['"]''');

void main() {
  final sources = <String, String>{
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart')))
      file.path.replaceAll('\\', '/'): file.readAsStringSync(),
  };

  List<String> filesMatching(RegExp pattern, {Set<String> except = const {}}) =>
      [
        for (final entry in sources.entries)
          if (!except.contains(entry.key) && pattern.hasMatch(entry.value))
            entry.key,
      ]..sort();

  test('the Drift factory and the Drift path files exist (non-vacuous)', () {
    for (final file in _driftPathFiles) {
      expect(sources.containsKey(file), isTrue, reason: file);
    }
  });

  test('FinancialOperationEngine is constructed only by the bootstrap and the '
      'Drift factory', () {
    expect(
      filesMatching(
        RegExp(r'\bFinancialOperationEngine\s*\('),
        except: {_engineFile},
      ),
      [_bootstrapFile, _factoryFile],
    );
  });

  test('only the Drift factory uses the d13FirstSlice policy, with no '
      'unrestricted policy and no Hive or Memory idempotency store', () {
    expect(
      filesMatching(
        RegExp(r'OperationNamespacePolicy\.d13FirstSlice\s*\('),
        except: {_policyFile},
      ),
      [_factoryFile],
    );
    final factory = sources[_factoryFile]!;
    expect(
      factory,
      contains('namespacePolicy: const OperationNamespacePolicy.d13FirstSlice()'),
    );
    for (final forbidden in [
      'unrestricted',
      'HiveIdempotencyStore',
      'MemoryIdempotencyStore',
      'FinancialEngineBootstrap',
      'package:hive',
      'Box<',
    ]) {
      expect(factory, isNot(contains(forbidden)), reason: forbidden);
    }
    expect(
      RegExp(
        r'IdempotencyGuard\(\s*store:\s*DriftIdempotencyStore\(database\)',
      ).hasMatch(factory),
      isTrue,
      reason: 'The Drift Engine must get a dedicated Guard and Drift store.',
    );
  });

  test('the bootstrap never uses the Drift path', () {
    final bootstrap = sources[_bootstrapFile]!;
    expect(bootstrap, contains('const OperationNamespacePolicy.unrestricted()'));
    for (final forbidden in [
      'd13FirstSlice',
      'Drift',
      'drift_',
      'ScopedFinancialExecutor',
    ]) {
      expect(bootstrap, isNot(contains(forbidden)), reason: forbidden);
    }
  });

  test('Drift executor, coordinator, store, Opening Balance expectations '
      'and account-opening service are constructed only by the factory', () {
    for (final entry in _driftConstructions.entries) {
      expect(
        filesMatching(
          RegExp('\\b${entry.key}\\s*\\('),
          except: {entry.value},
        ),
        [_factoryFile],
        reason: entry.key,
      );
    }
  });

  test('the Book access policy is constructed only by the factory and the '
      'account-opening service, and checked before the Engine', () {
    expect(
      filesMatching(
        RegExp(r'\bDriftBookAccessPolicy\s*\('),
        except: {_bookAccessFile},
      ),
      [_accountOpeningFile, _factoryFile],
    );
    final factory = sources[_factoryFile]!;
    final check = factory.indexOf('_bookAccess.check(scope)');
    final engineCall = factory.indexOf('_engine.execute(');
    expect(check, isNonNegative);
    expect(engineCall, greaterThan(check));
  });

  test('nothing outside lib/infrastructure/database/ imports the Drift path',
      () {
    final violations = <String>[];
    for (final entry in sources.entries) {
      if (entry.key.startsWith(_databaseDirectory)) continue;
      for (final directive in _directive.allMatches(entry.value)) {
        for (final literal in _uriLiteral.allMatches(directive.group(0)!)) {
          final uri = literal.group(1)!;
          if (_driftPathFiles.any(
            (file) => uri.endsWith(file.split('/').last),
          )) {
            violations.add('${entry.key} -> $uri');
          }
        }
      }
    }
    expect(violations, isEmpty);
  });

  test('lib/financial_engine/ imports no infrastructure or storage code', () {
    final violations = <String>[];
    for (final entry in sources.entries) {
      if (!entry.key.startsWith('lib/financial_engine/')) continue;
      for (final directive in _directive.allMatches(entry.value)) {
        for (final literal in _uriLiteral.allMatches(directive.group(0)!)) {
          final uri = literal.group(1)!;
          if (uri.contains('infrastructure/') ||
              uri.startsWith('package:drift') ||
              uri.startsWith('package:sqlite3') ||
              uri.startsWith('package:wafferly_storage')) {
            violations.add('${entry.key} -> $uri');
          }
        }
      }
    }
    expect(violations, isEmpty);
  });
}
