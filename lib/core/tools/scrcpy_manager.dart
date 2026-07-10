import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class ScrcpyManager {
  static String? _extractedDir;
  static String? _binaryPath;

  static Future<String> _getExtractDir() async {
    if (_extractedDir != null) return _extractedDir!;
    final appDir = await getApplicationSupportDirectory();
    _extractedDir = '${appDir.path}/scrcpy';
    return _extractedDir!;
  }

  /// Get path to usable scrcpy binary
  static Future<String?> getBinaryPath() async {
    if (_binaryPath != null) {
      final f = File(_binaryPath!);
      if (await f.exists()) return _binaryPath;
    }

    // Check extracted location
    final dir = await _getExtractDir();
    final binName = Platform.isWindows ? 'scrcpy.exe' : 'scrcpy';
    final extracted = '$dir/$binName';
    if (await File(extracted).exists()) {
      _binaryPath = extracted;
      return extracted;
    }

    // Check system PATH
    try {
      final cmd = Platform.isWindows ? 'where' : 'which';
      final r = await Process.run(cmd, ['scrcpy']);
      if (r.exitCode == 0) {
        final path = r.stdout.toString().trim().split('\n').first.trim();
        if (path.isNotEmpty) {
          _binaryPath = path;
          return path;
        }
      }
    } catch (_) {}

    // Try to extract from assets
    final ok = await extract();
    if (ok && await File(extracted).exists()) {
      _binaryPath = extracted;
      return extracted;
    }

    return null;
  }

  /// Check if scrcpy is available
  static Future<bool> isAvailable() async {
    return await getBinaryPath() != null;
  }

  /// Extract scrcpy from bundled assets
  static Future<bool> extract() async {
    try {
      final dir = await _getExtractDir();
      final targetDir = Directory(dir);
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      if (Platform.isMacOS) {
        await _extractAsset('assets/bin/scrcpy/macos/scrcpy', '$dir/scrcpy');
        await _extractAsset('assets/bin/scrcpy/macos/scrcpy-server', '$dir/scrcpy-server');
        await Process.run('chmod', ['+x', '$dir/scrcpy']);
      } else if (Platform.isWindows) {
        // Binary + all DLLs
        for (final name in [
          'scrcpy.exe',
          'scrcpy-server',
          'SDL2.dll',
          'avcodec-61.dll',
          'avformat-61.dll',
          'avutil-59.dll',
          'swresample-5.dll',
          'libusb-1.0.dll',
          'AdbWinApi.dll',
          'AdbWinUsbApi.dll',
        ]) {
          await _extractAsset('assets/bin/scrcpy/windows/$name', '$dir/$name');
        }
      } else {
        await _extractAsset('assets/bin/scrcpy/linux/scrcpy', '$dir/scrcpy');
        await _extractAsset('assets/bin/scrcpy/linux/scrcpy-server', '$dir/scrcpy-server');
        await Process.run('chmod', ['+x', '$dir/scrcpy']);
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
}
