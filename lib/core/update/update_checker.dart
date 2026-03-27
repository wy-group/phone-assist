import 'dart:convert';
import 'package:http/http.dart' as http;

class ReleaseInfo {
  final String version;
  final String htmlUrl;
  final String body;
  final String publishedAt;

  const ReleaseInfo({
    required this.version,
    required this.htmlUrl,
    required this.body,
    required this.publishedAt,
  });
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
        return ReleaseInfo(
          version: latestVersion,
          htmlUrl: data['html_url'] as String? ?? '',
          body: data['body'] as String? ?? '',
          publishedAt: data['published_at'] as String? ?? '',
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
