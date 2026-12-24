import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<QueryExecutor> openDatabaseConnection() async {
  final dir = await getApplicationDocumentsDirectory();
  final path = p.join(dir.path, 'salarywise.db');
  return NativeDatabase(File(path));
}
