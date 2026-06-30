import 'dart:io';

import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  PermissionService._();

  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  static Future<bool> requestLocationPermission() async {
    if (Platform.isAndroid) {
      final notification = await Permission.notification.request();

      if (!notification.isGranted) {
        return false;
      }
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      await openAppSettings();
      return false;
    }

    if (Platform.isIOS) {
      if (permission != LocationPermission.always) {
        await openAppSettings();
        return false;
      }
    }

    if (Platform.isAndroid) {
      final background = await Permission.locationAlways.request();

      if (background.isPermanentlyDenied) {
        await openAppSettings();
        return false;
      }

      if (!background.isGranted) {
        return false;
      }
    }

    return true;
  }

  static Future<void> openAppSettingsPage() async {
    await openAppSettings();
  }

  static Future<bool> checkLocationService() async {
    return await Geolocator.isLocationServiceEnabled();
  }
}
