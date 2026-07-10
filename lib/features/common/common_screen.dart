import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import '../../core/adb/adb_tool.dart';
import '../../core/adb/port_mapping_manager.dart';
import '../../core/tools/gnirehtet_manager.dart';
import '../../models/adb_function.dart';
import '../../providers/common_provider.dart';
import '../../widgets/grid_item_card.dart';
import '../../widgets/section_title.dart';
import '../../widgets/tip_dialog.dart';

const _iconColors = [
  Color(0xFFEF5350),
  Color(0xFF42A5F5),
  Color(0xFF66BB6A),
  Color(0xFFFFA726),
  Color(0xFFAB47BC),
  Color(0xFFFF7043),
  Color(0xFF26C6DA),
];

class CommonScreen extends ConsumerWidget {
  const CommonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(commonProvider);
    final notifier = ref.read(commonProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    final commonItems = [
      AdbFunction(
          title: l10n.installApp,
          icon: Icons.install_mobile,
          type: AdbFunctionType.installApk),
      AdbFunction(
          title: l10n.inputText,
          icon: Icons.edit,
          type: AdbFunctionType.inputText),
      AdbFunction(
          title: l10n.screenshot,
          icon: Icons.photo_camera,
          type: AdbFunctionType.screenshot),
      AdbFunction(
          title: l10n.viewActivity,
          icon: Icons.visibility,
          type: AdbFunctionType.viewCurrentActivity),
      AdbFunction(
          title: l10n.readClipboard,
          icon: Icons.content_copy,
          type: AdbFunctionType.readClipboard),
      AdbFunction(
          title: l10n.portReverse,
          icon: Icons.swap_horiz,
          type: AdbFunctionType.portReverse),
      AdbFunction(
          title: l10n.usbInternet,
          icon: Icons.usb,
          type: AdbFunctionType.usbInternet),
    ];

    final sysItems = [
      AdbFunction(
          title: l10n.rebootDevice,
          icon: Icons.restart_alt,
          type: AdbFunctionType.rebootDevice),
      AdbFunction(
          title: l10n.isRooted,
          icon: Icons.verified_user,
          type: AdbFunctionType.isRooted),
      AdbFunction(
          title: l10n.wifiInfo,
          icon: Icons.wifi,
          type: AdbFunctionType.wifiInfo),
      AdbFunction(
          title: l10n.cpuInfo,
          icon: Icons.memory,
          type: AdbFunctionType.cpuInfo),
      AdbFunction(
          title: l10n.networkStatus,
          icon: Icons.network_check,
          type: AdbFunctionType.networkStatus),
      AdbFunction(
          title: l10n.batteryStatus,
          icon: Icons.battery_std,
          type: AdbFunctionType.batteryStatus),
      AdbFunction(
          title: l10n.screenResolution,
          icon: Icons.screenshot_monitor,
          type: AdbFunctionType.screenResolution),
      AdbFunction(
          title: l10n.developerOptions,
          icon: Icons.developer_mode,
          type: AdbFunctionType.developerOptions),
    ];

    // Listen for dialog triggers
    ref.listen<CommonState>(commonProvider, (prev, next) {
      if (next.showDialog && next.dialogMessage != null) {
        showTipDialog(context, next.dialogMessage!);
        notifier.dismissDialog();
      }
      if (next.showInputDialog && !(prev?.showInputDialog ?? false)) {
        _showTextInputDialog(context, notifier, l10n);
      }
      if (next.showPortReverseDialog && !(prev?.showPortReverseDialog ?? false)) {
        _showPortReverseDialog(context, notifier, l10n);
      }
      if (next.showUsbInternetDialog && !(prev?.showUsbInternetDialog ?? false)) {
        _showUsbInternetDialog(context, notifier, l10n);
      }
    });

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // Common functions
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, left: 15),
                child:
                    SectionTitle(title: l10n.commonFunctions, barColor: Colors.red),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                child: _buildGrid(context, commonItems, notifier),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        // System functions
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, left: 15),
                child: SectionTitle(
                    title: l10n.systemFunctions, barColor: Colors.blue),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                child: _buildGrid(context, sysItems, notifier),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(
      BuildContext context, List<AdbFunction> items, CommonNotifier notifier) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items.asMap().entries.map((entry) {
        final color = _iconColors[entry.key % _iconColors.length];
        return SizedBox(
          width: 120,
          height: 90,
          child: GridItemCard(
            title: entry.value.title,
            icon: entry.value.icon,
            iconColor: color,
            onTap: () => notifier.executeAction(entry.value.type),
          ),
        );
      }).toList(),
    );
  }

  void _showPortReverseDialog(
      BuildContext context, CommonNotifier notifier, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => _PortReverseDialog(notifier: notifier, l10n: l10n),
    ).then((_) {
      notifier.setShowPortReverseDialog(false);
    });
  }

  void _showUsbInternetDialog(
      BuildContext context, CommonNotifier notifier, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => _UsbInternetDialog(notifier: notifier, l10n: l10n),
    ).then((_) {
      notifier.setShowUsbInternetDialog(false);
    });
  }

  void _showTextInputDialog(
      BuildContext context, CommonNotifier notifier, AppLocalizations l10n) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: l10n.inputHint,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifier.setShowInputDialog(false);
            },
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifier.setShowInputDialog(false);
              notifier.sendInputText(controller.text);
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    ).then((_) {
      notifier.setShowInputDialog(false);
      controller.dispose();
    });
  }
}

