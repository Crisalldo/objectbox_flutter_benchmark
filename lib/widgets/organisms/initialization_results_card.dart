import 'package:flutter/material.dart';
import '../atoms/label_value_row.dart';

class InitializationResultsCard extends StatelessWidget {
  final double? initializationTime;

  const InitializationResultsCard({
    super.key,
    this.initializationTime,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Don't show card if no data
    if (initializationTime == null) {
      return const SizedBox.shrink();
    }

    // Mock data for UI development
    final displayTime = initializationTime?.toStringAsFixed(4) ?? '1234.5678';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.timer,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Database Initialization',
                  style: theme.textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            LabelValueRow(
              label: 'Cold Startup Time',
              value: '$displayTime ms',
            ),
            const SizedBox(height: 8),
            Text(
              'Time taken to initialize the database on cold startup',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
