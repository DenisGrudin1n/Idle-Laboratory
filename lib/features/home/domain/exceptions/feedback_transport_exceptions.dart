/// Non-network HTTP rejection from the feedback form endpoint.
class FeedbackSubmitException implements Exception {
  FeedbackSubmitException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Screenshot host rejected the upload or returned a non-HTTPS body.
class FeedbackScreenshotUploadException implements Exception {
  FeedbackScreenshotUploadException(this.message);
  final String message;

  @override
  String toString() => message;
}
