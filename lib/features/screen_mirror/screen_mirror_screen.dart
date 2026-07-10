import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import '../../core/adb/adb_path_manager.dart';
import '../../core/adb/adb_tool.dart';
import '../../providers/devices_provider.dart';
import '../../providers/screen_mirror_provider.dart';

class ScreenMirrorScreen extends ConsumerStatefulWidget {
  const ScreenMirrorScreen({super.key});

  @override
  ConsumerState<ScreenMirrorScreen> createState() =>
      _ScreenMirrorScreenState();
}

class _ScreenMirrorScreenState extends ConsumerState<ScreenMirrorScreen> {
  double _scale = 0.8;
  bool _poppedOut = false;
  WindowController? _popoutController;

  @override
  void dispose() {
    ref.read(screenMirrorProvider.notifier).stop();
    super.dispose();
  }

  Future<void> _popoutWindow() async {
    ref.read(screenMirrorProvider.notifier).stop();

    _popoutController = await DesktopMultiWindow.createWindow(jsonEncode({
      'deviceId': AdbTool.selectedDeviceId,
      'adbPath': AdbPathManager.currentAdbPath,
    }));
    _popoutController!
      ..setFrame(const Offset(200, 100) & const Size(360, 740))
      ..setTitle('Phone Mirror')
      ..show();

    setState(() => _poppedOut = true);
  }

  void _recallWindow() {
    try {
      _popoutController?.close();
    } catch (e) {
      // Window may already be closed
    }
    _popoutController = null;
    setState(() => _poppedOut = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(screenMirrorProvider);
    final notifier = ref.read(screenMirrorProvider.notifier);
    final l10n = AppLocalizations.of(context)!;
    final selectedDevice = ref.watch(devicesProvider).selectedDevice;

    if (selectedDevice == null) {
      return Center(
        child: Text(l10n.noDeviceConnected,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: Colors.grey)),
      );
    }

    // Popped out to separate window
    if (_poppedOut) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.open_in_new, size: 64, color: Colors.blue[300]),
            const SizedBox(height: 16),
            Text(l10n.mirrorPoppedOut,
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text(l10n.mirrorPoppedOutHint,
                style: TextStyle(fontSize: 13, color: Colors.grey[500])),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              icon: const Icon(Icons.keyboard_return),
              label: Text(l10n.backToEmbed),
              onPressed: _recallWindow,
            ),
          ],
        ),
      );
    }

    // scrcpy mode running
    if (state.mode == MirrorMode.scrcpy && state.isRunning) {
      return Column(
        children: [
          _buildToolbar(context, state, notifier, l10n),
          const Divider(height: 1),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cast_connected,
                      size: 64, color: Colors.green[300]),
                  const SizedBox(height: 16),
                  Text(l10n.scrcpyRunning,
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(l10n.scrcpyRunningHint,
                      style: TextStyle(fontSize: 13, color: Colors.grey[500])),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        _buildToolbar(context, state, notifier, l10n),
        const Divider(height: 1),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: !state.hasFrame
                      ? _buildPlaceholder(context, state, notifier, l10n)
                      : _buildScreenView(context, state, notifier),
                ),
              ),
              _buildSideControls(context, notifier, l10n),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToolbar(BuildContext context, ScreenMirrorState state,
      ScreenMirrorNotifier notifier, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Mode switcher
          if (state.scrcpyAvailable) ...[
            SegmentedButton<MirrorMode>(
              segments: [
                ButtonSegment(
                  value: MirrorMode.screencap,
                  label: Text(l10n.screencapMode),
                  icon: const Icon(Icons.screenshot, size: 16),
                ),
                ButtonSegment(
                  value: MirrorMode.scrcpy,
                  label: Text(l10n.scrcpyMode),
                  icon: const Icon(Icons.cast, size: 16),
                ),
              ],
              selected: {state.mode},
              onSelectionChanged: (s) => notifier.setMode(s.first),
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                textStyle: WidgetStatePropertyAll(
                    const TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(width: 12),
          ],
          // Start/stop
          state.isRunning
              ? FilledButton.icon(
                  icon: const Icon(Icons.stop, size: 18),
                  label: Text(l10n.stopMirror),
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.red[400]),
                  onPressed: () => notifier.stop(),
                )
              : FilledButton.icon(
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: Text(l10n.startMirror),
                  onPressed: () => notifier.start(),
                ),
          const SizedBox(width: 12),
          // Single capture
          if (state.mode == MirrorMode.screencap)
            OutlinedButton.icon(
              icon: const Icon(Icons.camera_alt, size: 18),
              label: Text(l10n.captureOnce),
              onPressed: () => notifier.captureOnce(),
            ),
          const SizedBox(width: 12),
          // Scale slider
          if (state.mode == MirrorMode.screencap && state.hasFrame) ...[
            Icon(Icons.zoom_out, size: 16, color: Colors.grey[600]),
            SizedBox(
              width: 120,
              child: Slider(
                value: _scale,
                min: 0.3,
                max: 1.0,
                onChanged: (v) => setState(() => _scale = v),
              ),
            ),
            Icon(Icons.zoom_in, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text('${(_scale * 100).round()}%',
                style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
          const Spacer(),
          // Pop out button
          if (state.mode == MirrorMode.screencap && state.hasFrame)
            IconButton(
              icon: const Icon(Icons.open_in_new, size: 20),
              tooltip: l10n.popoutWindow,
              onPressed: _popoutWindow,
            ),
          // FPS
          if (state.isRunning && state.mode == MirrorMode.screencap)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${state.actualFps.toStringAsFixed(1)} FPS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: state.actualFps > 1.5
                      ? Colors.green[700]
                      : Colors.orange[700],
                ),
              ),
            ),
          if (state.hasFrame) ...[
            const SizedBox(width: 8),
            Text(
              '${state.screenWidth}×${state.screenHeight}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context, ScreenMirrorState state,
      ScreenMirrorNotifier notifier, AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.phonelink, size: 80, color: Colors.grey[300]),
        const SizedBox(height: 16),
        Text(l10n.mirrorPlaceholder,
            style: TextStyle(fontSize: 15, color: Colors.grey[500])),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow),
          label: Text(l10n.startMirror),
          onPressed: () => notifier.start(),
        ),
        if (state.scrcpyAvailable) ...[
          const SizedBox(height: 12),
          Text(l10n.scrcpyAvailableHint,
              style: TextStyle(fontSize: 12, color: Colors.green[600])),
        ],
      ],
    );
  }

  Widget _buildScreenView(BuildContext context, ScreenMirrorState state,
      ScreenMirrorNotifier notifier) {
    final aspectRatio = state.screenWidth / state.screenHeight;

    return FractionallySizedBox(
      heightFactor: _scale,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[800]!, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: _InteractiveScreen(
              notifier: notifier,
              image: state.image,
              imageBytes: state.imageBytes,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSideControls(BuildContext context,
      ScreenMirrorNotifier notifier, AppLocalizations l10n) {
    return Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _SideButton(
            icon: Icons.volume_up,
            tooltip: l10n.volumeUp,
            onPressed: () async {
              await notifier.pressVolumeUp();
              notifier.captureOnce();
            },
          ),
          _SideButton(
            icon: Icons.volume_down,
            tooltip: l10n.volumeDown,
            onPressed: () async {
              await notifier.pressVolumeDown();
              notifier.captureOnce();
            },
          ),
          const SizedBox(height: 24),
          _SideButton(
            icon: Icons.power_settings_new,
            tooltip: l10n.power,
            onPressed: () async {
              await notifier.pressPower();
              notifier.captureOnce();
            },
          ),
          const Spacer(),
          _SideButton(
            icon: Icons.arrow_back,
            tooltip: l10n.backButton,
            onPressed: () async {
              await notifier.pressBack();
              notifier.captureOnce();
            },
          ),
          const SizedBox(height: 4),
          _SideButton(
            icon: Icons.circle_outlined,
            tooltip: l10n.homeButton,
            onPressed: () async {
              await notifier.pressHome();
              notifier.captureOnce();
            },
          ),
          const SizedBox(height: 4),
          _SideButton(
            icon: Icons.crop_square,
            tooltip: l10n.recentsButton,
            onPressed: () async {
              await notifier.pressRecents();
              notifier.captureOnce();
            },
          ),
        ],
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _SideButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: Colors.grey[700]),
        ),
      ),
    );
  }
}

