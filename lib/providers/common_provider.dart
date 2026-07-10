import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/adb/adb_tool.dart';
import '../models/adb_function.dart';

class CommonState {
  final String? dialogMessage;
  final bool showDialog;
  final bool showInputDialog;
  final bool showPortReverseDialog;
  final bool showUsbInternetDialog;

  const CommonState({
    this.dialogMessage,
    this.showDialog = false,
    this.showInputDialog = false,
    this.showPortReverseDialog = false,
    this.showUsbInternetDialog = false,
  });

  CommonState copyWith({
    String? Function()? dialogMessage,
    bool? showDialog,
    bool? showInputDialog,
    bool? showPortReverseDialog,
    bool? showUsbInternetDialog,
  }) {
    return CommonState(
      dialogMessage:
          dialogMessage != null ? dialogMessage() : this.dialogMessage,
      showDialog: showDialog ?? this.showDialog,
      showInputDialog: showInputDialog ?? this.showInputDialog,
      showPortReverseDialog: showPortReverseDialog ?? this.showPortReverseDialog,
      showUsbInternetDialog: showUsbInternetDialog ?? this.showUsbInternetDialog,
    );
  }
}

class CommonNotifier extends StateNotifier<CommonState> {
  CommonNotifier() : super(const CommonState());

  void showTip(String message) {
    state = state.copyWith(
      dialogMessage: () => message,
      showDialog: true,
    );
  }

  void dismissDialog() {
    state = state.copyWith(
      showDialog: false,
      dialogMessage: () => null,
    );
  }

  void setShowInputDialog(bool show) {
    state = state.copyWith(showInputDialog: show);
  }

  Future<void> executeAction(AdbFunctionType type) async {
    if (AdbTool.selectedDeviceId == null) {
      showTip('No device available');
      return;
    }

    try {
      switch (type) {
        case AdbFunctionType.installApk:
          await _installApp();
        case AdbFunctionType.inputText:
          setShowInputDialog(true);
        case AdbFunctionType.screenshot:
          await _takeScreenshot();
        case AdbFunctionType.viewCurrentActivity:
          await _viewActivity();
        case AdbFunctionType.readClipboard:
          await _readClipboard();
        case AdbFunctionType.portReverse:
          state = state.copyWith(showPortReverseDialog: true);
        case AdbFunctionType.rebootDevice:
          await _execAndShow('reboot');
        case AdbFunctionType.isRooted:
          await _execAndShow('su -c id');
        case AdbFunctionType.wifiInfo:
          await _execAndShow('dumpsys wifi');
        case AdbFunctionType.cpuInfo:
          await _execAndShow('top -n 1');
        case AdbFunctionType.networkStatus:
          await _execAndShow('dumpsys connectivity');
        case AdbFunctionType.batteryStatus:
          await _execAndShow('dumpsys battery');
        case AdbFunctionType.screenResolution:
          await _execAndShow('wm size');
        case AdbFunctionType.developerOptions:
          await _execAndShow(
              'am start -a android.settings.APPLICATION_DEVELOPMENT_SETTINGS');
        case AdbFunctionType.usbInternet:
          state = state.copyWith(showUsbInternetDialog: true);
        default:
          break;
      }
    } catch (e) {
      showTip('Operation failed: $e');
    }
  }

  static const _maxOutputLength = 10000;

  Future<void> _execAndShow(String command) async {
    final result = await AdbTool.exec(command);
    if (result.isEmpty) {
      showTip('No result returned');
    } else if (result.length > _maxOutputLength) {
      showTip('${result.substring(0, _maxOutputLength)}\n\n... (truncated)');
    } else {
      showTip(result);
    }
  }

