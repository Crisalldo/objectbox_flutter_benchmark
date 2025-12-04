class StorageMetrics {
  final int databaseSizeBytes;
  final int recordCount;

  StorageMetrics({
    required this.databaseSizeBytes,
    required this.recordCount,
  });

  /// Calculate size per record in bytes
  double get sizePerRecord {
    if (recordCount == 0) return 0;
    return databaseSizeBytes / recordCount;
  }

  /// Get human-readable database size
  String get humanReadableSize {
    return _formatBytes(databaseSizeBytes);
  }

  /// Get human-readable size per record
  String get humanReadableSizePerRecord {
    return _formatBytes(sizePerRecord.toInt());
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  /// Convert StorageMetrics to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'database_size_bytes': databaseSizeBytes,
      'record_count': recordCount,
      'size_per_record': sizePerRecord,
    };
  }

  /// Create StorageMetrics from Map
  factory StorageMetrics.fromMap(Map<String, dynamic> map) {
    return StorageMetrics(
      databaseSizeBytes: map['database_size_bytes'] as int,
      recordCount: map['record_count'] as int,
    );
  }

  /// Convert to JSON string for database storage
  String toJson() {
    return '{'
        '"database_size_bytes":$databaseSizeBytes,'
        '"record_count":$recordCount,'
        '"size_per_record":$sizePerRecord'
        '}';
  }

  @override
  String toString() {
    return 'StorageMetrics{size: $humanReadableSize, records: $recordCount, per record: $humanReadableSizePerRecord}';
  }
}
