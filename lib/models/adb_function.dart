import 'package:flutter/material.dart';

enum AdbFunctionType {
  // common
  installApk,
  inputText,
  screenshot,
  viewCurrentActivity,
  readClipboard,
  portReverse,
  // system
  rebootDevice,
  isRooted,
  wifiInfo,
  cpuInfo,
  networkStatus,
  batteryStatus,
  screenResolution,
  developerOptions,
  usbInternet,
  // app
  uninstall,
  launch,
  forceStop,
  restartApp,
  clearData,
  clearAndRestart,
  resetPermissions,
  resetPermissionsAndRestart,
  grantAllPermissions,
  getPath,
  exportApk,
  getAppSize,
}

class AdbFunction {
  final String title;
  final IconData icon;
  final AdbFunctionType type;

  const AdbFunction({
    required this.title,
    required this.icon,
    required this.type,
  });
}
