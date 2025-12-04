import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../models/device_info.dart';
import '../models/benchmark_result.dart';
import '../models/crud_operation.dart';
import '../models/storage_metrics.dart';
import '../models/memory_metrics.dart';
import '../services/device_info_service.dart';
import '../services/benchmark_service.dart';
import '../services/database_service.dart';
import '../services/memory_service.dart';
import '../utils/logger.dart';
import '../widgets/atoms/status_chip.dart';

class BenchmarkProvider extends ChangeNotifier {
  // Services
  final DeviceInfoService _deviceInfoService = DeviceInfoService();
  final BenchmarkService _benchmarkService = BenchmarkService();
  final DatabaseService _databaseService = DatabaseService();
  final MemoryService _memoryService = MemoryService();

  // Device information
  DeviceInfo? _deviceInfo;
  DeviceInfo? get deviceInfo => _deviceInfo;

  // Benchmark state
  BenchmarkStatus _status = BenchmarkStatus.ready;
  BenchmarkStatus get status => _status;

  String _currentOperation = 'Ready to start';
  String get currentOperation => _currentOperation;

  double _progress = 0.0;
  double get progress => _progress;

  bool _shouldSkipUpdate = false;
  bool get shouldSkipUpdate => _shouldSkipUpdate;

  // Results
  double? _initializationTime;
  double? get initializationTime => _initializationTime;

  final Map<CrudOperation, Map<int, BenchmarkResult>> _crudResults = {};
  Map<CrudOperation, Map<int, BenchmarkResult>> get crudResults => _crudResults;

  StorageMetrics? _storageMetrics;
  StorageMetrics? get storageMetrics => _storageMetrics;

  // Memory tracking
  MemoryMetrics? _baselineMemory;
  MemoryMetrics? get baselineMemory => _baselineMemory;

  MemoryMetrics? _currentMemory;
  MemoryMetrics? get currentMemory => _currentMemory;

  bool _isMemoryTrackingAvailable = false;
  bool get isMemoryTrackingAvailable => _isMemoryTrackingAvailable;

  // Error handling
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Load device information
  Future<void> loadDeviceInfo() async {
    try {
      Logger.info('Loading device information');
      _deviceInfo = await _deviceInfoService.getDeviceInfo();

      // Initialize memory tracking
      _isMemoryTrackingAvailable = await _memoryService.initialize();

      if (_isMemoryTrackingAvailable) {
        // Capture baseline memory
        _baselineMemory = await _memoryService.captureSnapshot();
        _currentMemory = _baselineMemory;
        Logger.info('Memory tracking enabled');
      }

      notifyListeners();
      Logger.info('Device info loaded: $_deviceInfo');
    } catch (e) {
      Logger.error('Failed to load device info', error: e);
      _errorMessage = 'Failed to load device information: $e';
      notifyListeners();
    }
  }

  /// Update current memory snapshot
  Future<void> updateMemorySnapshot() async {
    if (!_isMemoryTrackingAvailable) return;

    try {
      _currentMemory = await _memoryService.captureSnapshot();
      notifyListeners();
    } catch (e) {
      Logger.warning('Failed to update memory snapshot: $e');
    }
  }

