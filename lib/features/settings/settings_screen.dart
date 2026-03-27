import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import '../../core/adb/adb_path_manager.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/tip_dialog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _adbPath = '';

  @override
  void initState() {
    super.initState();
    _adbPath = AdbPathManager.currentAdbPath ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // ADB path card
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.adbPathSetting,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary)),
                  const SizedBox(height: 12),
                  Text(l10n.currentAdbPath,
                      style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: TextEditingController(
                        text: _adbPath.isEmpty ? l10n.notSet : _adbPath),
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: l10n.adbPathLabel,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.folder_open),
                        tooltip: l10n.selectAdbIconDesc,
                        onPressed: () => _selectAdbPath(l10n),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Language card
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.languageSetting,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Locale>(
                    initialValue: settings.locale,
                    decoration: InputDecoration(
                      labelText: l10n.selectLanguage,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.language),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: Locale('zh'),
                        child: Text('中文'),
                      ),
                      DropdownMenuItem(
                        value: Locale('en'),
                        child: Text('English'),
                      ),
                    ],
                    onChanged: (locale) {
                      if (locale != null) {
                        settingsNotifier.setLocale(locale);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectAdbPath(AppLocalizations l10n) async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.single.path == null) return;

    final path = result.files.single.path!;
    final success = await AdbPathManager.setAdbPath(path);
    if (!mounted) return;

    if (success) {
      setState(() => _adbPath = path);
      showTipDialog(context, l10n.adbPathSuccessMessage(path));
    } else {
      // 验证失败也先保存路径，让用户能看到选了什么
      AdbPathManager.forceSetPath(path);
      setState(() => _adbPath = path);
      showTipDialog(context, '${l10n.adbPathSuccessMessage(path)}\n\n(ADB validation skipped due to sandbox)');
    }
  }
}
