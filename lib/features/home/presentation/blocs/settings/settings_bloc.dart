import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/core/enums/main_music_theme.dart';
import 'package:idle_laboratory/features/home/data/repositories/settings_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/audio_settings.dart';
import 'package:idle_laboratory/features/home/domain/ports/app_exit_port.dart';
import 'package:idle_laboratory/features/home/domain/services/app_lifecycle_service.dart';
import 'package:idle_laboratory/features/home/domain/services/audio_service.dart';
import 'package:injectable/injectable.dart';

part 'settings_event.dart';
part 'settings_state.dart';
part 'settings_bloc.freezed.dart';

@injectable
class SettingsBloc extends SafeBloc<SettingsEvent, SettingsState> {
  SettingsBloc(
    this._settingsRepository,
    this._audioService,
    this._lifecycleService,
    this._appExitPort,
  ) : super(SettingsState.initial()) {
    on<_Started>(_onStarted);
    on<_ToggleScientificNotation>(_onToggleScientificNotation);
    on<_MusicVolumeChanged>(_onMusicVolumeChanged);
    on<_SfxVolumeChanged>(_onSfxVolumeChanged);
    on<_VoiceVolumeChanged>(_onVoiceVolumeChanged);
    on<_MusicEnabledChanged>(_onMusicEnabledChanged);
    on<_SfxEnabledChanged>(_onSfxEnabledChanged);
    on<_VoiceEnabledChanged>(_onVoiceEnabledChanged);
    on<_MainMusicThemeChanged>(_onMainMusicThemeChanged);
    on<_ExitConfirmed>(_onExitConfirmed);
    // Hydrate via the event queue so the first user tap cannot race a parallel emit.
    add(const SettingsEvent.started());
  }

  static const _persistDebounce = Duration(milliseconds: 200);

  final SettingsRepository _settingsRepository;
  final AudioService _audioService;
  final AppLifecycleService _lifecycleService;
  final AppExitPort _appExitPort;
  Timer? _audioPersistTimer;

  Future<void> _onStarted(_Started event, Emitter<SettingsState> emit) async {
    final useScientific = await _settingsRepository.getUseScientificNotation();
    final audio = await _settingsRepository.getAudioSettings();
    _audioService.applySettings(audio);
    await _audioService.ensureAmbientPlaying();
    if (isClosed) return;
    emit(
      state.copyWith(
        isScientificNotation: useScientific ?? false,
        musicVolume: audio.musicVolume,
        sfxVolume: audio.sfxVolume,
        voiceVolume: audio.voiceVolume,
        musicEnabled: audio.musicEnabled,
        sfxEnabled: audio.sfxEnabled,
        voiceEnabled: audio.voiceEnabled,
        mainMusicTheme: audio.mainMusicTheme,
      ),
    );
  }

  Future<void> _onToggleScientificNotation(
    _ToggleScientificNotation event,
    Emitter<SettingsState> emit,
  ) async {
    final newValue = !state.isScientificNotation;
    emit(state.copyWith(isScientificNotation: newValue));
    await _settingsRepository.saveUseScientificNotation(useScientific: newValue);
  }

  void _onMusicVolumeChanged(_MusicVolumeChanged event, Emitter<SettingsState> emit) {
    emit(state.copyWith(musicVolume: event.volume.clamp(0.0, 1.0)));
    _applyAndSchedulePersist();
  }

  void _onSfxVolumeChanged(_SfxVolumeChanged event, Emitter<SettingsState> emit) {
    emit(state.copyWith(sfxVolume: event.volume.clamp(0.0, 1.0)));
    _applyAndSchedulePersist();
  }

  void _onVoiceVolumeChanged(_VoiceVolumeChanged event, Emitter<SettingsState> emit) {
    emit(state.copyWith(voiceVolume: event.volume.clamp(0.0, 1.0)));
    _applyAndSchedulePersist();
  }

  void _onMusicEnabledChanged(_MusicEnabledChanged event, Emitter<SettingsState> emit) {
    emit(state.copyWith(musicEnabled: event.enabled));
    _applyAndSchedulePersist();
  }

  void _onSfxEnabledChanged(_SfxEnabledChanged event, Emitter<SettingsState> emit) {
    emit(state.copyWith(sfxEnabled: event.enabled));
    _applyAndSchedulePersist();
  }

  void _onVoiceEnabledChanged(_VoiceEnabledChanged event, Emitter<SettingsState> emit) {
    emit(state.copyWith(voiceEnabled: event.enabled));
    _applyAndSchedulePersist();
  }

  Future<void> _onMainMusicThemeChanged(
    _MainMusicThemeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(mainMusicTheme: event.theme));
    await _audioService.setMainMusicTheme(event.theme);
    _schedulePersist();
  }

  Future<void> _onExitConfirmed(_ExitConfirmed event, Emitter<SettingsState> emit) async {
    _audioPersistTimer?.cancel();
    await _settingsRepository.saveAudioSettings(_currentAudio());
    await _lifecycleService.prepareForExit();
    await _appExitPort.exitApp();
  }

  AudioSettings _currentAudio() => AudioSettings(
        musicVolume: state.musicVolume,
        sfxVolume: state.sfxVolume,
        voiceVolume: state.voiceVolume,
        musicEnabled: state.musicEnabled,
        sfxEnabled: state.sfxEnabled,
        voiceEnabled: state.voiceEnabled,
        mainMusicTheme: state.mainMusicTheme,
      ).clamped();

  void _applyAndSchedulePersist() {
    final audio = _currentAudio();
    _audioService.applySettings(audio);
    _schedulePersist();
  }

  void _schedulePersist() {
    final audio = _currentAudio();
    _audioPersistTimer?.cancel();
    _audioPersistTimer = Timer(_persistDebounce, () {
      unawaited(_settingsRepository.saveAudioSettings(audio));
    });
  }

  @override
  Future<void> close() async {
    _audioPersistTimer?.cancel();
    await _settingsRepository.saveAudioSettings(_currentAudio());
    return super.close();
  }
}