  /// Run complete benchmark
  Future<void> runBenchmark() async {
    if (_status == BenchmarkStatus.running) {
      Logger.warning('Benchmark already running');
      return;
    }

    try {
      // Reset state
      _status = BenchmarkStatus.running;
      _progress = 0.0;
      _currentOperation = 'Starting benchmark...';
      _errorMessage = null;
      _initializationTime = null;
      _crudResults.clear();
      _storageMetrics = null;
      _shouldSkipUpdate = false;
      notifyListeners();

      // Enable wakelock to keep screen on during benchmark
      await WakelockPlus.enable();
      Logger.info('Wakelock enabled - screen will stay on');

      // Force GC and capture baseline memory before benchmark
      if (_isMemoryTrackingAvailable) {
        await _memoryService.forceGarbageCollection();
        _baselineMemory = await _memoryService.captureSnapshot();
        _currentMemory = _baselineMemory;
        Logger.info('Baseline memory captured: ${_baselineMemory?.totalMemoryMB.toStringAsFixed(2)} MB');
      }

      Logger.info('Starting benchmark');

      // Ensure device info is loaded
      if (_deviceInfo == null) {
        await loadDeviceInfo();
      }

      // Run full benchmark with callbacks
      await _benchmarkService.runFullBenchmark(
        onOperationUpdate: (operation) {
          _currentOperation = operation;
          notifyListeners();
        },
        onProgressUpdate: (progress) async {
          _progress = progress;
          // Update memory snapshot periodically during benchmark
          if (_isMemoryTrackingAvailable) {
            await updateMemorySnapshot();
          }
          notifyListeners();
        },
        onResultUpdate: (result) {
          // Store result in appropriate map
          if (!_crudResults.containsKey(result.operation)) {
            _crudResults[result.operation] = {};
          }
          _crudResults[result.operation]![result.datasetSize] = result;
          notifyListeners();
        },
        onInitComplete: (initTime) {
          _initializationTime = initTime;
          notifyListeners();
        },
        onStorageComplete: (metrics) {
          _storageMetrics = metrics;
          notifyListeners();
        },
        shouldSkipUpdate: () => _shouldSkipUpdate,
      );

      // Update status to completed
      _status = BenchmarkStatus.completed;
      _currentOperation = 'Benchmark completed successfully!';

      // Disable wakelock
      await WakelockPlus.disable();
      Logger.info('Wakelock disabled - screen can sleep');

      notifyListeners();

      Logger.info('Benchmark completed successfully');
    } catch (e, stackTrace) {
      Logger.error('Benchmark failed', error: e, stackTrace: stackTrace);
      _status = BenchmarkStatus.error;
      _currentOperation = 'Benchmark failed';
      _errorMessage = e.toString();

      // Disable wakelock on error
      await WakelockPlus.disable();
      Logger.info('Wakelock disabled after error');

      notifyListeners();
    }
  }


  /// Clear all data
  Future<void> clearData() async {
    try {
      Logger.info('Clearing all data');

      await _databaseService.clearCustomerData();

      // Disable wakelock if it was enabled
      await WakelockPlus.disable();

      // Reset state
      _status = BenchmarkStatus.ready;
      _progress = 0.0;
      _currentOperation = 'Ready to start';
      _initializationTime = null;
      _crudResults.clear();
      _storageMetrics = null;
      _errorMessage = null;

      notifyListeners();

      Logger.info('Data cleared');
    } catch (e) {
      Logger.error('Failed to clear data', error: e);
      _errorMessage = 'Failed to clear data: $e';
      notifyListeners();
    }
  }

  /// Get result for specific operation and dataset size
  BenchmarkResult? getResult(CrudOperation operation, int datasetSize) {
    return _crudResults[operation]?[datasetSize];
  }

  /// Check if results are available
  bool get hasResults => _crudResults.isNotEmpty;

  /// Get all results for a specific operation
  Map<int, BenchmarkResult>? getOperationResults(CrudOperation operation) {
    return _crudResults[operation];
  }

  /// Get memory metrics for export
  Map<String, dynamic>? get memoryMetricsForExport {
    if (!_isMemoryTrackingAvailable || _baselineMemory == null || _currentMemory == null) {
      return null;
    }

    final delta = _currentMemory!.difference(_baselineMemory!);

    return {
      'tracking_available': true,
      'baseline': _baselineMemory!.toMap(),
      'current': _currentMemory!.toMap(),
      'delta': {
        'current_rss': delta.currentRss,
        'current_heap': delta.currentHeap,
        'heap_capacity': delta.heapCapacity,
        'external_usage': delta.externalUsage,
        'total_memory': delta.totalMemoryBytes,
      },
    };
  }

  /// Request to skip remaining UPDATE operations
  void requestSkipUpdate() {
    if (_status == BenchmarkStatus.running) {
      Logger.info('User requested skip UPDATE operations');
      _shouldSkipUpdate = true;
      notifyListeners();
    }
  }
}
