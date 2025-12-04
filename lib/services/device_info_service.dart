import 'package:device_info_plus/device_info_plus.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/services.dart';
import '../models/device_info.dart' as models;
import '../utils/logger.dart';

class DeviceInfoService {
  // Singleton pattern
  static final DeviceInfoService _instance = DeviceInfoService._internal();
  factory DeviceInfoService() => _instance;
  DeviceInfoService._internal();

  // Platform channel for native device info
  static const platform = MethodChannel('com.example.objectbox_flutter_benchmark/device_info');

  final DeviceInfoPlugin _deviceInfoPlugin = DeviceInfoPlugin();
  final Battery _battery = Battery();

  /// Get complete device information
  Future<models.DeviceInfo> getDeviceInfo() async {
    try {
      Logger.info('Collecting device information');

      final deviceModel = await _getDeviceModel();
      final ram = await _getRamInfo();
      final cpuModel = await _getCpuModel();
      final cores = await _getCpuCores();
      final speed = await _getCpuSpeed();
      final batteryLevel = await _getBatteryLevel();

      final deviceInfo = models.DeviceInfo(
        model: deviceModel,
        ram: ram,
        cpuModel: cpuModel,
        cores: cores,
        speed: speed,
        batteryLevel: batteryLevel,
      );

      Logger.info('Device info collected: $deviceInfo');
      return deviceInfo;
    } catch (e, stackTrace) {
      Logger.error(
        'Failed to collect device info',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Get device model using device_info_plus
  Future<String> _getDeviceModel() async {
    try {
      final androidInfo = await _deviceInfoPlugin.androidInfo;
      final manufacturer = androidInfo.manufacturer;
      final model = androidInfo.model;
      return '$manufacturer $model';
    } catch (e) {
      Logger.warning('Failed to get device model: $e');
      return 'Unknown Device';
    }
  }

  /// Get RAM information via platform channel
  Future<String> _getRamInfo() async {
    try {
      final result = await platform.invokeMethod('getRamInfo');
      return result as String? ?? 'Unknown';
    } catch (e) {
      Logger.warning('Failed to get RAM info via platform channel: $e');
      // Note: device_info_plus doesn't provide RAM directly
      // We need platform channel for this
      return 'N/A';
    }
  }

  /// Get CPU model via platform channel
  Future<String> _getCpuModel() async {
    try {
      final result = await platform.invokeMethod('getCpuModel');
      return result as String? ?? 'Unknown';
    } catch (e) {
      Logger.warning('Failed to get CPU model via platform channel: $e');
      // Fallback: Try to get from AndroidDeviceInfo
      try {
        final androidInfo = await _deviceInfoPlugin.androidInfo;
        // Use hardware or board as fallback
        if (androidInfo.hardware.isNotEmpty) {
          return androidInfo.hardware;
        }
        if (androidInfo.board.isNotEmpty) {
          return androidInfo.board;
        }
        return 'Unknown CPU';
      } catch (e2) {
        return 'Unknown';
      }
    }
  }

  /// Get CPU core count via platform channel
  Future<int> _getCpuCores() async {
    try {
      final result = await platform.invokeMethod('getCpuCores');
      return result as int? ?? 0;
    } catch (e) {
      Logger.warning('Failed to get CPU cores via platform channel: $e');
      // Fallback: Estimate based on device type
      return 8; // Default estimate for modern devices
    }
  }

  /// Get CPU speed via platform channel
  Future<String> _getCpuSpeed() async {
    try {
      final result = await platform.invokeMethod('getCpuSpeed');
      return result as String? ?? 'Unknown';
    } catch (e) {
      Logger.warning('Failed to get CPU speed via platform channel: $e');
      return 'N/A';
    }
  }

  /// Get battery level using battery_plus
  Future<int> _getBatteryLevel() async {
    try {
      final batteryLevel = await _battery.batteryLevel;
      return batteryLevel;
    } catch (e) {
      Logger.warning('Failed to get battery level: $e');
      return 0;
    }
  }
}
