import 'dart:developer' as developer;

/// Logging utility wrapper around dart:developer log
class Logger {
  // Private constructor to prevent instantiation
  Logger._();

  /// Log an info message
  static void info(String message, {String? name}) {
    developer.log(
      message,
      name: name ?? 'ObjectBoxBenchmark',
      level: 800,
    );
  }

  /// Log a debug message
  static void debug(String message, {String? name}) {
    developer.log(
      message,
      name: name ?? 'ObjectBoxBenchmark',
      level: 500,
    );
  }

  /// Log a warning message
  static void warning(String message, {String? name}) {
    developer.log(
      message,
      name: name ?? 'ObjectBoxBenchmark',
      level: 900,
    );
  }

  /// Log an error message
  static void error(String message, {Object? error, StackTrace? stackTrace, String? name}) {
    developer.log(
      message,
      name: name ?? 'ObjectBoxBenchmark',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log a benchmark result
  static void benchmark(String operation, double timeMs, {int? recordCount}) {
    final message = recordCount != null
        ? '$operation completed in ${timeMs.toStringAsFixed(4)} ms ($recordCount records)'
        : '$operation completed in ${timeMs.toStringAsFixed(4)} ms';

    developer.log(
      message,
      name: 'Benchmark',
      level: 800,
    );
  }
}
