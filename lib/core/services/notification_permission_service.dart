import 'package:permission_handler/permission_handler.dart';

class NotificationPermissionService {
  Future<PermissionStatus> getStatus() {
    return Permission.notification.status;
  }

  Future<bool> isGranted() async {
    final status = await getStatus();

    return status.isGranted || status.isProvisional;
  }

  Future<PermissionStatus> requestPermission() async {
    final status = await getStatus();

    if (status.isGranted ||
        status.isProvisional ||
        status.isPermanentlyDenied ||
        status.isRestricted) {
      return status;
    }

    return Permission.notification.request();
  }

  Future<bool> openSettings() {
    return openAppSettings();
  }
}
