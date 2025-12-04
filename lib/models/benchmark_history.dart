import 'dart:convert';
import 'package:objectbox/objectbox.dart';
import 'benchmark_result.dart';
import 'crud_operation.dart';
import 'device_info.dart';
import 'storage_metrics.dart';

@Entity()
class BenchmarkHistory {
  @Id()
  int id;

  @Property(type: PropertyType.date)
  DateTime timestamp;

  // Store complex objects as JSON strings
  String deviceInfoJson;
  double initTime;
  String resultsJson;
  String? storageMetricsJson;
  String? memoryMetricsJson; // Memory metrics for baseline and current memory

  BenchmarkHistory({
    this.id = 0,
    required this.timestamp,
    required this.deviceInfoJson,
    required this.initTime,
    required this.resultsJson,
    this.storageMetricsJson,
    this.memoryMetricsJson,
  });

  // Convenience constructor that accepts objects
  factory BenchmarkHistory.fromObjects({
    int id = 0,
    required DateTime timestamp,
    required DeviceInfo deviceInfo,
    required double initTime,
    required Map<CrudOperation, Map<int, BenchmarkResult>> results,
    StorageMetrics? storageMetrics,
    Map<String, dynamic>? memoryMetrics,
  }) {
    return BenchmarkHistory(
      id: id,
      timestamp: timestamp,
      deviceInfoJson: jsonEncode(deviceInfo.toMap()),
      initTime: initTime,
      resultsJson: _resultsToJson(results),
      storageMetricsJson: storageMetrics != null ? jsonEncode(storageMetrics.toMap()) : null,
      memoryMetricsJson: memoryMetrics != null ? jsonEncode(memoryMetrics) : null,
    );
  }

  // Convenience getters for object access
  DeviceInfo get deviceInfo => DeviceInfo.fromMap(
    jsonDecode(deviceInfoJson) as Map<String, dynamic>,
  );

  Map<CrudOperation, Map<int, BenchmarkResult>> get results =>
    _resultsFromJson(resultsJson);

  StorageMetrics? get storageMetrics => storageMetricsJson != null
    ? StorageMetrics.fromMap(
        jsonDecode(storageMetricsJson!) as Map<String, dynamic>,
      )
    : null;

  Map<String, dynamic>? get memoryMetrics => memoryMetricsJson != null
    ? jsonDecode(memoryMetricsJson!) as Map<String, dynamic>
    : null;

  /// Convert BenchmarkHistory to Map for export
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'device_info': deviceInfoJson,
      'init_time': initTime,
      'results': resultsJson,
      'storage_metrics': storageMetricsJson,
      'memory_metrics': memoryMetricsJson,
    };
  }

  /// Create BenchmarkHistory from Map (for compatibility)
  factory BenchmarkHistory.fromMap(Map<String, dynamic> map) {
    return BenchmarkHistory(
      id: map['id'] as int? ?? 0,
      timestamp: DateTime.parse(map['timestamp'] as String),
      deviceInfoJson: map['device_info'] as String,
      initTime: map['init_time'] as double,
      resultsJson: map['results'] as String,
      storageMetricsJson: map['storage_metrics'] as String?,
      memoryMetricsJson: map['memory_metrics'] as String?,
    );
  }

  /// Convert results map to JSON string
  static String _resultsToJson(Map<CrudOperation, Map<int, BenchmarkResult>> results) {
    final Map<String, dynamic> jsonMap = {};

    for (final entry in results.entries) {
      final operation = entry.key;
      final sizeResults = entry.value;

      final Map<String, dynamic> sizeMap = {};
      for (final sizeEntry in sizeResults.entries) {
        sizeMap[sizeEntry.key.toString()] = sizeEntry.value.toMap();
      }

      jsonMap[operation.name] = sizeMap;
    }

    return jsonEncode(jsonMap);
  }

  /// Parse results from JSON string
  static Map<CrudOperation, Map<int, BenchmarkResult>> _resultsFromJson(
      String jsonStr) {
    final Map<String, dynamic> jsonMap =
        jsonDecode(jsonStr) as Map<String, dynamic>;
    final Map<CrudOperation, Map<int, BenchmarkResult>> results = {};

    for (final entry in jsonMap.entries) {
      final operation = CrudOperationExtension.fromString(entry.key);
      final sizeMap = entry.value as Map<String, dynamic>;

      final Map<int, BenchmarkResult> sizeResults = {};
      for (final sizeEntry in sizeMap.entries) {
        final size = int.parse(sizeEntry.key);
        sizeResults[size] =
            BenchmarkResult.fromMap(sizeEntry.value as Map<String, dynamic>);
      }

      results[operation] = sizeResults;
    }

    return results;
  }

  @override
  String toString() {
    return 'BenchmarkHistory{id: $id, timestamp: $timestamp, device: ${deviceInfo.model}, initTime: ${initTime.toStringAsFixed(4)} ms}';
  }
}
