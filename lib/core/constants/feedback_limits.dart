abstract final class FeedbackLimits {
  FeedbackLimits._();

  static const maxAttachments = 3;
  static const maxAttachmentBytes = 2 * 1024 * 1024; // 2 MiB each
  static const minMessageLength = 8;
  static const maxMessageLength = 4000;
  static const maxNameLength = 80;
  static const maxEmailLength = 120;
  static const submitCooldown = Duration(seconds: 45);

  /// Drop in-memory retry payloads (incl. screenshot bytes) after this age.
  static const queueTtl = Duration(minutes: 15);

  /// Lightweight check when the optional email field is non-empty.
  static final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
}
