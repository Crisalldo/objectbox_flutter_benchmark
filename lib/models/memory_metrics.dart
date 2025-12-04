/// Memory metrics for tracking app memory usage during benchmarks
class MemoryMetrics {
  /// Memory used by the current isolate in bytes
  final int currentRss;

  /// Memory used by the current isolate's heap in bytes
  final int currentHeap;

  /// Memory that the current isolate can use before triggering GC in bytes
  final int heapCapacity;

  /// Memory used for external allocations in bytes
  final int externalUsage;

  /// Timestamp when metrics were captured
  final DateTime timestamp;

  MemoryMetrics({
    required this.currentRss,
    required this.currentHeap,
    required this.heapCapacity,
    required this.externalUsage,
    required this.timestamp,
  });

  /// Convert MemoryMetrics to Map for storage/export
  Map<String, dynamic> toMap() {
    return {
      'current_rss': currentRss,
      'current_heap': currentHeap,
      'heap_capacity': heapCapacity,
      'external_usage': externalUsage,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create MemoryMetrics from Map
  factory MemoryMetrics.fromMap(Map<String, dynamic> map) {
    return MemoryMetrics(
      currentRss: map['current_rss'] as int,
      currentHeap: map['current_heap'] as int,
      heapCapacity: map['heap_capacity'] as int,
      externalUsage: map['external_usage'] as int,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  /// Get memory in megabytes (human readable)
  double get currentRssMB => currentRss / (1024 * 1024);
  double get currentHeapMB => currentHeap / (1024 * 1024);
  double get heapCapacityMB => heapCapacity / (1024 * 1024);
  double get externalUsageMB => externalUsage / (1024 * 1024);

  /// Get total memory usage (RSS + external)
  int get totalMemoryBytes => currentRss + externalUsage;
  double get totalMemoryMB => totalMemoryBytes / (1024 * 1024);

  /// Calculate memory difference from another snapshot
  MemoryMetrics difference(MemoryMetrics baseline) {
    return MemoryMetrics(
      currentRss: currentRss - baseline.currentRss,
      currentHeap: currentHeap - baseline.currentHeap,
      heapCapacity: heapCapacity - baseline.heapCapacity,
      externalUsage: externalUsage - baseline.externalUsage,
      timestamp: timestamp,
    );
  }

  @override
  String toString() {
    return 'MemoryMetrics{RSS: ${currentRssMB.toStringAsFixed(2)} MB, '
        'Heap: ${currentHeapMB.toStringAsFixed(2)} MB, '
        'Capacity: ${heapCapacityMB.toStringAsFixed(2)} MB, '
        'External: ${externalUsageMB.toStringAsFixed(2)} MB, '
        'Total: ${totalMemoryMB.toStringAsFixed(2)} MB}';
  }
}

/// Memory usage snapshot for a specific operation
class OperationMemorySnapshot {
  /// Memory before operation
  final MemoryMetrics before;

  /// Memory after operation
  final MemoryMetrics after;

  /// Memory delta (difference)
  late final MemoryMetrics delta;

  /// Peak memory during operation (if tracked)
  final MemoryMetrics? peak;

  /// Operation name/description
  final String operationName;

  /// Dataset size (number of records)
  final int? recordCount;

  OperationMemorySnapshot({
    required this.before,
    required this.after,
    required this.operationName,
    this.recordCount,
    this.peak,
  }) {
    delta = after.difference(before);
  }

  /// Convert to Map for storage/export
  Map<String, dynamic> toMap() {
    return {
      'operation_name': operationName,
      'record_count': recordCount,
      'before': before.toMap(),
      'after': after.toMap(),
      'delta': delta.toMap(),
      if (peak != null) 'peak': peak!.toMap(),
    };
  }

  /// Create from Map
  factory OperationMemorySnapshot.fromMap(Map<String, dynamic> map) {
    return OperationMemorySnapshot(
      operationName: map['operation_name'] as String,
      recordCount: map['record_count'] as int?,
      before: MemoryMetrics.fromMap(map['before'] as Map<String, dynamic>),
      after: MemoryMetrics.fromMap(map['after'] as Map<String, dynamic>),
      peak: map['peak'] != null
          ? MemoryMetrics.fromMap(map['peak'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  String toString() {
    final recordInfo = recordCount != null ? ' ($recordCount records)' : '';
    return '$operationName$recordInfo: Delta RSS: ${delta.currentRssMB.toStringAsFixed(2)} MB, '
        'Delta Total: ${delta.totalMemoryMB.toStringAsFixed(2)} MB';
  }
}
