class DeviceInfo {
  final String model;
  final String ram;
  final String cpuModel;
  final int cores;
  final String speed;
  final int batteryLevel;

  DeviceInfo({
    required this.model,
    required this.ram,
    required this.cpuModel,
    required this.cores,
    required this.speed,
    required this.batteryLevel,
  });

  /// Convert DeviceInfo to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'model': model,
      'ram': ram,
      'cpu_model': cpuModel,
      'cores': cores,
      'speed': speed,
      'battery_level': batteryLevel,
    };
  }

  /// Create DeviceInfo from Map
  factory DeviceInfo.fromMap(Map<String, dynamic> map) {
    return DeviceInfo(
      model: map['model'] as String,
      ram: map['ram'] as String,
      cpuModel: map['cpu_model'] as String,
      cores: map['cores'] as int,
      speed: map['speed'] as String,
      batteryLevel: map['battery_level'] as int,
    );
  }

  /// Convert to JSON string for database storage
  String toJson() {
    return '{'
        '"model":"$model",'
        '"ram":"$ram",'
        '"cpu_model":"$cpuModel",'
        '"cores":$cores,'
        '"speed":"$speed",'
        '"battery_level":$batteryLevel'
        '}';
  }

  @override
  String toString() {
    return 'DeviceInfo{model: $model, ram: $ram, cpu: $cpuModel, cores: $cores, speed: $speed, battery: $batteryLevel%}';
  }
}
