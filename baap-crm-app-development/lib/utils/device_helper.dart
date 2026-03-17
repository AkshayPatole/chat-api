import 'dart:io' show Platform;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
 
class DeviceHelper {
  static final _instance = DeviceHelper._internal();
  DeviceHelper._internal();
  factory DeviceHelper() => _instance;
 
  Future<String?> getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
 
    if (kIsWeb) {
      // Web doesn't support Platform, so provide a fallback
      final webInfo = await deviceInfo.webBrowserInfo;
      return webInfo.userAgent ?? "web-device";
    }
 
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id; // or androidInfo.id
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor;
    } else if (Platform.isMacOS) {
      final macInfo = await deviceInfo.macOsInfo;
      return macInfo.systemGUID;
    } else if (Platform.isWindows) {
      final winInfo = await deviceInfo.windowsInfo;
      return winInfo.deviceId;
    } else if (Platform.isLinux) {
      final linuxInfo = await deviceInfo.linuxInfo;
      return linuxInfo.machineId;
    }
 
    return "unknown-device";
  }
}
 
 