import 'dart:typed_data';

import 'package:idle_laboratory/core/constants/feedback_limits.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_attachment.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_image_pick_port.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

/// [ImagePicker] bridge for feedback gallery attachments.
@LazySingleton(as: FeedbackImagePickPort)
class FeedbackImagePicker implements FeedbackImagePickPort {
  FeedbackImagePicker({@ignoreParam ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<FeedbackImagePickResult> pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 72,
      requestFullMetadata: false,
    );
    if (file == null) return const FeedbackImagePickCancelled();

    final bytes = await file.readAsBytes();
    if (bytes.length > FeedbackLimits.maxAttachmentBytes) {
      return const FeedbackImagePickTooLarge();
    }

    return FeedbackImagePicked(
      FeedbackAttachment(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        fileName: file.name.isEmpty ? 'screenshot.jpg' : file.name,
        bytes: Uint8List.fromList(bytes),
      ),
    );
  }
}
