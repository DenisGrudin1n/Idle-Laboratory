import 'package:idle_laboratory/features/home/domain/models/feedback_attachment.dart';

/// Gallery image pick for feedback attachments (plugin bridge lives in data/).
abstract class FeedbackImagePickPort {
  /// Picks one gallery image. Applies [FeedbackLimits] size gate in the adapter.
  Future<FeedbackImagePickResult> pickFromGallery();
}

/// Outcome of [FeedbackImagePickPort.pickFromGallery].
sealed class FeedbackImagePickResult {
  const FeedbackImagePickResult();
}

/// User dismissed the picker.
final class FeedbackImagePickCancelled extends FeedbackImagePickResult {
  const FeedbackImagePickCancelled();
}

/// Bytes exceed [FeedbackLimits.maxAttachmentBytes].
final class FeedbackImagePickTooLarge extends FeedbackImagePickResult {
  const FeedbackImagePickTooLarge();
}

/// Ready to add to the form.
final class FeedbackImagePicked extends FeedbackImagePickResult {
  const FeedbackImagePicked(this.attachment);

  final FeedbackAttachment attachment;
}
