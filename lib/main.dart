import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/adb/adb_path_manager.dart';
import 'features/screen_mirror/mirror_window.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Sub-window entry point
  if (args.firstOrNull == 'multi_window') {
    if (args.length < 2) return;
    final windowId = int.tryParse(args[1]);
    if (windowId == null) return;
    Map<String, dynamic> argument = <String, dynamic>{};
    if (args.length > 2) {
      try {
        argument = jsonDecode(args[2]) as Map<String, dynamic>;
      } catch (e) {
        // Invalid JSON argument, use empty map
      }
    }
    runApp(MirrorWindowApp(windowId: windowId, argument: argument));
    return;
  }

  // Main window
  try {
    await AdbPathManager.getAdbPath();
  } catch (e) {
    // ADB not found on startup, user can set it in settings
  }
  runApp(const ProviderScope(child: PhoneAssistApp()));
}
