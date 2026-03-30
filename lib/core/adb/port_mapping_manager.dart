import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'adb_tool.dart';

class PortMapping {
  final int remotePort;
  final int localPort;
  final bool enabled;

  const PortMapping({
    required this.remotePort,
    required this.localPort,
    this.enabled = true,
  });

  Map<String, dynamic> toJson() => {
        'remotePort': remotePort,
        'localPort': localPort,
        'enabled': enabled,
      };

  factory PortMapping.fromJson(Map<String, dynamic> json) => PortMapping(
        remotePort: json['remotePort'] as int,
        localPort: json['localPort'] as int,
        enabled: json['enabled'] as bool? ?? true,
      );

  PortMapping copyWith({int? remotePort, int? localPort, bool? enabled}) =>
      PortMapping(
        remotePort: remotePort ?? this.remotePort,
        localPort: localPort ?? this.localPort,
        enabled: enabled ?? this.enabled,
      );
}

class PortMappingManager {
  static const _savedPortsKey = 'saved_port_mappings';
  static const _autoMappingKey = 'auto_port_mapping';

  static Future<bool> isAutoMappingEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoMappingKey) ?? false;
  }

  static Future<void> setAutoMapping(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoMappingKey, enabled);
  }

  static Future<List<PortMapping>> getSavedMappings() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_savedPortsKey);
    if (json == null || json.isEmpty) return [];
    final list = jsonDecode(json) as List;
    return list
        .map((e) => PortMapping.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveMappings(List<PortMapping> mappings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _savedPortsKey, jsonEncode(mappings.map((e) => e.toJson()).toList()));
  }

  /// Apply all enabled saved port mappings to the current device
  static Future<int> applyEnabledMappings() async {
    final mappings = await getSavedMappings();
    int applied = 0;
    for (final m in mappings) {
      if (!m.enabled) continue;
      final r = await AdbTool.reverseAdd(m.remotePort, m.localPort);
      if (r.success) applied++;
    }
    return applied;
  }
}
