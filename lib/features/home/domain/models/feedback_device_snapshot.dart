import 'package:freezed_annotation/freezed_annotation.dart';

part 'feedback_device_snapshot.freezed.dart';

@freezed
abstract class FeedbackDeviceSnapshot with _$FeedbackDeviceSnapshot {
  const factory FeedbackDeviceSnapshot({
    required String appVersion,
    required String buildNumber,
    required String platform,
    required String osVersion,
    required String deviceModel,
  }) = _FeedbackDeviceSnapshot;

  const FeedbackDeviceSnapshot._();

  Map<String, String> toFormFields() => {
        'appVersion': appVersion,
        'buildNumber': buildNumber,
        'platform': platform,
        'osVersion': osVersion,
        'deviceModel': deviceModel,
      };
}
