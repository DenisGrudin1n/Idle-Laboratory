import 'package:idle_laboratory/core/constants/feedback_endpoints.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_endpoint_port.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: FeedbackEndpointPort)
class FeedbackEndpointConfig implements FeedbackEndpointPort {
  const FeedbackEndpointConfig();

  @override
  String get submitUrl => FeedbackEndpoints.submitUrl.trim();

  @override
  bool get isConfigured => submitUrl.isNotEmpty;

  @override
  String get screenshotUploadUrl => FeedbackEndpoints.screenshotUploadUrl.trim();

  @override
  String get screenshotRetention => FeedbackEndpoints.screenshotRetention.trim();
}
