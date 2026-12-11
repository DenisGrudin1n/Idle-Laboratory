import 'package:idle_laboratory/features/home/domain/models/audio_settings.dart';
import 'package:injectable/injectable.dart';

/// Holds current audio bus volumes. Playback adapters land later via ports.
@lazySingleton
class AudioService {
  AudioSettings _settings = AudioSettings.defaults();

  AudioSettings get settings => _settings;

  double get musicVolume => _settings.musicVolume;
  double get sfxVolume => _settings.sfxVolume;
  double get voiceVolume => _settings.voiceVolume;

  void applyVolumes(AudioSettings settings) {
    _settings = settings.clamped();
  }

  /// Placeholder until BGM / SFX / VO playback is wired.
  void playSfx(String cueId) {}

  void playMusic(String trackId) {}

  void playVoice(String lineId) {}
}
