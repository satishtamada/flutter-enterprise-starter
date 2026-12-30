import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core_localization/core_localization.dart';
import 'package:feature_settings/src/domain/app_permission.dart';
import 'package:feature_settings/src/presentation/settings_providers.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(appPermissionsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ref = this.ref;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(appLocaleProvider);
    final permissions = ref.watch(appPermissionsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(strings.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            strings.appearance,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.palette_outlined),
                  const SizedBox(width: 16),
                  Expanded(child: Text(strings.theme)),
                  themeMode.when(
                    loading: () => const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    error: (error, stackTrace) => IconButton(
                      tooltip: strings.retryLoadingTheme,
                      onPressed: () => ref.invalidate(themeModeProvider),
                      icon: const Icon(Icons.refresh),
                    ),
                    data: (mode) => DropdownButton<ThemeMode>(
                      value: mode,
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text(strings.themeSystem),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text(strings.themeLight),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text(strings.themeDark),
                        ),
                      ],
                      onChanged: (mode) {
                        if (mode != null) {
                          unawaited(
                            ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(mode),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (themeMode.hasError)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(strings.saveThemeError),
            ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.language),
                  const SizedBox(width: 16),
                  Expanded(child: Text(strings.language)),
                  locale.when(
                    loading: () => const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    error: (error, stackTrace) => IconButton(
                      tooltip: strings.retry,
                      onPressed: () => ref.invalidate(appLocaleProvider),
                      icon: const Icon(Icons.refresh),
                    ),
                    data: (selectedLocale) => DropdownButton<Locale>(
                      value: Locale(selectedLocale.languageCode),
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem(
                          value: const Locale('en'),
                          child: Text(strings.languageEnglish),
                        ),
                        DropdownMenuItem(
                          value: const Locale('hi'),
                          child: Text(strings.languageHindi),
                        ),
                      ],
                      onChanged: (newLocale) {
                        if (newLocale != null) {
                          unawaited(
                            ref
                                .read(appLocaleProvider.notifier)
                                .setLocale(newLocale),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            strings.appPermissions,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            strings.permissionDisclosure,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          permissions.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => Card(
              child: ListTile(
                leading: const Icon(Icons.error_outline),
                title: Text(strings.permissionCheckError),
                trailing: TextButton(
                  onPressed: () => ref.invalidate(appPermissionsProvider),
                  child: Text(strings.retry),
                ),
              ),
            ),
            data: (statuses) => Column(
              children: AppPermission.values
                  .map(
                    (permission) => _PermissionCard(
                      permission: permission,
                      status: statuses[permission]!,
                      strings: strings,
                      onRequest: () => ref
                          .read(appPermissionsProvider.notifier)
                          .request(permission),
                      onOpenSettings: () => ref
                          .read(appPermissionsProvider.notifier)
                          .openSettings(context),
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.permission,
    required this.status,
    required this.strings,
    required this.onRequest,
    required this.onOpenSettings,
  });

  final AppPermission permission;
  final AppPermissionStatus status;
  final AppLocalizations strings;
  final VoidCallback onRequest;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final needsSettings =
        status == AppPermissionStatus.permanentlyDenied ||
        status == AppPermissionStatus.restricted;
    final isGranted =
        status == AppPermissionStatus.granted ||
        status == AppPermissionStatus.limited ||
        status == AppPermissionStatus.provisional;
    final label = switch (permission) {
      AppPermission.camera => strings.permissionCamera,
      AppPermission.location => strings.permissionLocation,
      AppPermission.notifications => strings.permissionNotifications,
    };
    final description = switch (permission) {
      AppPermission.camera => strings.permissionCameraDescription,
      AppPermission.location => strings.permissionLocationDescription,
      AppPermission.notifications => strings.permissionNotificationsDescription,
    };
    final statusLabel = switch (status) {
      AppPermissionStatus.granted => strings.permissionAllowed,
      AppPermissionStatus.denied => strings.permissionNotAllowed,
      AppPermissionStatus.permanentlyDenied => strings.permissionBlocked,
      AppPermissionStatus.restricted => strings.permissionRestricted,
      AppPermissionStatus.limited => strings.permissionLimited,
      AppPermissionStatus.provisional => strings.permissionProvisional,
    };

    return Card(
      child: ListTile(
        key: ValueKey('permission-${permission.name}'),
        leading: Icon(_permissionIcon(permission)),
        title: Text(label),
        subtitle: Text('$description\n$statusLabel'),
        isThreeLine: true,
        trailing: isGranted
            ? const Icon(Icons.check_circle_outline)
            : TextButton(
                onPressed: needsSettings ? onOpenSettings : onRequest,
                child: Text(
                  needsSettings
                      ? strings.openSystemSettings
                      : strings.allowPermission,
                ),
              ),
      ),
    );
  }
}

IconData _permissionIcon(AppPermission permission) => switch (permission) {
  AppPermission.camera => Icons.camera_alt_outlined,
  AppPermission.location => Icons.location_on_outlined,
  AppPermission.notifications => Icons.notifications_outlined,
};
