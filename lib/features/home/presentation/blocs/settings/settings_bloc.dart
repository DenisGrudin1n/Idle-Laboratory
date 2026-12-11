import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/features/home/data/repositories/settings_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/audio_settings.dart';
import 'package:idle_laboratory/features/home/domain/services/audio_service.dart';
import 'package:injectable/injectable.dart';

part 'settings_event.dart';
part 'settings_state.dart';
part 'settings_bloc.freezed.dart';

@injectable
class SettingsBloc extends SafeBloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._settingsRepository, this._audioService) : super(SettingsState.initial()) {
    on<_ToggleScientificNotation>(_onToggleScientificNotation);
    on<_MusicVolumeChanged>(_onMusicVolumeChanged);
    on<_SfxVolumeChanged>(_onSfxVolumeChanged);
    on<_VoiceVolumeChanged>(_onVoiceVolumeChanged);
    unawaited(_loadSettings());
  }

  static const _persistDebounce = Duration(milliseconds: 200);

  final SettingsRepository _settingsRepository;
  final AudioService _audioService;
  Timer? _audioPersistTimer;

  Future<void> _loadSettings() async {
    final useScientific = await _settingsRepository.getUseScientificNotation();
    final audio = await _settingsRepository.getAudioSettings();
    _audioService.applyVolumes(audio);
    if (isClosed) return;
    emit(
      state.copyWith(
        isScientificNotation: useScientific ?? false,
        musicVolume: audio.musicVolume,
        sfxVolume: audio.sfxVolume,
        voiceVolume: audio.voiceVolume,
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
    final volume = event.volume.clamp(0.0, 1.0);
    emit(state.copyWith(musicVolume: volume));
    _applyAndSchedulePersist();
  }

  void _onSfxVolumeChanged(_SfxVolumeChanged event, Emitter<SettingsState> emit) {
    final volume = event.volume.clamp(0.0, 1.0);
    emit(state.copyWith(sfxVolume: volume));
    _applyAndSchedulePersist();
  }

  void _onVoiceVolumeChanged(_VoiceVolumeChanged event, Emitter<SettingsState> emit) {
    final volume = event.volume.clamp(0.0, 1.0);
    emit(state.copyWith(voiceVolume: volume));
    _applyAndSchedulePersist();
  }

  void _applyAndSchedulePersist() {
    final audio = AudioSettings(
      musicVolume: state.musicVolume,
      sfxVolume: state.sfxVolume,
      voiceVolume: state.voiceVolume,
    ).clamped();
    _audioService.applyVolumes(audio);
    _audioPersistTimer?.cancel();
    _audioPersistTimer = Timer(_persistDebounce, () {
      unawaited(_settingsRepository.saveAudioSettings(audio));
    });
  }

  @override
  Future<void> close() async {
    _audioPersistTimer?.cancel();
    final audio = AudioSettings(
      musicVolume: state.musicVolume,
      sfxVolume: state.sfxVolume,
      voiceVolume: state.voiceVolume,
    ).clamped();
    await _settingsRepository.saveAudioSettings(audio);
    return super.close();
  }
}