class _PortReverseDialog extends StatefulWidget {
  final CommonNotifier notifier;
  final AppLocalizations l10n;

  const _PortReverseDialog({required this.notifier, required this.l10n});

  @override
  State<_PortReverseDialog> createState() => _PortReverseDialogState();
}

class _PortReverseDialogState extends State<_PortReverseDialog> {
  final _remotePortController = TextEditingController();
  final _localPortController = TextEditingController();
  List<PortMapping> _savedMappings = [];
  bool _loading = true;
  bool _samePort = true;
  bool _autoMapping = false;
  int? _editingIndex;
  final _editRemoteController = TextEditingController();
  final _editLocalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _remotePortController.dispose();
    _localPortController.dispose();
    _editRemoteController.dispose();
    _editLocalController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    final enabled = await PortMappingManager.isAutoMappingEnabled();
    final mappings = await PortMappingManager.getSavedMappings();
    if (mounted) {
      setState(() {
        _autoMapping = enabled;
        _savedMappings = mappings;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    await PortMappingManager.saveMappings(_savedMappings);
  }

  Future<void> _addMapping() async {
    final remotePort = int.tryParse(_remotePortController.text.trim());
    if (remotePort == null || remotePort <= 0 || remotePort > 65535) {
      widget.notifier.showTip(widget.l10n.portInvalid);
      return;
    }
    final localPort = _samePort
        ? remotePort
        : int.tryParse(_localPortController.text.trim());
    if (localPort == null || localPort <= 0 || localPort > 65535) {
      widget.notifier.showTip(widget.l10n.portInvalid);
      return;
    }
    final mapping = PortMapping(remotePort: remotePort, localPort: localPort);
    // Apply immediately
    final r = await AdbTool.reverseAdd(remotePort, localPort);
    if (!r.success) {
      widget.notifier.showTip(widget.l10n.portReverseFailed);
      return;
    }
    setState(() {
      // adb keeps one mapping per remote port — mirror that in the list
      final existing =
          _savedMappings.indexWhere((m) => m.remotePort == remotePort);
      if (existing >= 0) {
        _savedMappings[existing] = mapping;
      } else {
        _savedMappings.add(mapping);
      }
    });
    await _save();
    _remotePortController.clear();
    _localPortController.clear();
  }

  Future<void> _toggleMapping(int index, bool enabled) async {
    final m = _savedMappings[index];
    if (enabled) {
      await AdbTool.reverseAdd(m.remotePort, m.localPort);
    } else {
      await AdbTool.reverseRemove(m.remotePort);
    }
    setState(() => _savedMappings[index] = m.copyWith(enabled: enabled));
    await _save();
  }

  Future<void> _removeMapping(int index) async {
    final m = _savedMappings[index];
    if (m.enabled) {
      await AdbTool.reverseRemove(m.remotePort);
    }
    setState(() => _savedMappings.removeAt(index));
    await _save();
  }

  Future<void> _removeAll() async {
    await widget.notifier.removeAllReverseMappings();
    setState(() => _savedMappings.clear());
    await _save();
  }

  void _startEdit(int index) {
    final m = _savedMappings[index];
    _editRemoteController.text = m.remotePort.toString();
    _editLocalController.text = m.localPort.toString();
    setState(() => _editingIndex = index);
  }

  Future<void> _confirmEdit(int index) async {
    final newRemote = int.tryParse(_editRemoteController.text.trim());
    final newLocal = int.tryParse(_editLocalController.text.trim());
    if (newRemote == null || newRemote <= 0 || newRemote > 65535 ||
        newLocal == null || newLocal <= 0 || newLocal > 65535) {
      widget.notifier.showTip(widget.l10n.portInvalid);
      return;
    }
    final old = _savedMappings[index];
    // Remove old mapping if it was enabled
    if (old.enabled) {
      await AdbTool.reverseRemove(old.remotePort);
    }
    final updated = PortMapping(
        remotePort: newRemote, localPort: newLocal, enabled: old.enabled);
    // Apply new if enabled
    if (updated.enabled) {
      await AdbTool.reverseAdd(updated.remotePort, updated.localPort);
    }
    setState(() {
      _savedMappings[index] = updated;
      _editingIndex = null;
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.swap_horiz, color: Colors.blue),
          const SizedBox(width: 8),
          Text(l10n.portReverse),
        ],
      ),
      content: SizedBox(
        width: 450,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Add mapping
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _remotePortController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText:
                          _samePort ? l10n.portNumber : l10n.devicePort,
                      hintText: '8081',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                if (!_samePort) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.arrow_forward, size: 20),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _localPortController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.hostPort,
                        hintText: '8081',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _addMapping,
                  child: Text(l10n.portReverseAdd),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(
                  height: 24,
                  child: Checkbox(
                    value: _samePort,
                    onChanged: (v) => setState(() => _samePort = v ?? true),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                Text(l10n.portSameAsDevice,
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            // Auto mapping toggle
            Row(
              children: [
                SizedBox(
                  height: 24,
                  child: Switch(
                    value: _autoMapping,
                    onChanged: (v) async {
                      setState(() => _autoMapping = v);
                      await PortMappingManager.setAutoMapping(v);
                    },
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(width: 8),
                Text(l10n.autoMapping,
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            // Saved mappings
            Row(
              children: [
                Text(l10n.currentMappings,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                const Spacer(),
                if (_savedMappings.isNotEmpty)
                  TextButton.icon(
                    icon: const Icon(Icons.delete_sweep, size: 16),
                    label: Text(l10n.removeAll,
                        style: const TextStyle(fontSize: 12)),
                    onPressed: _removeAll,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              constraints: const BoxConstraints(maxHeight: 260),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                          child:
                              CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : _savedMappings.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: Text(l10n.noMappings,
                                style: TextStyle(
                                    color: Colors.grey[500], fontSize: 13)),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: _savedMappings.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final m = _savedMappings[i];
                            if (_editingIndex == i) {
                              return _buildEditRow(i);
                            }
                            return ListTile(
                              dense: true,
                              visualDensity: VisualDensity.compact,
                              leading: SizedBox(
                                width: 32,
                                child: Switch(
                                  value: m.enabled,
                                  onChanged: (v) => _toggleMapping(i, v),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                              title: Text(
                                m.remotePort == m.localPort
                                    ? 'tcp:${m.remotePort}'
                                    : 'tcp:${m.remotePort} → tcp:${m.localPort}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontFamily: 'monospace',
                                  color: m.enabled
                                      ? null
                                      : Colors.grey,
                                  decoration: m.enabled
                                      ? null
                                      : TextDecoration.lineThrough,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        size: 16),
                                    onPressed: () => _startEdit(i),
                                    tooltip: l10n.editMapping,
                                    visualDensity:
                                        VisualDensity.compact,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close,
                                        size: 16),
                                    onPressed: () =>
                                        _removeMapping(i),
                                    tooltip: l10n.portReverseRemove,
                                    visualDensity:
                                        VisualDensity.compact,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.confirm),
        ),
      ],
    );
  }

  Widget _buildEditRow(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _editRemoteController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: widget.l10n.devicePort,
                border: const OutlineInputBorder(),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.arrow_forward, size: 16),
          ),
          Expanded(
            child: TextField(
              controller: _editLocalController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: widget.l10n.hostPort,
                border: const OutlineInputBorder(),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.check, size: 18, color: Colors.green),
            onPressed: () => _confirmEdit(index),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: Colors.grey),
            onPressed: () => setState(() => _editingIndex = null),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _UsbInternetDialog extends StatefulWidget {
  final CommonNotifier notifier;
  final AppLocalizations l10n;

  const _UsbInternetDialog({required this.notifier, required this.l10n});

  @override
  State<_UsbInternetDialog> createState() => _UsbInternetDialogState();
}

class _UsbInternetDialogState extends State<_UsbInternetDialog> {
  bool _checking = true;
  bool _available = false;
  bool _running = false;
  bool _toggling = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    setState(() => _checking = true);
    final available = await GnirehtetManager.isAvailable();
    if (mounted) {
      setState(() {
        _checking = false;
        _available = available;
        _running = GnirehtetManager.isRunning;
      });
    }
  }

  Future<void> _toggle() async {
    setState(() {
      _toggling = true;
      _error = null;
    });

    if (_running) {
      await GnirehtetManager.stop();
      if (mounted) {
        setState(() {
          _running = false;
          _toggling = false;
        });
      }
    } else {
      final (success, message) = await GnirehtetManager.start();
      if (mounted) {
        setState(() {
          _running = success;
          _toggling = false;
          if (!success) _error = message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.usb, color: Colors.blue),
          const SizedBox(width: 8),
          Text(l10n.usbInternet),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Description
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l10n.usbInternetDesc,
                        style: TextStyle(fontSize: 13, color: Colors.blue.shade700)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_checking)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (!_available)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(l10n.usbInternetNotAvailable,
                          style: TextStyle(fontSize: 13, color: Colors.orange.shade700)),
                    ),
                  ],
                ),
              )
            else ...[
              // Status indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: _running ? Colors.green.shade50 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _running ? Colors.green.shade300 : Colors.grey.shade300,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _running ? Colors.green : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _running ? l10n.usbInternetRunning : l10n.usbInternetStopped,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: _running ? Colors.green.shade700 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Toggle button
              SizedBox(
                width: double.infinity,
                child: _toggling
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(8),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : FilledButton.icon(
                        onPressed: _toggle,
                        icon: Icon(_running ? Icons.stop : Icons.play_arrow),
                        label: Text(_running ? l10n.usbInternetStop : l10n.usbInternetStart),
                        style: FilledButton.styleFrom(
                          backgroundColor: _running ? Colors.red : Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.usbInternetStartFailed(_error!),
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}
