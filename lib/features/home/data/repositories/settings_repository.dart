import 'package:idle_laboratory/features/home/domain/models/audio_settings.dart';

abstract class SettingsRepository {
  Future<bool?> getUseScientificNotation();
  Future<void> saveUseScientificNotation({required bool useScientific});

  Future<AudioSettings> getAudioSettings();
  Future<void> saveAudioSettings(AudioSettings settings);

  Future<void> clearAll();
}
