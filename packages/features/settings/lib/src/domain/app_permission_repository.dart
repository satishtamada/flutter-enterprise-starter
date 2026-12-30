import 'package:feature_settings/src/domain/app_permission.dart';

abstract interface class AppPermissionRepository {
  Future<Map<AppPermission, AppPermissionStatus>> checkPermissions();

  Future<Map<AppPermission, AppPermissionStatus>> requestPermission(
    AppPermission permission,
  );

  Future<bool> openAppSettings();
}
