import 'dart:convert';

import 'package:idle_laboratory/core/constants/storage_keys.dart';
import 'package:idle_laboratory/core/exceptions/game_exceptions.dart';
import 'package:idle_laboratory/features/home/data/data_sources/local_storage_data_source.dart';
import 'package:idle_laboratory/features/home/data/repositories/settings_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/audio_settings.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._dataSource);
  final LocalStorageDataSource _dataSource;

  @override
  Future<bool?> getUseScientificNotation() =>
      guardAsync(() => _dataSource.getBool(StorageKeys.useScientificNotation));

  @override
  Future<void> saveUseScientificNotation({required bool useScientific}) =>
      guardAsync(() => _dataSource.setBool(StorageKeys.useScientificNotation, value: useScientific));

  @override
  Future<AudioSettings> getAudioSettings() => guardAsync(() {
        final raw = _dataSource.getString(StorageKeys.audioSettings);
        if (raw == null || raw.isEmpty) return AudioSettings.defaults();
        final decoded = jsonDecode(raw);
        if (decoded is! Map<String, dynamic>) return AudioSettings.defaults();
        return AudioSettings.fromJson(decoded).clamped();
      });

  @override
  Future<void> saveAudioSettings(AudioSettings settings) => guardAsync(() async {
        final clamped = settings.clamped();
        await _dataSource.setString(StorageKeys.audioSettings, jsonEncode(clamped.toJson()));
      });

  @override
  Future<void> clearAll() => guardAsync(() async {
        await _dataSource.remove(StorageKeys.useScientificNotation);
        await _dataSource.remove(StorageKeys.audioSettings);
      });
}
