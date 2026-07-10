import 'package:flutter_test/flutter_test.dart';
import 'package:phone_assist/core/adb/port_mapping_manager.dart';
import 'package:phone_assist/models/app_info.dart';
import 'package:phone_assist/models/device_file.dart';
import 'package:phone_assist/models/device_info.dart';

void main() {
  group('DeviceFile', () {
    test('displaySize formats byte counts', () {
      DeviceFile f(int size) => DeviceFile(name: 'f', path: '/f', size: size);
      expect(f(0).displaySize, '0 B');
      expect(f(500).displaySize, '500 B');
      expect(f(2048).displaySize, '2.0 KB');
      expect(f(5 * 1024 * 1024).displaySize, '5.0 MB');
      expect(f(3 * 1024 * 1024 * 1024).displaySize, '3.0 GB');
    });

    test('directories show no size', () {
      const dir = DeviceFile(
          name: 'd', path: '/d', isDirectory: true, size: 4096);
      expect(dir.displaySize, '-');
    });

    test('extension is lowercase and empty for edge cases', () {
      DeviceFile f(String name) => DeviceFile(name: name, path: '/$name');
      expect(f('photo.JPG').extension, 'jpg');
      expect(f('archive.tar.gz').extension, 'gz');
      expect(f('README').extension, '');
      expect(f('.hidden').extension, ''); // leading dot is not an extension
      expect(
          const DeviceFile(name: 'a.b', path: '/a.b', isDirectory: true)
              .extension,
          '');
    });
  });

  group('AppInfo', () {
    test('equality is based on packageName only', () {
      const a = AppInfo(appName: 'x', packageName: 'com.foo');
      const b = AppInfo(appName: 'y', packageName: 'com.foo');
      const c = AppInfo(appName: 'x', packageName: 'com.bar');
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });
  });

  group('BatteryStatus.fromCode', () {
    test('maps dumpsys battery status codes', () {
      expect(BatteryStatus.fromCode('2'), BatteryStatus.charging);
      expect(BatteryStatus.fromCode('3'), BatteryStatus.discharging);
      expect(BatteryStatus.fromCode('4'), BatteryStatus.notCharging);
      expect(BatteryStatus.fromCode('5'), BatteryStatus.full);
      expect(BatteryStatus.fromCode('1'), BatteryStatus.unknown);
      expect(BatteryStatus.fromCode(null), BatteryStatus.unknown);
      expect(BatteryStatus.fromCode('garbage'), BatteryStatus.unknown);
    });
  });

  group('PortMapping', () {
    test('json round trip preserves fields', () {
      const m = PortMapping(remotePort: 8081, localPort: 3000, enabled: false);
      final restored = PortMapping.fromJson(m.toJson());
      expect(restored.remotePort, 8081);
      expect(restored.localPort, 3000);
      expect(restored.enabled, isFalse);
    });

    test('fromJson defaults enabled to true (older saved data)', () {
      final m = PortMapping.fromJson({'remotePort': 80, 'localPort': 80});
      expect(m.enabled, isTrue);
    });

    test('copyWith replaces only the given fields', () {
      const m = PortMapping(remotePort: 1, localPort: 2);
      final n = m.copyWith(enabled: false);
      expect(n.remotePort, 1);
      expect(n.localPort, 2);
      expect(n.enabled, isFalse);
      final o = n.copyWith(localPort: 9);
      expect(o.localPort, 9);
      expect(o.enabled, isFalse);
    });
  });
}
