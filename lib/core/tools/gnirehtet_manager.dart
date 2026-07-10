import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../adb/adb_path_manager.dart';
import '../adb/adb_tool.dart';

class GnirehtetManager {
  static Process? _process;
  static String? _extractedDir;

  static bool get isRunning => _process != null;

  /// gnirehtet invokes `adb`, but GUI apps get a minimal PATH.
  /// Point it at the adb we already located via the ADB env var.
  static Future<Map<String, String>> _launchEnv() async {
    final adbPath =
        AdbPathManager.currentAdbPath ?? await AdbPathManager.getAdbPath();
    return {if (adbPath != null) 'ADB': adbPath};
  }

  static Future<String> _getExtractDir() async {
    if (_extractedDir != null) return _extractedDir!;
    final appDir = await getApplicationSupportDirectory();
    _extractedDir = '${appDir.path}/gnirehtet';
    return _extractedDir!;
  }

  /// Check if gnirehtet is available
  static Future<bool> isAvailable() async {
    // Check extracted location
    final dir = await _getExtractDir();
    if (Platform.isMacOS) {
      if (await File('$dir/gnirehtet.jar').exists()) return true;
    } else if (Platform.isWindows) {
      if (await File('$dir/gnirehtet.exe').exists()) return true;
    } else {
      if (await File('$dir/gnirehtet').exists()) return true;
    }

    // Check system PATH
    try {
      final cmd = Platform.isWindows ? 'where' : 'which';
      final r = await Process.run(cmd, ['gnirehtet']);
      if (r.exitCode == 0 && r.stdout.toString().trim().isNotEmpty) {
        return true;
      }
    } catch (_) {}

    // Try to extract from assets
    return extract();
  }

  /// Extract gnirehtet from bundled assets
  static Future<bool> extract() async {
    try {
      final dir = await _getExtractDir();
      final targetDir = Directory(dir);
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      if (Platform.isMacOS) {
        // macOS: Java version (jar + apk)
        await _extractAsset('assets/bin/gnirehtet/macos/gnirehtet.jar', '$dir/gnirehtet.jar');
        await _extractAsset('assets/bin/gnirehtet/macos/gnirehtet.apk', '$dir/gnirehtet.apk');
      } else if (Platform.isWindows) {
        await _extractAsset('assets/bin/gnirehtet/windows/gnirehtet.exe', '$dir/gnirehtet.exe');
        await _extractAsset('assets/bin/gnirehtet/windows/gnirehtet.apk', '$dir/gnirehtet.apk');
      } else {
        await _extractAsset('assets/bin/gnirehtet/linux/gnirehtet', '$dir/gnirehtet');
        await Process.run('chmod', ['+x', '$dir/gnirehtet']);
        await _extractAsset('assets/bin/gnirehtet/linux/gnirehtet.apk', '$dir/gnirehtet.apk');
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _extractAsset(String assetPath, String targetPath) async {
    final data = await rootBundle.load(assetPath);
    await File(targetPath).writeAsBytes(data.buffer.asUint8List(), flush: true);
  }

  /// Start gnirehtet reverse tethering
  static Future<(bool, String)> start() async {
    if (_process != null) return (true, 'Already running');

    final available = await isAvailable();
    if (!available) return (false, 'gnirehtet not found');

    final dir = await _getExtractDir();
    final deviceId = AdbTool.selectedDeviceId;
    final env = await _launchEnv();

    try {
      if (Platform.isMacOS) {
        // macOS: use java -jar
        final jarPath = '$dir/gnirehtet.jar';
        if (await File(jarPath).exists()) {
          final args = <String>[
            '-jar', jarPath, 'run',
            if (deviceId != null && deviceId.isNotEmpty) ...['-s', deviceId],
          ];
          _process = await Process.start('java', args,
              workingDirectory: dir, environment: env);
        } else {
          // Fallback to system PATH
          _process = await _startFromPath(deviceId);
        }
      } else if (Platform.isWindows) {
        final exePath = '$dir/gnirehtet.exe';
        if (await File(exePath).exists()) {
          final args = <String>[
            'run',
            if (deviceId != null && deviceId.isNotEmpty) ...['-s', deviceId],
          ];
          _process = await Process.start(exePath, args,
              workingDirectory: dir, environment: env);
        } else {
          _process = await _startFromPath(deviceId);
        }
      } else {
        final binPath = '$dir/gnirehtet';
        if (await File(binPath).exists()) {
          final args = <String>[
            'run',
            if (deviceId != null && deviceId.isNotEmpty) ...['-s', deviceId],
          ];
          _process = await Process.start(binPath, args,
              workingDirectory: dir, environment: env);
        } else {
          _process = await _startFromPath(deviceId);
        }
      }

      final process = _process;
      if (process == null) return (false, 'Failed to start');

      // Drain output so the child never blocks on a full pipe buffer;
      // keep recent stderr for error reporting.
      final stderrTail = StringBuffer();
      process.stdout.listen((_) {});
      process.stderr
          .transform(const Utf8Decoder(allowMalformed: true))
          .listen((chunk) {
        stderrTail.write(chunk);
        if (stderrTail.length > 4096) {
          final s = stderrTail.toString();
          stderrTail
            ..clear()
            ..write(s.substring(s.length - 2048));
        }
      });

      process.exitCode.then((_) {
        if (identical(_process, process)) _process = null;
      });

      // Detect an immediate crash (missing java, adb failure, ...).
      final earlyExit = await Future.any<int?>([
        process.exitCode,
        Future.delayed(const Duration(milliseconds: 1500), () => null),
      ]);
      if (earlyExit != null) {
        _process = null;
        final err = stderrTail.toString().trim();
        return (false, err.isNotEmpty ? err : 'Exited with code $earlyExit');
      }

      return (true, 'Started');
    } catch (e) {
      _process = null;
      return (false, e.toString());
    }
  }

  static Future<Process?> _startFromPath(String? deviceId) async {
    try {
      final cmd = Platform.isWindows ? 'where' : 'which';
      final r = await Process.run(cmd, ['gnirehtet']);
      if (r.exitCode == 0) {
        final path = r.stdout.toString().trim().split('\n').first.trim();
        if (path.isNotEmpty) {
          final args = <String>[
            'run',
            if (deviceId != null && deviceId.isNotEmpty) ...['-s', deviceId],
          ];
          return Process.start(path, args,
              workingDirectory: File(path).parent.path,
              environment: await _launchEnv());
        }
      }
    } catch (_) {}
    return null;
  }

  /// Stop gnirehtet
  static Future<void> stop() async {
    if (_process != null) {
      _process!.kill();
      _process = null;
    }

    // Also run stop command
    final dir = await _getExtractDir();
    final env = await _launchEnv();
    try {
      if (Platform.isMacOS) {
        final jarPath = '$dir/gnirehtet.jar';
        if (await File(jarPath).exists()) {
          await Process.run('java', ['-jar', jarPath, 'stop'],
              workingDirectory: dir, environment: env);
          return;
        }
      } else if (Platform.isWindows) {
        final exePath = '$dir/gnirehtet.exe';
        if (await File(exePath).exists()) {
          await Process.run(exePath, ['stop'],
              workingDirectory: dir, environment: env);
          return;
        }
      } else {
        final binPath = '$dir/gnirehtet';
        if (await File(binPath).exists()) {
          await Process.run(binPath, ['stop'],
              workingDirectory: dir, environment: env);
          return;
        }
      }
      // Fallback: try system PATH
      try {
        await Process.run('gnirehtet', ['stop'], environment: env);
      } catch (_) {}
    } catch (_) {}
  }
}
