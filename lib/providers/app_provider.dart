import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/adb/adb_tool.dart';
import '../models/app_info.dart';
import '../models/adb_function.dart';

class AppState {
  final List<AppInfo> appList;
  final AppInfo? selectedApp;
  final AppInfoData? appInfo;
  final bool isLoading;
  final String? dialogMessage;
  final bool showDialog;

  const AppState({
    this.appList = const [],
    this.selectedApp,
    this.appInfo,
    this.isLoading = false,
    this.dialogMessage,
    this.showDialog = false,
  });

  AppState copyWith({
    List<AppInfo>? appList,
    AppInfo? Function()? selectedApp,
    AppInfoData? Function()? appInfo,
    bool? isLoading,
    String? Function()? dialogMessage,
    bool? showDialog,
  }) {
    return AppState(
      appList: appList ?? this.appList,
      selectedApp: selectedApp != null ? selectedApp() : this.selectedApp,
      appInfo: appInfo != null ? appInfo() : this.appInfo,
      isLoading: isLoading ?? this.isLoading,
      dialogMessage:
          dialogMessage != null ? dialogMessage() : this.dialogMessage,
      showDialog: showDialog ?? this.showDialog,
    );
  }
}

class AppNotifier extends StateNotifier<AppState> {
  AppNotifier() : super(const AppState());

