import 'package:idle_laboratory/features/home/domain/models/feedback_attachment.dart';

/// Uploads feedback screenshots to a temporary host; returns HTTPS URLs.
abstract class FeedbackScreenshotUploadPort {
  Future<List<String>> uploadAll(List<FeedbackAttachment> attachments);
}
