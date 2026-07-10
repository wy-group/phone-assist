import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:phone_assist/core/adb/adb_tool.dart';

/// Build a synthetic `screencap` (raw) payload.
Uint8List rawFrame({
  required int w,
  required int h,
  int format = 1,
  int headerSize = 16,
  int extraBytes = 0,
}) {
  final b = Uint8List(headerSize + w * h * 4 + extraBytes);
  final bd = ByteData.sublistView(b);
  bd.setUint32(0, w, Endian.little);
  bd.setUint32(4, h, Endian.little);
  bd.setUint32(8, format, Endian.little);
  if (headerSize >= 16) bd.setUint32(12, 1, Endian.little); // colorspace
  return b;
}

void main() {
  setUp(() {
    AdbTool.selectedDeviceId = null;
  });

  group('parseDevicesOutput', () {
    test('parses a typical device list', () {
      const output = 'List of devices attached\n703f39b8\tdevice';
      expect(AdbTool.parseDevicesOutput(output), ['703f39b8']);
    });

    test('handles Windows CRLF line endings', () {
      const output =
          'List of devices attached\r\n703f39b8\tdevice\r\nemulator-5554\tdevice\r\n';
      expect(AdbTool.parseDevicesOutput(output), ['703f39b8', 'emulator-5554']);
    });

    test('excludes offline and unauthorized devices', () {
      const output = 'List of devices attached\n'
          'aaa\tdevice\n'
          'bbb\toffline\n'
          'ccc\tunauthorized\n';
      expect(AdbTool.parseDevicesOutput(output), ['aaa']);
    });

    test('ignores daemon startup noise', () {
      const output = '* daemon not running; starting now at tcp:5037\n'
          '* daemon started successfully\n'
          'List of devices attached\n'
          '703f39b8\tdevice';
      expect(AdbTool.parseDevicesOutput(output), ['703f39b8']);
    });

    test('returns empty list when no devices attached', () {
      expect(AdbTool.parseDevicesOutput('List of devices attached'), isEmpty);
      expect(AdbTool.parseDevicesOutput(''), isEmpty);
    });

    test('parses network device serials', () {
      const output = 'List of devices attached\n192.168.1.10:5555\tdevice';
      expect(AdbTool.parseDevicesOutput(output), ['192.168.1.10:5555']);
    });
  });

  group('parseScreenResolution', () {
    test('parses physical size', () {
      expect(AdbTool.parseScreenResolution('Physical size: 1440x3200'),
          (1440, 3200));
    });

    test('prefers override size when present', () {
      const output = 'Physical size: 1440x3200\nOverride size: 1080x2400';
      expect(AdbTool.parseScreenResolution(output), (1080, 2400));
    });

    test('returns null for garbage', () {
      expect(AdbTool.parseScreenResolution(''), isNull);
      expect(AdbTool.parseScreenResolution('error: no devices found'), isNull);
    });
  });

  group('parseRawScreencap', () {
    test('parses a frame with a 16-byte header (API 28+)', () {
      final bytes = rawFrame(w: 4, h: 2);
      // Mark the first pixel so we can verify the offset.
      bytes.setRange(16, 20, [1, 2, 3, 4]);
      final frame = AdbTool.parseRawScreencap(bytes);
      expect(frame, isNotNull);
      final (w, h, rgba) = frame!;
      expect(w, 4);
      expect(h, 2);
      expect(rgba.length, 4 * 2 * 4);
      expect(rgba.sublist(0, 4), [1, 2, 3, 4]);
    });

    test('parses a frame with a 12-byte header (pre-API 28)', () {
      final bytes = rawFrame(w: 3, h: 3, headerSize: 12);
      final frame = AdbTool.parseRawScreencap(bytes);
      expect(frame, isNotNull);
      expect(frame!.$1, 3);
      expect(frame.$2, 3);
      expect(frame.$3.length, 3 * 3 * 4);
    });

    test('rejects non-RGBA_8888 formats', () {
      expect(AdbTool.parseRawScreencap(rawFrame(w: 2, h: 2, format: 2)),
          isNull);
    });

    test('rejects truncated or padded payloads', () {
      final truncated = rawFrame(w: 4, h: 4).sublist(0, 16 + 4 * 4 * 4 - 8);
      expect(AdbTool.parseRawScreencap(truncated), isNull);
      expect(
          AdbTool.parseRawScreencap(rawFrame(w: 4, h: 4, extraBytes: 32)),
          isNull);
    });

    test('rejects absurd dimensions and empty input', () {
      expect(AdbTool.parseRawScreencap(Uint8List(0)), isNull);
      expect(AdbTool.parseRawScreencap(Uint8List(8)), isNull);
      final zeroDim = rawFrame(w: 1, h: 1);
      ByteData.sublistView(zeroDim).setUint32(0, 0, Endian.little);
      expect(AdbTool.parseRawScreencap(zeroDim), isNull);
    });
  });

  group('isValidPackageName', () {
    test('accepts normal package names', () {
      expect(AdbTool.isValidPackageName('com.example.app'), isTrue);
      expect(AdbTool.isValidPackageName('com.tencent.mm'), isTrue);
      expect(AdbTool.isValidPackageName('a.b'), isTrue);
      expect(AdbTool.isValidPackageName('Com.Example_1.App2'), isTrue);
    });

    test('rejects invalid package names', () {
      expect(AdbTool.isValidPackageName(''), isFalse);
      expect(AdbTool.isValidPackageName('com'), isFalse); // single segment
      expect(AdbTool.isValidPackageName('com.4bad'), isFalse); // digit start
      expect(AdbTool.isValidPackageName('com.ex-ample'), isFalse); // hyphen
      expect(AdbTool.isValidPackageName('com..double'), isFalse);
      expect(
          AdbTool.isValidPackageName('com.foo; rm -rf /'), isFalse); // injection
    });
  });

  group('escapeInputText', () {
    test('replaces spaces with %s', () {
      expect(AdbTool.escapeInputText('hello world'), 'hello%sworld');
    });

    test('escapes shell metacharacters', () {
      expect(AdbTool.escapeInputText('a&b'), 'a\\&b');
      expect(AdbTool.escapeInputText('<tag>'), '\\<tag\\>');
      expect(AdbTool.escapeInputText('(x);|y'), '\\(x\\)\\;\\|y');
      expect(AdbTool.escapeInputText("it's"), "it\\'s");
      expect(AdbTool.escapeInputText('say "hi"'), 'say%s\\"hi\\"');
    });

    test('escapes backslashes first (no double-escaping)', () {
      expect(AdbTool.escapeInputText(r'a\b'), r'a\\b');
      expect(AdbTool.escapeInputText(r'a\&b'), r'a\\\&b');
    });
  });

  group('isNetworkDevice', () {
    test('detects ip:port and mDNS serials', () {
      expect(AdbTool.isNetworkDevice('192.168.1.10:5555'), isTrue);
      expect(
          AdbTool.isNetworkDevice('adb-703f39b8-xJqJDN._adb-tls-connect._tcp'),
          isTrue);
    });

    test('treats USB serials and emulators as local', () {
      expect(AdbTool.isNetworkDevice('703f39b8'), isFalse);
      expect(AdbTool.isNetworkDevice('emulator-5554'), isFalse);
    });

    test('falls back to selectedDeviceId when id is null', () {
      AdbTool.selectedDeviceId = '10.0.0.2:5555';
      expect(AdbTool.isNetworkDevice(null), isTrue);
      AdbTool.selectedDeviceId = null;
      expect(AdbTool.isNetworkDevice(null), isFalse);
    });
  });
}
