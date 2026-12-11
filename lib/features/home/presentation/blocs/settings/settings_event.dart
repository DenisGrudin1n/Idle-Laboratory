part of 'settings_bloc.dart';

@freezed
abstract class SettingsEvent with _$SettingsEvent {
  const factory SettingsEvent.toggleScientificNotation() = _ToggleScientificNotation;
  const factory SettingsEvent.musicVolumeChanged(double volume) = _MusicVolumeChanged;
  const factory SettingsEvent.sfxVolumeChanged(double volume) = _SfxVolumeChanged;
  const factory SettingsEvent.voiceVolumeChanged(double volume) = _VoiceVolumeChanged;
}
