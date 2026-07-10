import 'dart:async' show Completer, unawaited;
import 'dart:convert' show Utf8Decoder;
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/adb/adb_path_manager.dart';
import '../core/adb/adb_tool.dart';
import '../core/tools/scrcpy_manager.dart';
import '../core/utils/png_utils.dart';

enum MirrorMode { screencap, scrcpy }

class ScreenMirrorState {
  /// Frame from the raw-capture fast path (already decoded).
  final ui.Image? image;

  /// Frame from the PNG fallback path.
  final Uint8List? imageBytes;
  final bool isRunning;
  final int screenWidth;
  final int screenHeight;
  final double actualFps;
  final String? error;
  final MirrorMode mode;
  final bool scrcpyAvailable;

  const ScreenMirrorState({
    this.image,
    this.imageBytes,
    this.isRunning = false,
    this.screenWidth = 1080,
    this.screenHeight = 2400,
    this.actualFps = 0,
    this.error,
    this.mode = MirrorMode.screencap,
    this.scrcpyAvailable = false,
  });

  bool get hasFrame => image != null || imageBytes != null;

  ScreenMirrorState copyWith({
    ui.Image? Function()? image,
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
      image: image != null ? image() : this.image,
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
  // Raw capture skips PNG encode/decode but transfers ~10-20MB per frame;
  // whether that wins depends on the link speed, so it is chosen by
  // measurement in _probeCaptureMethod().
  bool _useRaw = false;
  int _rawFailures = 0;
  // The previously displayed frame; disposed one publish later so the
  // widget tree never paints a disposed image.
  ui.Image? _retiredImage;

  ScreenMirrorNotifier() : super(const ScreenMirrorState()) {
    _detectScrcpy();
  }

  Future<void> _detectScrcpy() async {
    try {
      final available = await ScrcpyManager.isAvailable();
      if (!_disposed) {
        state = state.copyWith(scrcpyAvailable: available);
      }
    } catch (_) {}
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

    _useRaw = false;
    _rawFailures = 0;

    state = state.copyWith(isRunning: true, error: () => null);
    _frameTimes.clear();
    _looping = true;
    unawaited(_captureLoop());
  }

  /// Pick the faster capture method for this device by timing one PNG and
  /// one raw frame. Both probe frames are published, so the user sees
  /// content while the choice is being made.
  Future<void> _probeCaptureMethod() async {
    _useRaw = false;
    // Raw is never worth it over the network.
    if (AdbTool.isNetworkDevice(AdbTool.selectedDeviceId)) return;
    try {
      final sw = Stopwatch()..start();
      final pngOk = await _capturePng(countFps: true);
      final pngMs = sw.elapsedMilliseconds;
      if (!_looping || _disposed) return;
      sw
        ..reset()
        ..start();
      final rawOk = await _captureRaw(countFps: true);
      final rawMs = sw.elapsedMilliseconds;
      if (!rawOk) return; // raw unsupported on this device
      _useRaw = !pngOk || rawMs < pngMs;
    } catch (_) {
      _useRaw = false;
    }
  }

  Future<void> _captureLoop() async {
    await _probeCaptureMethod();
    while (_looping && !_disposed) {
      try {
        final gotFrame = await _captureFrame(countFps: true);
        if (!_looping || _disposed) break;
        if (!gotFrame) {
          // Capture failed (device busy/disconnected) — back off instead of
          // spinning at full speed.
          await Future.delayed(const Duration(milliseconds: 500));
        }
      } catch (e) {
        if (!_disposed) {
          state = state.copyWith(error: () => e.toString());
        }
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
  }

  /// Capture one frame and publish it. Returns false when nothing usable
  /// came back from the device.
  Future<bool> _captureFrame({required bool countFps}) async {
    if (_useRaw) {
      if (await _captureRaw(countFps: countFps)) {
        _rawFailures = 0;
        return true;
      }
      _rawFailures++;
      if (_rawFailures >= 2) _useRaw = false; // stop wasting time on raw
      return false;
    }
    return _capturePng(countFps: countFps);
  }

  Future<bool> _captureRaw({required bool countFps}) async {
    final frame = await AdbTool.screencapRaw();
    if (frame == null) return false;
    final (w, h, rgba) = frame;
    final image = await _decodePixels(rgba, w, h);
    if (_disposed) {
      image.dispose();
      return true;
    }
    if (countFps) _updateFps();
    _publish(image: image, width: w, height: h, countFps: countFps);
    return true;
  }

  Future<bool> _capturePng({required bool countFps}) async {
    final bytes = await AdbTool.screencapBytes();
    if (bytes == null || _disposed) return bytes != null;
    if (countFps) _updateFps();
    final dim = parsePngDimensions(bytes);
    _publish(bytes: bytes, width: dim?.$1, height: dim?.$2, countFps: countFps);
    return true;
  }

  void _publish({
    ui.Image? image,
    Uint8List? bytes,
    int? width,
    int? height,
    required bool countFps,
  }) {
    // Dispose the frame retired on the previous publish; the currently
    // displayed one becomes the next candidate.
    _retiredImage?.dispose();
    _retiredImage = state.image;
    state = state.copyWith(
      image: () => image,
      imageBytes: () => bytes,
      error: () => null,
      actualFps: countFps ? _currentFps() : null,
      screenWidth: width,
      screenHeight: height,
    );
  }

  static Future<ui.Image> _decodePixels(Uint8List rgba, int w, int h) {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(rgba, w, h, ui.PixelFormat.rgba8888,
        completer.complete);
    return completer.future;
  }

  void _updateFps() {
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
      final scrcpyPath = await ScrcpyManager.getBinaryPath();
      if (scrcpyPath == null) {
        state = state.copyWith(
          error: () => 'scrcpy not found',
          isRunning: false,
        );
        return;
      }
      final deviceId = AdbTool.selectedDeviceId;
      final args = <String>[
        if (deviceId != null && deviceId.isNotEmpty) ...['-s', deviceId],
        '--window-title=Phone Assist Mirror',
      ];
      // GUI apps get a minimal PATH (no adb), and an extracted scrcpy binary
      // has no compiled-in server path — pass both through the environment.
      final env = <String, String>{};
      final serverFile = File('${File(scrcpyPath).parent.path}/scrcpy-server');
      if (await serverFile.exists()) {
        env['SCRCPY_SERVER_PATH'] = serverFile.path;
      }
      final adbPath =
          AdbPathManager.currentAdbPath ?? await AdbPathManager.getAdbPath();
      if (adbPath != null) env['ADB'] = adbPath;
      final process = await Process.start(scrcpyPath, args,
          workingDirectory: File(scrcpyPath).parent.path, environment: env);
      _scrcpyProcess = process;
      state = state.copyWith(isRunning: true, error: () => null);

      // Drain output so scrcpy never blocks on a full pipe buffer;
      // keep recent stderr to surface launch failures.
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

      process.exitCode.then((code) {
        if (_disposed) return;
        if (identical(_scrcpyProcess, process)) {
          _scrcpyProcess = null;
          final err = stderrTail.toString().trim();
          state = state.copyWith(
            isRunning: false,
            error: () => code != 0 && err.isNotEmpty ? err : null,
          );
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
      await _captureFrame(countFps: false);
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
    // Keep swipes short — `input swipe` blocks for the whole duration,
    // so long animations directly translate into perceived lag.
    final duration = (distance * 0.25).clamp(80, 400).round();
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
    _retiredImage?.dispose();
    _retiredImage = null;
    state.image?.dispose();
    unawaited(AdbTool.closeInputShell());
    super.dispose();
  }
}

final screenMirrorProvider =
    StateNotifierProvider<ScreenMirrorNotifier, ScreenMirrorState>((ref) {
  return ScreenMirrorNotifier();
});
