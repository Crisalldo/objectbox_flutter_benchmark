import 'package:flutter/material.dart';
import '../molecules/benchmark_data_table.dart';
import '../../models/crud_operation.dart';

class CrudOperationCard extends StatefulWidget {
  final CrudOperation operation;
  final List<BenchmarkDataRow> data;
  final Widget? chart;

  const CrudOperationCard({
    super.key,
    required this.operation,
    required this.data,
    this.chart,
  });

  @override
  State<CrudOperationCard> createState() => _CrudOperationCardState();
}

class _CrudOperationCardState extends State<CrudOperationCard> {
  bool _showChart = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  widget.operation.icon,
                  color: widget.operation.color,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  '${widget.operation.displayName} Operations',
                  style: theme.textTheme.headlineSmall,
                ),
                const Spacer(),
                if (widget.chart != null)
                  IconButton(
                    icon: Icon(
                      _showChart ? Icons.table_chart : Icons.bar_chart,
                      color: theme.colorScheme.primary,
                    ),
                    onPressed: () {
                      setState(() {
                        _showChart = !_showChart;
                      });
                    },
                    tooltip: _showChart ? 'Show Table' : 'Show Chart',
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Show either table or chart
            if (!_showChart) ...[
              BenchmarkDataTable(data: widget.data),
            ] else if (widget.chart != null) ...[
              SizedBox(
                height: 300,
                child: widget.chart,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
