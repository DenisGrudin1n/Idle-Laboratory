/// Plugin-free surface for music playback (looping BGM + story cue).
abstract class AudioPlaybackPort {
  Future<void> playLoop(String assetPath, {required double volume});

  Future<void> playCue(String assetPath, {required double volume, required bool loop});

  Future<void> stopLoop();

  Future<void> stopCue();

  Future<void> setLoopVolume(double volume);

  Future<void> setCueVolume(double volume);

  Future<void> pauseAll();

  Future<void> resumeAll();

  Future<void> dispose();
}
