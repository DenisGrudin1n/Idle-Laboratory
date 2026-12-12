import 'package:idle_laboratory/core/enums/main_music_theme.dart';
import 'package:idle_laboratory/l10n/app_localizations.dart';

extension MainMusicThemeL10n on MainMusicTheme {
  String localize(AppLocalizations l10n) => switch (this) {
        MainMusicTheme.chill => l10n.settingsMusicThemeChill,
        MainMusicTheme.focus => l10n.settingsMusicThemeFocus,
      };
}
