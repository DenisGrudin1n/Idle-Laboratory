import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/constants/storage_keys.dart';
import 'package:idle_laboratory/features/home/data/data_sources/local_storage_data_source.dart';
import 'package:idle_laboratory/features/home/data/repositories/achievements_repository_impl.dart';
import 'package:idle_laboratory/features/home/domain/models/achievements_progress_model/achievements_progress_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalStorageDataSource extends Mock implements LocalStorageDataSource {}

void main() {
  late _MockLocalStorageDataSource dataSource;
  late AchievementsRepositoryImpl repository;

  setUp(() {
    dataSource = _MockLocalStorageDataSource();
    repository = AchievementsRepositoryImpl(dataSource);
  });

  test('getProgress returns null when the key is absent', () async {
    when(() => dataSource.getString(StorageKeys.achievementsState)).thenReturn(null);

    expect(await repository.getProgress(), isNull);
  });

  test('saveProgress and getProgress round-trip the achievements blob', () async {
    String? stored;
    when(() => dataSource.setString(StorageKeys.achievementsState, any())).thenAnswer((invocation) async {
      stored = invocation.positionalArguments[1] as String;
      return true;
    });
    when(() => dataSource.getString(StorageKeys.achievementsState)).thenAnswer((_) => stored);

    const progress = AchievementsProgressModel(
      tutorialCompleted: true,
      launchDayKeys: ['2026-03-09'],
      entries: {
        'apprenticeFirstSpark': AchievementEntryModel(unlockedAtEpochMs: 100, tierProgress: 1),
      },
    );

    await repository.saveProgress(progress);

    final loaded = await repository.getProgress();
    expect(loaded?.tutorialCompleted, isTrue);
    expect(loaded?.launchDayKeys, ['2026-03-09']);
    expect(loaded?.entries['apprenticeFirstSpark']?.tierProgress, 1);
    expect(loaded?.entries['apprenticeFirstSpark']?.unlockedAtEpochMs, 100);
    final decoded = jsonDecode(stored!) as Map<String, dynamic>;
    expect(decoded['tutorialCompleted'], isTrue);
    final entries = decoded['entries'] as Map<String, dynamic>;
    final apprentice = entries['apprenticeFirstSpark'] as Map<String, dynamic>;
    expect(apprentice['tierProgress'], 1);
  });

  test('clearAll removes the achievements key', () async {
    when(() => dataSource.remove(StorageKeys.achievementsState)).thenAnswer((_) async => true);

    await repository.clearAll();

    verify(() => dataSource.remove(StorageKeys.achievementsState)).called(1);
  });
}
