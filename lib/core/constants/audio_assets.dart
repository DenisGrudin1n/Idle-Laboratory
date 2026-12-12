import 'package:idle_laboratory/core/enums/main_music_theme.dart';
import 'package:idle_laboratory/core/enums/story_music_track.dart';

/// Cross-platform music assets (AAC `.m4a` — required on iOS; OGG is not supported by AVPlayer).
abstract final class AudioAssets {
  static const mainChill = 'assets/audio/main1.m4a';
  static const mainFocus = 'assets/audio/main2.m4a';
  static const intro = 'assets/audio/intro.m4a';
  static const midgame = 'assets/audio/midgame.m4a';
  static const endgame = 'assets/audio/endgame.m4a';

  static String mainTheme(MainMusicTheme theme) => switch (theme) {
        MainMusicTheme.chill => mainChill,
        MainMusicTheme.focus => mainFocus,
      };

  static String story(StoryMusicTrack track) => switch (track) {
        StoryMusicTrack.intro => intro,
        StoryMusicTrack.midgame => midgame,
        StoryMusicTrack.endgame => endgame,
      };
}
