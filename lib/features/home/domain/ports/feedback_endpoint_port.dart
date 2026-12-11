/// Resolves the outbound feedback form URL (overridable in tests).
abstract class FeedbackEndpointPort {
  String get submitUrl;
  bool get isConfigured;
}
