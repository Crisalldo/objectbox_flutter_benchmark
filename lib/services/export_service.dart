import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import '../models/benchmark_history.dart';
import '../models/crud_operation.dart';
import '../utils/logger.dart';
import '../utils/formatters.dart';

class ExportService {
  // Singleton pattern
  static final ExportService _instance = ExportService._internal();
  factory ExportService() => _instance;
  ExportService._internal();

  /// Check if storage permission is granted
  /// On Android 13+ (API 33+), app-specific external storage doesn't require permission
  Future<PermissionStatus> checkStoragePermission() async {
    try {
      if (!Platform.isAndroid) {
        return PermissionStatus.granted;
      }

      // For Android 13+ (API 33+), we use app-specific external storage
      // which doesn't require permissions. Always return granted.
      Logger.info('Storage permission check: Using app-specific external storage (no permission required on Android 13+)');
      return PermissionStatus.granted;
    } catch (e) {
      Logger.error('Permission check failed', error: e);
      return PermissionStatus.denied;
    }
  }

  /// Request storage permission with proper handling
  /// On Android 13+ (API 33+), app-specific external storage doesn't require permission
  Future<PermissionStatus> requestStoragePermission() async {
    try {
      if (!Platform.isAndroid) {
        return PermissionStatus.granted;
      }

      // For Android 13+ (API 33+), the old WRITE_EXTERNAL_STORAGE permission
      // is deprecated and doesn't work. Since we're using app-specific external
      // storage via getExternalStorageDirectory(), no permission is required.
      // The files will be stored in: /storage/emulated/0/Android/data/[package]/files/
      Logger.info('Storage permission: No permission required for app-specific external storage');
      return PermissionStatus.granted;
    } catch (e) {
      Logger.error('Permission request failed', error: e);
      return PermissionStatus.denied;
    }
  }

