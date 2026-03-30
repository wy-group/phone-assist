import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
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
  List<String> _mappings = [];
  bool _loading = true;
  bool _samePort = true;

  @override
  void initState() {
    super.initState();
    _loadMappings();
  }

  @override
  void dispose() {
    _remotePortController.dispose();
    _localPortController.dispose();
    super.dispose();
  }

  Future<void> _loadMappings() async {
    setState(() => _loading = true);
    final list = await widget.notifier.getReverseMappings();
    if (mounted) setState(() { _mappings = list; _loading = false; });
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
    final success = await widget.notifier.addReverseMapping(remotePort, localPort);
    if (success) {
      _remotePortController.clear();
      _localPortController.clear();
      await _loadMappings();
    } else {
      widget.notifier.showTip(widget.l10n.portReverseFailed);
    }
  }

  Future<void> _removeMapping(String mapping) async {
    // mapping format: "(reverse) tcp:8081 tcp:8081"
    final match = RegExp(r'tcp:(\d+)').firstMatch(mapping);
    if (match == null) return;
    final port = int.tryParse(match.group(1)!);
    if (port == null) return;
    await widget.notifier.removeReverseMapping(port);
    await _loadMappings();
  }

  Future<void> _removeAll() async {
    await widget.notifier.removeAllReverseMappings();
    await _loadMappings();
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
        width: 420,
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
                      labelText: _samePort ? l10n.portNumber : l10n.devicePort,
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
                Text(l10n.portSameAsDevice, style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            // Current mappings
            Row(
              children: [
                Text(l10n.currentMappings,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const Spacer(),
                if (_mappings.isNotEmpty)
                  TextButton.icon(
                    icon: const Icon(Icons.delete_sweep, size: 16),
                    label: Text(l10n.removeAll, style: const TextStyle(fontSize: 12)),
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
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : _mappings.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: Text(l10n.noMappings,
                                style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: _mappings.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, i) {
                            return ListTile(
                              dense: true,
                              visualDensity: VisualDensity.compact,
                              leading: const Icon(Icons.compare_arrows, size: 18),
                              title: Text(_mappings[i],
                                  style: const TextStyle(
                                      fontSize: 13, fontFamily: 'monospace')),
                              trailing: IconButton(
                                icon: const Icon(Icons.close, size: 16),
                                onPressed: () => _removeMapping(_mappings[i]),
                                tooltip: l10n.portReverseRemove,
                                visualDensity: VisualDensity.compact,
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
}
