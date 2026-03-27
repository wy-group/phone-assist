enum BatteryStatus {
  charging,
  discharging,
  notCharging,
  full,
  unknown;

  static BatteryStatus fromCode(String? code) {
    switch (code) {
      case '2':
        return BatteryStatus.charging;
      case '3':
        return BatteryStatus.discharging;
      case '4':
        return BatteryStatus.notCharging;
      case '5':
        return BatteryStatus.full;
      default:
        return BatteryStatus.unknown;
    }
  }
}

class DeviceInfoData {
  final String androidVersion;
  final String sdkVersion;
  final String deviceModel;
  final String manufacturer;
  final String romVersion;
  final String buildFingerprint;
  final String ipAddress;
  final String macAddress;

  const DeviceInfoData({
    this.androidVersion = '',
    this.sdkVersion = '',
    this.deviceModel = '',
    this.manufacturer = '',
    this.romVersion = '',
    this.buildFingerprint = '',
    this.ipAddress = '',
    this.macAddress = '',
  });
}

class DeviceCenterInfoData {
  final String cpuUsage;
  final String memoryUsage;
  final String storageUsage;
  final String batteryLevel;
  final BatteryStatus batteryStatus;

  const DeviceCenterInfoData({
    this.cpuUsage = '',
    this.memoryUsage = '',
    this.storageUsage = '',
    this.batteryLevel = '',
    this.batteryStatus = BatteryStatus.unknown,
  });
}
