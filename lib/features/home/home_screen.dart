import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import '../../core/adb/adb_tool.dart';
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
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.phone_android, size: 18),
                  label: Text(l10n.launchEmulator),
                  onPressed: () => _showEmulatorDialog(context, l10n, notifier),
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

  Future<void> _showEmulatorDialog(
      BuildContext context, AppLocalizations l10n, DevicesNotifier notifier) async {
    showDialog(
      context: context,
      builder: (_) => _EmulatorDialog(l10n: l10n, onLaunched: () async {
        // Emulators take a while to boot — poll until a new device
        // shows up (or give up after ~60s).
        final before = ref.read(devicesProvider).devices.length;
        for (var i = 0; i < 12; i++) {
          await Future.delayed(const Duration(seconds: 5));
          if (!mounted) return;
          await notifier.refreshDevices();
          if (!mounted) return;
          if (ref.read(devicesProvider).devices.length > before) return;
        }
      }),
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

class _EmulatorDialog extends StatefulWidget {
  final AppLocalizations l10n;
  final VoidCallback onLaunched;

  const _EmulatorDialog({required this.l10n, required this.onLaunched});

  @override
  State<_EmulatorDialog> createState() => _EmulatorDialogState();
}

class _EmulatorDialogState extends State<_EmulatorDialog> {
  List<String>? _avds;
  bool _loading = true;
  String? _launching;
  bool _showCreate = false;

  @override
  void initState() {
    super.initState();
    _loadAvds();
  }

  Future<void> _loadAvds() async {
    setState(() => _loading = true);
    final avds = await AdbTool.listAvds();
    if (mounted) setState(() { _avds = avds; _loading = false; });
  }

  Future<void> _launch(String avdName) async {
    setState(() => _launching = avdName);
    final process = await AdbTool.launchEmulator(avdName);
    if (!mounted) return;
    if (process != null) {
      widget.onLaunched();
      Navigator.of(context).pop();
    } else {
      setState(() => _launching = null);
    }
  }

  Future<void> _delete(String avdName) async {
    final l10n = widget.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.tipTitle),
        content: Text(l10n.deleteConfirmEmulator(avdName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(l10n.deleteEmulator),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await AdbTool.deleteAvd(avdName);
    await _loadAvds();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    if (_showCreate) {
      return _CreateAvdDialog(
        l10n: l10n,
        onCreated: () {
          setState(() => _showCreate = false);
          _loadAvds();
        },
        onBack: () => setState(() => _showCreate = false),
      );
    }

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.phone_android, color: Colors.blue),
          const SizedBox(width: 8),
          Text(l10n.selectEmulator),
          const Spacer(),
          TextButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.createEmulator),
            onPressed: () => setState(() => _showCreate = true),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            : (_avds == null || _avds!.isEmpty)
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.info_outline, size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 12),
                          Text(l10n.noEmulatorFound,
                              style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: _avds!.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final avd = _avds![i];
                      final isLaunching = _launching == avd;
                      return ListTile(
                        leading: const Icon(Icons.smartphone),
                        title: Text(avd),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isLaunching)
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            else
                              FilledButton(
                                onPressed: _launching != null
                                    ? null
                                    : () => _launch(avd),
                                child: Text(l10n.launchEmulator),
                              ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: Icon(Icons.delete_outline,
                                  size: 18, color: Colors.red[400]),
                              onPressed: _launching != null
                                  ? null
                                  : () => _delete(avd),
                              tooltip: l10n.deleteEmulator,
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

class _CreateAvdDialog extends StatefulWidget {
  final AppLocalizations l10n;
  final VoidCallback onCreated;
  final VoidCallback onBack;

  const _CreateAvdDialog({
    required this.l10n,
    required this.onCreated,
    required this.onBack,
  });

  @override
  State<_CreateAvdDialog> createState() => _CreateAvdDialogState();
}

class _CreateAvdDialogState extends State<_CreateAvdDialog> {
  final _nameController = TextEditingController();
  List<String> _systemImages = [];
  List<String> _deviceProfiles = [];
  String? _selectedImage;
  String? _selectedDevice;
  bool _loading = true;
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final images = await AdbTool.listSystemImages();
    final devices = await AdbTool.listDeviceProfiles();
    if (mounted) {
      setState(() {
        _systemImages = images;
        _deviceProfiles = devices;
        if (images.isNotEmpty) _selectedImage = images.first;
        // Default to pixel device if available
        _selectedDevice = devices.firstWhere(
          (d) => d.toLowerCase().contains('pixel'),
          orElse: () => devices.isNotEmpty ? devices.first : '',
        );
        if (_selectedDevice != null && _selectedDevice!.isEmpty) {
          _selectedDevice = null;
        }
        _loading = false;
      });
    }
  }

  String _formatImageName(String image) {
    // "system-images;android-34;google_apis;arm64-v8a" -> "Android 34 (google_apis, arm64-v8a)"
    final parts = image.split(';');
    if (parts.length >= 4) {
      final api = parts[1].replaceAll('android-', 'Android ');
      return '$api (${parts[2]}, ${parts[3]})';
    }
    return image;
  }

  Future<void> _create() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _selectedImage == null || _selectedDevice == null) return;
    // Validate name: only letters, numbers, underscores, hyphens
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_-]*$').hasMatch(name)) return;

    setState(() => _creating = true);
    final (success, output) = await AdbTool.createAvd(
      name: name,
      systemImage: _selectedImage!,
      device: _selectedDevice!,
    );
    if (!mounted) return;

    if (success) {
      widget.onCreated();
    } else {
      setState(() => _creating = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${widget.l10n.createFailed}: $output')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, size: 20),
            onPressed: widget.onBack,
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 4),
          const Icon(Icons.add_circle_outline, color: Colors.green),
          const SizedBox(width: 8),
          Text(l10n.createEmulator),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: l10n.avdName,
                      hintText: l10n.avdNameHint,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // System image
                  if (_systemImages.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber, size: 18, color: Colors.orange[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(l10n.noSystemImages,
                                style: TextStyle(fontSize: 13, color: Colors.orange[700])),
                          ),
                        ],
                      ),
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue: _selectedImage,
                      decoration: InputDecoration(
                        labelText: l10n.systemImage,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      isExpanded: true,
                      items: _systemImages
                          .map((img) => DropdownMenuItem(
                                value: img,
                                child: Text(_formatImageName(img),
                                    style: const TextStyle(fontSize: 13),
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedImage = v),
                    ),
                  const SizedBox(height: 16),
                  // Device profile
                  if (_deviceProfiles.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber, size: 18, color: Colors.orange[700]),
                          const SizedBox(width: 8),
                          Text(l10n.noDeviceProfiles,
                              style: TextStyle(fontSize: 13, color: Colors.orange[700])),
                        ],
                      ),
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue: _selectedDevice,
                      decoration: InputDecoration(
                        labelText: l10n.deviceProfile,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      isExpanded: true,
                      items: _deviceProfiles
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(d,
                                    style: const TextStyle(fontSize: 13),
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedDevice = v),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onBack,
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _creating ||
                  _systemImages.isEmpty ||
                  _deviceProfiles.isEmpty
              ? null
              : _create,
          child: _creating
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).colorScheme.onPrimary),
                )
              : Text(l10n.create),
        ),
      ],
    );
  }
}
