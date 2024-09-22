import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

class DeviceInfoUtil {
  static String _deviceName = 'MeterConfigMobile';
  static String _deviceVersion = 'Unknown';

  // A private method to get device info, only called on first-time access
  static Future<void> _initDeviceInfo() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        _deviceName = androidInfo.model ?? 'MeterConfigMobile';
        _deviceVersion = androidInfo.version.release ?? 'Unknown';
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        _deviceName = iosInfo.name ?? 'MeterConfigMobile';
        _deviceVersion = iosInfo.systemVersion ?? 'Unknown';
      } else if (Platform.isWindows) {
        WindowsDeviceInfo windowsInfo = await deviceInfo.windowsInfo;
        _deviceName = windowsInfo.computerName ?? 'MeterConfigMobile';
        _deviceVersion = windowsInfo.editionId; // Customize as needed
      } else if (Platform.isMacOS) {
        MacOsDeviceInfo macInfo = await deviceInfo.macOsInfo;
        _deviceName = macInfo.model ?? 'MeterConfigMobile';
        _deviceVersion = macInfo.osRelease ?? 'Unknown';
      } else if (Platform.isLinux) {
        LinuxDeviceInfo linuxInfo = await deviceInfo.linuxInfo;
        _deviceName = linuxInfo.prettyName ?? 'MeterConfigMobile';
        _deviceVersion = linuxInfo.id; // Customize as needed
      } else if (Platform.isFuchsia) {
        _deviceName = 'Fuchsia Device';
        _deviceVersion = 'Fuchsia';
      }
    } catch (e) {
      // If any error occurs, keep the default values
      _deviceName = 'WaterMeteringMobile';
      _deviceVersion = 'Unknown';
    }
  }

  // Static method to get device name
  static Future<String> getUserAgent() async {
    if (_deviceName == 'WaterMeteringMobile' || _deviceName == 'Unknown') {
      await _initDeviceInfo();
    }
    return 'WaterMetering2Mobile@$_deviceName@$_deviceVersion';
  }
}
