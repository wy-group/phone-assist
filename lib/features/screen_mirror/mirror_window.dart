import 'dart:typed_data';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import '../../core/adb/adb_path_manager.dart';
import '../../core/adb/adb_tool.dart';

class MirrorWindowApp extends StatelessWidget {
  final int windowId;
  final Map<String, dynamic> argument;

  const MirrorWindowApp({
    super.key,
    required this.windowId,
    required this.argument,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: _MirrorWindowContent(
        windowId: windowId,
        deviceId: argument['deviceId'] as String?,
        adbPath: argument['adbPath'] as String?,
      ),
    );
  }
}

class _MirrorWindowContent extends StatefulWidget {
  final int windowId;
  final String? deviceId;
  final String? adbPath;

  const _MirrorWindowContent({
    required this.windowId,
    required this.deviceId,
    this.adbPath,
  });

  @override
  State<_MirrorWindowContent> createState() => _MirrorWindowContentState();
}

class _MirrorWindowContentState extends State<_MirrorWindowContent> {
  Uint8List? _imageBytes;
  bool _running = true;
  int _screenWidth = 1080;
  int _screenHeight = 2400;
  double _actualFps = 0;
  final _frameTimes = <int>[];
  Offset? _panStart;
  Offset? _panEnd;

  @override
  void initState() {
    super.initState();
    // Set selected device for ADB calls
    if (widget.deviceId != null) {
      AdbTool.selectedDeviceId = widget.deviceId;
    }
    _init();
  }

  Future<void> _init() async {
    // Sub-window is a separate process — set ADB path directly (no SharedPreferences)
    if (widget.adbPath != null) {
      AdbPathManager.setPathDirectly(widget.adbPath!);
    } else {
      // Fallback: try to find from system PATH
      await AdbPathManager.findFromSystem();
    }

    final resolution = await AdbTool.getScreenResolution();
    if (resolution != null && mounted) {
      setState(() {
        _screenWidth = resolution.$1;
        _screenHeight = resolution.$2;
      });
      // Resize window to match aspect ratio
      final height = 700.0;
      final width = height * _screenWidth / _screenHeight + 2; // +2 for border
      WindowController.fromWindowId(widget.windowId)
          .setFrame(Offset.zero & Size(width, height + 44)); // +44 for nav bar
    }
    _captureLoop();
  }

  Future<void> _captureLoop() async {
    while (_running && mounted) {
      try {
        final bytes = await AdbTool.screencapBytes();
        if (bytes != null && mounted && _running) {
          final now = DateTime.now().millisecondsSinceEpoch;
          _frameTimes.add(now);
          _frameTimes.removeWhere((t) => now - t > 2000);
          double fps = 0;
          if (_frameTimes.length >= 2) {
            final span = _frameTimes.last - _frameTimes.first;
            if (span > 0) fps = (_frameTimes.length - 1) / (span / 1000.0);
          }
          setState(() {
            _imageBytes = Uint8List.fromList(bytes);
            _actualFps = fps;
          });
        }
      } catch (e) {
        // screencap failed, will retry on next loop iteration
      }
    }
  }

  @override
  void dispose() {
    _running = false;
    super.dispose();
  }

  Future<void> _tap(double relX, double relY) async {
    final x = (relX * _screenWidth).round();
    final y = (relY * _screenHeight).round();
    await AdbTool.inputTap(x, y);
  }

  Future<void> _swipe(
      double relX1, double relY1, double relX2, double relY2) async {
    final x1 = (relX1 * _screenWidth).round();
    final y1 = (relY1 * _screenHeight).round();
    final x2 = (relX2 * _screenWidth).round();
    final y2 = (relY2 * _screenHeight).round();
    final distance = ((x2 - x1).abs() + (y2 - y1).abs());
    final duration = (distance * 0.5).clamp(100, 1000).round();
    await AdbTool.inputSwipe(x1, y1, x2, y2, duration);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // Screen
          Expanded(
            child: _imageBytes == null
                ? const Center(
                    child:
                        CircularProgressIndicator(color: Colors.white54))
                : _buildScreen(),
          ),
          // Bottom navigation bar
          Container(
            color: const Color(0xFF1E1E1E),
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Row(
              children: [
                Text(
                  _actualFps.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 9,
                    color: _actualFps > 1.5 ? Colors.green[300] : Colors.orange[300],
                  ),
                ),
                const Spacer(),
                _NavBtn(icon: Icons.arrow_back_ios_new, onTap: () => AdbTool.inputKeyEvent(4)),
                _NavBtn(icon: Icons.circle_outlined, onTap: () => AdbTool.inputKeyEvent(3)),
                _NavBtn(icon: Icons.crop_square_rounded, onTap: () => AdbTool.inputKeyEvent(187)),
                const SizedBox(width: 8),
                _NavBtn(icon: Icons.volume_down, onTap: () => AdbTool.inputKeyEvent(25)),
                _NavBtn(icon: Icons.volume_up, onTap: () => AdbTool.inputKeyEvent(24)),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScreen() {
    final aspectRatio = _screenWidth / _screenHeight;
    return Center(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) => _panStart = d.localPosition,
              onPanUpdate: (d) => _panEnd = d.localPosition,
              onPanEnd: (_) {
                if (_panStart == null) return;
                final end = _panEnd ?? _panStart!;
                final dx = (end.dx - _panStart!.dx).abs();
                final dy = (end.dy - _panStart!.dy).abs();
                if (dx < 10 && dy < 10) {
                  _tap(
                    _panStart!.dx / constraints.maxWidth,
                    _panStart!.dy / constraints.maxHeight,
                  );
                } else {
                  _swipe(
                    _panStart!.dx / constraints.maxWidth,
                    _panStart!.dy / constraints.maxHeight,
                    end.dx / constraints.maxWidth,
                    end.dy / constraints.maxHeight,
                  );
                }
                _panStart = null;
                _panEnd = null;
              },
              child: Image.memory(
                _imageBytes!,
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Icon(icon, size: 18, color: Colors.white70),
      ),
    );
  }
}
