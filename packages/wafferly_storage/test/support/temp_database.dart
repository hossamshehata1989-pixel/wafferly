import 'dart:io';

final class TempDatabase {
  TempDatabase(this.directory);

  final Directory directory;

  String get path =>
      '${directory.path}${Platform.pathSeparator}wafferly_storage_test.sqlite';

  Future<void> dispose() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }
}

Future<TempDatabase> createTempDatabase() async {
  final directory = await Directory.systemTemp.createTemp(
    'wafferly_storage_test_',
  );
  return TempDatabase(directory);
}
