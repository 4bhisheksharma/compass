import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Wraps [permission_handler] calls so a [MissingPluginException]
/// (common after hot reload when plugins were added) does not crash the app.
class PermissionService {
  static bool _pluginAvailable = true;

  static Future<bool> isLocationGranted() async {
    if (!_pluginAvailable) return true;

    try {
      final status = await Permission.locationWhenInUse.status;
      return status.isGranted;
    } on MissingPluginException {
      _pluginAvailable = false;
      return true;
    } on PlatformException {
      return false;
    }
  }

  static Future<bool> requestLocation() async {
    if (!_pluginAvailable) return true;

    try {
      final status = await Permission.locationWhenInUse.request();
      return status.isGranted;
    } on MissingPluginException {
      _pluginAvailable = false;
      return true;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> openSettings() async {
    if (!_pluginAvailable) return;

    try {
      await openAppSettings();
    } on MissingPluginException {
      _pluginAvailable = false;
    } on PlatformException {
      // Ignore — settings may be unavailable on this platform.
    }
  }

  static bool get pluginAvailable => _pluginAvailable;
}
