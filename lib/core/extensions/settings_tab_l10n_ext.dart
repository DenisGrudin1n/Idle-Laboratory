import 'package:idle_laboratory/core/enums/settings_tab.dart';
import 'package:idle_laboratory/l10n/app_localizations.dart';

extension SettingsTabL10n on SettingsTab {
  String localize(AppLocalizations l10n) => switch (this) {
        SettingsTab.gameplay => l10n.settingsSectionGameplay,
        SettingsTab.audio => l10n.settingsSectionAudio,
        SettingsTab.notifications => l10n.settingsSectionNotifications,
        SettingsTab.debug => l10n.settingsSectionDebug,
      };
}
