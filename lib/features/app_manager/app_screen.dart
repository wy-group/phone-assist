import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import '../../models/adb_function.dart';
import '../../models/app_info.dart';
import '../../providers/app_provider.dart';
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

class AppScreen extends ConsumerStatefulWidget {
  const AppScreen({super.key});

  @override
  ConsumerState<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends ConsumerState<AppScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(appProvider.notifier).getAppList());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appProvider);
    final notifier = ref.read(appProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    final items = [
      AdbFunction(
          title: l10n.uninstallApp,
          icon: Icons.delete,
          type: AdbFunctionType.uninstall),
      AdbFunction(
          title: l10n.launchApp,
          icon: Icons.play_arrow,
          type: AdbFunctionType.launch),
      AdbFunction(
          title: l10n.stopApp,
          icon: Icons.stop,
          type: AdbFunctionType.forceStop),
      AdbFunction(
          title: l10n.restartApp,
          icon: Icons.refresh,
          type: AdbFunctionType.restartApp),
      AdbFunction(
          title: l10n.clearData,
          icon: Icons.delete_sweep,
          type: AdbFunctionType.clearData),
      AdbFunction(
          title: l10n.clearAndRestart,
          icon: Icons.restart_alt,
          type: AdbFunctionType.clearAndRestart),
      AdbFunction(
          title: l10n.resetPermissions,
          icon: Icons.security,
          type: AdbFunctionType.resetPermissions),
      AdbFunction(
          title: l10n.resetPermissionsAndRestart,
          icon: Icons.restart_alt,
          type: AdbFunctionType.resetPermissionsAndRestart),
      AdbFunction(
          title: l10n.grantAllPermissions,
          icon: Icons.check_circle,
          type: AdbFunctionType.grantAllPermissions),
      AdbFunction(
          title: l10n.viewInstallPath,
          icon: Icons.folder,
          type: AdbFunctionType.getPath),
      AdbFunction(
          title: l10n.exportApk,
          icon: Icons.download,
          type: AdbFunctionType.exportApk),
      AdbFunction(
          title: l10n.appSize,
          icon: Icons.storage,
          type: AdbFunctionType.getAppSize),
    ];

    ref.listen<AppState>(appProvider, (prev, next) {
      if (next.showDialog && next.dialogMessage != null) {
        showTipDialog(context, next.dialogMessage!);
        notifier.dismissDialog();
      }
    });

    return Row(
      children: [
        // Left: app list
        SizedBox(
          width: 280,
          child: _AppListSection(
            appList: state.appList,
            selectedApp: state.selectedApp,
            onAppSelected: (app) {
              notifier.selectApp(app);
            },
          ),
        ),
        // Right: info & functions
        Expanded(
          child: _AppInfoAndFunctions(
            selectedApp: state.selectedApp,
            appInfo: state.appInfo,
            functions: items,
            l10n: l10n,
            onAction: (type) => notifier.executeAction(type),
          ),
        ),
      ],
    );
  }
}

class _AppListSection extends StatelessWidget {
  final List<AppInfo> appList;
  final AppInfo? selectedApp;
  final ValueChanged<AppInfo> onAppSelected;

  const _AppListSection({
    required this.appList,
    required this.selectedApp,
    required this.onAppSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: appList.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Scrollbar(
              child: ListView.builder(
                itemCount: appList.length,
                itemBuilder: (context, index) {
                  final app = appList[index];
                  final isSelected = app == selectedApp;
                  return ListTile(
                    selected: isSelected,
                    selectedTileColor:
                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    title: Text(app.appName,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(app.packageName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isSelected
                              ? Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.7)
                              : Colors.grey,
                        )),
                    onTap: () => onAppSelected(app),
                  );
                },
              ),
            ),
    );
  }
}

class _AppInfoAndFunctions extends StatelessWidget {
  final AppInfo? selectedApp;
  final AppInfoData? appInfo;
  final List<AdbFunction> functions;
  final AppLocalizations l10n;
  final ValueChanged<AdbFunctionType> onAction;

  const _AppInfoAndFunctions({
    required this.selectedApp,
    required this.appInfo,
    required this.functions,
    required this.l10n,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedApp == null) {
      return Center(
        child: Text(l10n.selectAApp,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: Colors.grey)),
      );
    }

    return Scrollbar(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // App info card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(
                        title: l10n.appInfoSectionTitle,
                        barColor: Colors.blue),
                    const SizedBox(height: 10),
                    if (appInfo == null)
                      Text(l10n.appInfoNoDetail,
                          style: const TextStyle(color: Colors.grey))
                    else
                      _buildAppInfoTable(context),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Functions
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle(
                      title: l10n.appFunctionsSectionTitle,
                      barColor: Colors.red),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: functions.asMap().entries.map((entry) {
                      final color =
                          _iconColors[entry.key % _iconColors.length];
                      return SizedBox(
                        width: 120,
                        height: 90,
                        child: GridItemCard(
                          title: entry.value.title,
                          icon: entry.value.icon,
                          iconColor: color,
                          onTap: () => onAction(entry.value.type),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfoTable(BuildContext context) {
    final info = appInfo!;
    final entries = <MapEntry<String, String>>[
      MapEntry(l10n.packageName, info.packageName),
      MapEntry(l10n.versionName, info.versionName),
      MapEntry(l10n.versionCode, info.versionCode),
      MapEntry(l10n.uid, info.uid),
      MapEntry(l10n.isSystemApp, info.isSystemApp ? l10n.yes : l10n.no),
      MapEntry(l10n.targetSdk, info.targetSdk),
      MapEntry(l10n.minSdk, info.minSdk),
      MapEntry(l10n.firstInstallTime, info.firstInstallTime),
      MapEntry(l10n.lastUpdateTime, info.lastUpdateTime),
      MapEntry(l10n.supportedAbi, info.supportedAbi),
    ].where((e) => e.value.isNotEmpty).toList();

    return SelectionArea(
      child: Column(
        children: entries
            .map((e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Text('${e.key}: ',
                          style: const TextStyle(color: Colors.grey)),
                      Expanded(child: Text(e.value)),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}
