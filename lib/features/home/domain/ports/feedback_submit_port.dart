import 'package:idle_laboratory/core/enums/feedback_category.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_device_snapshot.dart';

/// Posts validated feedback (+ screenshot URLs) to the configured form endpoint.
abstract class FeedbackSubmitPort {
  Future<void> submit({
    required String message,
    required String name,
    required String email,
    required FeedbackCategory category,
    required FeedbackDeviceSnapshot device,
    required List<String> screenshotUrls,
  });
}
