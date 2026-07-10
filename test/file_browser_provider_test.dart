import 'package:flutter_test/flutter_test.dart';
import 'package:phone_assist/providers/file_browser_provider.dart';

void main() {
  late FileBrowserNotifier notifier;

  setUp(() {
    notifier = FileBrowserNotifier();
  });

  tearDown(() {
    notifier.dispose();
  });

  group('parseLsOutput', () {
    test('parses a typical toybox ls -la listing', () {
      const output = '''
total 88
drwxrwx--x 17 root sdcard_rw 4096 2024-11-20 10:11 .
drwxrwx--x  4 root sdcard_rw 4096 2023-01-01 08:00 ..
drwxrwx--x  4 root sdcard_rw 4096 2024-06-02 21:14 Android
drwxrwx--x  3 root sdcard_rw 4096 2023-05-11 09:30 DCIM
-rw-rw----  1 root sdcard_rw 1048576 2024-01-15 10:30 report.pdf
-rw-rw----  1 root sdcard_rw 512 2024-03-02 18:00 notes.txt
''';
      final files = notifier.parseLsOutput(output, '/sdcard');

      // "total", "." and ".." are skipped
      expect(files.length, 4);

      final android = files.firstWhere((f) => f.name == 'Android');
      expect(android.isDirectory, isTrue);
      expect(android.path, '/sdcard/Android');
      expect(android.owner, 'root');
      expect(android.group, 'sdcard_rw');

      final pdf = files.firstWhere((f) => f.name == 'report.pdf');
      expect(pdf.isDirectory, isFalse);
      expect(pdf.size, 1048576);
      expect(pdf.date, '2024-01-15 10:30');
      expect(pdf.permissions, '-rw-rw----');
    });

    test('directories sort first, then case-insensitive by name', () {
      const output = '''
-rw-rw---- 1 root root 10 2024-01-01 00:00 zebra.txt
drwxrwx--x 2 root root 4096 2024-01-01 00:00 beta
-rw-rw---- 1 root root 10 2024-01-01 00:00 Apple.txt
drwxrwx--x 2 root root 4096 2024-01-01 00:00 Alpha
''';
      final files = notifier.parseLsOutput(output, '/x');
      expect(files.map((f) => f.name).toList(),
          ['Alpha', 'beta', 'Apple.txt', 'zebra.txt']);
    });

    test('handles file names containing spaces', () {
      const output =
          '-rw-rw---- 1 root sdcard_rw 2048 2024-01-15 10:30 my holiday photo.jpg';
      final files = notifier.parseLsOutput(output, '/sdcard/DCIM');
      expect(files.single.name, 'my holiday photo.jpg');
      expect(files.single.path, '/sdcard/DCIM/my holiday photo.jpg');
      expect(files.single.size, 2048);
    });

    test('strips symlink targets and marks them as symlinks', () {
      const output =
          'lrwxrwxrwx 1 root root 21 2009-01-01 08:00 sdcard -> /storage/self/primary';
      final files = notifier.parseLsOutput(output, '/');
      expect(files.single.name, 'sdcard');
      expect(files.single.isSymlink, isTrue);
      expect(files.single.isDirectory, isFalse);
      expect(files.single.path, '/sdcard');
    });

    test('does not duplicate slash when parent is root or ends with /', () {
      const output =
          'drwxr-xr-x 2 root root 4096 2024-01-01 00:00 system';
      expect(notifier.parseLsOutput(output, '/').single.path, '/system');
      expect(notifier.parseLsOutput(output, '/data/').single.path,
          '/data/system');
    });

    test('skips unstatable "?" entries instead of crashing', () {
      const output = '''
d????????? ? ? ? ? ? secured
drwxrwx--x 2 root root 4096 2024-01-01 00:00 visible
''';
      final files = notifier.parseLsOutput(output, '/data');
      expect(files.map((f) => f.name).toList(), ['visible']);
    });

    test('tolerates error lines mixed into the listing', () {
      const output = '''
ls: /sdcard/Android/data/com.foo: Permission denied
drwxrwx--x 2 root root 4096 2024-01-01 00:00 com.bar
''';
      final files = notifier.parseLsOutput(output, '/sdcard/Android/data');
      expect(files.map((f) => f.name).toList(), ['com.bar']);
    });

    test('returns empty list for empty output', () {
      expect(notifier.parseLsOutput('', '/sdcard'), isEmpty);
    });
  });
}
