import 'package:json_annotation/json_annotation.dart';

/// User-selectable main gameplay BGM. Default for new installs: [focus].
enum MainMusicTheme {
  /// Soft Minecraft-like chill loop (`main1.m4a`).
  @JsonValue('chill')
  chill,

  /// More focused / spacey loop (`main2.m4a`). Default.
  @JsonValue('focus')
  focus,
}
