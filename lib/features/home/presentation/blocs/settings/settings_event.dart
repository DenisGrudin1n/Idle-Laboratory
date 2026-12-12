part of 'settings_bloc.dart';

@freezed
abstract class SettingsEvent with _$SettingsEvent {
  const factory SettingsEvent.started() = _Started;
  const factory SettingsEvent.toggleScientificNotation() = _ToggleScientificNotation;
  const factory SettingsEvent.musicVolumeChanged(double volume) = _MusicVolumeChanged;
  const factory SettingsEvent.sfxVolumeChanged(double volume) = _SfxVolumeChanged;
  const factory SettingsEvent.voiceVolumeChanged(double volume) = _VoiceVolumeChanged;
  const factory SettingsEvent.musicEnabledChanged({required bool enabled}) = _MusicEnabledChanged;
  const factory SettingsEvent.sfxEnabledChanged({required bool enabled}) = _SfxEnabledChanged;
  const factory SettingsEvent.voiceEnabledChanged({required bool enabled}) = _VoiceEnabledChanged;
  const factory SettingsEvent.mainMusicThemeChanged(MainMusicTheme theme) = _MainMusicThemeChanged;
  const factory SettingsEvent.exitConfirmed() = _ExitConfirmed;
}
