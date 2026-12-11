import 'package:idle_laboratory/core/constants/feedback_endpoints.dart';
import 'package:injectable/injectable.dart';

/// Resolves the outbound feedback URL (overridable in tests).
@lazySingleton
class FeedbackEndpointConfig {
  const FeedbackEndpointConfig();

  String get submitUrl => FeedbackEndpoints.submitUrl.trim();
  bool get isConfigured => submitUrl.isNotEmpty;
}
