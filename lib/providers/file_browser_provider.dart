import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/adb/adb_tool.dart';
import '../models/device_file.dart';

class FileBrowserState {
  final String currentPath;
  final List<DeviceFile> files;
  final bool isLoading;
  final String? error;
  final List<String> pathHistory;

  const FileBrowserState({
    this.currentPath = '/sdcard',
    this.files = const [],
    this.isLoading = false,
    this.error,
    this.pathHistory = const ['/sdcard'],
  });

  FileBrowserState copyWith({
    String? currentPath,
    List<DeviceFile>? files,
    bool? isLoading,
    String? Function()? error,
    List<String>? pathHistory,
  }) {
    return FileBrowserState(
      currentPath: currentPath ?? this.currentPath,
      files: files ?? this.files,
      isLoading: isLoading ?? this.isLoading,
      error: error != null ? error() : this.error,
      pathHistory: pathHistory ?? this.pathHistory,
    );
  }
}

class FileBrowserNotifier extends StateNotifier<FileBrowserState> {
  FileBrowserNotifier() : super(const FileBrowserState());

  Future<void> loadDirectory([String? path]) async {
    final targetPath = path ?? state.currentPath;
    state = state.copyWith(isLoading: true, error: () => null);

    final result = await AdbTool.listFiles(targetPath);
    final files = parseLsOutput(result.output, targetPath);
    // `ls` exits non-zero when some entries are unreadable (e.g.
    // /sdcard/Android/data on Android 11+) but still lists the rest —
    // only treat it as an error when nothing could be parsed.
    if (!result.success && files.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        error: () => result.errorMessage ?? 'Load failed',
      );
      return;
    }

    // Update path history
    var history = List<String>.from(state.pathHistory);
    if (path != null) {
      final idx = history.indexOf(path);
      if (idx >= 0) {
        history = history.sublist(0, idx + 1);
      } else {
        history.add(path);
      }
    }

    state = state.copyWith(
      currentPath: targetPath,
      files: files,
      isLoading: false,
      pathHistory: history,
    );
  }

  /// Parse `ls -la` output into [DeviceFile]s. Public for testing.
  List<DeviceFile> parseLsOutput(String output, String parentPath) {
    final files = <DeviceFile>[];
    for (final line in output.split('\n')) {
      if (line.isEmpty || line.startsWith('total')) continue;

      // Parse `ls -la` output:
      // drwxrwx--x  5 root sdcard_rw 4096 2024-01-15 10:30 Android
      // -rw-rw----  1 root sdcard_rw 1234 2024-01-15 10:30 file.txt
      // lrwxrwxrwx  1 root root       12 2024-01-15 10:30 link -> target
      final parts = line.split(RegExp(r'\s+'));
      if (parts.length < 8) continue;

      final permissions = parts[0];
      final owner = parts.length > 2 ? parts[2] : '';
      final group = parts.length > 3 ? parts[3] : '';

      // Find size - it's a number before the date
      int sizeIndex = -1;
      for (int i = 3; i < parts.length; i++) {
        if (int.tryParse(parts[i]) != null &&
            i + 1 < parts.length &&
            RegExp(r'\d{4}-\d{2}-\d{2}').hasMatch(parts[i + 1])) {
          sizeIndex = i;
          break;
        }
      }
      if (sizeIndex < 0) continue;

      final size = int.tryParse(parts[sizeIndex]) ?? 0;
      final date = (sizeIndex + 2 < parts.length)
          ? '${parts[sizeIndex + 1]} ${parts[sizeIndex + 2]}'
          : '';

      // Name is everything after the date+time
      final nameStartIndex = sizeIndex + 3;
      if (nameStartIndex >= parts.length) continue;
      var name = parts.sublist(nameStartIndex).join(' ');

      // Handle symlinks: name -> target
      final isSymlink = permissions.startsWith('l');
      if (isSymlink && name.contains(' -> ')) {
        name = name.split(' -> ').first;
      }

      if (name == '.' || name == '..') continue;

      final isDir = permissions.startsWith('d');
      final cleanParent =
          parentPath.endsWith('/') ? parentPath : '$parentPath/';

      files.add(DeviceFile(
        name: name,
        path: '$cleanParent$name',
        isDirectory: isDir,
        isSymlink: isSymlink,
        permissions: permissions,
        owner: owner,
        group: group,
        size: size,
        date: date,
      ));
    }

    // Sort: directories first, then by name
    files.sort((a, b) {
      if (a.isDirectory && !b.isDirectory) return -1;
      if (!a.isDirectory && b.isDirectory) return 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return files;
  }

  Future<void> navigateUp() async {
    if (state.currentPath == '/') return;
    final lastSlash = state.currentPath.lastIndexOf('/');
    final parent = lastSlash <= 0 ? '/' : state.currentPath.substring(0, lastSlash);
    await loadDirectory(parent);
  }

  Future<void> enterDirectory(DeviceFile file) async {
    // Symlinks are enterable too (e.g. /sdcard -> /storage/self/primary);
    // `ls` follows the link, so a symlinked directory lists its target.
    if (!file.isDirectory && !file.isSymlink) return;
    await loadDirectory(file.path);
  }

  void navigateToPath(String path) {
    loadDirectory(path);
  }

  Future<String?> downloadFile(DeviceFile file) async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir == null) return null;

    final localPath = '$dir/${file.name}';
    final success = await AdbTool.pullFile(file.path, localPath);
    return success ? localPath : null;
  }

  Future<bool> uploadFile(String remotePath) async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.isEmpty || result.files.single.path == null) return false;

    final localPath = result.files.single.path!;
    final fileName = result.files.single.name;
    final cleanRemote =
        remotePath.endsWith('/') ? remotePath : '$remotePath/';
    final r = await AdbTool.pushFile(localPath, '$cleanRemote$fileName');
    if (r.success) {
      await loadDirectory();
    }
    return r.success;
  }

  /// Upload a local file by its path to the current remote directory
  Future<bool> uploadLocalFile(String localPath) async {
    final fileName = localPath.split('/').last.split('\\').last;
    final cleanRemote = state.currentPath.endsWith('/')
        ? state.currentPath
        : '${state.currentPath}/';
    final r = await AdbTool.pushFile(localPath, '$cleanRemote$fileName');
    if (r.success) {
      await loadDirectory();
    }
    return r.success;
  }

  Future<bool> deleteItem(DeviceFile file) async {
    final r = await AdbTool.deleteFile(file.path);
    if (r.success) {
      await loadDirectory();
    }
    return r.success;
  }

  Future<bool> createFolder(String name) async {
    final cleanPath = state.currentPath.endsWith('/')
        ? state.currentPath
        : '${state.currentPath}/';
    final r = await AdbTool.createDirectory('$cleanPath$name');
    if (r.success) {
      await loadDirectory();
    }
    return r.success;
  }

}

final fileBrowserProvider =
    StateNotifierProvider<FileBrowserNotifier, FileBrowserState>((ref) {
  return FileBrowserNotifier();
});
