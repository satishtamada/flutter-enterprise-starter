import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('persists and restores the selected theme mode', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(themeModeProvider.future), ThemeMode.system);
    await container
        .read(themeModeProvider.notifier)
        .setThemeMode(ThemeMode.dark);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('settings.themeMode'), 'dark');

    final restoredContainer = ProviderContainer();
    addTearDown(restoredContainer.dispose);
    expect(
      await restoredContainer.read(themeModeProvider.future),
      ThemeMode.dark,
    );
  });

  test('uses system appearance for an unrecognized saved value', () async {
    SharedPreferences.setMockInitialValues({'settings.themeMode': 'sepia'});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(themeModeProvider.future), ThemeMode.system);
  });

  test('persists and restores the selected language', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(appLocaleProvider.future), const Locale('en'));
    await container
        .read(appLocaleProvider.notifier)
        .setLocale(const Locale('hi'));

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('settings.locale'), 'hi');

    final restoredContainer = ProviderContainer();
    addTearDown(restoredContainer.dispose);
    expect(
      await restoredContainer.read(appLocaleProvider.future),
      const Locale('hi'),
    );
  });
}
