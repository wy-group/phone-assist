// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get common => 'Common';

  @override
  String get app => 'Apps';

  @override
  String get settings => 'Settings';

  @override
  String get selectDevice => 'Select Device';

  @override
  String get noDevice => 'No Device';

  @override
  String get noDeviceAvailable => 'No devices available';

  @override
  String get refresh => 'Refresh';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get cpu => 'CPU';

  @override
  String get memoryUsage => 'Memory Usage';

  @override
  String get storageUsage => 'Storage Usage';

  @override
  String get battery => 'Battery';

  @override
  String get deviceInfo => 'Device Info';

  @override
  String get selectDeviceHint =>
      'Please select a device to view its information.';

  @override
  String get noDeviceInfo => 'Unable to retrieve device details.';

  @override
  String get commonFunctions => 'Common Functions';

  @override
  String get installApp => 'Install App';

  @override
  String get installing => 'Installing...';

  @override
  String get installSuccess => 'Installation successful';

  @override
  String get installFailed => 'Installation failed';

  @override
  String get apkNotSelected => 'No APK file selected or selection is invalid.';

  @override
  String get inputText => 'Input Text';

  @override
  String get screenshot => 'Take Screenshot';

  @override
  String get folderNotSelected => 'No folder selected';

  @override
  String get screenshotSuccess => 'Screenshot saved successfully!';

  @override
  String get screenshotFailed => 'Screenshot failed';

  @override
  String get viewActivity => 'View Activity';

  @override
  String get readClipboard => 'Read Clipboard';

  @override
  String currentActivity(String activity) {
    return 'Current Activity:\n\n$activity';
  }

  @override
  String get activityNotFound => 'Unable to get Activity';

  @override
  String get systemFunctions => 'System Functions';

  @override
  String get rebootDevice => 'Reboot Device';

  @override
  String get isRooted => 'Is Rooted';

  @override
  String get wifiInfo => 'WiFi Info';

  @override
  String get cpuInfo => 'CPU Info';

  @override
  String get networkStatus => 'Network Status';

  @override
  String get batteryStatus => 'Battery Status';

  @override
  String get screenResolution => 'Screen Resolution';

  @override
  String get developerOptions => 'Developer Options';

  @override
  String get inputHint => 'Please enter text';

  @override
  String get escapeSpaces => 'Escape spaces (%s)';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get tipTitle => 'Tip';

  @override
  String get selectAApp => 'Please select an app';

  @override
  String get selectApp => 'Select App';

  @override
  String get appInfoSectionTitle => 'App Information';

  @override
  String get appFunctionsSectionTitle => 'App Functions';

  @override
  String get uninstallApp => 'Uninstall App';

  @override
  String get launchApp => 'Launch App';

  @override
  String get stopApp => 'Stop App';

  @override
  String get restartApp => 'Restart App';

  @override
  String get clearData => 'Clear Data';

  @override
  String get clearAndRestart => 'Clear and Restart';

  @override
  String get resetPermissions => 'Reset Permissions';

  @override
  String get resetPermissionsAndRestart => 'Reset Permissions and Restart';

  @override
  String get grantAllPermissions => 'Grant All Permissions';

  @override
  String get viewInstallPath => 'View Install Path';

  @override
  String get exportApk => 'Export APK';

  @override
  String get appSize => 'App Size';

  @override
  String get dialogSelectAppFirst => 'Please select an app first';

  @override
  String dialogUninstallSuccess(String name) {
    return 'Uninstall successful: $name';
  }

  @override
  String get dialogUninstallFailed => 'Uninstall failed';

  @override
  String dialogLaunchSuccess(String name) {
    return 'Launch successful: $name';
  }

  @override
  String get dialogLaunchFailed => 'Launch failed';

  @override
  String dialogStopSuccess(String name) {
    return 'App stopped: $name';
  }

  @override
  String get dialogStopFailed => 'Stop failed';

  @override
  String dialogRestartSuccess(String name) {
    return 'App restarted: $name';
  }

  @override
  String dialogClearSuccess(String name) {
    return 'Clear successful: $name';
  }

  @override
  String get dialogClearFailed => 'Clear failed';

  @override
  String dialogClearAndRestartSuccess(String name) {
    return 'Clear and restart successful: $name';
  }

  @override
  String dialogResetPermissionsSuccess(String name) {
    return 'Permissions reset: $name';
  }

  @override
  String get dialogResetPermissionsFailed => 'Reset failed';

  @override
  String dialogResetPermissionsAndRestartSuccess(String name) {
    return 'Permissions reset and restarted: $name';
  }

  @override
  String dialogGrantSuccess(String name) {
    return 'Grant completed: $name';
  }

  @override
  String get dialogGrantFailed => 'Grant failed';

  @override
  String get dialogGetPathFailed => 'Failed to get path';

  @override
  String dialogExportSuccess(String path) {
    return 'Export successful: $path';
  }

  @override
  String get dialogExportFailed => 'Export failed';

  @override
  String get dialogNoExportPath => 'No export path selected';

  @override
  String get dialogGetInstallPathFailed => 'Failed to get install path';

  @override
  String get dialogQueryFailed => 'Query failed';

  @override
  String dialogOperationSuccess(String result) {
    return 'Operation successful: $result';
  }

  @override
  String dialogOperationFailed(String error) {
    return 'Operation failed: $error';
  }

  @override
  String get dialogUnknownError => 'Unknown error';

  @override
  String get appInfoNoDetail => 'Unable to retrieve app details.';

  @override
  String get appInfoPlaceholder =>
      'Please select an app to view its information.';

  @override
  String get adbPathSetting => 'ADB Path Setting';

  @override
  String get currentAdbPath => 'Current ADB Path';

  @override
  String get selectAdbPath => 'Select ADB Path';

  @override
  String get adbPathSetSuccess => 'ADB path set successfully!';

  @override
  String get languageSetting => 'Language Setting';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get chinese => '中文';

  @override
  String get english => 'English';

  @override
  String get languageChanged => 'Language changed successfully!';

  @override
  String get restartRequired =>
      'Please restart the application to apply language changes.';

  @override
  String get notSet => 'Not Set';

  @override
  String get unknown => 'Unknown';

  @override
  String get none => 'None';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get loading => 'Loading...';

  @override
  String get noAppsFound => 'No apps found';

  @override
  String get searchApp => 'Search apps...';

  @override
  String get inputSuccess => 'Input successful';

  @override
  String get inputFailed => 'Input failed';

  @override
  String get androidVersion => 'Android Version';

  @override
  String get sdkVersion => 'SDK';

  @override
  String get deviceModel => 'Device Model';

  @override
  String get manufacturer => 'Manufacturer';

  @override
  String get romVersion => 'ROM Version';

  @override
  String get buildFingerprint => 'Build Fingerprint';

  @override
  String get ipAddress => 'IP Address';

  @override
  String get macAddress => 'MAC Address';

  @override
  String get batteryLevel => 'Battery';

  @override
  String get cpuUsage => 'CPU';

  @override
  String get memory => 'Memory';

  @override
  String get storage => 'Storage';

  @override
  String get chargingStatus => 'Charging';

  @override
  String get dischargingStatus => 'Discharging';

  @override
  String get fullStatus => 'Full';

  @override
  String get unknownStatus => 'Unknown';

  @override
  String get adbPathFound => 'ADB Path';

  @override
  String get adbNotFound => 'Valid ADB not found, please set manually';

  @override
  String get packageName => 'Package Name';

  @override
  String get versionName => 'Version Name';

  @override
  String get versionCode => 'Version Code';

  @override
  String get uid => 'UID';

  @override
  String get isSystemApp => 'Is System App';

  @override
  String get targetSdk => 'Target SDK';

  @override
  String get minSdk => 'Min SDK Version';

  @override
  String get firstInstallTime => 'First Install Time';

  @override
  String get lastUpdateTime => 'Last Update Time';

  @override
  String get supportedAbi => 'Supported ABI';

  @override
  String get adbPathLabel => 'ADB Path';

  @override
  String get selectAdbIconDesc => 'Select ADB';

  @override
  String adbPathSuccessMessage(String path) {
    return 'ADB path set successfully:\n$path';
  }

  @override
  String get fileBrowser => 'Files';

  @override
  String get fileBrowserTitle => 'File Browser';

  @override
  String get noDeviceConnected => 'Please connect a device first';

  @override
  String get parentDirectory => 'Parent Directory';

  @override
  String get currentPath => 'Current Path';

  @override
  String get fileName => 'Name';

  @override
  String get fileSize => 'Size';

  @override
  String get fileDate => 'Date';

  @override
  String get filePermissions => 'Permissions';

  @override
  String get downloadFile => 'Download';

  @override
  String get uploadFile => 'Upload';

  @override
  String get deleteFile => 'Delete';

  @override
  String get createFolder => 'New Folder';

  @override
  String get refreshFiles => 'Refresh';

  @override
  String get folderName => 'Folder name';

  @override
  String get folderNameHint => 'Enter folder name';

  @override
  String get createFolderSuccess => 'Folder created';

  @override
  String get createFolderFailed => 'Failed to create folder';

  @override
  String deleteConfirm(String name) {
    return 'Are you sure you want to delete $name?';
  }

  @override
  String get deleteSuccess => 'Deleted successfully';

  @override
  String get deleteFailed => 'Delete failed';

  @override
  String downloadSuccess(String path) {
    return 'Downloaded to: $path';
  }

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get uploadSuccess => 'Upload successful';

  @override
  String get uploadFailed => 'Upload failed';

  @override
  String get searchHint => 'Search current directory...';

  @override
  String searchResultCount(int count) {
    return '$count items found';
  }

  @override
  String get emptyDirectory => 'Empty directory';

  @override
  String get loadFailed => 'Load failed';

  @override
  String get screenMirror => 'Mirror';

  @override
  String get startMirror => 'Start Mirror';

  @override
  String get stopMirror => 'Stop Mirror';

  @override
  String get captureOnce => 'Capture';

  @override
  String get refreshRate => 'Refresh Rate';

  @override
  String get mirrorPlaceholder => 'Click Start Mirror to preview phone screen';

  @override
  String get screencapMode => 'Screenshot';

  @override
  String get scrcpyMode => 'scrcpy';

  @override
  String get scrcpyRunning => 'scrcpy is running...';

  @override
  String get scrcpyRunningHint => 'Use the scrcpy window to control the phone';

  @override
  String get scrcpyAvailableHint => 'scrcpy detected, switch for high FPS mode';

  @override
  String get volumeUp => 'Volume Up';

  @override
  String get volumeDown => 'Volume Down';

  @override
  String get power => 'Power';

  @override
  String get backButton => 'Back';

  @override
  String get homeButton => 'Home';

  @override
  String get recentsButton => 'Recents';

  @override
  String get popoutWindow => 'Pop Out';

  @override
  String get backToEmbed => 'Back to main window';

  @override
  String get screenScale => 'Scale';

  @override
  String get mirrorPoppedOut => 'Mirror is running in a separate window';

  @override
  String get mirrorPoppedOutHint =>
      'Close the window and click recall to return';

  @override
  String get navInternalStorage => 'Internal Storage';

  @override
  String get navSystem => 'System';

  @override
  String get navRoot => 'Root /';

  @override
  String get quickAccess => 'Quick Access';

  @override
  String get notChargingStatus => 'Not Charging';

  @override
  String get aboutApp => 'About';

  @override
  String get currentVersion => 'Current Version';

  @override
  String get checking => 'Checking...';

  @override
  String get checkUpdate => 'Check Update';

  @override
  String get alreadyLatest => 'Already up to date';

  @override
  String get newVersionAvailable => 'New Version Available';

  @override
  String newVersionMessage(String version) {
    return 'Version $version is available. Go to download?';
  }

  @override
  String get releaseNotes => 'Release Notes';

  @override
  String get goToDownload => 'Download';

  @override
  String get portReverse => 'Port Mapping';

  @override
  String get portNumber => 'Port';

  @override
  String get devicePort => 'Device Port';

  @override
  String get hostPort => 'Host Port';

  @override
  String get portReverseAdd => 'Add';

  @override
  String get portReverseRemove => 'Remove';

  @override
  String get portReverseFailed => 'Port mapping failed';

  @override
  String get portInvalid => 'Please enter a valid port (1-65535)';

  @override
  String get portSameAsDevice => 'Host port same as device port';

  @override
  String get currentMappings => 'Current Mappings';

  @override
  String get noMappings => 'No port mappings';

  @override
  String get removeAll => 'Remove All';

  @override
  String get autoMapping => 'Auto map on device connect';

  @override
  String get autoMappingEnabled => 'Auto mapping enabled';

  @override
  String get autoMappingDisabled => 'Auto mapping disabled';

  @override
  String get savedPorts => 'Saved Ports';

  @override
  String autoMappingApplied(int count) {
    return 'Auto mapped $count ports';
  }

  @override
  String get editMapping => 'Edit';

  @override
  String get portEnabled => 'Enabled';

  @override
  String get portDisabled => 'Disabled';

  @override
  String get launchEmulator => 'Launch Emulator';

  @override
  String get noEmulatorFound => 'No emulators available';

  @override
  String get emulatorNotFound =>
      'Emulator not found, please verify Android SDK is installed';

  @override
  String emulatorLaunching(String name) {
    return 'Launching emulator: $name';
  }

  @override
  String get emulatorLaunchFailed => 'Failed to launch emulator';

  @override
  String get selectEmulator => 'Select Emulator';

  @override
  String get createEmulator => 'Create Emulator';

  @override
  String get deleteEmulator => 'Delete';

  @override
  String get avdName => 'Emulator Name';

  @override
  String get avdNameHint => 'Enter name (letters, no spaces)';

  @override
  String get systemImage => 'System Image';

  @override
  String get deviceProfile => 'Device Profile';

  @override
  String get create => 'Create';

  @override
  String get creating => 'Creating...';

  @override
  String get createSuccess => 'Emulator created successfully';

  @override
  String get createFailed => 'Create failed';

  @override
  String deleteConfirmEmulator(String name) {
    return 'Delete emulator $name?';
  }

  @override
  String get noSystemImages =>
      'No system images found, please download via SDK Manager';

  @override
  String get noDeviceProfiles => 'No device profiles found';

  @override
  String get avdManagerNotFound =>
      'avdmanager not found, please install Android SDK cmdline-tools';

  @override
  String get usbInternet => 'USB Internet';

  @override
  String get usbInternetStart => 'Enable USB Internet';

  @override
  String get usbInternetStop => 'Disable USB Internet';

  @override
  String get usbInternetRunning => 'USB internet is running';

  @override
  String get usbInternetStopped => 'USB internet stopped';

  @override
  String usbInternetStartFailed(String error) {
    return 'USB internet failed: $error';
  }

  @override
  String get usbInternetNotAvailable =>
      'gnirehtet not found. Place the gnirehtet binary in system PATH or contact developer';

  @override
  String get usbInternetExtracting => 'Preparing gnirehtet...';

  @override
  String get usbInternetDesc => 'Share computer internet with phone via USB';

  @override
  String get dropFilesHere => 'Drop files here to upload';

  @override
  String get uploading => 'Uploading...';

  @override
  String uploadedCount(int count) {
    return 'Uploaded $count files';
  }
}
