import 'package:freezed_annotation/freezed_annotation.dart';

part 'audio_settings.freezed.dart';
part 'audio_settings.g.dart';

/// Persisted audio bus volumes (`0.0…1.0`). Mute = `0`.
@freezed
abstract class AudioSettings with _$AudioSettings {
  const factory AudioSettings({
    @Default(0.7) double musicVolume,
    @Default(0.8) double sfxVolume,
    @Default(1.0) double voiceVolume,
  }) = _AudioSettings;

  const AudioSettings._();

  factory AudioSettings.fromJson(Map<String, dynamic> json) => _$AudioSettingsFromJson(json);

  factory AudioSettings.defaults() => const AudioSettings();

  /// Clamps each bus into `[0, 1]`.
  AudioSettings clamped() => AudioSettings(
        musicVolume: musicVolume.clamp(0.0, 1.0),
        sfxVolume: sfxVolume.clamp(0.0, 1.0),
        voiceVolume: voiceVolume.clamp(0.0, 1.0),
      );
}
