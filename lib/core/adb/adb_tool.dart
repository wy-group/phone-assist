import 'dart:async';
import 'dart:io';

import 'adb_path_manager.dart';
import 'adb_result.dart';

class AdbTool {
  static String? selectedDeviceId;

  /// Escape a string for safe use inside single quotes in a POSIX shell command.
  static String _shellEscape(String s) =>
      "'${s.replaceAll("'", "'\\''")}'";

  /// Validate Android package name format.
  static bool _isValidPackageName(String name) =>
      RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)+$').hasMatch(name);

  // ---------- core execution ----------

  static const _commandTimeout = Duration(seconds: 30);

  static Future<AdbResult> _executeCommand(List<String> args) async {
    try {
      var adbPath = AdbPathManager.currentAdbPath;
      if (adbPath == null) {
        try {
          adbPath = await AdbPathManager.getAdbPath();
        } catch (_) {
          adbPath = await AdbPathManager.findFromSystem();
        }
      }
      if (adbPath == null) return AdbResult.fail('ADB path not found');

      final result = await Process.run(adbPath, args).timeout(_commandTimeout);
      final stdout = result.stdout.toString().trim();
      final stderr = result.stderr.toString().trim();
      final output = stderr.isEmpty ? stdout : '$stdout\n$stderr'.trim();
      if (result.exitCode == 0) {
        return AdbResult.ok(output);
      }
      return AdbResult(
        success: false,
        output: output,
        errorMessage: stderr.isNotEmpty ? stderr : 'Exit code: ${result.exitCode}',
      );
    } on TimeoutException {
      return AdbResult.fail('Command timed out');
    } catch (e) {
      return AdbResult.fail('Execution failed: $e');
    }
  }

  static List<String> _deviceArgs([String? deviceId]) {
    final id = deviceId ?? selectedDeviceId;
    return (id != null && id.isNotEmpty) ? ['-s', id] : [];
  }

  // ---------- shell ----------

  static Future<AdbResult> execShell(String command, [String? deviceId]) {
    return _executeCommand([
      ..._deviceArgs(deviceId),
      'shell',
      command,
    ]);
  }

  static Future<String> exec(String command, [String? deviceId]) async {
    final r = await execShell(command, deviceId);
    return r.output;
  }

  // ---------- device ----------

  static Future<List<String>> getConnectedDevices() async {
    final result = await _executeCommand(['devices']);
    if (!result.success) return [];
    return result.output
        .split('\n')
        .skip(1)
        .map((l) => l.trim().split(RegExp(r'\s+')))
        .where((p) => p.length >= 2 && p[1] == 'device')
        .map((p) => p[0])
        .toList();
  }

  static Future<AdbResult> disconnectDevice(String deviceId) {
    return _executeCommand(['disconnect', deviceId]);
  }

  // ---------- screenshot ----------

  static Future<bool> takeScreenshot(String savePath, [String? deviceId]) async {
    final id = deviceId ?? selectedDeviceId;
    if (id == null || id.isEmpty) return false;
    try {
      final remote = '/sdcard/screen_${DateTime.now().millisecondsSinceEpoch}.png';
      final args = _deviceArgs(id);
      await _executeCommand([...args, 'shell', 'screencap', '-p', remote]);
      final pull = await _executeCommand([...args, 'pull', remote, savePath]);
      await _executeCommand([...args, 'shell', 'rm', remote]);
      return pull.success;
    } catch (e) {
      return false;
    }
  }

  // ---------- install / uninstall ----------

  static Future<bool> installApk(String apkPath, [String? deviceId]) async {
    final id = deviceId ?? selectedDeviceId;
    if (id == null || id.isEmpty) return false;
    final r = await _executeCommand([..._deviceArgs(id), 'install', '-r', apkPath]);
    return r.success && r.output.contains('Success');
  }

  static Future<bool> uninstallApp(String packageName, [String? deviceId]) async {
    final id = deviceId ?? selectedDeviceId;
    if (id == null || id.isEmpty) return false;
    if (!_isValidPackageName(packageName)) return false;
    final r = await _executeCommand([..._deviceArgs(id), 'uninstall', packageName]);
    return r.success && r.output.contains('Success');
  }

  // ---------- launch app ----------

  static Future<bool> launchApp(String packageName, [String? deviceId]) async {
    if (!_isValidPackageName(packageName)) return false;
    final r = await execShell(
      'am start -n \$(cmd package resolve-activity --brief $packageName | tail -n 1)',
      deviceId,
    );
    if (r.success && !r.output.contains('Error')) return true;
    // Fallback: use monkey as last resort
    final r2 = await execShell(
      'monkey -p $packageName -c android.intent.category.LAUNCHER 1',
      deviceId,
    );
    return r2.success;
  }

  // ---------- input ----------

  static Future<bool> inputText(String text, [String? deviceId]) async {
    final id = deviceId ?? selectedDeviceId;
    if (id == null || id.isEmpty) return false;
    // Escape special characters for ADB input text:
    // space -> %s, & -> \&, < -> \<, > -> \>, etc.
    final processed = text
        .replaceAll('\\', '\\\\')
        .replaceAll(' ', '%s')
        .replaceAll('&', '\\&')
        .replaceAll('<', '\\<')
        .replaceAll('>', '\\>')
        .replaceAll('(', '\\(')
        .replaceAll(')', '\\)')
        .replaceAll(';', '\\;')
        .replaceAll('|', '\\|')
        .replaceAll("'", "\\'")
        .replaceAll('"', '\\"');
    final r = await _executeCommand([
      ..._deviceArgs(id),
      'shell',
      'input',
      'text',
      processed,
    ]);
    return r.success;
  }

  // ---------- activity ----------

  static Future<String?> getCurrentActivity([String? deviceId]) async {
    final id = deviceId ?? selectedDeviceId;
    if (id == null || id.isEmpty) return null;
    final r = await execShell('dumpsys activity activities', id);
    final match = RegExp(r'ResumedActivity:.* ([\w\.]+\/[\w\.\$]+)').firstMatch(r.output);
    return match?.group(1);
  }

  // ---------- pull file ----------

  static Future<bool> pullFile(String devicePath, String localPath, [String? deviceId]) async {
    final id = deviceId ?? selectedDeviceId;
    if (id == null || id.isEmpty) return false;
    final r = await _executeCommand([..._deviceArgs(id), 'pull', devicePath, localPath]);
    return r.success;
  }

  // ---------- file browser ----------

  static Future<AdbResult> listFiles(String path, [String? deviceId]) {
    return execShell('ls -la ${_shellEscape(path)}', deviceId);
  }

  static Future<AdbResult> pushFile(String localPath, String remotePath,
      [String? deviceId]) {
    final id = deviceId ?? selectedDeviceId;
    return _executeCommand([..._deviceArgs(id), 'push', localPath, remotePath]);
  }

  static Future<AdbResult> deleteFile(String remotePath, [String? deviceId]) {
    return execShell('rm -rf ${_shellEscape(remotePath)}', deviceId);
  }

  static Future<AdbResult> createDirectory(String remotePath,
      [String? deviceId]) {
    return execShell('mkdir -p ${_shellEscape(remotePath)}', deviceId);
  }

  // ---------- screen mirror ----------

  static Future<List<int>?> screencapBytes([String? deviceId]) async {
    try {
      final adbPath =
          AdbPathManager.currentAdbPath ?? await AdbPathManager.getAdbPath();
      if (adbPath == null) return null;

      final id = deviceId ?? selectedDeviceId;
      final args = [
        if (id != null && id.isNotEmpty) ...['-s', id],
        'exec-out',
        'screencap',
        '-p',
      ];
      final result = await Process.run(adbPath, args,
          stdoutEncoding: null, stderrEncoding: null);
      if (result.exitCode != 0) return null;
      final bytes = result.stdout as List<int>;
      if (bytes.length < 100) return null; // too small, likely error
      return bytes;
    } catch (e) {
      return null;
    }
  }

  static Future<(int, int)?> getScreenResolution([String? deviceId]) async {
    final r = await execShell('wm size', deviceId);
    // Output: "Physical size: 1080x2400"
    final match = RegExp(r'(\d+)x(\d+)').firstMatch(r.output);
    final w = match?.group(1);
    final h = match?.group(2);
    if (w == null || h == null) return null;
    final width = int.tryParse(w);
    final height = int.tryParse(h);
    if (width == null || height == null || width <= 0 || height <= 0) return null;
    return (width, height);
  }

  static Future<bool> inputTap(int x, int y, [String? deviceId]) async {
    final r = await execShell('input tap $x $y', deviceId);
    return r.success;
  }

  static Future<bool> inputSwipe(
      int x1, int y1, int x2, int y2, int durationMs,
      [String? deviceId]) async {
    final r = await execShell(
        'input swipe $x1 $y1 $x2 $y2 $durationMs', deviceId);
    return r.success;
  }

  static Future<bool> inputKeyEvent(int keyCode, [String? deviceId]) async {
    final r = await execShell('input keyevent $keyCode', deviceId);
    return r.success;
  }

  // ---------- port reverse ----------

  static Future<AdbResult> reverseAdd(int remotePort, int localPort,
      [String? deviceId]) {
    return _executeCommand([
      ..._deviceArgs(deviceId),
      'reverse',
      'tcp:$remotePort',
      'tcp:$localPort',
    ]);
  }

  static Future<AdbResult> reverseRemove(int remotePort, [String? deviceId]) {
    return _executeCommand([
      ..._deviceArgs(deviceId),
      'reverse',
      '--remove',
      'tcp:$remotePort',
    ]);
  }

  static Future<AdbResult> reverseRemoveAll([String? deviceId]) {
    return _executeCommand([
      ..._deviceArgs(deviceId),
      'reverse',
      '--remove-all',
    ]);
  }

  static Future<List<String>> reverseList([String? deviceId]) async {
    final r = await _executeCommand([
      ..._deviceArgs(deviceId),
      'reverse',
      '--list',
    ]);
    if (!r.success || r.output.isEmpty) return [];
    return r.output
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
  }

  // ---------- raw adb command ----------

  static Future<String> executeRaw(List<String> args) async {
    final r = await _executeCommand(args);
    return r.output;
  }
}
