import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/features/home/domain/models/audio_settings.dart';

void main() {
  test('clamped pins each bus to 0…1', () {
    expect(
      const AudioSettings(musicVolume: 1.2, sfxVolume: -1, voiceVolume: 0.5).clamped(),
      const AudioSettings(musicVolume: 1, sfxVolume: 0, voiceVolume: 0.5),
    );
  });

  test('defaults match product defaults', () {
    expect(AudioSettings.defaults().musicVolume, 0.7);
    expect(AudioSettings.defaults().sfxVolume, 0.8);
    expect(AudioSettings.defaults().voiceVolume, 1.0);
  });
}
