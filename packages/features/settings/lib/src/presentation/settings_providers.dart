import 'package:feature_settings/src/data/permission_handler_repository.dart';
import 'package:feature_settings/src/domain/app_permission.dart';
import 'package:feature_settings/src/domain/app_permission_repository.dart';
import 'package:core_localization/core_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeModePreferenceKey = 'settings.themeMode';
const _localePreferenceKey = 'settings.locale';

final themeModeProvider = AsyncNotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    final preferences = await SharedPreferences.getInstance();
    final savedMode = preferences.getString(_themeModePreferenceKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == savedMode,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_themeModePreferenceKey, mode.name);
      return mode;
    });
  }
}

final appLocaleProvider = AsyncNotifierProvider<AppLocaleController, Locale>(
  AppLocaleController.new,
);

class AppLocaleController extends AsyncNotifier<Locale> {
  @override
  Future<Locale> build() async {
    final preferences = await SharedPreferences.getInstance();
    final languageCode = preferences.getString(_localePreferenceKey);
    return Locale(languageCode == 'hi' ? 'hi' : 'en');
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode != 'en' && locale.languageCode != 'hi') {
      throw ArgumentError.value(
        locale,
        'locale',
        'Only English and Hindi are supported.',
      );
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_localePreferenceKey, locale.languageCode);
      return Locale(locale.languageCode);
    });
  }
}

final appPermissionRepositoryProvider = Provider<AppPermissionRepository>(
  (ref) => const PermissionHandlerRepository(),
);

final appPermissionsProvider =
    AsyncNotifierProvider<
      AppPermissionsController,
      Map<AppPermission, AppPermissionStatus>
    >(AppPermissionsController.new);

class AppPermissionsController
    extends AsyncNotifier<Map<AppPermission, AppPermissionStatus>> {
  AppPermissionRepository get _repository =>
      ref.read(appPermissionRepositoryProvider);

  @override
  Future<Map<AppPermission, AppPermissionStatus>> build() =>
      _repository.checkPermissions();

  Future<void> request(AppPermission permission) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.requestPermission(permission),
    );
  }

  Future<void> openSettings(BuildContext context) async {
    final didOpen = await _repository.openAppSettings();
    if (!didOpen && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).openSettingsError)),
      );
    }
  }
}
