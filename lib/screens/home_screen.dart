import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../widgets/organisms/device_info_card.dart';
import '../widgets/organisms/benchmark_control_card.dart';
import '../widgets/organisms/initialization_results_card.dart';
import '../widgets/organisms/crud_operation_card.dart';
import '../widgets/organisms/storage_analysis_card.dart';
import '../widgets/organisms/memory_usage_card.dart';
import '../widgets/molecules/benchmark_data_table.dart';
import '../widgets/molecules/result_chart.dart';
import '../providers/benchmark_provider.dart';
import '../models/crud_operation.dart';
import '../models/benchmark_history.dart';
import '../services/export_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ObjectBox Benchmark'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              _showAboutDialog(context);
            },
            tooltip: 'About',
          ),
        ],
      ),
      body: Consumer<BenchmarkProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Device Information Card
                DeviceInfoCard(
                  deviceModel: provider.deviceInfo?.model,
                  ram: provider.deviceInfo?.ram,
                  cpuModel: provider.deviceInfo?.cpuModel,
                  cores: provider.deviceInfo?.cores,
                  cpuSpeed: provider.deviceInfo?.speed,
                  batteryLevel: provider.deviceInfo?.batteryLevel,
                ),
                const SizedBox(height: 16),

                // Benchmark Control Card
                BenchmarkControlCard(
                  status: provider.status,
                  progress: provider.progress,
                  currentOperation: provider.currentOperation,
                  onStartPressed: () {
                    provider.runBenchmark();
                  },
                  onClearPressed: () {
                    _confirmClearData(context, provider);
                  },
                  onSkipUpdatePressed: () {
                    provider.requestSkipUpdate();
                  },
                ),
                const SizedBox(height: 16),

                // Initialization Results Card
                if (provider.initializationTime != null)
                  InitializationResultsCard(
                    initializationTime: provider.initializationTime,
                  ),
                if (provider.initializationTime != null)
                  const SizedBox(height: 16),

                // CREATE Operations Card
                _buildCrudOperationCard(
                  CrudOperation.create,
                  provider,
                ),
                const SizedBox(height: 16),

                // READ Operations Card
                _buildCrudOperationCard(
                  CrudOperation.read,
                  provider,
                ),
                const SizedBox(height: 16),

                // UPDATE Operations Card
                _buildCrudOperationCard(
                  CrudOperation.update,
                  provider,
                ),
                const SizedBox(height: 16),

                // DELETE Operations Card
                _buildCrudOperationCard(
                  CrudOperation.delete,
                  provider,
                ),
                const SizedBox(height: 16),

                // Storage Analysis Card
                if (provider.storageMetrics != null)
                  StorageAnalysisCard(
                    databaseSizeBytes: provider.storageMetrics?.databaseSizeBytes,
                    recordCount: provider.storageMetrics?.recordCount,
                  ),
                if (provider.storageMetrics != null)
                  const SizedBox(height: 16),

                // Memory Usage Card
                MemoryUsageCard(
                  currentMemory: provider.currentMemory,
                  baselineMemory: provider.baselineMemory,
                  isTrackingAvailable: provider.isMemoryTrackingAvailable,
                ),
                const SizedBox(height: 16),

                // Export Card
                if (provider.hasResults)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Export Results',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Export current benchmark results to CSV file',
                            style: TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await _exportCurrentBenchmark(context, provider);
                              },
                              icon: const Icon(Icons.file_download),
                              label: const Text('Export to CSV'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (provider.hasResults)
                  const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Build CRUD operation card with real data
  Widget _buildCrudOperationCard(
    CrudOperation operation,
    BenchmarkProvider provider,
  ) {
    final results = provider.getOperationResults(operation);

    // Convert results to table data
    final tableData = results?.entries.map((entry) {
      return BenchmarkDataRow(
        datasetSize: entry.key,
        timeMs: entry.value.timeMs,
      );
    }).toList() ?? [];

    // Convert results to chart data
    final chartData = results?.entries.map((entry) {
      return ChartDataPoint(
        datasetSize: entry.key,
        timeMs: entry.value.timeMs,
      );
    }).toList() ?? [];

    return CrudOperationCard(
      operation: operation,
      data: tableData,
      chart: chartData.isNotEmpty
          ? ResultChart(
              data: chartData,
              barColor: operation.color,
              title: '${operation.displayName} Operations',
            )
          : null,
    );
  }

  /// Confirm clear data action
  void _confirmClearData(BuildContext context, BenchmarkProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Data'),
        content: const Text(
          'This will clear all benchmark data. History will be preserved. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              provider.clearData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data cleared')),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  /// Show about dialog
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sembast Benchmark'),
        content: const Text(
          'A Flutter benchmarking application that measures Sembast performance '
          'with CRUD operations across different dataset sizes.\n\n'
          'Built with Flutter and Sembast.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  /// Export current benchmark results to CSV
  Future<void> _exportCurrentBenchmark(
    BuildContext context,
    BenchmarkProvider provider,
  ) async {
    // Check if there are results to export
    if (!provider.hasResults || provider.deviceInfo == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No benchmark results to export. Run a benchmark first.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final exportService = ExportService();

    // Request storage permission
    if (!context.mounted) return;
    final permissionStatus = await exportService.requestStoragePermission();

    if (!context.mounted) return;

    // Handle permission results
    if (permissionStatus.isDenied) {
      _showPermissionDeniedDialog(context);
      return;
    }

    if (permissionStatus.isPermanentlyDenied) {
      _showPermissionPermanentlyDeniedDialog(context);
      return;
    }

    // Permission granted, proceed with export
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exporting benchmark data...'),
        duration: Duration(seconds: 1),
      ),
    );

    try {
      // Create a BenchmarkHistory object from current results
      final currentResults = BenchmarkHistory.fromObjects(
        timestamp: DateTime.now(),
        deviceInfo: provider.deviceInfo!,
        initTime: provider.initializationTime ?? 0.0,
        results: Map.from(provider.crudResults),
        storageMetrics: provider.storageMetrics,
        memoryMetrics: provider.memoryMetricsForExport,
      );

      // Export to CSV
      final filePath = await exportService.exportBenchmarkToCsv(currentResults);

      if (!context.mounted) return;

      if (filePath != null) {
        // Success
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exported successfully to:\n$filePath'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      } else {
        // Failed
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Export failed. Please try again.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      // Error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export error: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Show permission denied dialog
  void _showPermissionDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Storage Permission Required'),
        content: const Text(
          'Storage permission is needed to export benchmark results to CSV files.\n\n'
          'Please grant storage permission to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Try requesting permission again
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  /// Show permission permanently denied dialog
  void _showPermissionPermanentlyDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Storage Permission Denied'),
        content: const Text(
          'Storage permission has been permanently denied.\n\n'
          'To export benchmark results, please:\n'
          '1. Go to App Settings\n'
          '2. Enable Storage permission\n'
          '3. Return to the app and try again',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }
}