  /// Export benchmark history to CSV file
  /// Returns the file path if successful, null otherwise
  /// Note: Caller should request permission before calling this
  Future<String?> exportBenchmarkToCsv(BenchmarkHistory history) async {
    try {
      Logger.info('Starting CSV export');

      // Generate CSV content
      final csvContent = _generateCsvContent(history);

      // Get export directory
      final directory = await _getExportDirectory();
      if (directory == null) {
        Logger.error('Failed to get export directory');
        return null;
      }

      // Generate filename with timestamp
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(history.timestamp);
      final filename = 'benchmark_$timestamp.csv';
      final filePath = '${directory.path}/$filename';

      // Write file
      final file = File(filePath);
      await file.writeAsString(csvContent);

      Logger.info('CSV exported successfully to: $filePath');
      return filePath;
    } catch (e, stackTrace) {
      Logger.error(
        'Failed to export CSV',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }


  /// Get export directory (app's external directory or Documents)
  Future<Directory?> _getExportDirectory() async {
    try {
      // Try to get external storage directory (doesn't require permission)
      Directory? directory;

      if (Platform.isAndroid) {
        // Use app's external storage directory
        directory = await getExternalStorageDirectory();

        // Create a subdirectory for exports
        if (directory != null) {
          final exportDir = Directory('${directory.path}/benchmarks');
          if (!await exportDir.exists()) {
            await exportDir.create(recursive: true);
          }
          return exportDir;
        }
      }

      // Fallback to documents directory
      directory = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${directory.path}/benchmarks');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      return exportDir;
    } catch (e) {
      Logger.error('Failed to get export directory', error: e);
      return null;
    }
  }

  /// Generate CSV content from benchmark history
  String _generateCsvContent(BenchmarkHistory history) {
    final buffer = StringBuffer();

    // Header section - Device Info
    buffer.writeln('ObjectBox Benchmark Results');
    buffer.writeln('Exported: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}');
    buffer.writeln('');

    // Device Information
    buffer.writeln('Device Information');
    buffer.writeln('Device Model,${_escapeCsv(history.deviceInfo.model)}');
    buffer.writeln('RAM,${_escapeCsv(history.deviceInfo.ram)}');
    buffer.writeln('CPU Model,${_escapeCsv(history.deviceInfo.cpuModel)}');
    buffer.writeln('CPU Cores,${history.deviceInfo.cores}');
    buffer.writeln('CPU Speed,${_escapeCsv(history.deviceInfo.speed)}');
    buffer.writeln('Battery Level,${history.deviceInfo.batteryLevel}%');
    buffer.writeln('');

    // Database Initialization
    buffer.writeln('Database Initialization');
    buffer.writeln('Time (ms),${history.initTime.toStringAsFixed(4)}');
    buffer.writeln('');

    // CRUD Operations Results
    buffer.writeln('CRUD Operations Benchmark Results');
    buffer.writeln('Operation,Dataset Size,Time (ms),Records/Second');
    buffer.writeln('');

    // Process each operation
    for (final operation in CrudOperation.values) {
      final results = history.results[operation];
      if (results != null && results.isNotEmpty) {
        // Sort by dataset size
        final sortedEntries = results.entries.toList()
          ..sort((a, b) => a.key.compareTo(b.key));

        for (final entry in sortedEntries) {
          final result = entry.value;
          buffer.writeln(
            '${operation.displayName},'
            '${entry.key},'
            '${result.timeMs.toStringAsFixed(4)},'
            '${result.recordsPerSecond.toStringAsFixed(2)}',
          );
        }
      }
    }

    buffer.writeln('');

    // Storage Metrics
    if (history.storageMetrics != null) {
      buffer.writeln('Storage Analysis');
      buffer.writeln('Database Size (bytes),${history.storageMetrics!.databaseSizeBytes}');
      buffer.writeln('Database Size (formatted),${Formatters.formatBytes(history.storageMetrics!.databaseSizeBytes)}');
      buffer.writeln('Record Count,${history.storageMetrics!.recordCount}');
      buffer.writeln('Size per Record (bytes),${history.storageMetrics!.sizePerRecord.toStringAsFixed(2)}');
    }

    buffer.writeln('');

    // Memory Metrics
    if (history.memoryMetrics != null && history.memoryMetrics!['tracking_available'] == true) {
      buffer.writeln('Memory Usage Analysis');

      final baseline = history.memoryMetrics!['baseline'] as Map<String, dynamic>?;
      final current = history.memoryMetrics!['current'] as Map<String, dynamic>?;
      final delta = history.memoryMetrics!['delta'] as Map<String, dynamic>?;

      if (baseline != null) {
        buffer.writeln('Baseline Memory (bytes),${baseline['current_rss']}');
        buffer.writeln('Baseline Memory (formatted),${Formatters.formatBytes(baseline['current_rss'] as int)}');
      }

      if (current != null) {
        buffer.writeln('Final Memory (bytes),${current['current_rss']}');
        buffer.writeln('Final Memory (formatted),${Formatters.formatBytes(current['current_rss'] as int)}');
      }

      if (delta != null) {
        buffer.writeln('Memory Delta (bytes),${delta['current_rss']}');
        buffer.writeln('Memory Delta (formatted),${Formatters.formatBytes((delta['current_rss'] as int).abs())}');
        buffer.writeln('Total Memory Delta (bytes),${delta['total_memory']}');
        buffer.writeln('Total Memory Delta (formatted),${Formatters.formatBytes((delta['total_memory'] as int).abs())}');
      }
    } else {
      buffer.writeln('Memory Usage Analysis');
      buffer.writeln('Memory tracking not available');
      buffer.writeln('Note: Memory tracking requires running in debug or profile mode');
    }

    return buffer.toString();
  }

  /// Escape CSV values (handle commas and quotes)
  String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      // Replace quotes with double quotes and wrap in quotes
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  /// Export all benchmark history to a single CSV file
  Future<String?> exportAllHistory(List<BenchmarkHistory> historyList) async {
    try {
      if (historyList.isEmpty) {
        Logger.warning('No history to export');
        return null;
      }

      Logger.info('Starting export of all history (${historyList.length} records)');

      // Get export directory
      final directory = await _getExportDirectory();
      if (directory == null) {
        Logger.error('Failed to get export directory');
        return null;
      }

      // Generate filename
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filename = 'benchmark_history_$timestamp.csv';
      final filePath = '${directory.path}/$filename';

      // Generate CSV content for all history
      final csvContent = _generateAllHistoryCsv(historyList);

      // Write file
      final file = File(filePath);
      await file.writeAsString(csvContent);

      Logger.info('All history exported successfully to: $filePath');
      return filePath;
    } catch (e, stackTrace) {
      Logger.error(
        'Failed to export all history',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Generate CSV for all history records
  String _generateAllHistoryCsv(List<BenchmarkHistory> historyList) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln('ObjectBox Benchmark History');
    buffer.writeln('Exported: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}');
    buffer.writeln('Total Records: ${historyList.length}');
    buffer.writeln('');

    // Table header
    buffer.write('Timestamp,Device Model,RAM,CPU Model,Cores,CPU Speed,Battery,');
    buffer.write('Init Time (ms),');

    // Add headers for each operation and dataset size
    for (final operation in CrudOperation.values) {
      for (final size in [100, 1000, 10000, 50000]) {
        buffer.write('${operation.displayName} $size (ms),');
        buffer.write('${operation.displayName} $size (rec/s),');
      }
    }

    buffer.write('DB Size (bytes),Record Count,');
    buffer.write('Memory Baseline (bytes),Memory Final (bytes),Memory Delta (bytes)');
    buffer.writeln('');

    // Data rows
    for (final history in historyList) {
      buffer.write('${DateFormat('yyyy-MM-dd HH:mm:ss').format(history.timestamp)},');
      buffer.write('${_escapeCsv(history.deviceInfo.model)},');
      buffer.write('${_escapeCsv(history.deviceInfo.ram)},');
      buffer.write('${_escapeCsv(history.deviceInfo.cpuModel)},');
      buffer.write('${history.deviceInfo.cores},');
      buffer.write('${_escapeCsv(history.deviceInfo.speed)},');
      buffer.write('${history.deviceInfo.batteryLevel}%,');
      buffer.write('${history.initTime.toStringAsFixed(4)},');

      // Add data for each operation and dataset size
      for (final operation in CrudOperation.values) {
        for (final size in [100, 1000, 10000, 50000]) {
          final result = history.results[operation]?[size];
          if (result != null) {
            buffer.write('${result.timeMs.toStringAsFixed(4)},');
            buffer.write('${result.recordsPerSecond.toStringAsFixed(2)},');
          } else {
            buffer.write('N/A,N/A,');
          }
        }
      }

      // Storage metrics
      if (history.storageMetrics != null) {
        buffer.write('${history.storageMetrics!.databaseSizeBytes},');
        buffer.write('${history.storageMetrics!.recordCount},');
      } else {
        buffer.write('N/A,N/A,');
      }

      // Memory metrics
      if (history.memoryMetrics != null && history.memoryMetrics!['tracking_available'] == true) {
        final baseline = history.memoryMetrics!['baseline'] as Map<String, dynamic>?;
        final current = history.memoryMetrics!['current'] as Map<String, dynamic>?;
        final delta = history.memoryMetrics!['delta'] as Map<String, dynamic>?;

        buffer.write('${baseline?['current_rss'] ?? 'N/A'},');
        buffer.write('${current?['current_rss'] ?? 'N/A'},');
        buffer.write('${delta?['current_rss'] ?? 'N/A'}');
      } else {
        buffer.write('N/A,N/A,N/A');
      }

      buffer.writeln('');
    }

    return buffer.toString();
  }
}
