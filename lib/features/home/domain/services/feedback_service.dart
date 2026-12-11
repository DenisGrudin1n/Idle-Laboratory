import 'package:idle_laboratory/core/constants/feedback_limits.dart';
import 'package:idle_laboratory/core/enums/feedback_category.dart';
import 'package:idle_laboratory/features/home/data/feedback/feedback_device_info_collector.dart';
import 'package:idle_laboratory/features/home/data/feedback/feedback_endpoint_config.dart';
import 'package:idle_laboratory/features/home/data/feedback/feedback_form_client.dart';
import 'package:idle_laboratory/features/home/data/feedback/feedback_screenshot_uploader.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_attachment.dart';
import 'package:injectable/injectable.dart';

enum FeedbackValidationError {
  notConfigured,
  messageTooShort,
  messageTooLong,
  nameTooLong,
  emailInvalid,
  tooManyAttachments,
  attachmentTooLarge,
  attachmentUploadFailed,
  cooldown,
}

class FeedbackValidationException implements Exception {
  FeedbackValidationException(this.errors) : assert(errors.isNotEmpty, 'errors required');

  final List<FeedbackValidationError> errors;
}

/// Validates, rate-limits, and submits beta feedback (thin outbound HTTPS only).
@lazySingleton
class FeedbackService {
  FeedbackService(
    this._client,
    this._deviceInfo,
    this._endpointConfig,
    this._screenshotUploader,
  );

  final FeedbackFormClient _client;
  final FeedbackDeviceInfoCollector _deviceInfo;
  final FeedbackEndpointConfig _endpointConfig;
  final FeedbackScreenshotUploader _screenshotUploader;

  DateTime? _lastSubmitAt;
  _QueuedFeedback? _queued;

  bool get hasQueued => _queued != null;

  /// Collects every current validation problem (field + form). Empty = ok to send.
  List<FeedbackValidationError> validate({
    required String message,
    required String name,
    required String email,
    required List<FeedbackAttachment> attachments,
    bool ignoreCooldown = false,
  }) {
    if (!_endpointConfig.isConfigured) {
      return const [FeedbackValidationError.notConfigured];
    }

    final errors = <FeedbackValidationError>[];
    final trimmedMessage = message.trim();
    if (trimmedMessage.length < FeedbackLimits.minMessageLength) {
      errors.add(FeedbackValidationError.messageTooShort);
    } else if (trimmedMessage.length > FeedbackLimits.maxMessageLength) {
      errors.add(FeedbackValidationError.messageTooLong);
    }
    if (name.trim().length > FeedbackLimits.maxNameLength) {
      errors.add(FeedbackValidationError.nameTooLong);
    }
    final trimmedEmail = email.trim();
    if (trimmedEmail.isNotEmpty) {
      if (trimmedEmail.length > FeedbackLimits.maxEmailLength ||
          !FeedbackLimits.emailPattern.hasMatch(trimmedEmail)) {
        errors.add(FeedbackValidationError.emailInvalid);
      }
    }
    if (attachments.length > FeedbackLimits.maxAttachments) {
      errors.add(FeedbackValidationError.tooManyAttachments);
    } else {
      for (final attachment in attachments) {
        if (attachment.sizeBytes > FeedbackLimits.maxAttachmentBytes) {
          errors.add(FeedbackValidationError.attachmentTooLarge);
          break;
        }
      }
    }
    if (!ignoreCooldown && _lastSubmitAt != null) {
      final elapsed = DateTime.now().difference(_lastSubmitAt!);
      if (elapsed < FeedbackLimits.submitCooldown) {
        errors.add(FeedbackValidationError.cooldown);
      }
    }
    return errors;
  }

  /// Submits now. Queues only on transport failures (not HTTP / upload policy rejects).
  ///
  /// If screenshots are attached, every image must upload successfully before the
  /// form is posted — otherwise nothing is sent.
  Future<void> submit({
    required String message,
    required String name,
    required String email,
    required FeedbackCategory category,
    required List<FeedbackAttachment> attachments,
  }) async {
    final errors = validate(
      message: message,
      name: name,
      email: email,
      attachments: attachments,
    );
    if (errors.isNotEmpty) throw FeedbackValidationException(errors);

    final payload = _QueuedFeedback(
      message: message.trim(),
      name: name.trim(),
      email: email.trim(),
      category: category,
      attachments: List<FeedbackAttachment>.unmodifiable(attachments),
    );

    try {
      await _send(payload);
      _queued = null;
      _lastSubmitAt = DateTime.now();
    } on FeedbackValidationException {
      rethrow;
    } on FeedbackSubmitException {
      rethrow;
    } on Object {
      _queued = payload;
      rethrow;
    }
  }

  /// Retries the last failed submission (if any). Returns `false` when nothing queued.
  Future<bool> flushQueue() async {
    final queued = _queued;
    if (queued == null) return false;

    final errors = validate(
      message: queued.message,
      name: queued.name,
      email: queued.email,
      attachments: queued.attachments,
      ignoreCooldown: true,
    );
    if (errors.isNotEmpty) throw FeedbackValidationException(errors);

    await _send(queued);
    _queued = null;
    _lastSubmitAt = DateTime.now();
    return true;
  }

  Future<void> _send(_QueuedFeedback payload) async {
    var screenshotUrls = const <String>[];
    if (payload.attachments.isNotEmpty) {
      try {
        screenshotUrls = await _screenshotUploader.uploadAll(payload.attachments);
      } on FeedbackScreenshotUploadException {
        throw FeedbackValidationException(const [
          FeedbackValidationError.attachmentUploadFailed,
        ]);
      } on Object {
        // Network / timeout while uploading — treat as attachment failure (atomic).
        throw FeedbackValidationException(const [
          FeedbackValidationError.attachmentUploadFailed,
        ]);
      }
    }

    final device = await _deviceInfo.collect();
    await _client.submit(
      message: payload.message,
      name: payload.name,
      email: payload.email,
      category: payload.category,
      device: device,
      screenshotUrls: screenshotUrls,
    );
  }
}

class _QueuedFeedback {
  const _QueuedFeedback({
    required this.message,
    required this.name,
    required this.email,
    required this.category,
    required this.attachments,
  });

  final String message;
  final String name;
  final String email;
  final FeedbackCategory category;
  final List<FeedbackAttachment> attachments;
}
