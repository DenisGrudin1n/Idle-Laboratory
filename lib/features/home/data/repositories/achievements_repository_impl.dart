import 'dart:convert';

import 'package:idle_laboratory/core/constants/storage_keys.dart';
import 'package:idle_laboratory/core/exceptions/game_exceptions.dart';
import 'package:idle_laboratory/features/home/data/data_sources/local_storage_data_source.dart';
import 'package:idle_laboratory/features/home/data/repositories/achievements_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/achievements_progress_model/achievements_progress_model.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AchievementsRepository)
class AchievementsRepositoryImpl implements AchievementsRepository {
  const AchievementsRepositoryImpl(this._dataSource);

  final LocalStorageDataSource _dataSource;

  @override
  Future<AchievementsProgressModel?> getProgress() => guardAsync(() async {
        final raw = _dataSource.getString(StorageKeys.achievementsState);
        if (raw == null) return null;
        return AchievementsProgressModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      });

  @override
  Future<void> saveProgress(AchievementsProgressModel progress) => guardAsync(() async {
        await _dataSource.setString(StorageKeys.achievementsState, jsonEncode(progress.toJson()));
      });

  @override
  Future<void> clearAll() => guardAsync(() => _dataSource.remove(StorageKeys.achievementsState));
}
