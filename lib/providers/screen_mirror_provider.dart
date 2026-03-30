import 'dart:async' show unawaited;
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/adb/adb_tool.dart';

enum MirrorMode { screencap, scrcpy }

class ScreenMirrorState {
  final Uint8List? imageBytes;
  final bool isRunning;
  final int screenWidth;
  final int screenHeight;
  final double actualFps;
  final String? error;
  final MirrorMode mode;
  final bool scrcpyAvailable;

  const ScreenMirrorState({
    this.imageBytes,
    this.isRunning = false,
    this.screenWidth = 1080,
    this.screenHeight = 2400,
    this.actualFps = 0,
    this.error,
    this.mode = MirrorMode.screencap,
    this.scrcpyAvailable = false,
  });

  ScreenMirrorState copyWith({
    Uint8List? Function()? imageBytes,
    bool? isRunning,
    int? screenWidth,
    int? screenHeight,
    double? actualFps,
    String? Function()? error,
    MirrorMode? mode,
    bool? scrcpyAvailable,
  }) {
    return ScreenMirrorState(
      imageBytes: imageBytes != null ? imageBytes() : this.imageBytes,
      isRunning: isRunning ?? this.isRunning,
      screenWidth: screenWidth ?? this.screenWidth,
      screenHeight: screenHeight ?? this.screenHeight,
      actualFps: actualFps ?? this.actualFps,
      error: error != null ? error() : this.error,
      mode: mode ?? this.mode,
      scrcpyAvailable: scrcpyAvailable ?? this.scrcpyAvailable,
    );
  }
}

class ScreenMirrorNotifier extends StateNotifier<ScreenMirrorState> {
  bool _looping = false;
  bool _disposed = false;
  Process? _scrcpyProcess;
  // FPS calculation
  final _frameTimes = <int>[];

  ScreenMirrorNotifier() : super(const ScreenMirrorState()) {
    _detectScrcpy();
  }

  Future<void> _detectScrcpy() async {
    try {
      final result = await Process.run('which', ['scrcpy']);
      if (!_disposed) {
        state = state.copyWith(scrcpyAvailable: result.exitCode == 0);
      }
    } catch (e) {
      // scrcpy detection failed, not critical
    }
  }

  void setMode(MirrorMode mode) {
    if (state.isRunning) stop();
    state = state.copyWith(mode: mode);
  }

  Future<void> start() async {
    if (state.isRunning || _looping) return;

    if (state.mode == MirrorMode.scrcpy) {
      await _startScrcpy();
      return;
    }

    // Screencap mode
    final resolution = await AdbTool.getScreenResolution();
    if (resolution != null) {
      state = state.copyWith(
        screenWidth: resolution.$1,
        screenHeight: resolution.$2,
      );
    }

    state = state.copyWith(isRunning: true, error: () => null);
    _frameTimes.clear();
    _looping = true;
    unawaited(_captureLoop());
  }

  Future<void> _captureLoop() async {
    while (_looping && !_disposed) {
      final sw = Stopwatch()..start();
      try {
        final bytes = await AdbTool.screencapBytes();
        if (bytes != null && !_disposed && _looping) {
          sw.stop();
          _updateFps(sw.elapsedMilliseconds);
          final dim = _parsePngDimensions(bytes);
          state = state.copyWith(
            imageBytes: () => Uint8List.fromList(bytes),
            error: () => null,
            actualFps: _currentFps(),
            screenWidth: dim?.$1,
            screenHeight: dim?.$2,
          );
        }
      } catch (e) {
        if (!_disposed) {
          state = state.copyWith(error: () => e.toString());
        }
      }
    }
  }

