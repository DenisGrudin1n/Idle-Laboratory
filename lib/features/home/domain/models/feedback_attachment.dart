import 'dart:typed_data';

import 'package:meta/meta.dart';

/// In-memory image attachment for the feedback form (not persisted).
///
/// Equality is by [id] only so Freezed UI state does not deep-compare image bytes.
@immutable
class FeedbackAttachment {
  const FeedbackAttachment({
    required this.id,
    required this.fileName,
    required this.bytes,
  });

  final String id;
  final String fileName;
  final Uint8List bytes;

  int get sizeBytes => bytes.length;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is FeedbackAttachment && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
