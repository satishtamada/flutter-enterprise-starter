import 'package:feature_settings/src/domain/app_permission.dart';
import 'package:feature_settings/src/domain/app_permission_repository.dart';
import 'package:permission_handler/permission_handler.dart' as handler;

class PermissionHandlerRepository implements AppPermissionRepository {
  const PermissionHandlerRepository();

  @override
  Future<Map<AppPermission, AppPermissionStatus>> checkPermissions() async {
    final statuses = await Future.wait(
      AppPermission.values.map(
        (permission) => _platformPermission(permission).status,
      ),
    );
    return Map.unmodifiable({
      for (var index = 0; index < AppPermission.values.length; index++)
        AppPermission.values[index]: _mapStatus(statuses[index]),
    });
  }

  @override
  Future<Map<AppPermission, AppPermissionStatus>> requestPermission(
    AppPermission permission,
  ) async {
    await _platformPermission(permission).request();
    return checkPermissions();
  }

  @override
  Future<bool> openAppSettings() => handler.openAppSettings();

  handler.Permission _platformPermission(AppPermission permission) =>
      switch (permission) {
        AppPermission.camera => handler.Permission.camera,
        AppPermission.location => handler.Permission.locationWhenInUse,
        AppPermission.notifications => handler.Permission.notification,
      };

  AppPermissionStatus _mapStatus(handler.PermissionStatus status) {
    if (status.isGranted) {
      return AppPermissionStatus.granted;
    }
    if (status.isPermanentlyDenied) {
      return AppPermissionStatus.permanentlyDenied;
    }
    if (status.isRestricted) {
      return AppPermissionStatus.restricted;
    }
    if (status.isLimited) {
      return AppPermissionStatus.limited;
    }
    if (status.isProvisional) {
      return AppPermissionStatus.provisional;
    }
    return AppPermissionStatus.denied;
  }
}
