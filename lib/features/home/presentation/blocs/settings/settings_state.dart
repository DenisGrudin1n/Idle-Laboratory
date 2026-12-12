part of 'settings_bloc.dart';

@freezed
abstract class SettingsState with _$SettingsState {
  const factory SettingsState({
    required bool isScientificNotation,
    @Default(0.7) double musicVolume,
    @Default(0.8) double sfxVolume,
    @Default(1.0) double voiceVolume,
    @Default(true) bool musicEnabled,
    @Default(true) bool sfxEnabled,
    @Default(true) bool voiceEnabled,
    @Default(MainMusicTheme.focus) MainMusicTheme mainMusicTheme,
  }) = _SettingsState;

  factory SettingsState.initial() => const SettingsState(isScientificNotation: false);
}
