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
          icon: Icons.content_paste,
          type: AdbFunctionType.readClipboard),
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
