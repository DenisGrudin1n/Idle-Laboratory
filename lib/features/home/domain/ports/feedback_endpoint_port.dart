/// Resolves outbound feedback endpoints (overridable in tests).
abstract class FeedbackEndpointPort {
  String get submitUrl;
  bool get isConfigured;

  /// Temporary screenshot host (Litterbox by default).
  String get screenshotUploadUrl;

  /// Litterbox-style retention window (`1h` | `12h` | `24h` | `72h`).
  String get screenshotRetention;
}
