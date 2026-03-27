class AppInfo {
  final String appName;
  final String packageName;

  const AppInfo({required this.appName, required this.packageName});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppInfo && packageName == other.packageName;

  @override
  int get hashCode => packageName.hashCode;
}

class AppInfoData {
  final String packageName;
  final String versionName;
  final String versionCode;
  final String uid;
  final bool isSystemApp;
  final String targetSdk;
  final String minSdk;
  final String firstInstallTime;
  final String lastUpdateTime;
  final String supportedAbi;

  const AppInfoData({
    this.packageName = '',
    this.versionName = '',
    this.versionCode = '',
    this.uid = '',
    this.isSystemApp = false,
    this.targetSdk = '',
    this.minSdk = '',
    this.firstInstallTime = '',
    this.lastUpdateTime = '',
    this.supportedAbi = '',
  });
}
