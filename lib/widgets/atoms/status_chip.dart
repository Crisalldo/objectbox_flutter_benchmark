import 'package:flutter/material.dart';
import '../../config/theme.dart';

enum BenchmarkStatus {
  ready,
  running,
  completed,
  error,
}

class StatusChip extends StatelessWidget {
  final BenchmarkStatus status;

  const StatusChip({
    super.key,
    required this.status,
  });

  Color _getStatusColor() {
    switch (status) {
      case BenchmarkStatus.ready:
        return AppTheme.statusReady;
      case BenchmarkStatus.running:
        return AppTheme.statusRunning;
      case BenchmarkStatus.completed:
        return AppTheme.statusCompleted;
      case BenchmarkStatus.error:
        return AppTheme.statusError;
    }
  }

  IconData _getStatusIcon() {
    switch (status) {
      case BenchmarkStatus.ready:
        return Icons.play_circle_outline;
      case BenchmarkStatus.running:
        return Icons.refresh;
      case BenchmarkStatus.completed:
        return Icons.check_circle;
      case BenchmarkStatus.error:
        return Icons.error;
    }
  }

  String _getStatusText() {
    switch (status) {
      case BenchmarkStatus.ready:
        return 'Ready';
      case BenchmarkStatus.running:
        return 'Running';
      case BenchmarkStatus.completed:
        return 'Completed';
      case BenchmarkStatus.error:
        return 'Error';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getStatusColor();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getStatusIcon(),
            size: 18,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            _getStatusText(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
