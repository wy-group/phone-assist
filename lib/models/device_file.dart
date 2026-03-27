class DeviceFile {
  final String name;
  final String path;
  final bool isDirectory;
  final bool isSymlink;
  final String permissions;
  final String owner;
  final String group;
  final int size;
  final String date;

  const DeviceFile({
    required this.name,
    required this.path,
    this.isDirectory = false,
    this.isSymlink = false,
    this.permissions = '',
    this.owner = '',
    this.group = '',
    this.size = 0,
    this.date = '',
  });

  String get displaySize {
    if (isDirectory) return '-';
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    if (size < 1024 * 1024 * 1024) {
      return '${(size / 1024 / 1024).toStringAsFixed(1)} MB';
    }
    return '${(size / 1024 / 1024 / 1024).toStringAsFixed(1)} GB';
  }

  String get extension {
    if (isDirectory) return '';
    final dotIndex = name.lastIndexOf('.');
    return dotIndex > 0 ? name.substring(dotIndex + 1).toLowerCase() : '';
  }
}
