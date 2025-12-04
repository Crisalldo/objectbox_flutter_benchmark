import 'package:flutter/material.dart';
import '../atoms/label_value_row.dart';

class StorageAnalysisCard extends StatelessWidget {
  final int? databaseSizeBytes;
  final int? recordCount;

  const StorageAnalysisCard({
    super.key,
    this.databaseSizeBytes,
    this.recordCount,
  });

  String _formatBytes(int? bytes) {
    if (bytes == null) return '-';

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

  String _formatSizePerRecord(int? bytes, int? records) {
    if (bytes == null || records == null || records == 0) return '-';
    final sizePerRecord = bytes / records;
    return _formatBytes(sizePerRecord.toInt());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Don't show if no data
    if (databaseSizeBytes == null && recordCount == null) {
      return const SizedBox.shrink();
    }

    // Mock data for UI development
    final displaySize = databaseSizeBytes ?? 15728640; // ~15 MB
    final displayRecords = recordCount ?? 50000;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.storage,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Storage Analysis',
                  style: theme.textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            LabelValueRow(
              label: 'Database Size',
              value: _formatBytes(displaySize),
              icon: Icons.folder,
            ),
            const SizedBox(height: 12),
            LabelValueRow(
              label: 'Total Records',
              value: displayRecords.toString(),
              icon: Icons.description,
            ),
            const SizedBox(height: 12),
            LabelValueRow(
              label: 'Size per Record',
              value: _formatSizePerRecord(displaySize, displayRecords),
              icon: Icons.info_outline,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.grey.shade700,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info,
                    size: 16,
                    color: Colors.blue.shade400,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Storage measured after writing 50,000 records',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
