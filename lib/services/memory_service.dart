import 'dart:developer' as developer;
import 'dart:io';
import 'package:vm_service/vm_service.dart';
import 'package:vm_service/vm_service_io.dart';
import '../models/memory_metrics.dart';
import '../utils/logger.dart';

/// Service for tracking memory usage during benchmarks
class MemoryService {
  // Singleton pattern
  static final MemoryService _instance = MemoryService._internal();
  factory MemoryService() => _instance;
  MemoryService._internal();

  VmService? _vmService;
  String? _isolateId;
  bool _isInitialized = false;

  /// Initialize VM Service connection for memory profiling
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Get the VM service info
      final serviceInfo = await developer.Service.getInfo();
      final serverUri = serviceInfo.serverUri;

      if (serverUri == null) {
        Logger.info('VM Service not available - using basic memory tracking');
        Logger.info('VM Service is available in debug/profile mode automatically');
        return false;
      }

      // Connect to VM service
      final wsUri = 'ws://${serverUri.authority}${serverUri.path}ws';
      _vmService = await vmServiceConnectUri(wsUri);

      // Get the main isolate
      final vm = await _vmService!.getVM();
      if (vm.isolates != null && vm.isolates!.isNotEmpty) {
        _isolateId = vm.isolates!.first.id;
        _isInitialized = true;
        Logger.info('Memory tracking initialized successfully');
        return true;
      }

      return false;
    } catch (e) {
      Logger.info('VM Service not available - using basic memory tracking');
      Logger.info('Full memory tracking works in debug/profile mode');
      return false;
    }
  }

  /// Capture current memory snapshot
  Future<MemoryMetrics> captureSnapshot() async {
    if (!_isInitialized || _vmService == null || _isolateId == null) {
      // Return basic metrics if VM service not available
      return _captureBasicMemory();
    }

    try {
      // Get memory usage from VM service
      final memoryUsage = await _vmService!.getMemoryUsage(_isolateId!);

      return MemoryMetrics(
        currentRss: memoryUsage.heapUsage ?? 0,
        currentHeap: memoryUsage.heapUsage ?? 0,
        heapCapacity: memoryUsage.heapCapacity ?? 0,
        externalUsage: memoryUsage.externalUsage ?? 0,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      Logger.warning('Failed to capture VM memory snapshot: $e');
      return _captureBasicMemory();
    }
  }

  /// Capture basic memory metrics without VM service
  MemoryMetrics _captureBasicMemory() {
    try {
      // Use ProcessInfo for basic RSS on supported platforms
      int rss = 0;

      if (Platform.isAndroid || Platform.isLinux) {
        // Try to read from /proc/self/status
        try {
          final statusFile = File('/proc/self/status');
          if (statusFile.existsSync()) {
            final content = statusFile.readAsStringSync();
            final rssLine = content.split('\n').firstWhere(
              (line) => line.startsWith('VmRSS:'),
              orElse: () => '',
            );

            if (rssLine.isNotEmpty) {
              final parts = rssLine.split(RegExp(r'\s+'));
              if (parts.length >= 2) {
                rss = int.tryParse(parts[1]) ?? 0;
                rss = rss * 1024; // Convert from KB to bytes
              }
            }
          }
        } catch (e) {
          // Ignore file read errors
        }
      }

      return MemoryMetrics(
        currentRss: rss,
        currentHeap: 0, // Not available without VM service
        heapCapacity: 0,
        externalUsage: 0,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      return MemoryMetrics(
        currentRss: 0,
        currentHeap: 0,
        heapCapacity: 0,
        externalUsage: 0,
        timestamp: DateTime.now(),
      );
    }
  }

  /// Force garbage collection
  Future<void> forceGarbageCollection() async {
    if (!_isInitialized || _vmService == null || _isolateId == null) {
      Logger.info('GC requested (VM service not available)');
      return;
    }

    try {
      // Request full GC
      await _vmService!.getAllocationProfile(_isolateId!, gc: true);
      Logger.info('Garbage collection completed');

      // Wait a bit for GC to complete
      await Future.delayed(const Duration(milliseconds: 100));
    } catch (e) {
      Logger.warning('Failed to force GC: $e');
    }
  }

  /// Capture memory snapshot for an operation
  Future<OperationMemorySnapshot> captureOperationMemory({
    required String operationName,
    required Future<void> Function() operation,
    int? recordCount,
    bool runGcBefore = false,
  }) async {
    // Optionally run GC before to get clean baseline
    if (runGcBefore) {
      await forceGarbageCollection();
    }

    // Capture before snapshot
    final before = await captureSnapshot();

    if (before.currentRss > 0) {
      Logger.info('Memory before $operationName: ${before.totalMemoryMB.toStringAsFixed(2)} MB');
    }

    // Run the operation
    await operation();

    // Capture after snapshot
    final after = await captureSnapshot();

    if (after.currentRss > 0) {
      Logger.info('Memory after $operationName: ${after.totalMemoryMB.toStringAsFixed(2)} MB');
    }

    final snapshot = OperationMemorySnapshot(
      before: before,
      after: after,
      operationName: operationName,
      recordCount: recordCount,
    );

    if (snapshot.delta.currentRss != 0) {
      Logger.info('Memory delta for $operationName: ${snapshot.delta.totalMemoryMB.toStringAsFixed(2)} MB');
    }

    return snapshot;
  }

  /// Get memory usage summary
  String getMemorySummary(MemoryMetrics metrics) {
    if (metrics.currentRss == 0) {
      return 'Memory tracking not available (run with --observe flag)';
    }

    return 'Total: ${metrics.totalMemoryMB.toStringAsFixed(2)} MB '
        '(RSS: ${metrics.currentRssMB.toStringAsFixed(2)} MB'
        '${metrics.currentHeap > 0 ? ', Heap: ${metrics.currentHeapMB.toStringAsFixed(2)} MB' : ''}'
        '${metrics.externalUsage > 0 ? ', External: ${metrics.externalUsageMB.toStringAsFixed(2)} MB' : ''})';
  }

  /// Log memory statistics
  void logMemoryStats(MemoryMetrics metrics, String context) {
    Logger.info('$context - ${getMemorySummary(metrics)}');
  }

  /// Check if memory tracking is available
  bool get isMemoryTrackingAvailable => _isInitialized && _vmService != null;

  /// Cleanup VM service connection
  Future<void> dispose() async {
    if (_vmService != null) {
      await _vmService!.dispose();
      _vmService = null;
      _isolateId = null;
      _isInitialized = false;
    }
  }
}
