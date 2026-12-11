import 'dart:developer' as developer;
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_device_snapshot.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_device_info_port.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Collects app/device metadata for feedback payloads (Flutter plugin bridge).
@LazySingleton(as: FeedbackDeviceInfoPort)
class FeedbackDeviceInfoCollector implements FeedbackDeviceInfoPort {
  FeedbackDeviceInfoCollector();

  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  @override
  Future<FeedbackDeviceSnapshot> collect() async {
    final package = await PackageInfo.fromPlatform();
    final platform = Platform.operatingSystem;
    var osVersion = Platform.operatingSystemVersion;
    var deviceModel = 'unknown';

    try {
      if (Platform.isAndroid) {
        final android = await _deviceInfo.androidInfo;
        deviceModel = '${android.manufacturer} ${android.model}'.trim();
        osVersion = 'Android ${android.version.release} (SDK ${android.version.sdkInt})';
      } else if (Platform.isIOS) {
        final ios = await _deviceInfo.iosInfo;
        deviceModel = ios.utsname.machine;
        osVersion = '${ios.systemName} ${ios.systemVersion}';
      } else if (Platform.isMacOS) {
        final mac = await _deviceInfo.macOsInfo;
        deviceModel = mac.model;
        osVersion = 'macOS ${mac.osRelease}';
      }
    } on Object catch (error, stackTrace) {
      // Keep Platform fallbacks if plugin read fails.
      developer.log(
        'device info plugin failed; using Platform fallbacks',
        name: 'idle_laboratory.feedback',
        error: error,
        stackTrace: stackTrace,
      );
    }

    return FeedbackDeviceSnapshot(
      appVersion: package.version,
      buildNumber: package.buildNumber,
      platform: platform,
      osVersion: osVersion,
      deviceModel: deviceModel,
    );
  }
}
