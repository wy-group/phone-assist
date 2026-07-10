import 'package:flutter_test/flutter_test.dart';
import 'package:phone_assist/core/adb/port_mapping_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('getSavedMappings returns empty list by default', () async {
    expect(await PortMappingManager.getSavedMappings(), isEmpty);
  });

  test('saveMappings / getSavedMappings round trip', () async {
    await PortMappingManager.saveMappings(const [
      PortMapping(remotePort: 8081, localPort: 8081),
      PortMapping(remotePort: 9090, localPort: 3000, enabled: false),
    ]);

    final restored = await PortMappingManager.getSavedMappings();
    expect(restored.length, 2);
    expect(restored[0].remotePort, 8081);
    expect(restored[0].enabled, isTrue);
    expect(restored[1].remotePort, 9090);
    expect(restored[1].localPort, 3000);
    expect(restored[1].enabled, isFalse);
  });

  test('saving an empty list clears mappings', () async {
    await PortMappingManager.saveMappings(
        const [PortMapping(remotePort: 1, localPort: 1)]);
    await PortMappingManager.saveMappings(const []);
    expect(await PortMappingManager.getSavedMappings(), isEmpty);
  });

  test('auto mapping defaults to off and persists', () async {
    expect(await PortMappingManager.isAutoMappingEnabled(), isFalse);
    await PortMappingManager.setAutoMapping(true);
    expect(await PortMappingManager.isAutoMappingEnabled(), isTrue);
    await PortMappingManager.setAutoMapping(false);
    expect(await PortMappingManager.isAutoMappingEnabled(), isFalse);
  });
}
