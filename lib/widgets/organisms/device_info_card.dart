import 'package:flutter/material.dart';
import '../atoms/label_value_row.dart';

class DeviceInfoCard extends StatelessWidget {
  final String? deviceModel;
  final String? ram;
  final String? cpuModel;
  final int? cores;
  final String? cpuSpeed;
  final int? batteryLevel;

  const DeviceInfoCard({
    super.key,
    this.deviceModel,
    this.ram,
    this.cpuModel,
    this.cores,
    this.cpuSpeed,
    this.batteryLevel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Mock data for UI development
    final displayModel = deviceModel ?? 'Galaxy S21';
    final displayRam = ram ?? '8 GB';
    final displayCpu = cpuModel ?? 'Snapdragon 888';
    final displayCores = cores?.toString() ?? '8';
    final displaySpeed = cpuSpeed ?? '2.84 GHz';
    final displayBattery = batteryLevel != null ? '$batteryLevel%' : '87%';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Device Information',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            LabelValueRow(
              label: 'Model',
              value: displayModel,
              icon: Icons.phone_android,
            ),
            const SizedBox(height: 12),
            LabelValueRow(
              label: 'RAM',
              value: displayRam,
              icon: Icons.memory,
            ),
            const SizedBox(height: 12),
            LabelValueRow(
              label: 'CPU Model',
              value: displayCpu,
              icon: Icons.developer_board,
            ),
            const SizedBox(height: 12),
            LabelValueRow(
              label: 'CPU Cores',
              value: displayCores,
              icon: Icons.settings_system_daydream,
            ),
            const SizedBox(height: 12),
            LabelValueRow(
              label: 'CPU Speed',
              value: displaySpeed,
              icon: Icons.speed,
            ),
            const SizedBox(height: 12),
            LabelValueRow(
              label: 'Battery',
              value: displayBattery,
              icon: Icons.battery_full,
            ),
          ],
        ),
      ),
    );
  }
}
