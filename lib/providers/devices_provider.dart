import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/adb/adb_tool.dart';
import '../core/adb/port_mapping_manager.dart';
import '../models/device_info.dart';

class DevicesState {
  final List<String> devices;
  final String? selectedDevice;
  final DeviceInfoData? deviceInfo;
  final DeviceCenterInfoData? centerInfo;
  final bool isLoading;

  const DevicesState({
    this.devices = const [],
    this.selectedDevice,
    this.deviceInfo,
    this.centerInfo,
    this.isLoading = false,
  });

  DevicesState copyWith({
    List<String>? devices,
    String? Function()? selectedDevice,
    DeviceInfoData? Function()? deviceInfo,
    DeviceCenterInfoData? Function()? centerInfo,
    bool? isLoading,
  }) {
    return DevicesState(
      devices: devices ?? this.devices,
      selectedDevice:
          selectedDevice != null ? selectedDevice() : this.selectedDevice,
      deviceInfo: deviceInfo != null ? deviceInfo() : this.deviceInfo,
      centerInfo: centerInfo != null ? centerInfo() : this.centerInfo,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class DevicesNotifier extends StateNotifier<DevicesState> {
  DevicesNotifier() : super(const DevicesState());

  /// Incremented for every device-info load so stale loads can be ignored.
  int _loadRequestId = 0;

  Future<void> refreshDevices() async {
    state = state.copyWith(isLoading: true);
    final newDevices = await AdbTool.getConnectedDevices();

    String? selected;
    if (state.selectedDevice == null && newDevices.isNotEmpty) {
      selected = newDevices.first;
    } else if (state.selectedDevice != null &&
        !newDevices.contains(state.selectedDevice)) {
      selected = newDevices.isNotEmpty ? newDevices.first : null;
    } else {
      selected = state.selectedDevice;
    }

    state = state.copyWith(
      devices: newDevices,
      selectedDevice: () => selected,
      isLoading: false,
    );

    AdbTool.selectedDeviceId = selected;
    if (selected != null) {
      await _loadDeviceInfo(selected);
      await _autoApplyPortMappings();
    } else {
      state = state.copyWith(
        deviceInfo: () => null,
        centerInfo: () => null,
      );
    }
  }

  Future<void> _autoApplyPortMappings() async {
    try {
      final enabled = await PortMappingManager.isAutoMappingEnabled();
      if (!enabled) return;
      final mappings = await PortMappingManager.getSavedMappings();
      if (mappings.isEmpty) return;
      await PortMappingManager.applyEnabledMappings();
    } catch (_) {}
  }

  Future<void> selectDevice(String? deviceId) async {
    state = state.copyWith(selectedDevice: () => deviceId);
    AdbTool.selectedDeviceId = deviceId;
    if (deviceId != null) {
      await _loadDeviceInfo(deviceId);
    } else {
      _loadRequestId++; // invalidate any in-flight load
      state = state.copyWith(
        deviceInfo: () => null,
        centerInfo: () => null,
        isLoading: false,
      );
    }
  }

  Future<void> disconnectSelectedDevice() async {
    final deviceId = state.selectedDevice;
    if (deviceId == null) return;
    state = state.copyWith(isLoading: true);
    await AdbTool.disconnectDevice(deviceId);
    await refreshDevices();
  }

  Future<void> _loadDeviceInfo(String deviceId) async {
    final requestId = ++_loadRequestId;
    state = state.copyWith(isLoading: true);
    // Ignore stale results if the selection changed while loading.
    bool isCurrent() =>
        requestId == _loadRequestId && state.selectedDevice == deviceId;
    try {
    final args = ['-s', deviceId, 'shell', 'getprop'];
    final propsOutput = await AdbTool.executeRaw(args);
    final propMap = <String, String>{};
    for (final line in propsOutput.split('\n')) {
      final match = RegExp(r'\[(.*?)\]\s*:\s*\[(.*?)\]').firstMatch(line);
      if (match != null) {
        propMap[match.group(1)!] = match.group(2)!;
      }
    }

    // IP & MAC
    final ifOutput = await AdbTool.executeRaw(
        ['-s', deviceId, 'shell', 'ip', 'addr', 'show', 'wlan0']);
    final ipMatch = RegExp(r'inet ([0-9.]+)').firstMatch(ifOutput);
    final macMatch = RegExp(r'link/ether ([0-9a-f:]+)').firstMatch(ifOutput);

    // CPU
    final cpuStat = await AdbTool.executeRaw(
        ['-s', deviceId, 'shell', 'cat', '/proc/stat']);
    final cpuLine = cpuStat.split('\n').where((l) => l.startsWith('cpu ')).firstOrNull;
    String cpuUsage = '';
    if (cpuLine != null) {
      final values =
          cpuLine.split(RegExp(r'\s+')).skip(1).map((s) => int.tryParse(s)).whereType<int>().toList();
      if (values.length >= 7) {
        final idle = values[3] + values[4];
        final total = values.fold(0, (a, b) => a + b);
        if (total > 0) cpuUsage = '${100 - (idle * 100 ~/ total)}%';
      }
    }

    // Memory
    final memOutput = await AdbTool.executeRaw(
        ['-s', deviceId, 'shell', 'cat', '/proc/meminfo']);
    final totalMem = int.tryParse(
            RegExp(r'MemTotal:\s+(\d+)').firstMatch(memOutput)?.group(1) ??
                '') ??
        0;
    final freeMem = int.tryParse(
            RegExp(r'MemAvailable:\s+(\d+)').firstMatch(memOutput)?.group(1) ??
                '') ??
        0;
    String memoryUsage = '';
    if (totalMem > 0) {
      memoryUsage = '${(totalMem - freeMem) * 100 ~/ totalMem}%';
    }

    // Storage
    final dfOutput =
        await AdbTool.executeRaw(['-s', deviceId, 'shell', 'df', '/data']);
    final storageLine =
        dfOutput.split('\n').skip(1).firstOrNull;
    String storageUsage = '';
    if (storageLine != null) {
      final parts = storageLine.trim().split(RegExp(r'\s+'));
      if (parts.length >= 5) {
        final total = int.tryParse(parts[1]) ?? 0;
        final available = int.tryParse(parts[3]) ?? 0;
        if (total > 0) {
          final totalGB = total / 1024 / 1024;
          final availableGB = available / 1024 / 1024;
          storageUsage =
              '${(totalGB - availableGB).toStringAsFixed(1)}G / ${totalGB.toStringAsFixed(1)}G';
        }
      }
    }

    // Battery
    final batteryOutput = await AdbTool.executeRaw(
        ['-s', deviceId, 'shell', 'dumpsys', 'battery']);
    final level =
        RegExp(r'level: (\d+)').firstMatch(batteryOutput)?.group(1);
    final statusCode =
        RegExp(r'status: (\d+)').firstMatch(batteryOutput)?.group(1);
    final batteryStatus = BatteryStatus.fromCode(statusCode);
    final batteryLevel = level != null ? '$level%' : '';

    if (!isCurrent()) return;

    state = state.copyWith(
      deviceInfo: () => DeviceInfoData(
        androidVersion: propMap['ro.build.version.release'] ?? '',
        sdkVersion: propMap['ro.build.version.sdk'] ?? '',
        deviceModel: propMap['ro.product.model'] ?? '',
        manufacturer: propMap['ro.product.manufacturer'] ?? '',
        romVersion: propMap['ro.build.display.id'] ?? '',
        buildFingerprint: propMap['ro.build.fingerprint'] ?? '',
        ipAddress: ipMatch?.group(1) ?? '',
        macAddress: macMatch?.group(1) ?? '',
      ),
      centerInfo: () => DeviceCenterInfoData(
        cpuUsage: cpuUsage,
        memoryUsage: memoryUsage,
        storageUsage: storageUsage,
        batteryLevel: batteryLevel,
        batteryStatus: batteryStatus,
      ),
      isLoading: false,
    );
    } catch (e) {
      if (isCurrent()) {
        state = state.copyWith(isLoading: false);
      }
    }
  }
}

final devicesProvider =
    StateNotifierProvider<DevicesNotifier, DevicesState>((ref) {
  return DevicesNotifier();
});
