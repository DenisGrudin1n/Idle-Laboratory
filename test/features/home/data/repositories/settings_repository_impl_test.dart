import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/constants/storage_keys.dart';
import 'package:idle_laboratory/features/home/data/data_sources/local_storage_data_source.dart';
import 'package:idle_laboratory/features/home/data/repositories/settings_repository_impl.dart';
import 'package:idle_laboratory/features/home/domain/models/audio_settings.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalStorageDataSource extends Mock implements LocalStorageDataSource {}

void main() {
  late _MockLocalStorageDataSource dataSource;
  late SettingsRepositoryImpl repository;

  setUp(() {
    dataSource = _MockLocalStorageDataSource();
    repository = SettingsRepositoryImpl(dataSource);
  });

  test('getAudioSettings returns defaults when absent', () async {
    when(() => dataSource.getString(StorageKeys.audioSettings)).thenReturn(null);

    expect(await repository.getAudioSettings(), AudioSettings.defaults());
  });

  test('saveAudioSettings and getAudioSettings round-trip clamped volumes', () async {
    String? stored;
    when(() => dataSource.setString(StorageKeys.audioSettings, any())).thenAnswer((invocation) async {
      stored = invocation.positionalArguments[1] as String;
      return true;
    });
    when(() => dataSource.getString(StorageKeys.audioSettings)).thenAnswer((_) => stored);

    await repository.saveAudioSettings(
      const AudioSettings(musicVolume: 1.5, sfxVolume: -0.2, voiceVolume: 0.4),
    );

    final loaded = await repository.getAudioSettings();
    expect(loaded.musicVolume, 1.0);
    expect(loaded.sfxVolume, 0.0);
    expect(loaded.voiceVolume, 0.4);
    expect(jsonDecode(stored!), {
      'musicVolume': 1.0,
      'sfxVolume': 0.0,
      'voiceVolume': 0.4,
    });
  });

  test('clearAll removes scientific and audio keys', () async {
    when(() => dataSource.remove(StorageKeys.useScientificNotation)).thenAnswer((_) async => true);
    when(() => dataSource.remove(StorageKeys.audioSettings)).thenAnswer((_) async => true);

    await repository.clearAll();

    verify(() => dataSource.remove(StorageKeys.useScientificNotation)).called(1);
    verify(() => dataSource.remove(StorageKeys.audioSettings)).called(1);
  });
}
