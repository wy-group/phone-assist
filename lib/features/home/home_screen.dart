import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import '../../models/device_info.dart';
import '../../providers/devices_provider.dart';
import '../../widgets/info_card.dart';
import '../../widgets/section_title.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(devicesProvider.notifier).refreshDevices());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(devicesProvider);
    final notifier = ref.read(devicesProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return Scrollbar(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Device selector row
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: state.selectedDevice,
                    decoration: InputDecoration(
                      labelText: l10n.selectDevice,
                      border: const OutlineInputBorder(),
                    ),
                    items: state.devices.isEmpty
                        ? [
                            DropdownMenuItem(
                              value: null,
                              enabled: false,
                              child: Text(l10n.noDeviceAvailable),
                            )
                          ]
                        : state.devices
                            .map((d) =>
                                DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                    onChanged: (v) => notifier.selectDevice(v),
                    hint: Text(l10n.noDevice),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: state.isLoading ? null : () => notifier.refreshDevices(),
                  child: Text(l10n.refresh),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed:
                      state.selectedDevice != null && !state.isLoading
                          ? () => notifier.disconnectSelectedDevice()
                          : null,
                  child: Text(l10n.disconnect),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (state.isLoading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),

            // Center info cards
            if (state.selectedDevice != null && state.centerInfo != null)
              _buildCenterInfoCards(context, state.centerInfo!, l10n),

            const SizedBox(height: 16),

            // Device info card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(title: l10n.deviceInfo, barColor: Colors.blue),
                    const SizedBox(height: 10),
                    if (state.selectedDevice == null)
                      Text(l10n.selectDeviceHint)
                    else if (state.deviceInfo == null && !state.isLoading)
                      Text(l10n.noDeviceInfo,
                          style: const TextStyle(color: Colors.grey))
                    else if (state.deviceInfo != null)
                      _buildDeviceInfoTable(context, state.deviceInfo!, l10n),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterInfoCards(
      BuildContext context, DeviceCenterInfoData info, AppLocalizations l10n) {
    String batteryDisplay = info.batteryLevel;
    if (batteryDisplay.isNotEmpty) {
      final statusText = _batteryStatusText(info.batteryStatus, l10n);
      batteryDisplay = '$batteryDisplay ($statusText)';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 12),
      child: Row(
        children: [
          Expanded(
            child: InfoCard(
              title: l10n.cpuUsage,
              value: info.cpuUsage,
              icon: Icons.memory,
              iconColor: const Color(0xFFEF5350),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InfoCard(
              title: l10n.memory,
              value: info.memoryUsage,
              icon: Icons.storage,
              iconColor: const Color(0xFF42A5F5),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InfoCard(
              title: l10n.storage,
              value: info.storageUsage,
              icon: Icons.sd_storage,
              iconColor: const Color(0xFF66BB6A),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InfoCard(
              title: l10n.batteryLevel,
              value: batteryDisplay,
              icon: Icons.battery_full,
              iconColor: const Color(0xFFFFA726),
            ),
          ),
        ],
      ),
    );
  }

  String _batteryStatusText(BatteryStatus status, AppLocalizations l10n) {
    switch (status) {
      case BatteryStatus.charging:
        return l10n.chargingStatus;
      case BatteryStatus.discharging:
        return l10n.dischargingStatus;
      case BatteryStatus.notCharging:
        return l10n.notChargingStatus;
      case BatteryStatus.full:
        return l10n.fullStatus;
      case BatteryStatus.unknown:
        return l10n.unknownStatus;
    }
  }

  Widget _buildDeviceInfoTable(
      BuildContext context, DeviceInfoData info, AppLocalizations l10n) {
    final entries = <MapEntry<String, String>>[
      MapEntry(l10n.androidVersion, info.androidVersion),
      MapEntry(l10n.sdkVersion, info.sdkVersion),
      MapEntry(l10n.deviceModel, info.deviceModel),
      MapEntry(l10n.manufacturer, info.manufacturer),
      MapEntry(l10n.romVersion, info.romVersion),
      MapEntry(l10n.buildFingerprint, info.buildFingerprint),
      MapEntry(l10n.ipAddress, info.ipAddress),
      MapEntry(l10n.macAddress, info.macAddress),
    ].where((e) => e.value.isNotEmpty).toList();

    return SelectionArea(
      child: Column(
        children: entries
            .map((e) => Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Text('${e.key}:',
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      Expanded(
                        flex: 6,
                        child: Text(e.value,
                            style: Theme.of(context).textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}
