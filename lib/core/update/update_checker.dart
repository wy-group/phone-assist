import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ReleaseAsset {
  final String name;
  final String downloadUrl;
  final int size;

  const ReleaseAsset({
    required this.name,
    required this.downloadUrl,
    required this.size,
  });
}

class ReleaseInfo {
  final String version;
  final String htmlUrl;
  final String body;
  final String publishedAt;
  final List<ReleaseAsset> assets;

  const ReleaseInfo({
    required this.version,
    required this.htmlUrl,
    required this.body,
    required this.publishedAt,
    this.assets = const [],
  });

  /// Get the download asset matching current platform.
  ReleaseAsset? get platformAsset {
    final keyword = Platform.isMacOS
        ? 'macos'
        : Platform.isLinux
            ? 'linux'
            : Platform.isWindows
                ? 'windows'
                : '';
    if (keyword.isEmpty) return null;
    try {
      return assets.firstWhere(
        (a) => a.name.toLowerCase().contains(keyword),
      );
    } catch (_) {
      return null;
    }
  }
}

class UpdateChecker {
  static const _owner = 'wy-group';
  static const _repo = 'phone-assist';

  /// Check GitHub latest release and compare with current version.
  /// Returns [ReleaseInfo] if a newer version is available, otherwise null.
  static Future<ReleaseInfo?> checkForUpdate(String currentVersion) async {
    try {
      final uri = Uri.parse(
        'https://api.github.com/repos/$_owner/$_repo/releases/latest',
      );
      final response = await http.get(uri, headers: {
        'Accept': 'application/vnd.github.v3+json',
      }).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final data = json.decode(response.body) as Map<String, dynamic>;
      final tagName = data['tag_name'] as String? ?? '';
      final latestVersion = tagName.startsWith('v') ? tagName.substring(1) : tagName;

      if (_isNewer(latestVersion, currentVersion)) {
        final rawAssets = data['assets'] as List<dynamic>? ?? [];
        final assets = rawAssets.map((a) {
          final map = a as Map<String, dynamic>;
          return ReleaseAsset(
            name: map['name'] as String? ?? '',
            downloadUrl: map['browser_download_url'] as String? ?? '',
            size: map['size'] as int? ?? 0,
          );
        }).toList();

        return ReleaseInfo(
          version: latestVersion,
          htmlUrl: data['html_url'] as String? ?? '',
          body: data['body'] as String? ?? '',
          publishedAt: data['published_at'] as String? ?? '',
          assets: assets,
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Returns true if [remote] is newer than [local].
  /// Compares semantic version segments (e.g. "1.2.0" vs "1.0.0").
  static bool _isNewer(String remote, String local) {
    final r = remote.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final l = local.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    final len = r.length > l.length ? r.length : l.length;
    for (var i = 0; i < len; i++) {
      final rv = i < r.length ? r[i] : 0;
      final lv = i < l.length ? l[i] : 0;
      if (rv > lv) return true;
      if (rv < lv) return false;
    }
    return false;
  }
}
