import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'feedback_attachment.freezed.dart';

/// In-memory image attachment for the feedback form (not persisted).
@freezed
abstract class FeedbackAttachment with _$FeedbackAttachment {
  const factory FeedbackAttachment({
    required String id,
    required String fileName,
    required Uint8List bytes,
  }) = _FeedbackAttachment;

  const FeedbackAttachment._();

  int get sizeBytes => bytes.length;
}
