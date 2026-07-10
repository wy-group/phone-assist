import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'adb_path_manager.dart';
import 'adb_result.dart';

class AdbTool {
  static String? selectedDeviceId;

  /// Escape a string for safe use inside single quotes in a POSIX shell command.
  static String _shellEscape(String s) =>
      "'${s.replaceAll("'", "'\\''")}'";

  /// Validate Android package name format.
  static bool isValidPackageName(String name) =>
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

  /// True for devices connected over the network (ip:port or mDNS),
  /// where large raw transfers are slower than PNG.
  static bool isNetworkDevice(String? deviceId) {
    final id = deviceId ?? selectedDeviceId;
    if (id == null) return false;
    return id.contains(':') || id.contains('._tcp');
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

  /// Parse `adb devices` output into ready-to-use device serials.
  /// Skips the header, daemon-startup noise and non-ready states
  /// (offline / unauthorized / ...).
  static List<String> parseDevicesOutput(String output) {
    return output
        .split('\n')
        .map((l) => l.trim().split(RegExp(r'\s+')))
        .where((p) => p.length >= 2 && p[1] == 'device')
        .map((p) => p[0])
        .toList();
  }

  static Future<List<String>> getConnectedDevices() async {
    final result = await _executeCommand(['devices']);
    if (!result.success) return [];
    return parseDevicesOutput(result.output);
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
    if (!isValidPackageName(packageName)) return false;
    final r = await _executeCommand([..._deviceArgs(id), 'uninstall', packageName]);
    return r.success && r.output.contains('Success');
  }

  // ---------- launch app ----------

  static Future<bool> launchApp(String packageName, [String? deviceId]) async {
    if (!isValidPackageName(packageName)) return false;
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

  /// Escape special characters for `adb shell input text`:
  /// space -> %s, & -> \&, < -> \<, > -> \>, etc.
  static String escapeInputText(String text) {
    return text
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
  }

  static Future<bool> inputText(String text, [String? deviceId]) async {
    final id = deviceId ?? selectedDeviceId;
    if (id == null || id.isEmpty) return false;
    final processed = escapeInputText(text);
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

  static Future<Uint8List?> _execOutBytes(List<String> args) async {
    try {
      final adbPath =
          AdbPathManager.currentAdbPath ?? await AdbPathManager.getAdbPath();
      if (adbPath == null) return null;
      final result = await Process.run(adbPath, args,
              stdoutEncoding: null, stderrEncoding: null)
          .timeout(_commandTimeout);
      if (result.exitCode != 0) return null;
      final out = result.stdout as List<int>;
      return out is Uint8List ? out : Uint8List.fromList(out);
    } catch (e) {
      return null;
    }
  }

  static Future<Uint8List?> screencapBytes([String? deviceId]) async {
    final bytes = await _execOutBytes([
      ..._deviceArgs(deviceId),
      'exec-out',
      'screencap',
      '-p',
    ]);
    if (bytes == null || bytes.length < 100) return null; // too small, likely error
    return bytes;
  }

  /// Parse the output of `screencap` (no `-p`) into (width, height, rgba).
  /// Header: width, height, format (all uint32 LE), plus colorspace on
  /// API 28+. Format 1 = RGBA_8888. Returns null for anything that isn't
  /// tightly-packed RGBA_8888.
  static (int, int, Uint8List)? parseRawScreencap(Uint8List bytes) {
    if (bytes.length < 16) return null;
    final header = ByteData.sublistView(bytes, 0, 16);
    final w = header.getUint32(0, Endian.little);
    final h = header.getUint32(4, Endian.little);
    final format = header.getUint32(8, Endian.little);
    if (w == 0 || h == 0 || w > 16384 || h > 16384 || format != 1) return null;
    final need = w * h * 4;
    final int offset;
    if (bytes.length - 16 == need) {
      offset = 16;
    } else if (bytes.length - 12 == need) {
      offset = 12;
    } else {
      return null;
    }
    return (w, h, Uint8List.sublistView(bytes, offset));
  }

  /// Capture the screen as raw RGBA pixels — skips PNG encoding on the
  /// device and PNG decoding on the host. Whether this is faster than
  /// [screencapBytes] depends on the link speed (the transfer is much
  /// larger); callers probe both and pick.
  static Future<(int, int, Uint8List)?> screencapRaw([String? deviceId]) async {
    final bytes = await _execOutBytes([
      ..._deviceArgs(deviceId),
      'exec-out',
      'screencap',
    ]);
    if (bytes == null) return null;
    return parseRawScreencap(bytes);
  }

  /// Parse `wm size` output: "Physical size: 1080x2400" and optionally
  /// "Override size: 720x1600" — the override is the active resolution.
  static (int, int)? parseScreenResolution(String output) {
    final match = RegExp(r'Override size:\s*(\d+)x(\d+)').firstMatch(output) ??
        RegExp(r'(\d+)x(\d+)').firstMatch(output);
    final w = match?.group(1);
    final h = match?.group(2);
    if (w == null || h == null) return null;
    final width = int.tryParse(w);
    final height = int.tryParse(h);
    if (width == null || height == null || width <= 0 || height <= 0) return null;
    return (width, height);
  }

  static Future<(int, int)?> getScreenResolution([String? deviceId]) async {
    final r = await execShell('wm size', deviceId);
    return parseScreenResolution(r.output);
  }

  // ---------- fast input (persistent shell) ----------
  //
  // Spawning `adb shell input ...` per touch costs an adb handshake plus a
  // device-side shell startup (100-300ms) for every event. A long-lived
  // interactive shell removes that overhead — commands are written to its
  // stdin and execute in order.

  static Process? _inputShell;
  static String? _inputShellDevice;
  static Future<Process?>? _inputShellStarting;
  static String? _inputShellStartingDevice;

  static Future<void> closeInputShell() async {
    final p = _inputShell;
    _inputShell = null;
    _inputShellDevice = null;
    if (p != null) {
      try {
        p.kill();
      } catch (_) {}
    }
  }

  static Future<Process?> _ensureInputShell(String? deviceId) {
    final id = deviceId ?? selectedDeviceId;
    if (_inputShell != null && _inputShellDevice == id) {
      return Future.value(_inputShell);
    }
    // Rapid successive inputs race into this method before the first
    // spawn finishes — share the in-flight start instead of spawning a
    // second (leaked) shell.
    final pending = _inputShellStarting;
    if (pending != null && _inputShellStartingDevice == id) return pending;

    final starting = _startInputShell(id);
    _inputShellStarting = starting;
    _inputShellStartingDevice = id;
    starting.whenComplete(() {
      if (identical(_inputShellStarting, starting)) {
        _inputShellStarting = null;
        _inputShellStartingDevice = null;
      }
    });
    return starting;
  }

  static Future<Process?> _startInputShell(String? id) async {
    await closeInputShell();
    try {
      final adbPath =
          AdbPathManager.currentAdbPath ?? await AdbPathManager.getAdbPath();
      if (adbPath == null) return null;
      final p = await Process.start(adbPath, [
        if (id != null && id.isNotEmpty) ...['-s', id],
        'shell',
      ]);
      p.stdout.listen((_) {});
      p.stderr.listen((_) {});
      p.stdin.done.catchError((_) {});
      p.exitCode.then((_) {
        if (identical(_inputShell, p)) {
          _inputShell = null;
          _inputShellDevice = null;
        }
      });
      _inputShell = p;
      _inputShellDevice = id;
      return p;
    } catch (_) {
      return null;
    }
  }

  /// Send a command through the persistent shell (fire-and-forget);
  /// falls back to a one-shot `adb shell` invocation on failure.
  static Future<bool> _fastShell(String command, [String? deviceId]) async {
    final p = await _ensureInputShell(deviceId);
    if (p != null) {
      try {
        p.stdin.writeln(command);
        await p.stdin.flush();
        return true;
      } catch (_) {
        await closeInputShell();
      }
    }
    final r = await execShell(command, deviceId);
    return r.success;
  }

  static Future<bool> inputTap(int x, int y, [String? deviceId]) {
    return _fastShell('input tap $x $y', deviceId);
  }

  static Future<bool> inputSwipe(
      int x1, int y1, int x2, int y2, int durationMs,
      [String? deviceId]) {
    return _fastShell('input swipe $x1 $y1 $x2 $y2 $durationMs', deviceId);
  }

  static Future<bool> inputKeyEvent(int keyCode, [String? deviceId]) {
    return _fastShell('input keyevent $keyCode', deviceId);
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

  // ---------- emulator ----------

  /// Find emulator executable path based on ADB path.
  /// Emulator is usually at `<sdk>/emulator/emulator`
  static Future<String?> _getEmulatorPath() async {
    final adbPath = AdbPathManager.currentAdbPath ?? await AdbPathManager.getAdbPath();
    if (adbPath == null) return null;

    // ADB is at <sdk>/platform-tools/adb, emulator at <sdk>/emulator/emulator
    final sdkDir = File(adbPath).parent.parent.path;
    final emulatorName = Platform.isWindows ? 'emulator.exe' : 'emulator';
    final emulatorPath = '$sdkDir/emulator/$emulatorName';
    if (await File(emulatorPath).exists()) return emulatorPath;

    // Fallback: try system PATH
    try {
      final cmd = Platform.isWindows ? 'where' : 'which';
      final r = await Process.run(cmd, ['emulator']);
      if (r.exitCode == 0) {
        final path = r.stdout.toString().trim().split('\n').first.trim();
        if (path.isNotEmpty && await File(path).exists()) return path;
      }
    } catch (_) {}
    return null;
  }

  /// List available AVDs
  static Future<List<String>> listAvds() async {
    final emulatorPath = await _getEmulatorPath();
    if (emulatorPath == null) return [];
    try {
      final result = await Process.run(emulatorPath, ['-list-avds'])
          .timeout(const Duration(seconds: 10));
      if (result.exitCode != 0) return [];
      return result.stdout
          .toString()
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Launch an emulator by AVD name. Returns the Process (non-blocking).
  static Future<Process?> launchEmulator(String avdName) async {
    final emulatorPath = await _getEmulatorPath();
    if (emulatorPath == null) return null;
    try {
      return await Process.start(emulatorPath, ['-avd', avdName]);
    } catch (_) {
      return null;
    }
  }

  /// Get SDK root directory
  static Future<String?> getSdkDir() async {
    final adbPath = AdbPathManager.currentAdbPath ?? await AdbPathManager.getAdbPath();
    if (adbPath == null) return null;
    return File(adbPath).parent.parent.path;
  }

  /// Find avdmanager executable path
  static Future<String?> _getAvdManagerPath() async {
    final sdkDir = await getSdkDir();
    if (sdkDir == null) return null;

    // Try cmdline-tools/latest/bin/avdmanager first
    for (final sub in ['cmdline-tools/latest/bin', 'tools/bin']) {
      final name = Platform.isWindows ? 'avdmanager.bat' : 'avdmanager';
      final path = '$sdkDir/$sub/$name';
      if (await File(path).exists()) return path;
    }

    // Fallback: system PATH
    try {
      final cmd = Platform.isWindows ? 'where' : 'which';
      final r = await Process.run(cmd, ['avdmanager']);
      if (r.exitCode == 0) {
        final path = r.stdout.toString().trim().split('\n').first.trim();
        if (path.isNotEmpty) return path;
      }
    } catch (_) {}
    return null;
  }

  /// List installed system images from SDK directory
  static Future<List<String>> listSystemImages() async {
    final sdkDir = await getSdkDir();
    if (sdkDir == null) return [];

    final results = <String>[];
    final sysImagesDir = Directory('$sdkDir/system-images');
    if (!await sysImagesDir.exists()) return [];

    // Structure: system-images/<api>/<variant>/<arch>/
    // Split on both separators so this works on Windows too.
    String basename(String path) => path.split(RegExp(r'[/\\]')).last;
    try {
      await for (final apiDir in sysImagesDir.list()) {
        if (apiDir is! Directory) continue;
        final apiName = basename(apiDir.path);
        await for (final variantDir in apiDir.list()) {
          if (variantDir is! Directory) continue;
          final variant = basename(variantDir.path);
          await for (final archDir in variantDir.list()) {
            if (archDir is! Directory) continue;
            final arch = basename(archDir.path);
            results.add('system-images;$apiName;$variant;$arch');
          }
        }
      }
    } catch (_) {}
    return results;
  }

  /// List available device profiles
  static Future<List<String>> listDeviceProfiles() async {
    final avdManager = await _getAvdManagerPath();
    if (avdManager == null) return [];
    try {
      final result = await Process.run(avdManager, ['list', 'device', '-c'])
          .timeout(const Duration(seconds: 15));
      if (result.exitCode != 0) return [];
      return result.stdout
          .toString()
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Create a new AVD
  static Future<(bool, String)> createAvd({
    required String name,
    required String systemImage,
    required String device,
  }) async {
    final avdManager = await _getAvdManagerPath();
    if (avdManager == null) return (false, 'avdmanager not found');
    try {
      final result = await Process.run(
        avdManager,
        [
          'create', 'avd',
          '-n', name,
          '-k', systemImage,
          '-d', device,
          '--force',
        ],
        // Auto answer "no" to custom hardware profile question
        environment: {'TERM': 'dumb'},
        runInShell: false,
      ).timeout(const Duration(seconds: 30));

      final output = '${result.stdout}\n${result.stderr}'.trim();
      return (result.exitCode == 0, output);
    } catch (e) {
      return (false, e.toString());
    }
  }

  /// Delete an AVD
  static Future<bool> deleteAvd(String name) async {
    final avdManager = await _getAvdManagerPath();
    if (avdManager == null) return false;
    try {
      final result = await Process.run(avdManager, ['delete', 'avd', '-n', name])
          .timeout(const Duration(seconds: 15));
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }
}
