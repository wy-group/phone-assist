import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @home.
  ///
  /// In zh, this message translates to:
  /// **'首页'**
  String get home;

  /// No description provided for @common.
  ///
  /// In zh, this message translates to:
  /// **'常用'**
  String get common;

  /// No description provided for @app.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get app;

  /// No description provided for @settings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settings;

  /// No description provided for @selectDevice.
  ///
  /// In zh, this message translates to:
  /// **'选择设备'**
  String get selectDevice;

  /// No description provided for @noDevice.
  ///
  /// In zh, this message translates to:
  /// **'无设备'**
  String get noDevice;

  /// No description provided for @noDeviceAvailable.
  ///
  /// In zh, this message translates to:
  /// **'没有可用的设备'**
  String get noDeviceAvailable;

  /// No description provided for @refresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get refresh;

  /// No description provided for @disconnect.
  ///
  /// In zh, this message translates to:
  /// **'断开连接'**
  String get disconnect;

  /// No description provided for @cpu.
  ///
  /// In zh, this message translates to:
  /// **'CPU'**
  String get cpu;

  /// No description provided for @memoryUsage.
  ///
  /// In zh, this message translates to:
  /// **'内存占用'**
  String get memoryUsage;

  /// No description provided for @storageUsage.
  ///
  /// In zh, this message translates to:
  /// **'存储占用'**
  String get storageUsage;

  /// No description provided for @battery.
  ///
  /// In zh, this message translates to:
  /// **'电池'**
  String get battery;

  /// No description provided for @deviceInfo.
  ///
  /// In zh, this message translates to:
  /// **'设备信息'**
  String get deviceInfo;

  /// No description provided for @selectDeviceHint.
  ///
  /// In zh, this message translates to:
  /// **'请选择一个设备以查看其信息。'**
  String get selectDeviceHint;

  /// No description provided for @noDeviceInfo.
  ///
  /// In zh, this message translates to:
  /// **'未能获取到设备详细信息。'**
  String get noDeviceInfo;

  /// No description provided for @commonFunctions.
  ///
  /// In zh, this message translates to:
  /// **'常用功能'**
  String get commonFunctions;

  /// No description provided for @installApp.
  ///
  /// In zh, this message translates to:
  /// **'安装应用'**
  String get installApp;

  /// No description provided for @installing.
  ///
  /// In zh, this message translates to:
  /// **'正在安装...'**
  String get installing;

  /// No description provided for @installSuccess.
  ///
  /// In zh, this message translates to:
  /// **'安装成功'**
  String get installSuccess;

  /// No description provided for @installFailed.
  ///
  /// In zh, this message translates to:
  /// **'安装失败'**
  String get installFailed;

  /// No description provided for @apkNotSelected.
  ///
  /// In zh, this message translates to:
  /// **'未选择 APK 文件或选择有误。'**
  String get apkNotSelected;

  /// No description provided for @inputText.
  ///
  /// In zh, this message translates to:
  /// **'输入文本'**
  String get inputText;

  /// No description provided for @screenshot.
  ///
  /// In zh, this message translates to:
  /// **'截图保存'**
  String get screenshot;

  /// No description provided for @folderNotSelected.
  ///
  /// In zh, this message translates to:
  /// **'未选择文件夹'**
  String get folderNotSelected;

  /// No description provided for @screenshotSuccess.
  ///
  /// In zh, this message translates to:
  /// **'截图保存成功！'**
  String get screenshotSuccess;

  /// No description provided for @screenshotFailed.
  ///
  /// In zh, this message translates to:
  /// **'截图失败'**
  String get screenshotFailed;

  /// No description provided for @viewActivity.
  ///
  /// In zh, this message translates to:
  /// **'查看Activity'**
  String get viewActivity;

  /// No description provided for @readClipboard.
  ///
  /// In zh, this message translates to:
  /// **'读取剪贴板'**
  String get readClipboard;

  /// No description provided for @currentActivity.
  ///
  /// In zh, this message translates to:
  /// **'当前 Activity:\n\n{activity}'**
  String currentActivity(String activity);

  /// No description provided for @activityNotFound.
  ///
  /// In zh, this message translates to:
  /// **'无法获取 Activity'**
  String get activityNotFound;

  /// No description provided for @systemFunctions.
  ///
  /// In zh, this message translates to:
  /// **'系统功能'**
  String get systemFunctions;

  /// No description provided for @rebootDevice.
  ///
  /// In zh, this message translates to:
  /// **'重启设备'**
  String get rebootDevice;

  /// No description provided for @isRooted.
  ///
  /// In zh, this message translates to:
  /// **'是否已Root'**
  String get isRooted;

  /// No description provided for @wifiInfo.
  ///
  /// In zh, this message translates to:
  /// **'WiFi信息'**
  String get wifiInfo;

  /// No description provided for @cpuInfo.
  ///
  /// In zh, this message translates to:
  /// **'CPU情况'**
  String get cpuInfo;

  /// No description provided for @networkStatus.
  ///
  /// In zh, this message translates to:
  /// **'网络状态'**
  String get networkStatus;

  /// No description provided for @batteryStatus.
  ///
  /// In zh, this message translates to:
  /// **'电池状态'**
  String get batteryStatus;

  /// No description provided for @screenResolution.
  ///
  /// In zh, this message translates to:
  /// **'屏幕分辨率'**
  String get screenResolution;

  /// No description provided for @developerOptions.
  ///
  /// In zh, this message translates to:
  /// **'开发者界面'**
  String get developerOptions;

  /// No description provided for @inputHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入文本'**
  String get inputHint;

  /// No description provided for @escapeSpaces.
  ///
  /// In zh, this message translates to:
  /// **'转义空格 (%s)'**
  String get escapeSpaces;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get confirm;

  /// No description provided for @tipTitle.
  ///
  /// In zh, this message translates to:
  /// **'提示'**
  String get tipTitle;

  /// No description provided for @selectAApp.
  ///
  /// In zh, this message translates to:
  /// **'请选择一个应用'**
  String get selectAApp;

  /// No description provided for @selectApp.
  ///
  /// In zh, this message translates to:
  /// **'选择应用'**
  String get selectApp;

  /// No description provided for @appInfoSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'应用信息'**
  String get appInfoSectionTitle;

  /// No description provided for @appFunctionsSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'应用功能'**
  String get appFunctionsSectionTitle;

  /// No description provided for @uninstallApp.
  ///
  /// In zh, this message translates to:
  /// **'卸载应用'**
  String get uninstallApp;

  /// No description provided for @launchApp.
  ///
  /// In zh, this message translates to:
  /// **'启动应用'**
  String get launchApp;

  /// No description provided for @stopApp.
  ///
  /// In zh, this message translates to:
  /// **'停止运行'**
  String get stopApp;

  /// No description provided for @restartApp.
  ///
  /// In zh, this message translates to:
  /// **'重启应用'**
  String get restartApp;

  /// No description provided for @clearData.
  ///
  /// In zh, this message translates to:
  /// **'清除数据'**
  String get clearData;

  /// No description provided for @clearAndRestart.
  ///
  /// In zh, this message translates to:
  /// **'清除并重启'**
  String get clearAndRestart;

  /// No description provided for @resetPermissions.
  ///
  /// In zh, this message translates to:
  /// **'重置权限'**
  String get resetPermissions;

  /// No description provided for @resetPermissionsAndRestart.
  ///
  /// In zh, this message translates to:
  /// **'重置权限并重启'**
  String get resetPermissionsAndRestart;

  /// No description provided for @grantAllPermissions.
  ///
  /// In zh, this message translates to:
  /// **'授权所有权限'**
  String get grantAllPermissions;

  /// No description provided for @viewInstallPath.
  ///
  /// In zh, this message translates to:
  /// **'查看安装路径'**
  String get viewInstallPath;

  /// No description provided for @exportApk.
  ///
  /// In zh, this message translates to:
  /// **'导出Apk'**
  String get exportApk;

  /// No description provided for @appSize.
  ///
  /// In zh, this message translates to:
  /// **'应用大小'**
  String get appSize;

  /// No description provided for @dialogSelectAppFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先选择一个应用'**
  String get dialogSelectAppFirst;

  /// No description provided for @dialogUninstallSuccess.
  ///
  /// In zh, this message translates to:
  /// **'卸载成功：{name}'**
  String dialogUninstallSuccess(String name);

  /// No description provided for @dialogUninstallFailed.
  ///
  /// In zh, this message translates to:
  /// **'卸载失败'**
  String get dialogUninstallFailed;

  /// No description provided for @dialogLaunchSuccess.
  ///
  /// In zh, this message translates to:
  /// **'启动成功：{name}'**
  String dialogLaunchSuccess(String name);

  /// No description provided for @dialogLaunchFailed.
  ///
  /// In zh, this message translates to:
  /// **'启动失败'**
  String get dialogLaunchFailed;

  /// No description provided for @dialogStopSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已停止运行：{name}'**
  String dialogStopSuccess(String name);

  /// No description provided for @dialogStopFailed.
  ///
  /// In zh, this message translates to:
  /// **'停止失败'**
  String get dialogStopFailed;

  /// No description provided for @dialogRestartSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已重启应用：{name}'**
  String dialogRestartSuccess(String name);

  /// No description provided for @dialogClearSuccess.
  ///
  /// In zh, this message translates to:
  /// **'清除成功：{name}'**
  String dialogClearSuccess(String name);

  /// No description provided for @dialogClearFailed.
  ///
  /// In zh, this message translates to:
  /// **'清除失败'**
  String get dialogClearFailed;

  /// No description provided for @dialogClearAndRestartSuccess.
  ///
  /// In zh, this message translates to:
  /// **'清除并重启成功：{name}'**
  String dialogClearAndRestartSuccess(String name);

  /// No description provided for @dialogResetPermissionsSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已重置权限：{name}'**
  String dialogResetPermissionsSuccess(String name);

  /// No description provided for @dialogResetPermissionsFailed.
  ///
  /// In zh, this message translates to:
  /// **'重置失败'**
  String get dialogResetPermissionsFailed;

  /// No description provided for @dialogResetPermissionsAndRestartSuccess.
  ///
  /// In zh, this message translates to:
  /// **'已重置权限并重启：{name}'**
  String dialogResetPermissionsAndRestartSuccess(String name);

  /// No description provided for @dialogGrantSuccess.
  ///
  /// In zh, this message translates to:
  /// **'授权完成：{name}'**
  String dialogGrantSuccess(String name);

  /// No description provided for @dialogGrantFailed.
  ///
  /// In zh, this message translates to:
  /// **'授权失败'**
  String get dialogGrantFailed;

  /// No description provided for @dialogGetPathFailed.
  ///
  /// In zh, this message translates to:
  /// **'获取路径失败'**
  String get dialogGetPathFailed;

  /// No description provided for @dialogExportSuccess.
  ///
  /// In zh, this message translates to:
  /// **'导出成功：{path}'**
  String dialogExportSuccess(String path);

  /// No description provided for @dialogExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出失败'**
  String get dialogExportFailed;

  /// No description provided for @dialogNoExportPath.
  ///
  /// In zh, this message translates to:
  /// **'未选择导出路径'**
  String get dialogNoExportPath;

  /// No description provided for @dialogGetInstallPathFailed.
  ///
  /// In zh, this message translates to:
  /// **'获取安装路径失败'**
  String get dialogGetInstallPathFailed;

  /// No description provided for @dialogQueryFailed.
  ///
  /// In zh, this message translates to:
  /// **'查询失败'**
  String get dialogQueryFailed;

  /// No description provided for @dialogOperationSuccess.
  ///
  /// In zh, this message translates to:
  /// **'操作成功：{result}'**
  String dialogOperationSuccess(String result);

  /// No description provided for @dialogOperationFailed.
  ///
  /// In zh, this message translates to:
  /// **'操作失败：{error}'**
  String dialogOperationFailed(String error);

  /// No description provided for @dialogUnknownError.
  ///
  /// In zh, this message translates to:
  /// **'未知错误'**
  String get dialogUnknownError;

  /// No description provided for @appInfoNoDetail.
  ///
  /// In zh, this message translates to:
  /// **'未能获取到应用详细信息。'**
  String get appInfoNoDetail;

  /// No description provided for @appInfoPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'请选择一个应用以查看其信息。'**
  String get appInfoPlaceholder;

  /// No description provided for @adbPathSetting.
  ///
  /// In zh, this message translates to:
  /// **'ADB路径设置'**
  String get adbPathSetting;

  /// No description provided for @currentAdbPath.
  ///
  /// In zh, this message translates to:
  /// **'当前ADB路径'**
  String get currentAdbPath;

  /// No description provided for @selectAdbPath.
  ///
  /// In zh, this message translates to:
  /// **'选择ADB路径'**
  String get selectAdbPath;

  /// No description provided for @adbPathSetSuccess.
  ///
  /// In zh, this message translates to:
  /// **'ADB路径设置成功！'**
  String get adbPathSetSuccess;

  /// No description provided for @languageSetting.
  ///
  /// In zh, this message translates to:
  /// **'语言设置'**
  String get languageSetting;

  /// No description provided for @selectLanguage.
  ///
  /// In zh, this message translates to:
  /// **'选择语言'**
  String get selectLanguage;

  /// No description provided for @chinese.
  ///
  /// In zh, this message translates to:
  /// **'中文'**
  String get chinese;

  /// No description provided for @english.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @languageChanged.
  ///
  /// In zh, this message translates to:
  /// **'语言切换成功！'**
  String get languageChanged;

  /// No description provided for @restartRequired.
  ///
  /// In zh, this message translates to:
  /// **'请重启应用以应用语言更改。'**
  String get restartRequired;

  /// No description provided for @notSet.
  ///
  /// In zh, this message translates to:
  /// **'未设置'**
  String get notSet;

  /// No description provided for @unknown.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get unknown;

  /// No description provided for @none.
  ///
  /// In zh, this message translates to:
  /// **'无'**
  String get none;

  /// No description provided for @yes.
  ///
  /// In zh, this message translates to:
  /// **'是'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In zh, this message translates to:
  /// **'否'**
  String get no;

  /// No description provided for @loading.
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get loading;

  /// No description provided for @noAppsFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到应用'**
  String get noAppsFound;

  /// No description provided for @searchApp.
  ///
  /// In zh, this message translates to:
  /// **'搜索应用...'**
  String get searchApp;

  /// No description provided for @inputSuccess.
  ///
  /// In zh, this message translates to:
  /// **'输入成功'**
  String get inputSuccess;

  /// No description provided for @inputFailed.
  ///
  /// In zh, this message translates to:
  /// **'输入失败'**
  String get inputFailed;

  /// No description provided for @androidVersion.
  ///
  /// In zh, this message translates to:
  /// **'Android 版本'**
  String get androidVersion;

  /// No description provided for @sdkVersion.
  ///
  /// In zh, this message translates to:
  /// **'SDK'**
  String get sdkVersion;

  /// No description provided for @deviceModel.
  ///
  /// In zh, this message translates to:
  /// **'设备型号'**
  String get deviceModel;

  /// No description provided for @manufacturer.
  ///
  /// In zh, this message translates to:
  /// **'厂商'**
  String get manufacturer;

  /// No description provided for @romVersion.
  ///
  /// In zh, this message translates to:
  /// **'ROM版本'**
  String get romVersion;

  /// No description provided for @buildFingerprint.
  ///
  /// In zh, this message translates to:
  /// **'Build Fingerprint'**
  String get buildFingerprint;

  /// No description provided for @ipAddress.
  ///
  /// In zh, this message translates to:
  /// **'IP 地址'**
  String get ipAddress;

  /// No description provided for @macAddress.
  ///
  /// In zh, this message translates to:
  /// **'MAC 地址'**
  String get macAddress;

  /// No description provided for @batteryLevel.
  ///
  /// In zh, this message translates to:
  /// **'电量'**
  String get batteryLevel;

  /// No description provided for @cpuUsage.
  ///
  /// In zh, this message translates to:
  /// **'CPU'**
  String get cpuUsage;

  /// No description provided for @memory.
  ///
  /// In zh, this message translates to:
  /// **'内存'**
  String get memory;

  /// No description provided for @storage.
  ///
  /// In zh, this message translates to:
  /// **'存储'**
  String get storage;

  /// No description provided for @chargingStatus.
  ///
  /// In zh, this message translates to:
  /// **'正在充电'**
  String get chargingStatus;

  /// No description provided for @dischargingStatus.
  ///
  /// In zh, this message translates to:
  /// **'放电中'**
  String get dischargingStatus;

  /// No description provided for @fullStatus.
  ///
  /// In zh, this message translates to:
  /// **'已充满'**
  String get fullStatus;

  /// No description provided for @unknownStatus.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get unknownStatus;

  /// No description provided for @adbPathFound.
  ///
  /// In zh, this message translates to:
  /// **'ADB 路径'**
  String get adbPathFound;

  /// No description provided for @adbNotFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到有效的 ADB，请手动设置'**
  String get adbNotFound;

  /// No description provided for @packageName.
  ///
  /// In zh, this message translates to:
  /// **'包名'**
  String get packageName;

  /// No description provided for @versionName.
  ///
  /// In zh, this message translates to:
  /// **'版本号'**
  String get versionName;

  /// No description provided for @versionCode.
  ///
  /// In zh, this message translates to:
  /// **'版本码'**
  String get versionCode;

  /// No description provided for @uid.
  ///
  /// In zh, this message translates to:
  /// **'UID'**
  String get uid;

  /// No description provided for @isSystemApp.
  ///
  /// In zh, this message translates to:
  /// **'是否系统应用'**
  String get isSystemApp;

  /// No description provided for @targetSdk.
  ///
  /// In zh, this message translates to:
  /// **'targetSdk'**
  String get targetSdk;

  /// No description provided for @minSdk.
  ///
  /// In zh, this message translates to:
  /// **'minSdkVersion'**
  String get minSdk;

  /// No description provided for @firstInstallTime.
  ///
  /// In zh, this message translates to:
  /// **'首次安装时间'**
  String get firstInstallTime;

  /// No description provided for @lastUpdateTime.
  ///
  /// In zh, this message translates to:
  /// **'更新时间'**
  String get lastUpdateTime;

  /// No description provided for @supportedAbi.
  ///
  /// In zh, this message translates to:
  /// **'支持架构'**
  String get supportedAbi;

  /// No description provided for @adbPathLabel.
  ///
  /// In zh, this message translates to:
  /// **'ADB 路径'**
  String get adbPathLabel;

  /// No description provided for @selectAdbIconDesc.
  ///
  /// In zh, this message translates to:
  /// **'选择 ADB'**
  String get selectAdbIconDesc;

  /// No description provided for @adbPathSuccessMessage.
  ///
  /// In zh, this message translates to:
  /// **'ADB 路径设置成功：\n{path}'**
  String adbPathSuccessMessage(String path);

  /// No description provided for @fileBrowser.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get fileBrowser;

  /// No description provided for @fileBrowserTitle.
  ///
  /// In zh, this message translates to:
  /// **'文件浏览'**
  String get fileBrowserTitle;

  /// No description provided for @noDeviceConnected.
  ///
  /// In zh, this message translates to:
  /// **'请先连接设备'**
  String get noDeviceConnected;

  /// No description provided for @parentDirectory.
  ///
  /// In zh, this message translates to:
  /// **'上级目录'**
  String get parentDirectory;

  /// No description provided for @currentPath.
  ///
  /// In zh, this message translates to:
  /// **'当前路径'**
  String get currentPath;

  /// No description provided for @fileName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get fileName;

  /// No description provided for @fileSize.
  ///
  /// In zh, this message translates to:
  /// **'大小'**
  String get fileSize;

  /// No description provided for @fileDate.
  ///
  /// In zh, this message translates to:
  /// **'日期'**
  String get fileDate;

  /// No description provided for @filePermissions.
  ///
  /// In zh, this message translates to:
  /// **'权限'**
  String get filePermissions;

  /// No description provided for @downloadFile.
  ///
  /// In zh, this message translates to:
  /// **'下载文件'**
  String get downloadFile;

  /// No description provided for @uploadFile.
  ///
  /// In zh, this message translates to:
  /// **'上传文件'**
  String get uploadFile;

  /// No description provided for @deleteFile.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get deleteFile;

  /// No description provided for @createFolder.
  ///
  /// In zh, this message translates to:
  /// **'新建文件夹'**
  String get createFolder;

  /// No description provided for @refreshFiles.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get refreshFiles;

  /// No description provided for @folderName.
  ///
  /// In zh, this message translates to:
  /// **'文件夹名称'**
  String get folderName;

  /// No description provided for @folderNameHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入文件夹名称'**
  String get folderNameHint;

  /// No description provided for @createFolderSuccess.
  ///
  /// In zh, this message translates to:
  /// **'创建成功'**
  String get createFolderSuccess;

  /// No description provided for @createFolderFailed.
  ///
  /// In zh, this message translates to:
  /// **'创建失败'**
  String get createFolderFailed;

  /// No description provided for @deleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除 {name} 吗？'**
  String deleteConfirm(String name);

  /// No description provided for @deleteSuccess.
  ///
  /// In zh, this message translates to:
  /// **'删除成功'**
  String get deleteSuccess;

  /// No description provided for @deleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'删除失败'**
  String get deleteFailed;

  /// No description provided for @downloadSuccess.
  ///
  /// In zh, this message translates to:
  /// **'下载成功：{path}'**
  String downloadSuccess(String path);

  /// No description provided for @downloadFailed.
  ///
  /// In zh, this message translates to:
  /// **'下载失败'**
  String get downloadFailed;

  /// No description provided for @uploadSuccess.
  ///
  /// In zh, this message translates to:
  /// **'上传成功'**
  String get uploadSuccess;

  /// No description provided for @uploadFailed.
  ///
  /// In zh, this message translates to:
  /// **'上传失败'**
  String get uploadFailed;

  /// No description provided for @searchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索当前目录...'**
  String get searchHint;

  /// No description provided for @searchResultCount.
  ///
  /// In zh, this message translates to:
  /// **'找到 {count} 项'**
  String searchResultCount(int count);

  /// No description provided for @emptyDirectory.
  ///
  /// In zh, this message translates to:
  /// **'空目录'**
  String get emptyDirectory;

  /// No description provided for @loadFailed.
  ///
  /// In zh, this message translates to:
  /// **'加载失败'**
  String get loadFailed;

  /// No description provided for @screenMirror.
  ///
  /// In zh, this message translates to:
  /// **'投屏'**
  String get screenMirror;

  /// No description provided for @startMirror.
  ///
  /// In zh, this message translates to:
  /// **'开始投屏'**
  String get startMirror;

  /// No description provided for @stopMirror.
  ///
  /// In zh, this message translates to:
  /// **'停止投屏'**
  String get stopMirror;

  /// No description provided for @captureOnce.
  ///
  /// In zh, this message translates to:
  /// **'截屏'**
  String get captureOnce;

  /// No description provided for @refreshRate.
  ///
  /// In zh, this message translates to:
  /// **'刷新率'**
  String get refreshRate;

  /// No description provided for @mirrorPlaceholder.
  ///
  /// In zh, this message translates to:
  /// **'点击开始投屏以预览手机画面'**
  String get mirrorPlaceholder;

  /// No description provided for @screencapMode.
  ///
  /// In zh, this message translates to:
  /// **'截图模式'**
  String get screencapMode;

  /// No description provided for @scrcpyMode.
  ///
  /// In zh, this message translates to:
  /// **'scrcpy模式'**
  String get scrcpyMode;

  /// No description provided for @scrcpyRunning.
  ///
  /// In zh, this message translates to:
  /// **'scrcpy 投屏中...'**
  String get scrcpyRunning;

  /// No description provided for @scrcpyRunningHint.
  ///
  /// In zh, this message translates to:
  /// **'请在 scrcpy 窗口中操作手机'**
  String get scrcpyRunningHint;

  /// No description provided for @scrcpyAvailableHint.
  ///
  /// In zh, this message translates to:
  /// **'检测到 scrcpy，可切换高帧率模式'**
  String get scrcpyAvailableHint;

  /// No description provided for @volumeUp.
  ///
  /// In zh, this message translates to:
  /// **'音量+'**
  String get volumeUp;

  /// No description provided for @volumeDown.
  ///
  /// In zh, this message translates to:
  /// **'音量-'**
  String get volumeDown;

  /// No description provided for @power.
  ///
  /// In zh, this message translates to:
  /// **'电源键'**
  String get power;

  /// No description provided for @backButton.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get backButton;

  /// No description provided for @homeButton.
  ///
  /// In zh, this message translates to:
  /// **'主页'**
  String get homeButton;

  /// No description provided for @recentsButton.
  ///
  /// In zh, this message translates to:
  /// **'最近任务'**
  String get recentsButton;

  /// No description provided for @popoutWindow.
  ///
  /// In zh, this message translates to:
  /// **'弹出窗口'**
  String get popoutWindow;

  /// No description provided for @backToEmbed.
  ///
  /// In zh, this message translates to:
  /// **'收回到主界面'**
  String get backToEmbed;

  /// No description provided for @screenScale.
  ///
  /// In zh, this message translates to:
  /// **'缩放'**
  String get screenScale;

  /// No description provided for @mirrorPoppedOut.
  ///
  /// In zh, this message translates to:
  /// **'投屏已弹出到独立窗口'**
  String get mirrorPoppedOut;

  /// No description provided for @mirrorPoppedOutHint.
  ///
  /// In zh, this message translates to:
  /// **'关闭独立窗口后可点击收回'**
  String get mirrorPoppedOutHint;

  /// No description provided for @navInternalStorage.
  ///
  /// In zh, this message translates to:
  /// **'内部存储'**
  String get navInternalStorage;

  /// No description provided for @navSystem.
  ///
  /// In zh, this message translates to:
  /// **'系统'**
  String get navSystem;

  /// No description provided for @navRoot.
  ///
  /// In zh, this message translates to:
  /// **'根目录 /'**
  String get navRoot;

  /// No description provided for @quickAccess.
  ///
  /// In zh, this message translates to:
  /// **'快捷访问'**
  String get quickAccess;

  /// No description provided for @notChargingStatus.
  ///
  /// In zh, this message translates to:
  /// **'未充电'**
  String get notChargingStatus;

  /// No description provided for @aboutApp.
  ///
  /// In zh, this message translates to:
  /// **'关于应用'**
  String get aboutApp;

  /// No description provided for @currentVersion.
  ///
  /// In zh, this message translates to:
  /// **'当前版本'**
  String get currentVersion;

  /// No description provided for @checking.
  ///
  /// In zh, this message translates to:
  /// **'检查中...'**
  String get checking;

  /// No description provided for @checkUpdate.
  ///
  /// In zh, this message translates to:
  /// **'检查更新'**
  String get checkUpdate;

  /// No description provided for @alreadyLatest.
  ///
  /// In zh, this message translates to:
  /// **'已是最新版本'**
  String get alreadyLatest;

  /// No description provided for @newVersionAvailable.
  ///
  /// In zh, this message translates to:
  /// **'发现新版本'**
  String get newVersionAvailable;

  /// No description provided for @newVersionMessage.
  ///
  /// In zh, this message translates to:
  /// **'新版本 {version} 已发布，是否前往下载？'**
  String newVersionMessage(String version);

  /// No description provided for @releaseNotes.
  ///
  /// In zh, this message translates to:
  /// **'更新日志'**
  String get releaseNotes;

  /// No description provided for @goToDownload.
  ///
  /// In zh, this message translates to:
  /// **'前往下载'**
  String get goToDownload;

  /// No description provided for @portReverse.
  ///
  /// In zh, this message translates to:
  /// **'端口映射'**
  String get portReverse;

  /// No description provided for @portNumber.
  ///
  /// In zh, this message translates to:
  /// **'端口号'**
  String get portNumber;

  /// No description provided for @devicePort.
  ///
  /// In zh, this message translates to:
  /// **'设备端口'**
  String get devicePort;

  /// No description provided for @hostPort.
  ///
  /// In zh, this message translates to:
  /// **'本机端口'**
  String get hostPort;

  /// No description provided for @portReverseAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get portReverseAdd;

  /// No description provided for @portReverseRemove.
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get portReverseRemove;

  /// No description provided for @portReverseFailed.
  ///
  /// In zh, this message translates to:
  /// **'端口映射失败'**
  String get portReverseFailed;

  /// No description provided for @portInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效端口号 (1-65535)'**
  String get portInvalid;

  /// No description provided for @portSameAsDevice.
  ///
  /// In zh, this message translates to:
  /// **'本机端口与设备端口相同'**
  String get portSameAsDevice;

  /// No description provided for @currentMappings.
  ///
  /// In zh, this message translates to:
  /// **'当前映射'**
  String get currentMappings;

  /// No description provided for @noMappings.
  ///
  /// In zh, this message translates to:
  /// **'暂无端口映射'**
  String get noMappings;

  /// No description provided for @removeAll.
  ///
  /// In zh, this message translates to:
  /// **'全部移除'**
  String get removeAll;

  /// No description provided for @autoMapping.
  ///
  /// In zh, this message translates to:
  /// **'连接设备自动映射'**
  String get autoMapping;

  /// No description provided for @autoMappingEnabled.
  ///
  /// In zh, this message translates to:
  /// **'已开启自动映射'**
  String get autoMappingEnabled;

  /// No description provided for @autoMappingDisabled.
  ///
  /// In zh, this message translates to:
  /// **'已关闭自动映射'**
  String get autoMappingDisabled;

  /// No description provided for @savedPorts.
  ///
  /// In zh, this message translates to:
  /// **'已保存的端口'**
  String get savedPorts;

  /// No description provided for @autoMappingApplied.
  ///
  /// In zh, this message translates to:
  /// **'已自动映射 {count} 个端口'**
  String autoMappingApplied(int count);

  /// No description provided for @editMapping.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get editMapping;

  /// No description provided for @portEnabled.
  ///
  /// In zh, this message translates to:
  /// **'已启用'**
  String get portEnabled;

  /// No description provided for @portDisabled.
  ///
  /// In zh, this message translates to:
  /// **'已禁用'**
  String get portDisabled;

  /// No description provided for @launchEmulator.
  ///
  /// In zh, this message translates to:
  /// **'启动模拟器'**
  String get launchEmulator;

  /// No description provided for @noEmulatorFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到可用的模拟器'**
  String get noEmulatorFound;

  /// No description provided for @emulatorNotFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到 emulator，请确认 Android SDK 已安装'**
  String get emulatorNotFound;

  /// No description provided for @emulatorLaunching.
  ///
  /// In zh, this message translates to:
  /// **'正在启动模拟器: {name}'**
  String emulatorLaunching(String name);

  /// No description provided for @emulatorLaunchFailed.
  ///
  /// In zh, this message translates to:
  /// **'启动模拟器失败'**
  String get emulatorLaunchFailed;

  /// No description provided for @selectEmulator.
  ///
  /// In zh, this message translates to:
  /// **'选择模拟器'**
  String get selectEmulator;

  /// No description provided for @createEmulator.
  ///
  /// In zh, this message translates to:
  /// **'创建模拟器'**
  String get createEmulator;

  /// No description provided for @deleteEmulator.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get deleteEmulator;

  /// No description provided for @avdName.
  ///
  /// In zh, this message translates to:
  /// **'模拟器名称'**
  String get avdName;

  /// No description provided for @avdNameHint.
  ///
  /// In zh, this message translates to:
  /// **'输入名称(英文，无空格)'**
  String get avdNameHint;

  /// No description provided for @systemImage.
  ///
  /// In zh, this message translates to:
  /// **'系统镜像'**
  String get systemImage;

  /// No description provided for @deviceProfile.
  ///
  /// In zh, this message translates to:
  /// **'设备型号'**
  String get deviceProfile;

  /// No description provided for @create.
  ///
  /// In zh, this message translates to:
  /// **'创建'**
  String get create;

  /// No description provided for @creating.
  ///
  /// In zh, this message translates to:
  /// **'创建中...'**
  String get creating;

  /// No description provided for @createSuccess.
  ///
  /// In zh, this message translates to:
  /// **'模拟器创建成功'**
  String get createSuccess;

  /// No description provided for @createFailed.
  ///
  /// In zh, this message translates to:
  /// **'创建失败'**
  String get createFailed;

  /// No description provided for @deleteConfirmEmulator.
  ///
  /// In zh, this message translates to:
  /// **'确定删除模拟器 {name} 吗？'**
  String deleteConfirmEmulator(String name);

  /// No description provided for @noSystemImages.
  ///
  /// In zh, this message translates to:
  /// **'未找到系统镜像，请先通过 SDK Manager 下载'**
  String get noSystemImages;

  /// No description provided for @noDeviceProfiles.
  ///
  /// In zh, this message translates to:
  /// **'未找到设备型号'**
  String get noDeviceProfiles;

  /// No description provided for @avdManagerNotFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到 avdmanager，请确认 Android SDK cmdline-tools 已安装'**
  String get avdManagerNotFound;

  /// No description provided for @usbInternet.
  ///
  /// In zh, this message translates to:
  /// **'USB共享上网'**
  String get usbInternet;

  /// No description provided for @usbInternetStart.
  ///
  /// In zh, this message translates to:
  /// **'开启USB上网'**
  String get usbInternetStart;

  /// No description provided for @usbInternetStop.
  ///
  /// In zh, this message translates to:
  /// **'关闭USB上网'**
  String get usbInternetStop;

  /// No description provided for @usbInternetRunning.
  ///
  /// In zh, this message translates to:
  /// **'USB上网运行中'**
  String get usbInternetRunning;

  /// No description provided for @usbInternetStopped.
  ///
  /// In zh, this message translates to:
  /// **'USB上网已关闭'**
  String get usbInternetStopped;

  /// No description provided for @usbInternetStartFailed.
  ///
  /// In zh, this message translates to:
  /// **'USB上网启动失败: {error}'**
  String usbInternetStartFailed(String error);

  /// No description provided for @usbInternetNotAvailable.
  ///
  /// In zh, this message translates to:
  /// **'gnirehtet 未找到，请将 gnirehtet 可执行文件放入系统 PATH 或联系开发者'**
  String get usbInternetNotAvailable;

  /// No description provided for @usbInternetExtracting.
  ///
  /// In zh, this message translates to:
  /// **'正在准备 gnirehtet...'**
  String get usbInternetExtracting;

  /// No description provided for @usbInternetDesc.
  ///
  /// In zh, this message translates to:
  /// **'通过USB让手机使用电脑的网络上网'**
  String get usbInternetDesc;

  /// No description provided for @dropFilesHere.
  ///
  /// In zh, this message translates to:
  /// **'拖拽文件到此处上传'**
  String get dropFilesHere;

  /// No description provided for @uploading.
  ///
  /// In zh, this message translates to:
  /// **'上传中...'**
  String get uploading;

  /// No description provided for @uploadedCount.
  ///
  /// In zh, this message translates to:
  /// **'已上传 {count} 个文件'**
  String uploadedCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
