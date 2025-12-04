import 'package:flutter/material.dart';
import '../atoms/status_chip.dart';
import '../atoms/benchmark_button.dart';

class BenchmarkControlCard extends StatelessWidget {
  final BenchmarkStatus status;
  final double progress;
  final String currentOperation;
  final VoidCallback? onStartPressed;
  final VoidCallback? onClearPressed;
  final VoidCallback? onSkipUpdatePressed;

  const BenchmarkControlCard({
    super.key,
    this.status = BenchmarkStatus.ready,
    this.progress = 0.0,
    this.currentOperation = 'Ready to start',
    this.onStartPressed,
    this.onClearPressed,
    this.onSkipUpdatePressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRunning = status == BenchmarkStatus.running;

    // Check if we're in UPDATE phase - match various forms
    final operationLower = currentOperation.toLowerCase();
    final isUpdateRunning = isRunning && (
      operationLower.contains('update') ||
      operationLower.contains('updating')
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Benchmark Control',
                  style: theme.textTheme.headlineSmall,
                ),
                StatusChip(status: status),
              ],
            ),
            const SizedBox(height: 20),

            // Progress bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade400,
                      ),
                    ),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}%',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Current operation
            Container(
              width: double.infinity,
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
                  if (isRunning) ...[
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      currentOperation,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Primary Buttons
            Row(
              children: [
                Expanded(
                  child: BenchmarkButton(
                    label: 'Start Benchmark',
                    onPressed: isRunning ? null : onStartPressed,
                    variant: ButtonVariant.primary,
                    icon: Icons.play_arrow,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BenchmarkButton(
                    label: 'Clear Data',
                    onPressed: isRunning ? null : onClearPressed,
                    variant: ButtonVariant.secondary,
                    icon: Icons.delete_outline,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Skip Update Button (always visible, enabled only during UPDATE operations)
            SizedBox(
              width: double.infinity,
              child: BenchmarkButton(
                label: 'Skip Remaining Updates',
                onPressed: isUpdateRunning ? onSkipUpdatePressed : null,
                variant: ButtonVariant.warning,
                icon: Icons.skip_next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
