import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';

class DeviceService {
  static const String _deviceIdKey = 'device_id';
  static DeviceService? _instance;
  String? _deviceId;

  DeviceService._();

  static DeviceService get instance {
    _instance ??= DeviceService._();
    return _instance!;
  }

  Future<String> getDeviceId() async {
    if (_deviceId != null) {
      return _deviceId!;
    }

    final prefs = await SharedPreferences.getInstance();
    String? storedId = prefs.getString(_deviceIdKey);

    if (storedId != null && storedId.isNotEmpty) {
      _deviceId = storedId;
      return _deviceId!;
    }

    _deviceId = await _generateDeviceId();
    await prefs.setString(_deviceIdKey, _deviceId!);
    return _deviceId!;
  }

  Future<String> _generateDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    String deviceIdentifier;

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceIdentifier = 'AND_${androidInfo.id}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceIdentifier = 'IOS_${iosInfo.identifierForVendor}';
      } else {
        deviceIdentifier = 'UNKNOWN';
      }
    } catch (e) {
      deviceIdentifier = 'DEV';
    }

    const uuid = Uuid();
    final uniqueId = uuid.v4().substring(0, 8);
    return '${deviceIdentifier}_$uniqueId';
  }
}
