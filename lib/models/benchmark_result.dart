import 'crud_operation.dart';

class BenchmarkResult {
  final int datasetSize;
  final double timeMs;
  final CrudOperation operation;

  BenchmarkResult({
    required this.datasetSize,
    required this.timeMs,
    required this.operation,
  });

  /// Calculate records per second
  double get recordsPerSecond {
    if (timeMs == 0) return 0;
    return (datasetSize / timeMs) * 1000;
  }

  /// Convert BenchmarkResult to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'dataset_size': datasetSize,
      'time_ms': timeMs,
      'operation': operation.name,
      'records_per_second': recordsPerSecond,
    };
  }

  /// Create BenchmarkResult from Map
  factory BenchmarkResult.fromMap(Map<String, dynamic> map) {
    return BenchmarkResult(
      datasetSize: map['dataset_size'] as int,
      timeMs: map['time_ms'] as double,
      operation: CrudOperationExtension.fromString(map['operation'] as String),
    );
  }

  /// Convert to JSON string for database storage
  String toJson() {
    return '{'
        '"dataset_size":$datasetSize,'
        '"time_ms":$timeMs,'
        '"operation":"${operation.name}",'
        '"records_per_second":$recordsPerSecond'
        '}';
  }

  @override
  String toString() {
    return 'BenchmarkResult{operation: ${operation.displayName}, size: $datasetSize, time: ${timeMs.toStringAsFixed(4)} ms, rps: ${recordsPerSecond.toStringAsFixed(2)}}';
  }
}
