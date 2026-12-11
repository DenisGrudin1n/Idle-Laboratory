import 'package:idle_laboratory/features/home/domain/models/feedback_device_snapshot.dart';

/// Collects app/device metadata for feedback payloads.
abstract class FeedbackDeviceInfoPort {
  Future<FeedbackDeviceSnapshot> collect();
}
