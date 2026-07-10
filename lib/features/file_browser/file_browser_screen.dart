import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_assist/l10n/app_localizations.dart';
import '../../models/device_file.dart';
import '../../app.dart';
import '../../providers/devices_provider.dart';
import '../../providers/file_browser_provider.dart';
import '../../widgets/tip_dialog.dart';

class FileBrowserScreen extends ConsumerStatefulWidget {
  const FileBrowserScreen({super.key});

  @override
  ConsumerState<FileBrowserScreen> createState() => _FileBrowserScreenState();
}

class _FileBrowserScreenState extends ConsumerState<FileBrowserScreen> {
  bool _loaded = false;
  String _searchQuery = '';
  String? _lastPath;
  bool _dragging = false;
  bool _uploading = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(fileBrowserProvider);
    final notifier = ref.read(fileBrowserProvider.notifier);
    final l10n = AppLocalizations.of(context)!;
    final selectedDevice = ref.watch(devicesProvider).selectedDevice;

    if (selectedDevice == null) {
      _loaded = false;
      return Center(
        child: Text(l10n.noDeviceConnected,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: Colors.grey)),
      );
    }

    // Auto-load when device becomes available or changes
    if (!_loaded) {
      _loaded = true;
      Future.microtask(() => notifier.loadDirectory('/sdcard'));
    }

    // Reload when device changes
    ref.listen(devicesProvider.select((s) => s.selectedDevice), (prev, next) {
      if (next != null && prev != next) {
        _loaded = true;
        notifier.loadDirectory('/sdcard');
      }
    });

    // Clear search when directory changes
    if (_lastPath != state.currentPath) {
      _lastPath = state.currentPath;
      _searchQuery = '';
    }

    // Filter files by search query
    final filteredFiles = _searchQuery.isEmpty
        ? state.files
        : state.files
            .where((f) =>
                f.name.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

    final isActive = ref.watch(activeTabProvider) == 3;

    return DropTarget(
      onDragEntered: (_) { if (isActive) setState(() => _dragging = true); },
      onDragExited: (_) => setState(() => _dragging = false),
      onDragDone: (details) async {
        if (!isActive) return;
        setState(() { _dragging = false; _uploading = true; });
        int uploaded = 0;
        for (final file in details.files) {
          final success = await notifier.uploadLocalFile(file.path);
          if (success) uploaded++;
        }
        if (!mounted) return;
        setState(() => _uploading = false);
        showTipDialog(this.context,
            uploaded > 0 ? l10n.uploadedCount(uploaded) : l10n.uploadFailed);
      },
      child: Stack(
        children: [
          Row(
            children: [
              // Left: quick nav
              _QuickNav(notifier: notifier, currentPath: state.currentPath, l10n: l10n),
              const VerticalDivider(width: 1),
              // Right: file list
              Expanded(
                child: Column(
                  children: [
                    _Toolbar(state: state, notifier: notifier, l10n: l10n),
                    const Divider(height: 1),
                    _PathBreadcrumb(state: state, notifier: notifier),
                    const Divider(height: 1),
                    // Search bar
                    _SearchBar(
                      query: _searchQuery,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      resultCount:
                          _searchQuery.isEmpty ? null : filteredFiles.length,
                      l10n: l10n,
                    ),
                    if (_searchQuery.isNotEmpty) const Divider(height: 1),
                    Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state.error != null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.error_outline,
                                    size: 48, color: Colors.red[300]),
                                const SizedBox(height: 8),
                                Text(state.error!,
                                    style: const TextStyle(color: Colors.grey)),
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                  onPressed: () => notifier.loadDirectory(),
                                  icon: const Icon(Icons.refresh),
                                  label: Text(l10n.refreshFiles),
                                ),
                              ],
                            ),
                          )
                        : filteredFiles.isEmpty
                            ? Center(
                                child: Text(l10n.emptyDirectory,
                                    style: const TextStyle(color: Colors.grey)))
                            : _FileListView(
                                files: filteredFiles,
                                notifier: notifier,
                                l10n: l10n,
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Drag overlay
          if (_dragging)
            Positioned.fill(
              child: Container(
                color: Colors.blue.withValues(alpha: 0.1),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_upload, size: 48, color: Colors.blue),
                        const SizedBox(height: 12),
                        Text(l10n.dropFilesHere,
                            style: const TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          // Uploading overlay
          if (_uploading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.3),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(l10n.uploading),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatefulWidget {
  final String query;
  final ValueChanged<String> onChanged;
  final int? resultCount;
  final AppLocalizations l10n;

  const _SearchBar({
    required this.query,
    required this.onChanged,
    required this.resultCount,
    required this.l10n,
  });

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(covariant _SearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != oldWidget.query && widget.query != _controller.text) {
      _controller.text = widget.query;
      _controller.selection =
          TextSelection.collapsed(offset: widget.query.length);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 34,
              child: TextField(
                controller: _controller,
                onChanged: widget.onChanged,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: widget.l10n.searchHint,
                  hintStyle: const TextStyle(fontSize: 13),
                  prefixIcon: const Icon(Icons.search, size: 18),
                  suffixIcon: widget.query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () => widget.onChanged(''),
                          padding: EdgeInsets.zero,
                        )
                      : null,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
              ),
            ),
          ),
          if (widget.resultCount != null) ...[
            const SizedBox(width: 8),
            Text(
              widget.l10n.searchResultCount(widget.resultCount!),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickNav extends StatelessWidget {
  final FileBrowserNotifier notifier;
  final String currentPath;
  final AppLocalizations l10n;

  const _QuickNav({required this.notifier, required this.currentPath, required this.l10n});

  List<_NavItem> get _shortcuts => [
    _NavItem(l10n.navInternalStorage, '/sdcard', Icons.phone_android),
    _NavItem('DCIM', '/sdcard/DCIM', Icons.camera_alt),
    _NavItem('Pictures', '/sdcard/Pictures', Icons.photo_library),
    _NavItem('Download', '/sdcard/Download', Icons.download),
    _NavItem('Documents', '/sdcard/Documents', Icons.description),
    _NavItem('Music', '/sdcard/Music', Icons.music_note),
    _NavItem('Movies', '/sdcard/Movies', Icons.movie),
    _NavItem('Android/data', '/sdcard/Android/data', Icons.apps),
    _NavItem('Android/obb', '/sdcard/Android/obb', Icons.archive),
    _NavItem(l10n.navSystem, '/system', Icons.settings),
    _NavItem(l10n.navRoot, '/', Icons.folder_special),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              l10n.quickAccess,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _shortcuts.length,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemBuilder: (context, index) {
                final item = _shortcuts[index];
                final isActive = currentPath == item.path;
                return ListTile(
                  dense: true,
                  visualDensity: const VisualDensity(vertical: -2),
                  leading: Icon(item.icon, size: 20,
                      color: isActive
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[600]),
                  title: Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isActive ? FontWeight.w600 : FontWeight.normal,
                      color: isActive
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  selected: isActive,
                  selectedTileColor: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  onTap: () => notifier.navigateToPath(item.path),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final String label;
  final String path;
  final IconData icon;
  const _NavItem(this.label, this.path, this.icon);
}

class _Toolbar extends StatelessWidget {
  final FileBrowserState state;
  final FileBrowserNotifier notifier;
  final AppLocalizations l10n;

  const _Toolbar({
    required this.state,
    required this.notifier,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Back
          IconButton(
            icon: const Icon(Icons.arrow_upward),
            tooltip: l10n.parentDirectory,
            onPressed:
                state.currentPath == '/' ? null : () => notifier.navigateUp(),
          ),
          const SizedBox(width: 4),
          // Refresh
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refreshFiles,
            onPressed:
                state.isLoading ? null : () => notifier.loadDirectory(),
          ),
          const Spacer(),
          // Create folder
          OutlinedButton.icon(
            icon: const Icon(Icons.create_new_folder_outlined, size: 18),
            label: Text(l10n.createFolder),
            onPressed: () => _showCreateFolderDialog(context),
          ),
          const SizedBox(width: 8),
          // Upload
          FilledButton.icon(
            icon: const Icon(Icons.upload_file, size: 18),
            label: Text(l10n.uploadFile),
            onPressed: () async {
              final success =
                  await notifier.uploadFile(state.currentPath);
              if (context.mounted) {
                showTipDialog(context,
                    success ? l10n.uploadSuccess : l10n.uploadFailed);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showCreateFolderDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.createFolder),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.folderNameHint,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            Navigator.of(ctx).pop();
            _doCreateFolder(context, value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _doCreateFolder(context, controller.text);
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    ).then((_) => controller.dispose());
  }

  void _doCreateFolder(BuildContext context, String name) async {
    if (name.trim().isEmpty) return;
    final success = await notifier.createFolder(name.trim());
    if (context.mounted) {
      showTipDialog(
          context, success ? l10n.createFolderSuccess : l10n.createFolderFailed);
    }
  }
}

class _PathBreadcrumb extends StatelessWidget {
  final FileBrowserState state;
  final FileBrowserNotifier notifier;

  const _PathBreadcrumb({required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final segments = state.currentPath.split('/').where((s) => s.isNotEmpty).toList();

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Icon(Icons.phone_android, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 4),
          // Root
          InkWell(
            onTap: () => notifier.navigateToPath('/'),
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text('/', style: TextStyle(color: Colors.grey[700])),
            ),
          ),
          // Segments
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: segments.length,
              itemBuilder: (context, index) {
                final path = '/${segments.sublist(0, index + 1).join('/')}';
                final isLast = index == segments.length - 1;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chevron_right, size: 16, color: Colors.grey[400]),
                    InkWell(
                      onTap: isLast ? null : () => notifier.navigateToPath(path),
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 2),
                        child: Text(
                          segments[index],
                          style: TextStyle(
                            color: isLast
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[700],
                            fontWeight:
                                isLast ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FileListView extends StatelessWidget {
  final List<DeviceFile> files;
  final FileBrowserNotifier notifier;
  final AppLocalizations l10n;

  const _FileListView({
    required this.files,
    required this.notifier,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Container(
          color: Colors.grey[100],
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const SizedBox(width: 32),
              Expanded(flex: 4, child: Text(l10n.fileName, style: _headerStyle)),
              Expanded(flex: 2, child: Text(l10n.fileSize, style: _headerStyle)),
              Expanded(flex: 3, child: Text(l10n.fileDate, style: _headerStyle)),
              Expanded(
                  flex: 2,
                  child: Text(l10n.filePermissions, style: _headerStyle)),
              const SizedBox(width: 80),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Scrollbar(
            child: ListView.builder(
              itemCount: files.length,
              itemBuilder: (context, index) {
                final file = files[index];
                return _FileRow(
                  file: file,
                  notifier: notifier,
                  l10n: l10n,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  static const _headerStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.grey,
  );
}

class _FileRow extends StatelessWidget {
  final DeviceFile file;
  final FileBrowserNotifier notifier;
  final AppLocalizations l10n;

  const _FileRow({
    required this.file,
    required this.notifier,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: file.isDirectory || file.isSymlink
          ? () => notifier.enterDirectory(file)
          : null,
      onDoubleTap: !file.isDirectory && !file.isSymlink
          ? () => _downloadFile(context)
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            Icon(_iconForFile(file), size: 24, color: _colorForFile(file)),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: Text(
                file.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: file.isDirectory
                      ? Theme.of(context).colorScheme.primary
                      : null,
                  fontWeight:
                      file.isDirectory ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(file.displaySize,
                  style: const TextStyle(fontSize: 13, color: Colors.grey)),
            ),
            Expanded(
              flex: 3,
              child: Text(file.date,
                  style: const TextStyle(fontSize: 13, color: Colors.grey)),
            ),
            Expanded(
              flex: 2,
              child: Text(file.permissions,
                  style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: Colors.grey[600])),
            ),
            SizedBox(
              width: 80,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (!file.isDirectory)
                    IconButton(
                      icon: const Icon(Icons.download, size: 18),
                      tooltip: l10n.downloadFile,
                      onPressed: () => _downloadFile(context),
                      visualDensity: VisualDensity.compact,
                    ),
                  IconButton(
                    icon: Icon(Icons.delete_outline,
                        size: 18, color: Colors.red[300]),
                    tooltip: l10n.deleteFile,
                    onPressed: () => _confirmDelete(context),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _downloadFile(BuildContext context) async {
    final path = await notifier.downloadFile(file);
    if (context.mounted) {
      showTipDialog(context,
          path != null ? l10n.downloadSuccess(path) : l10n.downloadFailed);
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteFile),
        content: Text(l10n.deleteConfirm(file.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final success = await notifier.deleteItem(file);
              if (context.mounted) {
                showTipDialog(context,
                    success ? l10n.deleteSuccess : l10n.deleteFailed);
              }
            },
            child: Text(l10n.deleteFile),
          ),
        ],
      ),
    );
  }

  IconData _iconForFile(DeviceFile f) {
    if (f.isDirectory) return Icons.folder;
    if (f.isSymlink) return Icons.link;
    switch (f.extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'webp':
      case 'bmp':
        return Icons.image;
      case 'mp4':
      case 'avi':
      case 'mkv':
      case 'mov':
      case '3gp':
        return Icons.video_file;
      case 'mp3':
      case 'wav':
      case 'flac':
      case 'aac':
      case 'ogg':
        return Icons.audio_file;
      case 'apk':
        return Icons.android;
      case 'zip':
      case 'tar':
      case 'gz':
      case 'rar':
      case '7z':
        return Icons.archive;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'txt':
      case 'log':
      case 'json':
      case 'xml':
      case 'csv':
        return Icons.description;
      case 'db':
      case 'sqlite':
        return Icons.storage;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _colorForFile(DeviceFile f) {
    if (f.isDirectory) return const Color(0xFFFFA726);
    if (f.isSymlink) return Colors.teal;
    switch (f.extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'webp':
        return const Color(0xFF66BB6A);
      case 'mp4':
      case 'avi':
      case 'mkv':
      case 'mov':
        return const Color(0xFFEF5350);
      case 'mp3':
      case 'wav':
      case 'flac':
        return const Color(0xFFAB47BC);
      case 'apk':
        return const Color(0xFF66BB6A);
      default:
        return const Color(0xFF42A5F5);
    }
  }
}
