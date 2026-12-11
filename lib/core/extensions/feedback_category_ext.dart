import 'package:idle_laboratory/core/enums/feedback_category.dart';
import 'package:idle_laboratory/l10n/app_localizations.dart';

extension FeedbackCategoryExt on FeedbackCategory {
  String localize(AppLocalizations l10n) => switch (this) {
        FeedbackCategory.bug => l10n.feedbackCategoryBug,
        FeedbackCategory.balance => l10n.feedbackCategoryBalance,
        FeedbackCategory.ux => l10n.feedbackCategoryUx,
        FeedbackCategory.other => l10n.feedbackCategoryOther,
      };

  /// Wire value for form backends / Telegram subject lines.
  String get wireValue => name;
}
