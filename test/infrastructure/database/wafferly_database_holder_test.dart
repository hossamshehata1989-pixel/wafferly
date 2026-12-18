import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart';
import 'package:wafferly/infrastructure/database/wafferly_database_holder.dart';
import 'package:wafferly_storage/wafferly_storage.dart';

const _options = WafferlyDatabaseHolder.storageOptions;

void main() {
  late Directory directory;
  late String path;
  late List<String> logLines;
  final opened = <WafferlyDatabase>[];

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('wafferly_holder_test_');
    path = '${directory.path}${Platform.pathSeparator}wafferly.sqlite';
    logLines = <String>[];
  });

  // After a failed open the holder closes the database without awaiting, by
  // design, so Windows may keep the file locked for a moment.
  Future<void> deleteDirectory() async {
    const maxAttempts = 20;
    for (var attempt = 1; await directory.exists(); attempt++) {
      try {
        await directory.delete(recursive: true);
      } on FileSystemException {
        if (attempt >= maxAttempts) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  }

  tearDown(() async {
    for (final database in opened) {
      await database.close();
    }
    opened.clear();
    await deleteDirectory();
  });

  WafferlyDatabaseHolder holderFor({
    WafferlyDatabasePathResolver? resolve,
    WafferlyDatabaseFactory? factory,
    Duration openTimeout = const Duration(seconds: 10),
  }) {
    return WafferlyDatabaseHolder(
      resolveDatabaseFilePath: resolve ?? () async => path,
      databaseFactory: factory,
      openTimeout: openTimeout,
      log: logLines.add,
    );
  }

  void expectSanitized() {
    for (final line in logLines) {
      expect(line, startsWith('[wafferly.db] '));
      expect(line, isNot(contains(directory.path)));
      expect(line, isNot(contains('wafferly_holder_test_')));
      expect(line, isNot(contains('wafferly.sqlite')));
      expect(line, isNot(contains('secret')));
    }
  }

  test(
    'H1 - opens once with the storage policy; reopen sees the file',
    () async {
      final first = holderFor();
      expect(first.state, WafferlyDatabaseState.notStarted);
      expect(await first.open(), WafferlyDatabaseState.opened);
      opened.add(first.database!);

      final diagnostic = first.diagnostic!;
      expect(diagnostic.fileExistedBefore, isFalse);
      expect(diagnostic.userVersion, 1);
      expect(diagnostic.foreignKeys, 1);
      expect(diagnostic.synchronous, 2);
      expect(diagnostic.busyTimeoutMilliseconds, 5000);
      expect(diagnostic.inBackgroundIsolate, isTrue);
      expect(diagnostic.sqliteVersion, isNotEmpty);
      expect(logLines, hasLength(1));
      expect(
        logLines.single,
        matches(
          RegExp(
            r'^\[wafferly\.db\] state=opened elapsed_ms=\d+ '
            r'existed_before=false sqlite=\S+ user_version=1 fk=1 sync=2 '
            r'busy_ms=5000 bg=true$',
          ),
        ),
      );

      await opened.removeLast().close();

      final second = holderFor();
      expect(await second.open(), WafferlyDatabaseState.opened);
      opened.add(second.database!);
      expect(second.diagnostic!.fileExistedBefore, isTrue);
      expect(second.diagnostic!.userVersion, 1);
      expectSanitized();
    },
  );

  test('H2 - open() is idempotent and creates one database', () async {
    var factoryCalls = 0;
    final holder = holderFor(
      factory: (absolutePath) async {
        factoryCalls++;
        return _defaultDatabase(absolutePath);
      },
    );
    final firstCall = holder.open();
    final secondCall = holder.open();
    expect(identical(firstCall, secondCall), isTrue);
    expect(await firstCall, WafferlyDatabaseState.opened);
    expect(await holder.open(), WafferlyDatabaseState.opened);
    opened.add(holder.database!);
    expect(factoryCalls, 1);
    expect(logLines, hasLength(1));
  });

  test('H3 - timeout fails, closes without awaiting, and a late completion '
      'never flips the state to opened', () async {
    final release = Completer<void>();
    _HangingSeedDatabase? hanging;
    final holder = holderFor(
      openTimeout: const Duration(milliseconds: 300),
      factory: (absolutePath) async =>
          hanging = _HangingSeedDatabase(absolutePath, release.future),
    );

    expect(await holder.open(), WafferlyDatabaseState.failed);
    expect(holder.database, isNull);
    expect(holder.diagnostic!.reason, 'timeout');
    expect(hanging, isNotNull);
    expect(hanging!.closeCalls, 1, reason: 'close issued on timeout');
    expect(logLines, hasLength(1));
    expect(
      logLines.single,
      matches(
        RegExp(
          r'^\[wafferly\.db\] state=failed reason=timeout elapsed_ms=\d+ '
          r'existed_before=false bg=true$',
        ),
      ),
    );

    // Let the stalled open run to completion (or abort on close).
    release.complete();
    await hanging!.closed.timeout(const Duration(seconds: 20));
    await Future<void>.delayed(const Duration(milliseconds: 200));

    expect(holder.state, WafferlyDatabaseState.failed);
    expect(holder.database, isNull);
    expect(holder.diagnostic!.reason, 'timeout');
    expect(await holder.open(), WafferlyDatabaseState.failed);
    expect(hanging!.closeCalls, 1);
    expect(logLines, hasLength(1));
    expectSanitized();
  });

  test('H4 - invalid path and resolver errors are non-fatal', () async {
    final relative = holderFor(resolve: () async => 'relative.sqlite');
    expect(await relative.open(), WafferlyDatabaseState.failed);
    expect(relative.diagnostic!.reason, 'path');
    expect(relative.database, isNull);

    final throwing = holderFor(
      resolve: () async => throw StateError('secret ${directory.path}'),
    );
    expect(await throwing.open(), WafferlyDatabaseState.failed);
    expect(throwing.diagnostic!.reason, 'error');
    expect(throwing.diagnostic!.errorType, 'StateError');
    expect(throwing.diagnostic!.fileExistedBefore, isNull);

    expect(logLines, hasLength(2));
    expect(
      logLines.last,
      matches(
        RegExp(
          r'^\[wafferly\.db\] state=failed reason=error '
          r'error_type=StateError elapsed_ms=\d+ bg=true$',
        ),
      ),
    );
    expectSanitized();
  });

  test(
    'H5 - PRAGMA policy violation fails closed (background unwrap)',
    () async {
      final holder = holderFor(
        factory: (absolutePath) async => WafferlyDatabase(
          NativeDatabase.createInBackground(File(absolutePath), readPool: 0),
          storageOptions: _options,
          inBackgroundIsolate: true,
        ),
      );
      expect(await holder.open(), WafferlyDatabaseState.failed);
      expect(holder.diagnostic!.reason, 'configuration');
      expect(holder.diagnostic!.setting, 'foreign_keys');
      expect(holder.database, isNull);
      expect(
        logLines.single,
        matches(
          RegExp(
            r'^\[wafferly\.db\] state=failed reason=configuration '
            r'setting=foreign_keys elapsed_ms=\d+ existed_before=false '
            r'bg=true$',
          ),
        ),
      );
      expectSanitized();
    },
  );

  test('H6 - the shared holder uses the approved settings', () {
    expect(
      WafferlyDatabaseHolder.storageOptions.busyTimeout.inMilliseconds,
      5000,
    );
    expect(WafferlyDatabaseHolder.inBackgroundIsolate, isTrue);
    expect(
      WafferlyDatabaseHolder.shared.openTimeout,
      const Duration(seconds: 10),
    );
    expect(
      identical(WafferlyDatabaseHolder.shared, WafferlyDatabaseHolder.shared),
      isTrue,
    );
    expect(
      WafferlyDatabaseHolder.shared.state,
      WafferlyDatabaseState.notStarted,
    );
  });
}

WafferlyDatabase _defaultDatabase(String absolutePath) => WafferlyDatabase(
  createStorageExecutor(
    absoluteFilePath: absolutePath,
    options: _options,
    inBackgroundIsolate: true,
  ),
  storageOptions: _options,
  inBackgroundIsolate: true,
);

/// Test-only: stalls inside the onCreate transaction until [release].
class _HangingSeedDatabase extends WafferlyDatabase {
  _HangingSeedDatabase(String absolutePath, this.release)
    : super(
        createStorageExecutor(
          absoluteFilePath: absolutePath,
          options: _options,
          inBackgroundIsolate: true,
        ),
        storageOptions: _options,
        inBackgroundIsolate: true,
      );

  final Future<void> release;
  final _closed = Completer<void>();
  int closeCalls = 0;

  Future<void> get closed => _closed.future;

  @override
  Future<void> seedReferenceData() async {
    await release;
    await super.seedReferenceData();
  }

  @override
  Future<void> close() {
    closeCalls++;
    return super.close().whenComplete(() {
      if (!_closed.isCompleted) _closed.complete();
    });
  }
}
