import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/wasm.dart';

Future<QueryExecutor> openDatabaseConnection() async {
  final sqlite3 = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
  final fileSystem = await IndexedDbFileSystem.open(dbName: 'salarywise');
  sqlite3.registerVirtualFileSystem(fileSystem, makeDefault: true);
  return WasmDatabase(
    sqlite3: sqlite3,
    path: 'salarywise.db',
    fileSystem: fileSystem,
  );
}