  Future<void> getAppList() async {
    state = state.copyWith(isLoading: true);
    try {
      final output = await AdbTool.exec('pm list packages -f -3');
      final list = <AppInfo>[];
      for (final line in output.split('\n')) {
        final match = RegExp(r'package:(.+)=([\w\.\-\+]+)').firstMatch(line);
        if (match != null) {
          final packageName = match.group(2)!;
          final name = packageName.split('.').last;
          list.add(AppInfo(appName: name, packageName: packageName));
        }
      }
      state = state.copyWith(appList: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      showTip('Failed to load app list: $e');
    }
  }

  Future<void> selectApp(AppInfo? app) async {
    state = state.copyWith(selectedApp: () => app);
    if (app != null) await loadAppInfo(app.packageName);
  }

  Future<void> loadAppInfo(String packageName) async {
    try {
      final dump = await AdbTool.exec('dumpsys package $packageName');
      state = state.copyWith(appInfo: () => _parseAppInfo(dump));
    } catch (e) {
      showTip('Failed to load app info: $e');
    }
  }

  AppInfoData _parseAppInfo(String dump) {
    return AppInfoData(
      packageName:
          RegExp(r'Package \[([^\]]+)\]').firstMatch(dump)?.group(1) ?? '',
      versionName:
          RegExp(r'versionName=(\S+)').firstMatch(dump)?.group(1) ?? '',
      versionCode:
          RegExp(r'versionCode=(\d+)').firstMatch(dump)?.group(1) ?? '',
      uid: RegExp(r'userId=(\d+)').firstMatch(dump)?.group(1) ?? '',
      isSystemApp: RegExp(r'flags=\[.*SYSTEM.*\]').hasMatch(dump),
      targetSdk:
          RegExp(r'targetSdk=(\d+)').firstMatch(dump)?.group(1) ?? '',
      minSdk: RegExp(r'minSdk=(\d+)').firstMatch(dump)?.group(1) ?? '',
      firstInstallTime:
          RegExp(r'firstInstallTime=([^\n]+)').firstMatch(dump)?.group(1)?.trim() ??
              '',
      lastUpdateTime:
          RegExp(r'lastUpdateTime=([^\n]+)').firstMatch(dump)?.group(1)?.trim() ??
              '',
      supportedAbi:
          RegExp(r'primaryCpuAbi=([^\n]+)').firstMatch(dump)?.group(1)?.trim() ??
              '',
    );
  }

  void showTip(String message) {
    state = state.copyWith(
      dialogMessage: () => message,
      showDialog: true,
    );
  }

  void dismissDialog() {
    state = state.copyWith(
      showDialog: false,
      dialogMessage: () => null,
    );
  }

  Future<void> executeAction(AdbFunctionType type) async {
    final pkg = state.selectedApp?.packageName;
    if (pkg == null) return;

    try {
      switch (type) {
        case AdbFunctionType.uninstall:
          final result = await AdbTool.exec('pm uninstall $pkg');
          if (result.contains('Success')) {
            await getAppList();
            state = state.copyWith(selectedApp: () => null, appInfo: () => null);
            showTip('Uninstall successful: $pkg');
          } else {
            showTip('Uninstall failed');
          }
        case AdbFunctionType.launch:
          final launched = await AdbTool.launchApp(pkg);
          showTip(launched ? 'Launch successful: $pkg' : 'Launch failed: $pkg');
        case AdbFunctionType.forceStop:
          await AdbTool.exec('am force-stop $pkg');
          showTip('App stopped: $pkg');
        case AdbFunctionType.restartApp:
          await AdbTool.exec('am force-stop $pkg');
          await Future.delayed(const Duration(milliseconds: 300));
          await AdbTool.launchApp(pkg);
          showTip('App restarted: $pkg');
        case AdbFunctionType.clearData:
          final result = await AdbTool.exec('pm clear $pkg');
          showTip(result.contains('Success')
              ? 'Clear successful: $pkg'
              : 'Clear failed');
        case AdbFunctionType.clearAndRestart:
          await AdbTool.exec('pm clear $pkg');
          await Future.delayed(const Duration(milliseconds: 300));
          await AdbTool.launchApp(pkg);
          showTip('Clear and restart successful: $pkg');
        case AdbFunctionType.resetPermissions:
          await AdbTool.exec('pm reset-permissions $pkg');
          showTip('Permissions reset: $pkg');
        case AdbFunctionType.resetPermissionsAndRestart:
          await AdbTool.exec('pm reset-permissions $pkg');
          await Future.delayed(const Duration(milliseconds: 300));
          await AdbTool.launchApp(pkg);
          showTip('Permissions reset and restarted: $pkg');
        case AdbFunctionType.grantAllPermissions:
          final dump = await AdbTool.exec('dumpsys package $pkg');
          final permissions = RegExp(r'android\.permission\.\w+')
              .allMatches(dump)
              .map((m) => m.group(0)!)
              .toSet();
          var granted = 0;
          for (final perm in permissions) {
            final r = await AdbTool.exec('pm grant $pkg $perm');
            // `pm grant` prints nothing on success and an error otherwise
            if (r.trim().isEmpty) granted++;
          }
          showTip('Grant completed: $pkg\n($granted/${permissions.length})');
        case AdbFunctionType.getPath:
          final result = await AdbTool.exec('pm path $pkg');
          showTip(result.isNotEmpty ? result : 'Failed to get path');
        case AdbFunctionType.exportApk:
          await _exportApk(pkg);
        case AdbFunctionType.getAppSize:
          final result =
              await AdbTool.exec("dumpsys package $pkg | grep 'codePath\\|dataDir'");
          showTip(result.isNotEmpty ? result : 'Query failed');
        default:
          break;
      }
    } catch (e) {
      showTip('Operation failed: $e');
    }
  }

  Future<void> installApkFromPath(String localPath) async {
    showTip('Installing...');
    final success = await AdbTool.installApk(localPath);
    if (success) {
      await getAppList();
      showTip('Installation successful');
    } else {
      showTip('Installation failed');
    }
  }

  Future<void> _exportApk(String packageName) async {
    final pathResult = await AdbTool.exec('pm path $packageName');
    // Output format: "package:/data/app/.../base.apk"
    final apkPath = RegExp(r'package:(.+)').firstMatch(pathResult)?.group(1)?.trim();
    if (apkPath == null || apkPath.isEmpty) {
      showTip('Failed to get install path');
      return;
    }

    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir == null) {
      showTip('No export path selected');
      return;
    }

    final savePath =
        '$dir/${state.selectedApp?.appName}_${DateTime.now().millisecondsSinceEpoch}.apk';
    final success = await AdbTool.pullFile(apkPath, savePath);
    showTip(success ? 'Export successful: $savePath' : 'Export failed');
  }
}

final appProvider = StateNotifierProvider<AppNotifier, AppState>((ref) {
  return AppNotifier();
});
