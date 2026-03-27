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
    final windowId = int.parse(args[1]);
    final argument = args.length > 2 ? jsonDecode(args[2]) as Map<String, dynamic> : <String, dynamic>{};
    runApp(MirrorWindowApp(windowId: windowId, argument: argument));
    return;
  }

  // Main window
  await AdbPathManager.getAdbPath();
  runApp(const ProviderScope(child: PhoneAssistApp()));
}
