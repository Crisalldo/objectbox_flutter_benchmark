/// Application constants for the ObjectBox benchmark app
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  /// Dataset sizes to benchmark (in number of records)
  static const List<int> datasetSizes = [100, 1000, 10000, 50000];

  /// Total number of benchmark steps (1 init + 4 operations × 4 dataset sizes)
  static const int totalBenchmarkSteps = 17;

  /// Number of decimal places for time measurements
  static const int timePrecision = 4;

  /// Database name
  static const String databaseName = 'benchmark.db';

  /// Database version
  static const int databaseVersion = 1;

  /// Table names
  static const String customersTable = 'customers';
  static const String benchmarkHistoryTable = 'benchmark_history';

  /// Asset paths
  static const String customersCsvPath = 'assets/customers.csv';

  /// Export file name pattern
  static const String exportFileNamePattern = 'benchmark_%Y%m%d_%H%M%S.csv';
}
