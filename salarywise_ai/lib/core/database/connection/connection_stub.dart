import 'package:drift/drift.dart';

Future<QueryExecutor> openDatabaseConnection() {
  throw UnsupportedError(
    'No suitable database implementation was found on this platform.',
  );
}
