import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

class AdbPathManager {
  static const _prefKey = 'adb_path';
  static String? _cachedPath;

  static String? get currentAdbPath => _cachedPath;

  /// Set path directly without SharedPreferences (for sub-windows)
  static void setPathDirectly(String path) {
    _cachedPath = path;
  }

  /// Find ADB from system PATH only (no SharedPreferences)
  static Future<String?> findFromSystem() async {
    final path = await _getAdbFromSystemPath();
    if (path != null) {
      _cachedPath = path;
      return path;
    }
    final common = await _findAdbInCommonPaths();
    if (common != null) {
      _cachedPath = common;
      return common;
    }
    return null;
  }

  static Future<String?> getAdbPath() async {
    // 1. cached
    if (_cachedPath != null && await _isValidAdb(_cachedPath!)) {
      return _cachedPath;
    }

    // 2. saved preference
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved != null && await _isValidAdb(saved)) {
      _cachedPath = saved;
      return saved;
    }

    // 3. system PATH
    final systemPath = await _getAdbFromSystemPath();
    if (systemPath != null) {
      await setAdbPath(systemPath);
      return systemPath;
    }

    // 4. common paths
    final commonPath = await _findAdbInCommonPaths();
    if (commonPath != null) {
      await setAdbPath(commonPath);
      return commonPath;
    }

    return null;
  }

  static Future<bool> setAdbPath(String path) async {
    if (await _isValidAdb(path)) {
      _cachedPath = path;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, path);
      return true;
    }
    return false;
  }

  /// Force set path without validation (for sandbox environments)
  static Future<void> forceSetPath(String path) async {
    _cachedPath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, path);
  }

  static Future<void> reset() async {
    _cachedPath = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefKey);
  }

  static Future<bool> _isValidAdb(String path) async {
    try {
      if (path.isEmpty) return false;
      final file = File(path);
      if (!await file.exists()) return false;

      final result = await Process.run(path, ['version'])
          .timeout(const Duration(seconds: 5));
      return result.exitCode == 0 &&
          result.stdout.toString().contains('Android Debug Bridge');
    } catch (e) {
      return false;
    }
  }

  static Future<String?> _getAdbFromSystemPath() async {
    try {
      final isWindows = Platform.isWindows;
      final cmd = isWindows ? 'where' : 'which';
      final result = await Process.run(cmd, ['adb']);
      if (result.exitCode == 0) {
        final path = result.stdout.toString().trim().split('\n').first.trim();
        if (path.isNotEmpty && await _isValidAdb(path)) return path;
      }
    } catch (e) {
      // Failed to locate adb from system PATH
    }
    return null;
  }

  static Future<String?> _findAdbInCommonPaths() async {
    final userName = Platform.environment['USER'] ??
        Platform.environment['USERNAME'];
    final paths = <String>[];

    if (Platform.isMacOS) {
      if (userName != null && userName.isNotEmpty) {
        paths.add('/Users/$userName/Library/Android/sdk/platform-tools/adb');
      }
      paths.addAll([
        '/opt/homebrew/bin/adb',
        '/usr/local/bin/adb',
      ]);
    } else if (Platform.isWindows) {
      if (userName != null && userName.isNotEmpty) {
        paths.add(
            'C:\\Users\\$userName\\AppData\\Local\\Android\\sdk\\platform-tools\\adb.exe');
      }
      paths.add(
          'C:\\Program Files (x86)\\Android\\android-sdk\\platform-tools\\adb.exe');
    } else {
      if (userName != null && userName.isNotEmpty) {
        paths.add('/home/$userName/Android/Sdk/platform-tools/adb');
      }
      paths.addAll([
        '/usr/local/bin/adb',
        '/usr/bin/adb',
      ]);
    }

    for (final path in paths) {
      if (await _isValidAdb(path)) return path;
    }
    return null;
  }
}
