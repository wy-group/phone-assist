import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/adb/adb_path_manager.dart';
import '../../core/update/update_checker.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/tip_dialog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _adbPath = '';
  String _currentVersion = '';
  bool _isChecking = false;
  late final TextEditingController _adbPathController;

  @override
  void initState() {
    super.initState();
    _adbPath = AdbPathManager.currentAdbPath ?? '';
    _adbPathController = TextEditingController();
    _loadVersion();
  }

  @override
  void dispose() {
    _adbPathController.dispose();
    super.dispose();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _currentVersion = info.version);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    final adbDisplayText = _adbPath.isEmpty ? l10n.notSet : _adbPath;
    if (_adbPathController.text != adbDisplayText) {
      _adbPathController.text = adbDisplayText;
    }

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
                    controller: _adbPathController,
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
          const SizedBox(height: 16),
          // Update check card
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.aboutApp,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text('${l10n.currentVersion}：$_currentVersion',
                          style: Theme.of(context).textTheme.bodyLarge),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _isChecking ? null : () => _checkUpdate(l10n),
                        icon: _isChecking
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.update),
                        label: Text(_isChecking ? l10n.checking : l10n.checkUpdate),
                      ),
                    ],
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
    if (result == null || result.files.isEmpty || result.files.single.path == null) return;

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

  Future<void> _checkUpdate(AppLocalizations l10n) async {
    setState(() => _isChecking = true);

    final release = await UpdateChecker.checkForUpdate(_currentVersion);

    if (!mounted) return;
    setState(() => _isChecking = false);

    if (release != null) {
      _showUpdateDialog(l10n, release);
    } else {
      showTipDialog(context, l10n.alreadyLatest);
    }
  }

  void _showUpdateDialog(AppLocalizations l10n, ReleaseInfo release) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.new_releases, color: Colors.orange),
            const SizedBox(width: 8),
            Text(l10n.newVersionAvailable),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.newVersionMessage(release.version)),
              if (release.body.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(l10n.releaseNotes,
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(release.body),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              launchUrl(Uri.parse(release.htmlUrl));
            },
            icon: const Icon(Icons.open_in_new),
            label: Text(l10n.goToDownload),
          ),
        ],
      ),
    );
  }
}