  Future<void> _installApp() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['apk'],
    );
    if (result == null || result.files.isEmpty || result.files.single.path == null) {
      showTip('No APK file selected');
      return;
    }
    showTip('Installing...');
    final success = await AdbTool.installApk(result.files.single.path!);
    showTip(success ? 'Installation successful' : 'Installation failed');
  }

  Future<void> _takeScreenshot() async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir == null) {
      showTip('No folder selected');
      return;
    }
    final savePath =
        '$dir/screen_${DateTime.now().millisecondsSinceEpoch}.png';
    final success = await AdbTool.takeScreenshot(savePath);
    showTip(success ? 'Screenshot saved successfully!' : 'Screenshot failed');
  }

  Future<void> _viewActivity() async {
    final activity = await AdbTool.getCurrentActivity();
    showTip(activity != null
        ? 'Current Activity:\n\n$activity'
        : 'Unable to get Activity');
  }

  Future<void> _readClipboard() async {
    // Method 1: Android 12+ (cmd clipboard)
    var result = await AdbTool.exec('cmd clipboard get-text 2>/dev/null');
    if (result.isNotEmpty &&
        !result.contains('Exception') &&
        !result.contains('Error') &&
        !result.contains('Unknown command') &&
        !result.contains('not found')) {
      showTip(result);
      return;
    }

    // Method 2: service call clipboard (getPrimaryClip)
    // Works on most Android versions, but output needs hex parsing
    result = await AdbTool.exec('service call clipboard 2 i32 1 i32 0');
    if (result.contains('Parcel')) {
      final text = parseClipboardHex(result);
      if (text.isNotEmpty) {
        showTip(text);
        return;
      }
    }

    // Method 3: try older transaction code
    result = await AdbTool.exec('service call clipboard 1 i32 1 i32 0');
    if (result.contains('Parcel')) {
      final text = parseClipboardHex(result);
      if (text.isNotEmpty) {
        showTip(text);
        return;
      }
    }

    showTip('Clipboard is empty or cannot be read');
  }

  /// Parse `service call clipboard` Parcel hex dump into text.
  /// Public for testing.
  String parseClipboardHex(String raw) {
    // Extract all hex data between 0x addresses
    // Format: 0x00000010: 006c006c 006f0048 00000065 ... '..l.l.o.H...e...'
    final lines = raw.split('\n');
    final hexValues = <int>[];
    for (final line in lines) {
      final match = RegExp(r"^\s*0x[0-9a-f]+:\s+(.+?)\s+'").firstMatch(line);
      if (match == null) continue;
      final hexPart = match.group(1)!.trim();
      for (final word in hexPart.split(RegExp(r'\s+'))) {
        if (word.length != 8) continue;
        final val = int.tryParse(word, radix: 16);
        if (val == null) continue;
        // Each 32-bit word contains two UTF-16 chars (little-endian)
        final lo = val & 0xFFFF;
        final hi = (val >> 16) & 0xFFFF;
        hexValues.add(lo);
        hexValues.add(hi);
      }
    }

    // Find the actual string: skip metadata, look for the text length marker
    // The clip data starts after several int32 fields
    // Try to find printable chars sequence
    final buf = StringBuffer();
    bool started = false;
    int zeroCount = 0;
    for (final v in hexValues) {
      if (v >= 0x20 && v < 0xFFFF && v != 0xFFFF) {
        started = true;
        zeroCount = 0;
        buf.writeCharCode(v);
      } else if (started) {
        zeroCount++;
        if (zeroCount > 2) break;
      }
    }
    return buf.toString().trim();
  }

  Future<void> sendInputText(String text) async {
    final success = await AdbTool.inputText(text);
    showTip(success ? 'Input successful' : 'Input failed');
  }

  void setShowPortReverseDialog(bool show) {
    state = state.copyWith(showPortReverseDialog: show);
  }

  void setShowUsbInternetDialog(bool show) {
    state = state.copyWith(showUsbInternetDialog: show);
  }

  Future<List<String>> getReverseMappings() async {
    return AdbTool.reverseList();
  }

  Future<bool> addReverseMapping(int remotePort, int localPort) async {
    final r = await AdbTool.reverseAdd(remotePort, localPort);
    return r.success;
  }

  Future<bool> removeReverseMapping(int remotePort) async {
    final r = await AdbTool.reverseRemove(remotePort);
    return r.success;
  }

  Future<bool> removeAllReverseMappings() async {
    final r = await AdbTool.reverseRemoveAll();
    return r.success;
  }
}

final commonProvider =
    StateNotifierProvider<CommonNotifier, CommonState>((ref) {
  return CommonNotifier();
});
