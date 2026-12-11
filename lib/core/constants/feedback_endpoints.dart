/// Outbound feedback form URL (Formspree / Forminit / Make.com webhook → Telegram).
///
/// Default is the Idle Laboratory Formspree form (public endpoint by design).
/// Override at build time if needed:
/// `fflutter run --dart-define=FEEDBACK_FORM_URL=https://formspree.io/f/otherId`
///
/// Free Formspree rejects multipart files. Screenshots are uploaded to a temporary
/// host first; public URLs are sent as form fields (and mirrored into `message`).
///
/// Do **not** put Telegram bot tokens in the app — connect Telegram in Formspree Workflow.
abstract final class FeedbackEndpoints {
  FeedbackEndpoints._();

  static const submitUrl = String.fromEnvironment(
    'FEEDBACK_FORM_URL',
    defaultValue: 'https://formspree.io/f/mdezeoey',
  );

  /// Anonymous temporary image host used when the form endpoint cannot accept files.
  /// Override only if you host your own compatible upload API.
  static const screenshotUploadUrl = String.fromEnvironment(
    'FEEDBACK_SCREENSHOT_UPLOAD_URL',
    defaultValue: 'https://litterbox.catbox.moe/resources/internals/api.php',
  );

  /// Litterbox retention window (`1h` | `12h` | `24h` | `72h`).
  static const screenshotRetention = String.fromEnvironment(
    'FEEDBACK_SCREENSHOT_RETENTION',
    defaultValue: '72h',
  );

  static bool get isConfigured => submitUrl.trim().isNotEmpty;
}
