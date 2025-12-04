import 'package:flutter/material.dart';
import '../atoms/benchmark_button.dart';

class HistoryExportCard extends StatefulWidget {
  final VoidCallback? onExportPressed;
  final List<HistoryItem>? historyItems;

  const HistoryExportCard({
    super.key,
    this.onExportPressed,
    this.historyItems,
  });

  @override
  State<HistoryExportCard> createState() => _HistoryExportCardState();
}

class _HistoryExportCardState extends State<HistoryExportCard> {
  bool _showHistory = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Mock history data for UI development
    final displayHistory = widget.historyItems ??
        [
          HistoryItem(
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
            deviceModel: 'Galaxy S21',
            initTime: 1234.5678,
          ),
          HistoryItem(
            timestamp: DateTime.now().subtract(const Duration(days: 1)),
            deviceModel: 'Pixel 6',
            initTime: 987.6543,
          ),
          HistoryItem(
            timestamp: DateTime.now().subtract(const Duration(days: 2)),
            deviceModel: 'OnePlus 9',
            initTime: 1543.2109,
          ),
        ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.history,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Export & History',
                  style: theme.textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Export button
            SizedBox(
              width: double.infinity,
              child: BenchmarkButton(
                label: 'Export to CSV',
                onPressed: widget.onExportPressed ?? () {},
                variant: ButtonVariant.primary,
                icon: Icons.file_download,
              ),
            ),

            const SizedBox(height: 16),

            // History section
            InkWell(
              onTap: () {
                setState(() {
                  _showHistory = !_showHistory;
                });
              },
              child: Container(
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
                      _showHistory ? Icons.expand_less : Icons.expand_more,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Benchmark History (${displayHistory.length})',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),

            // History list
            if (_showHistory) ...[
              const SizedBox(height: 12),
              ...displayHistory.map((item) => _buildHistoryTile(item, theme)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTile(HistoryItem item, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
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
            Icons.phone_android,
            size: 20,
            color: Colors.grey.shade400,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.deviceModel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTimestamp(item.timestamp),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${item.initTime.toStringAsFixed(2)} ms',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Init Time',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.chevron_right,
            color: Colors.grey.shade600,
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}

class HistoryItem {
  final DateTime timestamp;
  final String deviceModel;
  final double initTime;

  HistoryItem({
    required this.timestamp,
    required this.deviceModel,
    required this.initTime,
  });
}
