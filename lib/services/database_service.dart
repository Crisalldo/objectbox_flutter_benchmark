import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/customer.dart';
import '../models/benchmark_history.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import '../objectbox.g.dart';

class DatabaseService {
  // Singleton pattern
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Store? _store;
  final Stopwatch _stopwatch = Stopwatch();

  /// Get ObjectBox store instance (create if doesn't exist)
  Future<Store> get store async {
    if (_store != null) return _store!;
    _store = await _initDatabase();
    return _store!;
  }

  /// Initialize database and return initialization time in milliseconds
  Future<double> initializeDatabase() async {
    try {
      _stopwatch.reset();
      _stopwatch.start();

      await store;

      _stopwatch.stop();
      final initTime = _stopwatch.elapsedMicroseconds / 1000.0;

      Logger.benchmark('Database initialization', initTime);
      return initTime;
    } catch (e, stackTrace) {
      Logger.error(
        'Failed to initialize database',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Internal database initialization
  Future<Store> _initDatabase() async {
    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final path = join(documentsDirectory.path, AppConstants.databaseName);

      Logger.info('Initializing ObjectBox database at: $path');

      // Create ObjectBox store
      return await openStore(directory: path);
    } catch (e) {
      Logger.error('Database initialization error', error: e);
      rethrow;
    }
  }

  /// Batch insert customers with timing using ObjectBox batch operations
  /// Returns time in milliseconds
  Future<double> batchInsert(List<Customer> customers) async {
    try {
      final db = await store;
      final box = db.box<Customer>();

      _stopwatch.reset();
      _stopwatch.start();

      // True batch insert using ObjectBox putMany
      box.putMany(customers);

      _stopwatch.stop();
      final timeMs = _stopwatch.elapsedMicroseconds / 1000.0;

      Logger.benchmark(
        'Batch insert',
        timeMs,
        recordCount: customers.length,
      );

      return timeMs;
    } catch (e, stackTrace) {
      Logger.error(
        'Batch insert failed',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Read records with timing using ObjectBox query
  /// Returns time in milliseconds
  Future<double> readRecords(int limit) async {
    try {
      final db = await store;
      final box = db.box<Customer>();

      _stopwatch.reset();
      _stopwatch.start();

      // Use ObjectBox query with limit
      final query = box.query().build();
      final records = query.find();
      query.close();

      // Take only the requested limit
      final limitedRecords = records.take(limit).toList();

      _stopwatch.stop();
      final timeMs = _stopwatch.elapsedMicroseconds / 1000.0;

      Logger.benchmark(
        'Read records',
        timeMs,
        recordCount: limitedRecords.length,
      );

      return timeMs;
    } catch (e, stackTrace) {
      Logger.error(
        'Read records failed',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Update records with timing using ObjectBox batch operations
  /// Returns time in milliseconds
  Future<double> updateRecords(int limit) async {
    try {
      final db = await store;
      final box = db.box<Customer>();

      _stopwatch.reset();
      _stopwatch.start();

      // Read first N records
      final query = box.query().build();
      final records = query.find();
      query.close();

      final toUpdate = records.take(limit).toList();

      // Update email field for batch update
      for (final customer in toUpdate) {
        customer.email = 'updated@benchmark.test';
      }

      // Batch update using putMany
      box.putMany(toUpdate);

      _stopwatch.stop();
      final timeMs = _stopwatch.elapsedMicroseconds / 1000.0;

      Logger.benchmark(
        'Update records',
        timeMs,
        recordCount: limit,
      );

      return timeMs;
    } catch (e, stackTrace) {
      Logger.error(
        'Update records failed',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Delete records with timing using ObjectBox batch operations
  /// Returns time in milliseconds
  Future<double> deleteRecords(int limit) async {
    try {
      final db = await store;
      final box = db.box<Customer>();

      _stopwatch.reset();
      _stopwatch.start();

      // Get first N record IDs
      final query = box.query().build();
      final records = query.find();
      query.close();

      final idsToDelete = records.take(limit).map((c) => c.id).toList();

      // Batch delete using removeMany
      box.removeMany(idsToDelete);

      _stopwatch.stop();
      final timeMs = _stopwatch.elapsedMicroseconds / 1000.0;

      Logger.benchmark(
        'Delete records',
        timeMs,
        recordCount: limit,
      );

      return timeMs;
    } catch (e, stackTrace) {
      Logger.error(
        'Delete records failed',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Get database file size in bytes
  Future<int> getDatabaseSize() async {
    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final dbPath = join(documentsDirectory.path, AppConstants.databaseName);
      final dbDir = Directory(dbPath);

      if (await dbDir.exists()) {
        int totalSize = 0;

        // ObjectBox uses multiple files, sum them all
        await for (final file in dbDir.list()) {
          if (file is File) {
            totalSize += await file.length();
          }
        }

        Logger.info('Database size: $totalSize bytes');
        return totalSize;
      }

      return 0;
    } catch (e) {
      Logger.error('Failed to get database size', error: e);
      return 0;
    }
  }

  /// Get total record count
  Future<int> getRecordCount() async {
    try {
      final db = await store;
      final box = db.box<Customer>();

      final count = box.count();
      Logger.info('Total records: $count');
      return count;
    } catch (e) {
      Logger.error('Failed to get record count', error: e);
      return 0;
    }
  }

  /// Save benchmark history
  Future<void> saveBenchmarkHistory(BenchmarkHistory history) async {
    try {
      final db = await store;
      final box = db.box<BenchmarkHistory>();

      box.put(history);

      Logger.info('Benchmark history saved');
    } catch (e, stackTrace) {
      Logger.error(
        'Failed to save benchmark history',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Load benchmark history
  Future<List<BenchmarkHistory>> loadBenchmarkHistory() async {
    try {
      final db = await store;
      final box = db.box<BenchmarkHistory>();

      // Get all records and sort by timestamp descending, limit to 10
      final query = box.query()
          .order(BenchmarkHistory_.timestamp, flags: Order.descending)
          .build();

      final allRecords = query.find();
      query.close();

      final history = allRecords.take(10).toList();

      Logger.info('Loaded ${history.length} benchmark history records');
      return history;
    } catch (e, stackTrace) {
      Logger.error(
        'Failed to load benchmark history',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  /// Clear all customer data
  Future<void> clearCustomerData() async {
    try {
      final db = await store;
      final box = db.box<Customer>();

      box.removeAll();

      Logger.info('Customer data cleared');
    } catch (e) {
      Logger.error('Failed to clear customer data', error: e);
      rethrow;
    }
  }

  /// Clear all data including history
  Future<void> clearAllData() async {
    try {
      final db = await store;
      final customerBox = db.box<Customer>();
      final historyBox = db.box<BenchmarkHistory>();

      customerBox.removeAll();
      historyBox.removeAll();

      Logger.info('All data cleared');
    } catch (e) {
      Logger.error('Failed to clear all data', error: e);
      rethrow;
    }
  }

  /// Close database connection
  Future<void> close() async {
    if (_store != null) {
      _store!.close();
      _store = null;
      Logger.info('Database connection closed');
    }
  }
}
