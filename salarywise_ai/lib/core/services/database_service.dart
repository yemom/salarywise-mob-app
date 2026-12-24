
import 'package:salarywise_ai/core/database/salarywise_database.dart';

/// Singleton service that initializes and provides access to the Drift database.
class DatabaseService {
  DatabaseService._internal();

  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() => _instance;

  SalaryWiseDatabase? _database;

  /// Whether the database has been opened.
  bool get isInitialized => _database != null;

  /// The database instance. Throws if not initialized.
  SalaryWiseDatabase get database {
    if (_database == null) {
      throw StateError('DatabaseService has not been initialized. Call init() first.');
    }
    return _database!;
  }

  /// Open (or reuse) the application database.
  Future<void> init() async {
    if (_database != null) return;
    _database = await SalaryWiseDatabase.open();
  }

  /// Close the database and release resources.
  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}

