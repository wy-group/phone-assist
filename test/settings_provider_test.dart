import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:phone_assist/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults to zh when nothing is saved', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = SettingsNotifier();
    await pumpEventQueue();
    expect(notifier.state.locale, const Locale('zh'));
    notifier.dispose();
  });

  test('loads the saved locale on startup', () async {
    SharedPreferences.setMockInitialValues({'app_locale': 'en'});
    final notifier = SettingsNotifier();
    await pumpEventQueue();
    expect(notifier.state.locale, const Locale('en'));
    notifier.dispose();
  });

  test('setLocale updates state and persists', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = SettingsNotifier();
    await pumpEventQueue();

    await notifier.setLocale(const Locale('en'));
    expect(notifier.state.locale, const Locale('en'));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_locale'), 'en');
    notifier.dispose();
  });
}
