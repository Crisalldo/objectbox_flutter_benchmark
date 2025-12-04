import 'package:flutter/material.dart';

class BenchmarkDataRow {
  final int datasetSize;
  final double? timeMs;
  final bool isLoading;

  BenchmarkDataRow({
    required this.datasetSize,
    this.timeMs,
    this.isLoading = false,
  });

  double? get recordsPerSecond {
    if (timeMs == null || timeMs == 0) return null;
    return (datasetSize / timeMs!) * 1000;
  }
}

class BenchmarkDataTable extends StatelessWidget {
  final List<BenchmarkDataRow> data;

  const BenchmarkDataTable({
    super.key,
    required this.data,
  });

  String _formatNumber(double? value) {
    if (value == null) return '-';
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(2)}K';
    }
    return value.toStringAsFixed(2);
  }

  String _formatDatasetSize(int size) {
    if (size >= 1000) {
      return '${(size / 1000).toStringAsFixed(0)}K';
    }
    return size.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Table(
      border: TableBorder.all(
        color: Colors.grey.shade700,
        width: 1,
      ),
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(2),
      },
      children: [
        // Header row
        TableRow(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
          ),
          children: [
            _buildHeaderCell('Dataset Size', theme),
            _buildHeaderCell('Time (ms)', theme),
            _buildHeaderCell('Records/sec', theme),
          ],
        ),

        // Data rows
        ...data.map((row) {
          return TableRow(
            children: [
              _buildDataCell(
                _formatDatasetSize(row.datasetSize),
                theme,
                isLoading: row.isLoading,
              ),
              _buildDataCell(
                row.timeMs?.toStringAsFixed(4) ?? '-',
                theme,
                isLoading: row.isLoading,
              ),
              _buildDataCell(
                _formatNumber(row.recordsPerSecond),
                theme,
                isLoading: row.isLoading,
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildHeaderCell(String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Text(
        text,
        style: theme.textTheme.labelLarge,
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildDataCell(String text, ThemeData theme, {bool isLoading = false}) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading) ...[
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isLoading ? Colors.grey : Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          if (!isLoading && text != '-') ...[
            const SizedBox(width: 4),
            Icon(
              Icons.check_circle,
              size: 14,
              color: Colors.green.shade400,
            ),
          ],
        ],
      ),
    );
  }
}
