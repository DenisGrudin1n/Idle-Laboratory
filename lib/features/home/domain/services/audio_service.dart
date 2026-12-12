import 'dart:async';

import 'package:idle_laboratory/core/constants/audio_assets.dart';
import 'package:idle_laboratory/core/enums/main_music_theme.dart';
import 'package:idle_laboratory/core/enums/story_music_track.dart';
import 'package:idle_laboratory/features/home/domain/models/audio_settings.dart';
import 'package:idle_laboratory/features/home/domain/ports/audio_playback_port.dart';
import 'package:injectable/injectable.dart';

/// Music / SFX / VO bus volumes + BGM orchestration. Playback via [AudioPlaybackPort].
@lazySingleton
class AudioService {
  AudioService(this._playback);

  final AudioPlaybackPort _playback;

  AudioSettings _settings = AudioSettings.defaults();
  bool _storyActive = false;
  bool _ambientDesired = false;

  AudioSettings get settings => _settings;

  double get musicVolume => _settings.musicVolume;
  double get sfxVolume => _settings.sfxVolume;
  double get voiceVolume => _settings.voiceVolume;
  bool get musicEnabled => _settings.musicEnabled;
  bool get sfxEnabled => _settings.sfxEnabled;
  bool get voiceEnabled => _settings.voiceEnabled;
  MainMusicTheme get mainMusicTheme => _settings.mainMusicTheme;

  void applySettings(AudioSettings settings) {
    final wasMusicEnabled = _settings.musicEnabled;
    _settings = settings.clamped();
    final musicVol = _settings.effectiveMusicVolume;
    unawaited(_playback.setLoopVolume(musicVol));
    unawaited(_playback.setCueVolume(musicVol));

    if (!_settings.musicEnabled) {
      unawaited(_stopAllMusic());
      return;
    }

    if (!wasMusicEnabled && _ambientDesired && !_storyActive) {
      unawaited(ensureAmbientPlaying());
    }
  }

  /// Starts (or restarts) the selected main ambient loop when no story cue is active.
  Future<void> ensureAmbientPlaying() async {
    _ambientDesired = true;
    if (_storyActive || !_settings.musicEnabled) return;
    await _playback.playLoop(
      AudioAssets.mainTheme(_settings.mainMusicTheme),
      volume: _settings.effectiveMusicVolume,
    );
  }

  Future<void> setMainMusicTheme(MainMusicTheme theme) async {
    if (_settings.mainMusicTheme == theme) return;
    _settings = _settings.copyWith(mainMusicTheme: theme);
    if (_storyActive || !_ambientDesired || !_settings.musicEnabled) return;
    await _playback.playLoop(
      AudioAssets.mainTheme(theme),
      volume: _settings.effectiveMusicVolume,
    );
  }

  /// Pauses ambient and plays a story cue (music bus volume).
  Future<void> playStoryMusic(StoryMusicTrack track, {bool loop = true}) async {
    _storyActive = true;
    await _playback.stopLoop();
    if (!_settings.musicEnabled) return;
    await _playback.playCue(
      AudioAssets.story(track),
      volume: _settings.effectiveMusicVolume,
      loop: loop,
    );
  }

  /// Stops story cue and restores ambient if it was desired.
  Future<void> stopStoryMusic() async {
    await _playback.stopCue();
    _storyActive = false;
    if (_ambientDesired) {
      await ensureAmbientPlaying();
    }
  }

  Future<void> handlePausedOrHidden() => _playback.pauseAll();

  Future<void> handleResumed() async {
    if (!_settings.musicEnabled) return;
    await _playback.resumeAll();
  }

  /// Placeholder until SFX catalog is wired.
  void playSfx(String cueId) {
    if (!_settings.sfxEnabled || _settings.effectiveSfxVolume <= 0) return;
  }

  void playVoice(String lineId) {
    if (!_settings.voiceEnabled || _settings.effectiveVoiceVolume <= 0) return;
  }

  Future<void> _stopAllMusic() async {
    await Future.wait([_playback.stopLoop(), _playback.stopCue()]);
  }

  @disposeMethod
  Future<void> dispose() => _playback.dispose();
}
