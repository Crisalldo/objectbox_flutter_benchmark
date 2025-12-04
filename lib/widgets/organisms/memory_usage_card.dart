import 'package:flutter/material.dart';
import '../../models/memory_metrics.dart';
import '../../utils/formatters.dart';

/// Card displaying current memory usage
class MemoryUsageCard extends StatelessWidget {
  final MemoryMetrics? currentMemory;
  final MemoryMetrics? baselineMemory;
  final bool isTrackingAvailable;

  const MemoryUsageCard({
    super.key,
    this.currentMemory,
    this.baselineMemory,
    required this.isTrackingAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.memory, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Memory Usage',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!isTrackingAvailable)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange[300], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Full memory tracking unavailable.\nUsing basic RSS tracking (Android only).\nFor detailed metrics, run in debug/profile mode.',
                        style: TextStyle(
                          color: Colors.orange[300],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else if (currentMemory == null)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    'No memory data yet',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ..._buildMemoryInfo(context, currentMemory!),

            if (baselineMemory != null && currentMemory != null) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Memory Change from Baseline',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              ..._buildMemoryDelta(context, currentMemory!, baselineMemory!),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMemoryInfo(BuildContext context, MemoryMetrics metrics) {
    return [
      _buildMetricRow(
        context,
        'Total Memory',
        Formatters.formatBytes(metrics.totalMemoryBytes),
        color: _getMemoryColor(metrics.totalMemoryMB),
      ),
      const SizedBox(height: 8),
      _buildMetricRow(
        context,
        'RSS',
        Formatters.formatBytes(metrics.currentRss),
      ),
      if (metrics.currentHeap > 0) ...[
        const SizedBox(height: 8),
        _buildMetricRow(
          context,
          'Heap Used',
          Formatters.formatBytes(metrics.currentHeap),
        ),
      ],
      if (metrics.heapCapacity > 0) ...[
        const SizedBox(height: 8),
        _buildMetricRow(
          context,
          'Heap Capacity',
          Formatters.formatBytes(metrics.heapCapacity),
        ),
      ],
      if (metrics.externalUsage > 0) ...[
        const SizedBox(height: 8),
        _buildMetricRow(
          context,
          'External',
          Formatters.formatBytes(metrics.externalUsage),
        ),
      ],
    ];
  }

  List<Widget> _buildMemoryDelta(BuildContext context, MemoryMetrics current, MemoryMetrics baseline) {
    final delta = current.difference(baseline);

    return [
      _buildMetricRow(
        context,
        'Total Change',
        _formatDelta(delta.totalMemoryBytes),
        color: delta.totalMemoryBytes > 0 ? Colors.orange[300] : Colors.green[300],
      ),
      const SizedBox(height: 8),
      _buildMetricRow(
        context,
        'RSS Change',
        _formatDelta(delta.currentRss),
        color: delta.currentRss > 0 ? Colors.orange[300] : Colors.green[300],
      ),
      if (delta.currentHeap != 0) ...[
        const SizedBox(height: 8),
        _buildMetricRow(
          context,
          'Heap Change',
          _formatDelta(delta.currentHeap),
          color: delta.currentHeap > 0 ? Colors.orange[300] : Colors.green[300],
        ),
      ],
    ];
  }

  Widget _buildMetricRow(BuildContext context, String label, String value, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey[400],
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: color ?? Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatDelta(int bytes) {
    final prefix = bytes > 0 ? '+' : '';
    return '$prefix${Formatters.formatBytes(bytes.abs())}';
  }

  Color? _getMemoryColor(double memoryMB) {
    if (memoryMB < 100) return Colors.green[300];
    if (memoryMB < 200) return Colors.orange[300];
    return Colors.red[300];
  }
}