  /// Parse width and height from PNG IHDR chunk header.
  /// PNG layout: 8-byte signature, then IHDR chunk at offset 8.
  /// IHDR data starts at offset 16: 4 bytes width, 4 bytes height (big-endian).
  (int, int)? _parsePngDimensions(List<int> bytes) {
    if (bytes.length < 24) return null;
    // Verify PNG signature
    if (bytes[0] != 0x89 || bytes[1] != 0x50 || bytes[2] != 0x4E || bytes[3] != 0x47) {
      return null;
    }
    final w = (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
    final h = (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23];
    if (w <= 0 || h <= 0) return null;
    return (w, h);
  }

  void _updateFps(int frameMs) {
    final now = DateTime.now().millisecondsSinceEpoch;
    _frameTimes.add(now);
    // Keep last 2 seconds of data
    _frameTimes.removeWhere((t) => now - t > 2000);
  }

  double _currentFps() {
    if (_frameTimes.length < 2) return 0;
    final span = _frameTimes.last - _frameTimes.first;
    if (span <= 0) return 0;
    return (_frameTimes.length - 1) / (span / 1000.0);
  }

  void stop() {
    _looping = false;
    _scrcpyProcess?.kill();
    _scrcpyProcess = null;
    state = state.copyWith(isRunning: false, actualFps: 0);
  }

  Future<void> _startScrcpy() async {
    try {
      final deviceId = AdbTool.selectedDeviceId;
      final args = <String>[
        if (deviceId != null && deviceId.isNotEmpty) ...['-s', deviceId],
        '--window-title=Phone Assist Mirror',
      ];
      _scrcpyProcess = await Process.start('scrcpy', args);
      state = state.copyWith(isRunning: true, error: () => null);
      _scrcpyProcess!.exitCode.then((_) {
        if (!_disposed) {
          _scrcpyProcess = null;
          state = state.copyWith(isRunning: false);
        }
      });
    } catch (e) {
      state = state.copyWith(
        error: () => 'scrcpy launch failed: $e',
        isRunning: false,
      );
    }
  }

  Future<void> captureOnce() async {
    try {
      final bytes = await AdbTool.screencapBytes();
      if (bytes != null && !_disposed) {
        final dim = _parsePngDimensions(bytes);
        state = state.copyWith(
          imageBytes: () => Uint8List.fromList(bytes),
          error: () => null,
          screenWidth: dim?.$1,
          screenHeight: dim?.$2,
        );
      }
    } catch (e) {
      if (!_disposed) {
        state = state.copyWith(error: () => e.toString());
      }
    }
  }

  Future<void> tap(double relX, double relY) async {
    final x = (relX * state.screenWidth).round();
    final y = (relY * state.screenHeight).round();
    await AdbTool.inputTap(x, y);
    if (!_looping) {
      await Future.delayed(const Duration(milliseconds: 300), captureOnce);
    }
  }

  Future<void> swipe(
      double relX1, double relY1, double relX2, double relY2) async {
    final x1 = (relX1 * state.screenWidth).round();
    final y1 = (relY1 * state.screenHeight).round();
    final x2 = (relX2 * state.screenWidth).round();
    final y2 = (relY2 * state.screenHeight).round();
    final distance = ((x2 - x1).abs() + (y2 - y1).abs());
    final duration = (distance * 0.5).clamp(100, 1000).round();
    await AdbTool.inputSwipe(x1, y1, x2, y2, duration);
    if (!_looping) {
      await Future.delayed(const Duration(milliseconds: 300), captureOnce);
    }
  }

  Future<void> pressBack() => AdbTool.inputKeyEvent(4);
  Future<void> pressHome() => AdbTool.inputKeyEvent(3);
  Future<void> pressRecents() => AdbTool.inputKeyEvent(187);
  Future<void> pressPower() => AdbTool.inputKeyEvent(26);
  Future<void> pressVolumeUp() => AdbTool.inputKeyEvent(24);
  Future<void> pressVolumeDown() => AdbTool.inputKeyEvent(25);

  @override
  void dispose() {
    _disposed = true;
    stop();
    super.dispose();
  }
}

final screenMirrorProvider =
    StateNotifierProvider<ScreenMirrorNotifier, ScreenMirrorState>((ref) {
  return ScreenMirrorNotifier();
});
