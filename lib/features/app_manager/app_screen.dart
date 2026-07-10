import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import '../../models/adb_function.dart';
import '../../models/app_info.dart';
import '../../app.dart';
import '../../providers/app_provider.dart';
import '../../providers/devices_provider.dart';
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
  bool _loaded = false;
  bool _dragging = false;
  bool _installing = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appProvider);
    final notifier = ref.read(appProvider.notifier);
    final l10n = AppLocalizations.of(context)!;
    final selectedDevice = ref.watch(devicesProvider).selectedDevice;

    if (selectedDevice == null) {
      _loaded = false;
      return Center(
        child: Text(l10n.noDeviceConnected,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: Colors.grey)),
      );
    }

    if (!_loaded) {
      _loaded = true;
      Future.microtask(() => notifier.getAppList());
    }

    ref.listen(devicesProvider.select((s) => s.selectedDevice), (prev, next) {
      if (next != null && prev != next) {
        _loaded = true;
        notifier.getAppList();
      }
    });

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

    final isActive = ref.watch(activeTabProvider) == 2;

    return DropTarget(
      onDragEntered: (_) { if (isActive) setState(() => _dragging = true); },
      onDragExited: (_) => setState(() => _dragging = false),
      onDragDone: (details) async {
        if (!isActive) return;
        setState(() { _dragging = false; _installing = true; });
        final apks = details.files
            .where((f) => f.path.toLowerCase().endsWith('.apk'))
            .toList();
        if (apks.isEmpty) {
          setState(() => _installing = false);
          if (mounted) showTipDialog(context, l10n.apkNotSelected);
          return;
        }
        for (final apk in apks) {
          await notifier.installApkFromPath(apk.path);
        }
        if (mounted) setState(() => _installing = false);
      },
      child: Stack(
        children: [
          Row(
            children: [
              // Left: app list
              SizedBox(
                width: 280,
                child: _AppListSection(
                  appList: state.appList,
                  selectedApp: state.selectedApp,
                  isLoading: state.isLoading,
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
          ),
          // Drag overlay
          if (_dragging)
            Positioned.fill(
              child: Container(
                color: Colors.green.withValues(alpha: 0.1),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.green, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.android, size: 48, color: Colors.green),
                        const SizedBox(height: 12),
                        Text(l10n.installApp,
                            style: const TextStyle(fontSize: 16, color: Colors.green, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          // Installing overlay
          if (_installing)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.3),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(l10n.installing),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AppListSection extends StatefulWidget {
  final List<AppInfo> appList;
  final AppInfo? selectedApp;
  final bool isLoading;
  final ValueChanged<AppInfo> onAppSelected;

  const _AppListSection({
    required this.appList,
    required this.selectedApp,
    required this.isLoading,
    required this.onAppSelected,
  });

  @override
  State<_AppListSection> createState() => _AppListSectionState();
}

class _AppListSectionState extends State<_AppListSection> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filtered = _query.isEmpty
        ? widget.appList
        : widget.appList
            .where((a) =>
                a.appName.toLowerCase().contains(_query.toLowerCase()) ||
                a.packageName.toLowerCase().contains(_query.toLowerCase()))
            .toList();

    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: SizedBox(
              height: 36,
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: l10n.searchApp,
                  hintStyle: const TextStyle(fontSize: 13),
                  prefixIcon: const Icon(Icons.search, size: 18),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () => setState(() => _query = ''),
                          padding: EdgeInsets.zero,
                        )
                      : null,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.searchResultCount(filtered.length),
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ),
            ),
          const SizedBox(height: 4),
          // App list
          Expanded(
            child: widget.isLoading && widget.appList.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(
                        child: Text(l10n.noAppsFound,
                            style: const TextStyle(color: Colors.grey)))
                    : Scrollbar(
                        child: ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final app = filtered[index];
                            final isSelected = app == widget.selectedApp;
                            return ListTile(
                              selected: isSelected,
                              selectedTileColor: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.1),
                              title: Text(app.appName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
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
                              onTap: () => widget.onAppSelected(app),
                            );
                          },
                        ),
                      ),
          ),
        ],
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
