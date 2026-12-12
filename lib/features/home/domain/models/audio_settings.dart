import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/enums/main_music_theme.dart';

part 'audio_settings.freezed.dart';
part 'audio_settings.g.dart';

/// Persisted audio prefs. Volumes `0.0…1.0`. Disabled buses skip playback entirely.
@freezed
abstract class AudioSettings with _$AudioSettings {
  const factory AudioSettings({
    @Default(0.7) double musicVolume,
    @Default(0.8) double sfxVolume,
    @Default(1.0) double voiceVolume,
    @Default(true) bool musicEnabled,
    @Default(true) bool sfxEnabled,
    @Default(true) bool voiceEnabled,
    @Default(MainMusicTheme.focus) MainMusicTheme mainMusicTheme,
  }) = _AudioSettings;

  const AudioSettings._();

  factory AudioSettings.fromJson(Map<String, dynamic> json) => _$AudioSettingsFromJson(json);

  factory AudioSettings.defaults() => const AudioSettings();

  /// Clamps each bus into `[0, 1]`.
  AudioSettings clamped() => AudioSettings(
        musicVolume: musicVolume.clamp(0.0, 1.0),
        sfxVolume: sfxVolume.clamp(0.0, 1.0),
        voiceVolume: voiceVolume.clamp(0.0, 1.0),
        musicEnabled: musicEnabled,
        sfxEnabled: sfxEnabled,
        voiceEnabled: voiceEnabled,
        mainMusicTheme: mainMusicTheme,
      );

  double get effectiveMusicVolume => musicEnabled ? musicVolume.clamp(0.0, 1.0) : 0.0;
  double get effectiveSfxVolume => sfxEnabled ? sfxVolume.clamp(0.0, 1.0) : 0.0;
  double get effectiveVoiceVolume => voiceEnabled ? voiceVolume.clamp(0.0, 1.0) : 0.0;
}