class _InteractiveScreen extends StatefulWidget {
  final ScreenMirrorNotifier notifier;
  final ui.Image? image;
  final Uint8List? imageBytes;

  const _InteractiveScreen({
    required this.notifier,
    required this.image,
    required this.imageBytes,
  });

  @override
  State<_InteractiveScreen> createState() => _InteractiveScreenState();
}

class _InteractiveScreenState extends State<_InteractiveScreen> {
  Offset? _start;
  Offset? _end;
  static const _swipeThreshold = 10.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (d) {
            _start = d.localPosition;
            _end = null;
          },
          onPanUpdate: (d) {
            _end = d.localPosition;
          },
          onPanEnd: (_) {
            if (_start == null) return;
            final end = _end ?? _start!;
            final dx = (end.dx - _start!.dx).abs();
            final dy = (end.dy - _start!.dy).abs();

            if (dx < _swipeThreshold && dy < _swipeThreshold) {
              widget.notifier.tap(
                _start!.dx / constraints.maxWidth,
                _start!.dy / constraints.maxHeight,
              );
            } else {
              widget.notifier.swipe(
                _start!.dx / constraints.maxWidth,
                _start!.dy / constraints.maxHeight,
                end.dx / constraints.maxWidth,
                end.dy / constraints.maxHeight,
              );
            }
            _start = null;
            _end = null;
          },
          child: widget.image != null
              ? RawImage(
                  image: widget.image,
                  fit: BoxFit.contain,
                )
              : Image.memory(
                  widget.imageBytes!,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
        );
      },
    );
  }
}
