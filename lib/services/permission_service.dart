import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  Future<bool> ensureCamera() async {
    if (kIsWeb) return true;
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<bool> ensureLocation() async {
    if (kIsWeb) return true;
    final status = await Permission.locationWhenInUse.request();
    return status.isGranted;
  }
}
