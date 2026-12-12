import 'dart:developer' as developer;

import 'package:audio_session/audio_session.dart';
import 'package:idle_laboratory/features/home/domain/ports/audio_playback_port.dart';
import 'package:injectable/injectable.dart';
import 'package:just_audio/just_audio.dart';

@LazySingleton(as: AudioPlaybackPort)
class JustAudioPlaybackAdapter implements AudioPlaybackPort {
  JustAudioPlaybackAdapter()
      : _loop = AudioPlayer(),
        _cue = AudioPlayer();

  final AudioPlayer _loop;
  final AudioPlayer _cue;

  String? _loopPath;
  String? _cuePath;
  Future<void>? _sessionReady;

  Future<void> _ensureSession() {
    return _sessionReady ??= () async {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    }();
  }

  Future<void> _load(AudioPlayer player, String assetPath) async {
    await _ensureSession();
    await player.setAudioSource(AudioSource.asset(assetPath));
  }

  @override
  Future<void> playLoop(String assetPath, {required double volume}) async {
    try {
      await _loop.setVolume(volume.clamp(0.0, 1.0));
      if (_loopPath == assetPath && _loop.playing) return;
      _loopPath = assetPath;
      await _load(_loop, assetPath);
      await _loop.setLoopMode(LoopMode.one);
      await _loop.play();
    } catch (error, stackTrace) {
      _loopPath = null;
      developer.log(
        'playLoop failed for $assetPath',
        name: 'idle_laboratory.audio',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> playCue(String assetPath, {required double volume, required bool loop}) async {
    try {
      await _cue.setVolume(volume.clamp(0.0, 1.0));
      _cuePath = assetPath;
      await _load(_cue, assetPath);
      await _cue.setLoopMode(loop ? LoopMode.one : LoopMode.off);
      await _cue.play();
    } catch (error, stackTrace) {
      _cuePath = null;
      developer.log(
        'playCue failed for $assetPath',
        name: 'idle_laboratory.audio',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> stopLoop() async {
    await _loop.stop();
    _loopPath = null;
  }

  @override
  Future<void> stopCue() async {
    await _cue.stop();
    _cuePath = null;
  }

  @override
  Future<void> setLoopVolume(double volume) => _loop.setVolume(volume.clamp(0.0, 1.0));

  @override
  Future<void> setCueVolume(double volume) => _cue.setVolume(volume.clamp(0.0, 1.0));

  @override
  Future<void> pauseAll() async {
    await Future.wait([
      if (_loop.playing) _loop.pause(),
      if (_cue.playing) _cue.pause(),
    ]);
  }

  @override
  Future<void> resumeAll() async {
    await Future.wait([
      if (_loopPath != null && !_loop.playing) _loop.play(),
      if (_cuePath != null && !_cue.playing) _cue.play(),
    ]);
  }

  @override
  Future<void> dispose() async {
    await Future.wait([_loop.dispose(), _cue.dispose()]);
  }
}
