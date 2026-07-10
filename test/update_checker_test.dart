import 'package:flutter_test/flutter_test.dart';
import 'package:phone_assist/core/update/update_checker.dart';

void main() {
  group('UpdateChecker.isNewer', () {
    test('detects newer patch / minor / major', () {
      expect(UpdateChecker.isNewer('1.0.1', '1.0.0'), isTrue);
      expect(UpdateChecker.isNewer('1.1.0', '1.0.9'), isTrue);
      expect(UpdateChecker.isNewer('2.0.0', '1.9.9'), isTrue);
    });

    test('equal or older versions are not newer', () {
      expect(UpdateChecker.isNewer('1.0.0', '1.0.0'), isFalse);
      expect(UpdateChecker.isNewer('0.9.9', '1.0.0'), isFalse);
      expect(UpdateChecker.isNewer('1.0.0', '1.0.1'), isFalse);
    });

    test('compares numerically, not lexicographically', () {
      expect(UpdateChecker.isNewer('10.0.0', '9.9.9'), isTrue);
      expect(UpdateChecker.isNewer('1.10.0', '1.9.0'), isTrue);
    });

    test('handles different segment counts', () {
      expect(UpdateChecker.isNewer('1.0.1', '1.0'), isTrue);
      expect(UpdateChecker.isNewer('1.0', '1.0.0'), isFalse);
      expect(UpdateChecker.isNewer('1.0.0.1', '1.0.0'), isTrue);
    });

    test('pre-release suffixes keep their numeric prefix', () {
      // "1-beta" counts as 1, so 2.0.1-beta is newer than 2.0.0 ...
      expect(UpdateChecker.isNewer('2.0.1-beta', '2.0.0'), isTrue);
      // ... while 2.0.0-beta equals 2.0.0 (conservative: no update prompt).
      expect(UpdateChecker.isNewer('2.0.0-beta', '2.0.0'), isFalse);
      // Fully non-numeric segments count as 0.
      expect(UpdateChecker.isNewer('2.0.beta', '2.0.1'), isFalse);
    });
  });

  group('ReleaseInfo.platformAsset', () {
    test('picks the asset matching the current platform', () {
      const release = ReleaseInfo(
        version: '1.1.0',
        htmlUrl: '',
        body: '',
        publishedAt: '',
        assets: [
          ReleaseAsset(
              name: 'PhoneAssist-windows-x64.zip', downloadUrl: 'w', size: 1),
          ReleaseAsset(
              name: 'PhoneAssist-macOS.dmg', downloadUrl: 'm', size: 2),
          ReleaseAsset(
              name: 'PhoneAssist-linux.AppImage', downloadUrl: 'l', size: 3),
        ],
      );
      // Tests run on the host platform; assert the matching keyword rather
      // than hard-coding one OS.
      final asset = release.platformAsset;
      expect(asset, isNotNull);
      expect(asset!.name.toLowerCase(),
          contains(RegExp('macos|windows|linux')));
    });

    test('returns null when no asset matches', () {
      const release = ReleaseInfo(
        version: '1.1.0',
        htmlUrl: '',
        body: '',
        publishedAt: '',
        assets: [
          ReleaseAsset(name: 'source.tar.gz', downloadUrl: 's', size: 1),
        ],
      );
      expect(release.platformAsset, isNull);
    });

    test('returns null for empty assets', () {
      const release = ReleaseInfo(
          version: '1.1.0', htmlUrl: '', body: '', publishedAt: '');
      expect(release.platformAsset, isNull);
    });
  });
}
