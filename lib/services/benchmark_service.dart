import 'package:flutter/foundation.dart';
import '../models/customer.dart';
import '../models/benchmark_result.dart';
import '../models/crud_operation.dart';
import '../models/storage_metrics.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import 'database_service.dart';
import 'csv_parser_service.dart';

/// Callback for operation updates (e.g., "Writing 1,000 records...")
typedef OperationCallback = void Function(String operation);

/// Callback for progress updates (0.0 to 1.0)
typedef ProgressCallback = void Function(double progress);

/// Callback for individual result updates
typedef ResultCallback = void Function(BenchmarkResult result);

/// Callback to check if operation should be skipped
typedef ShouldSkipCallback = bool Function();

class BenchmarkService {
  // Singleton pattern
  static final BenchmarkService _instance = BenchmarkService._internal();
  factory BenchmarkService() => _instance;
  BenchmarkService._internal();

  final DatabaseService _databaseService = DatabaseService();
  final CsvParserService _csvParser = CsvParserService();

  // Cache for customer data
  List<Customer>? _cachedCustomers;

  /// Run complete benchmark sequence
  ///
  /// Progress calculation: 17 total steps
  /// - 1 step: Database initialization
  /// - 16 steps: 4 operations × 4 dataset sizes
  Future<void> runFullBenchmark({
    required OperationCallback onOperationUpdate,
    required ProgressCallback onProgressUpdate,
    required ResultCallback onResultUpdate,
    required Function(double initTime) onInitComplete,
    required Function(StorageMetrics metrics) onStorageComplete,
    required ShouldSkipCallback shouldSkipUpdate,
  }) async {
    try {
      Logger.info('Starting full benchmark');

      int completedSteps = 0;
      final totalSteps = AppConstants.totalBenchmarkSteps;

      void updateProgress() {
        final progress = completedSteps / totalSteps;
        onProgressUpdate(progress);
      }

      // Step 1: Initialize database
      onOperationUpdate('Initializing database...');
      updateProgress();

      await _databaseService.clearCustomerData();
      final initTime = await _databaseService.initializeDatabase();
      onInitComplete(initTime);

      completedSteps++;
      updateProgress();

      // Load customer data once
      onOperationUpdate('Loading customer data from CSV...');
      _cachedCustomers = await _csvParser.parseCustomersCsv();
      Logger.info('Loaded ${_cachedCustomers!.length} customers');

      // Run CREATE benchmarks
      onOperationUpdate('Running CREATE benchmarks...');
      await _benchmarkCreate(
        onOperationUpdate: onOperationUpdate,
        onResultUpdate: onResultUpdate,
        onStepComplete: () {
          completedSteps++;
          updateProgress();
        },
      );

      // Run READ benchmarks
      onOperationUpdate('Running READ benchmarks...');
      await _benchmarkRead(
        onOperationUpdate: onOperationUpdate,
        onResultUpdate: onResultUpdate,
        onStepComplete: () {
          completedSteps++;
          updateProgress();
        },
      );

      // Run UPDATE benchmarks
      onOperationUpdate('Running UPDATE benchmarks...');
      await _benchmarkUpdate(
        onOperationUpdate: onOperationUpdate,
        onResultUpdate: onResultUpdate,
        onStepComplete: () {
          completedSteps++;
          updateProgress();
        },
        shouldSkip: shouldSkipUpdate,
      );

      // Run DELETE benchmarks
      onOperationUpdate('Running DELETE benchmarks...');
      await _benchmarkDelete(
        onOperationUpdate: onOperationUpdate,
        onResultUpdate: onResultUpdate,
        onStepComplete: () {
          completedSteps++;
          updateProgress();
        },
      );

      // Measure storage after 50K write
      onOperationUpdate('Measuring storage utilization...');
      final storageMetrics = await _measureStorage();
      onStorageComplete(storageMetrics);

      Logger.info('Full benchmark completed');
      onOperationUpdate('Benchmark completed!');
      onProgressUpdate(1.0);
    } catch (e, stackTrace) {
      Logger.error(
        'Benchmark failed',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Benchmark CREATE operations
  Future<Map<int, BenchmarkResult>> _benchmarkCreate({
    required OperationCallback onOperationUpdate,
    required ResultCallback onResultUpdate,
    required VoidCallback onStepComplete,
  }) async {
    final results = <int, BenchmarkResult>{};

    for (final size in AppConstants.datasetSizes) {
      onOperationUpdate('Creating $size records...');

      // Take first N customers from cached data
      final customers = _cachedCustomers!.take(size).toList();

      // Clear existing data first
      await _databaseService.clearCustomerData();

      // Perform batch insert with timing
      final timeMs = await _databaseService.batchInsert(customers);

      final result = BenchmarkResult(
        datasetSize: size,
        timeMs: timeMs,
        operation: CrudOperation.create,
      );

      results[size] = result;
      onResultUpdate(result);
      onStepComplete();

      Logger.info(
        'CREATE $size: ${timeMs.toStringAsFixed(4)} ms (${result.recordsPerSecond.toStringAsFixed(2)} rec/sec)',
      );
    }

    return results;
  }

  /// Benchmark READ operations
  Future<Map<int, BenchmarkResult>> _benchmarkRead({
    required OperationCallback onOperationUpdate,
    required ResultCallback onResultUpdate,
    required VoidCallback onStepComplete,
  }) async {
    final results = <int, BenchmarkResult>{};

    // Ensure we have data to read (insert 50K records first)
    await _databaseService.clearCustomerData();
    final maxCustomers = _cachedCustomers!.take(50000).toList();
    await _databaseService.batchInsert(maxCustomers);

    for (final size in AppConstants.datasetSizes) {
      onOperationUpdate('Reading $size records...');

      // Perform read with timing
      final timeMs = await _databaseService.readRecords(size);

      final result = BenchmarkResult(
        datasetSize: size,
        timeMs: timeMs,
        operation: CrudOperation.read,
      );

      results[size] = result;
      onResultUpdate(result);
      onStepComplete();

      Logger.info(
        'READ $size: ${timeMs.toStringAsFixed(4)} ms (${result.recordsPerSecond.toStringAsFixed(2)} rec/sec)',
      );
    }

    return results;
  }

  /// Benchmark UPDATE operations
  Future<Map<int, BenchmarkResult>> _benchmarkUpdate({
    required OperationCallback onOperationUpdate,
    required ResultCallback onResultUpdate,
    required VoidCallback onStepComplete,
    required ShouldSkipCallback shouldSkip,
  }) async {
    final results = <int, BenchmarkResult>{};

    // Ensure we have data to update (should already have 50K from read test)
    final currentCount = await _databaseService.getRecordCount();
    if (currentCount < 50000) {
      await _databaseService.clearCustomerData();
      final maxCustomers = _cachedCustomers!.take(50000).toList();
      await _databaseService.batchInsert(maxCustomers);
    }

    for (final size in AppConstants.datasetSizes) {
      // Check if skip was requested
      if (shouldSkip()) {
        Logger.info('UPDATE operations skipped by user after ${results.length} completed');
        onOperationUpdate('UPDATE operations skipped (${results.length}/4 completed)');

        // Mark remaining steps as complete for progress calculation
        final remainingSteps = AppConstants.datasetSizes.length - results.length;
        for (var i = 0; i < remainingSteps; i++) {
          onStepComplete();
        }
        break; // Exit the loop
      }

      onOperationUpdate('Updating $size records...');

      // Perform update with timing
      final timeMs = await _databaseService.updateRecords(size);

      final result = BenchmarkResult(
        datasetSize: size,
        timeMs: timeMs,
        operation: CrudOperation.update,
      );

      results[size] = result;
      onResultUpdate(result);
      onStepComplete();

      Logger.info(
        'UPDATE $size: ${timeMs.toStringAsFixed(4)} ms (${result.recordsPerSecond.toStringAsFixed(2)} rec/sec)',
      );
    }

    return results;
  }

  /// Benchmark DELETE operations
  Future<Map<int, BenchmarkResult>> _benchmarkDelete({
    required OperationCallback onOperationUpdate,
    required ResultCallback onResultUpdate,
    required VoidCallback onStepComplete,
  }) async {
    final results = <int, BenchmarkResult>{};

    for (final size in AppConstants.datasetSizes) {
      // Re-insert data before each delete test
      await _databaseService.clearCustomerData();
      final customers = _cachedCustomers!.take(size).toList();
      debugPrint('Customers Size: ${customers.length}');
      await _databaseService.batchInsert(customers);

      onOperationUpdate('Deleting $size records...');

      // Perform delete with timing
      final timeMs = await _databaseService.deleteRecords(size);

      final result = BenchmarkResult(
        datasetSize: size,
        timeMs: timeMs,
        operation: CrudOperation.delete,
      );

      results[size] = result;
      onResultUpdate(result);
      onStepComplete();

      Logger.info(
        'DELETE $size: ${timeMs.toStringAsFixed(4)} ms (${result.recordsPerSecond.toStringAsFixed(2)} rec/sec)',
      );
    }

    return results;
  }

  /// Measure storage utilization after 50K write
  Future<StorageMetrics> _measureStorage() async {
    try {
      // Ensure we have 50K records
      await _databaseService.clearCustomerData();
      final maxCustomers = _cachedCustomers!.take(50000).toList();
      await _databaseService.batchInsert(maxCustomers);

      final size = await _databaseService.getDatabaseSize();
      final count = await _databaseService.getRecordCount();

      final metrics = StorageMetrics(
        databaseSizeBytes: size,
        recordCount: count,
      );

      Logger.info('Storage metrics: $metrics');
      return metrics;
    } catch (e) {
      Logger.error('Failed to measure storage', error: e);
      rethrow;
    }
  }

}
