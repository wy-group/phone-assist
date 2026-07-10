// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get home => '首页';

  @override
  String get common => '常用';

  @override
  String get app => '应用';

  @override
  String get settings => '设置';

  @override
  String get selectDevice => '选择设备';

  @override
  String get noDevice => '无设备';

  @override
  String get noDeviceAvailable => '没有可用的设备';

  @override
  String get refresh => '刷新';

  @override
  String get disconnect => '断开连接';

  @override
  String get cpu => 'CPU';

  @override
  String get memoryUsage => '内存占用';

  @override
  String get storageUsage => '存储占用';

  @override
  String get battery => '电池';

  @override
  String get deviceInfo => '设备信息';

  @override
  String get selectDeviceHint => '请选择一个设备以查看其信息。';

  @override
  String get noDeviceInfo => '未能获取到设备详细信息。';

  @override
  String get commonFunctions => '常用功能';

  @override
  String get installApp => '安装应用';

  @override
  String get installing => '正在安装...';

  @override
  String get installSuccess => '安装成功';

  @override
  String get installFailed => '安装失败';

  @override
  String get apkNotSelected => '未选择 APK 文件或选择有误。';

  @override
  String get inputText => '输入文本';

  @override
  String get screenshot => '截图保存';

  @override
  String get folderNotSelected => '未选择文件夹';

  @override
  String get screenshotSuccess => '截图保存成功！';

  @override
  String get screenshotFailed => '截图失败';

  @override
  String get viewActivity => '查看Activity';

  @override
  String get readClipboard => '读取剪贴板';

  @override
  String currentActivity(String activity) {
    return '当前 Activity:\n\n$activity';
  }

  @override
  String get activityNotFound => '无法获取 Activity';

  @override
  String get systemFunctions => '系统功能';

  @override
  String get rebootDevice => '重启设备';

  @override
  String get isRooted => '是否已Root';

  @override
  String get wifiInfo => 'WiFi信息';

  @override
  String get cpuInfo => 'CPU情况';

  @override
  String get networkStatus => '网络状态';

  @override
  String get batteryStatus => '电池状态';

  @override
  String get screenResolution => '屏幕分辨率';

  @override
  String get developerOptions => '开发者界面';

  @override
  String get inputHint => '请输入文本';

  @override
  String get escapeSpaces => '转义空格 (%s)';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确定';

  @override
  String get tipTitle => '提示';

  @override
  String get selectAApp => '请选择一个应用';

  @override
  String get selectApp => '选择应用';

  @override
  String get appInfoSectionTitle => '应用信息';

  @override
  String get appFunctionsSectionTitle => '应用功能';

  @override
  String get uninstallApp => '卸载应用';

  @override
  String get launchApp => '启动应用';

  @override
  String get stopApp => '停止运行';

  @override
  String get restartApp => '重启应用';

  @override
  String get clearData => '清除数据';

  @override
  String get clearAndRestart => '清除并重启';

  @override
  String get resetPermissions => '重置权限';

  @override
  String get resetPermissionsAndRestart => '重置权限并重启';

  @override
  String get grantAllPermissions => '授权所有权限';

  @override
  String get viewInstallPath => '查看安装路径';

  @override
  String get exportApk => '导出Apk';

  @override
  String get appSize => '应用大小';

  @override
  String get dialogSelectAppFirst => '请先选择一个应用';

  @override
  String dialogUninstallSuccess(String name) {
    return '卸载成功：$name';
  }

  @override
  String get dialogUninstallFailed => '卸载失败';

  @override
  String dialogLaunchSuccess(String name) {
    return '启动成功：$name';
  }

  @override
  String get dialogLaunchFailed => '启动失败';

  @override
  String dialogStopSuccess(String name) {
    return '已停止运行：$name';
  }

  @override
  String get dialogStopFailed => '停止失败';

  @override
  String dialogRestartSuccess(String name) {
    return '已重启应用：$name';
  }

  @override
  String dialogClearSuccess(String name) {
    return '清除成功：$name';
  }

  @override
  String get dialogClearFailed => '清除失败';

  @override
  String dialogClearAndRestartSuccess(String name) {
    return '清除并重启成功：$name';
  }

  @override
  String dialogResetPermissionsSuccess(String name) {
    return '已重置权限：$name';
  }

  @override
  String get dialogResetPermissionsFailed => '重置失败';

  @override
  String dialogResetPermissionsAndRestartSuccess(String name) {
    return '已重置权限并重启：$name';
  }

  @override
  String dialogGrantSuccess(String name) {
    return '授权完成：$name';
  }

  @override
  String get dialogGrantFailed => '授权失败';

  @override
  String get dialogGetPathFailed => '获取路径失败';

  @override
  String dialogExportSuccess(String path) {
    return '导出成功：$path';
  }

  @override
  String get dialogExportFailed => '导出失败';

  @override
  String get dialogNoExportPath => '未选择导出路径';

  @override
  String get dialogGetInstallPathFailed => '获取安装路径失败';

  @override
  String get dialogQueryFailed => '查询失败';

  @override
  String dialogOperationSuccess(String result) {
    return '操作成功：$result';
  }

  @override
  String dialogOperationFailed(String error) {
    return '操作失败：$error';
  }

  @override
  String get dialogUnknownError => '未知错误';

  @override
  String get appInfoNoDetail => '未能获取到应用详细信息。';

  @override
  String get appInfoPlaceholder => '请选择一个应用以查看其信息。';

  @override
  String get adbPathSetting => 'ADB路径设置';

  @override
  String get currentAdbPath => '当前ADB路径';

  @override
  String get selectAdbPath => '选择ADB路径';

  @override
  String get adbPathSetSuccess => 'ADB路径设置成功！';

  @override
  String get languageSetting => '语言设置';

  @override
  String get selectLanguage => '选择语言';

  @override
  String get chinese => '中文';

  @override
  String get english => 'English';

  @override
  String get languageChanged => '语言切换成功！';

  @override
  String get restartRequired => '请重启应用以应用语言更改。';

  @override
  String get notSet => '未设置';

  @override
  String get unknown => '未知';

  @override
  String get none => '无';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get loading => '加载中...';

  @override
  String get noAppsFound => '未找到应用';

  @override
  String get searchApp => '搜索应用...';

  @override
  String get inputSuccess => '输入成功';

  @override
  String get inputFailed => '输入失败';

  @override
  String get androidVersion => 'Android 版本';

  @override
  String get sdkVersion => 'SDK';

  @override
  String get deviceModel => '设备型号';

  @override
  String get manufacturer => '厂商';

  @override
  String get romVersion => 'ROM版本';

  @override
  String get buildFingerprint => 'Build Fingerprint';

  @override
  String get ipAddress => 'IP 地址';

  @override
  String get macAddress => 'MAC 地址';

  @override
  String get batteryLevel => '电量';

  @override
  String get cpuUsage => 'CPU';

  @override
  String get memory => '内存';

  @override
  String get storage => '存储';

  @override
  String get chargingStatus => '正在充电';

  @override
  String get dischargingStatus => '放电中';

  @override
  String get fullStatus => '已充满';

  @override
  String get unknownStatus => '未知';

  @override
  String get adbPathFound => 'ADB 路径';

  @override
  String get adbNotFound => '未找到有效的 ADB，请手动设置';

  @override
  String get packageName => '包名';

  @override
  String get versionName => '版本号';

  @override
  String get versionCode => '版本码';

  @override
  String get uid => 'UID';

  @override
  String get isSystemApp => '是否系统应用';

  @override
  String get targetSdk => 'targetSdk';

  @override
  String get minSdk => 'minSdkVersion';

  @override
  String get firstInstallTime => '首次安装时间';

  @override
  String get lastUpdateTime => '更新时间';

  @override
  String get supportedAbi => '支持架构';

  @override
  String get adbPathLabel => 'ADB 路径';

  @override
  String get selectAdbIconDesc => '选择 ADB';

  @override
  String adbPathSuccessMessage(String path) {
    return 'ADB 路径设置成功：\n$path';
  }

  @override
  String get fileBrowser => '文件';

  @override
  String get fileBrowserTitle => '文件浏览';

  @override
  String get noDeviceConnected => '请先连接设备';

  @override
  String get parentDirectory => '上级目录';

  @override
  String get currentPath => '当前路径';

  @override
  String get fileName => '名称';

  @override
  String get fileSize => '大小';

  @override
  String get fileDate => '日期';

  @override
  String get filePermissions => '权限';

  @override
  String get downloadFile => '下载文件';

  @override
  String get uploadFile => '上传文件';

  @override
  String get deleteFile => '删除';

  @override
  String get createFolder => '新建文件夹';

  @override
  String get refreshFiles => '刷新';

  @override
  String get folderName => '文件夹名称';

  @override
  String get folderNameHint => '请输入文件夹名称';

  @override
  String get createFolderSuccess => '创建成功';

  @override
  String get createFolderFailed => '创建失败';

  @override
  String deleteConfirm(String name) {
    return '确定删除 $name 吗？';
  }

  @override
  String get deleteSuccess => '删除成功';

  @override
  String get deleteFailed => '删除失败';

  @override
  String downloadSuccess(String path) {
    return '下载成功：$path';
  }

  @override
  String get downloadFailed => '下载失败';

  @override
  String get uploadSuccess => '上传成功';

  @override
  String get uploadFailed => '上传失败';

  @override
  String get searchHint => '搜索当前目录...';

  @override
  String searchResultCount(int count) {
    return '找到 $count 项';
  }

  @override
  String get emptyDirectory => '空目录';

  @override
  String get loadFailed => '加载失败';

  @override
  String get screenMirror => '投屏';

  @override
  String get startMirror => '开始投屏';

  @override
  String get stopMirror => '停止投屏';

  @override
  String get captureOnce => '截屏';

  @override
  String get refreshRate => '刷新率';

  @override
  String get mirrorPlaceholder => '点击开始投屏以预览手机画面';

  @override
  String get screencapMode => '截图模式';

  @override
  String get scrcpyMode => 'scrcpy模式';

  @override
  String get scrcpyRunning => 'scrcpy 投屏中...';

  @override
  String get scrcpyRunningHint => '请在 scrcpy 窗口中操作手机';

  @override
  String get scrcpyAvailableHint => '检测到 scrcpy，可切换高帧率模式';

  @override
  String get volumeUp => '音量+';

  @override
  String get volumeDown => '音量-';

  @override
  String get power => '电源键';

  @override
  String get backButton => '返回';

  @override
  String get homeButton => '主页';

  @override
  String get recentsButton => '最近任务';

  @override
  String get popoutWindow => '弹出窗口';

  @override
  String get backToEmbed => '收回到主界面';

  @override
  String get screenScale => '缩放';

  @override
  String get mirrorPoppedOut => '投屏已弹出到独立窗口';

  @override
  String get mirrorPoppedOutHint => '关闭独立窗口后可点击收回';

  @override
  String get navInternalStorage => '内部存储';

  @override
  String get navSystem => '系统';

  @override
  String get navRoot => '根目录 /';

  @override
  String get quickAccess => '快捷访问';

  @override
  String get notChargingStatus => '未充电';

  @override
  String get aboutApp => '关于应用';

  @override
  String get currentVersion => '当前版本';

  @override
  String get checking => '检查中...';

  @override
  String get checkUpdate => '检查更新';

  @override
  String get alreadyLatest => '已是最新版本';

  @override
  String get newVersionAvailable => '发现新版本';

  @override
  String newVersionMessage(String version) {
    return '新版本 $version 已发布，是否前往下载？';
  }

  @override
  String get releaseNotes => '更新日志';

  @override
  String get goToDownload => '前往下载';

  @override
  String get portReverse => '端口映射';

  @override
  String get portNumber => '端口号';

  @override
  String get devicePort => '设备端口';

  @override
  String get hostPort => '本机端口';

  @override
  String get portReverseAdd => '添加';

  @override
  String get portReverseRemove => '移除';

  @override
  String get portReverseFailed => '端口映射失败';

  @override
  String get portInvalid => '请输入有效端口号 (1-65535)';

  @override
  String get portSameAsDevice => '本机端口与设备端口相同';

  @override
  String get currentMappings => '当前映射';

  @override
  String get noMappings => '暂无端口映射';

  @override
  String get removeAll => '全部移除';

  @override
  String get autoMapping => '连接设备自动映射';

  @override
  String get autoMappingEnabled => '已开启自动映射';

  @override
  String get autoMappingDisabled => '已关闭自动映射';

  @override
  String get savedPorts => '已保存的端口';

  @override
  String autoMappingApplied(int count) {
    return '已自动映射 $count 个端口';
  }

  @override
  String get editMapping => '编辑';

  @override
  String get portEnabled => '已启用';

  @override
  String get portDisabled => '已禁用';

  @override
  String get launchEmulator => '启动模拟器';

  @override
  String get noEmulatorFound => '未找到可用的模拟器';

  @override
  String get emulatorNotFound => '未找到 emulator，请确认 Android SDK 已安装';

  @override
  String emulatorLaunching(String name) {
    return '正在启动模拟器: $name';
  }

  @override
  String get emulatorLaunchFailed => '启动模拟器失败';

  @override
  String get selectEmulator => '选择模拟器';

  @override
  String get createEmulator => '创建模拟器';

  @override
  String get deleteEmulator => '删除';

  @override
  String get avdName => '模拟器名称';

  @override
  String get avdNameHint => '输入名称(英文，无空格)';

  @override
  String get systemImage => '系统镜像';

  @override
  String get deviceProfile => '设备型号';

  @override
  String get create => '创建';

  @override
  String get creating => '创建中...';

  @override
  String get createSuccess => '模拟器创建成功';

  @override
  String get createFailed => '创建失败';

  @override
  String deleteConfirmEmulator(String name) {
    return '确定删除模拟器 $name 吗？';
  }

  @override
  String get noSystemImages => '未找到系统镜像，请先通过 SDK Manager 下载';

  @override
  String get noDeviceProfiles => '未找到设备型号';

  @override
  String get avdManagerNotFound =>
      '未找到 avdmanager，请确认 Android SDK cmdline-tools 已安装';

  @override
  String get usbInternet => 'USB共享上网';

  @override
  String get usbInternetStart => '开启USB上网';

  @override
  String get usbInternetStop => '关闭USB上网';

  @override
  String get usbInternetRunning => 'USB上网运行中';

  @override
  String get usbInternetStopped => 'USB上网已关闭';

  @override
  String usbInternetStartFailed(String error) {
    return 'USB上网启动失败: $error';
  }

  @override
  String get usbInternetNotAvailable =>
      'gnirehtet 未找到，请将 gnirehtet 可执行文件放入系统 PATH 或联系开发者';

  @override
  String get usbInternetExtracting => '正在准备 gnirehtet...';

  @override
  String get usbInternetDesc => '通过USB让手机使用电脑的网络上网';

  @override
  String get dropFilesHere => '拖拽文件到此处上传';

  @override
  String get uploading => '上传中...';

  @override
  String uploadedCount(int count) {
    return '已上传 $count 个文件';
  }
}
