import 'package:idle_laboratory/core/constants/storage_keys.dart';
import 'package:idle_laboratory/core/enums/story_beat_id.dart';
import 'package:idle_laboratory/core/enums/tutorial_segment_id.dart';
import 'package:idle_laboratory/core/exceptions/game_exceptions.dart';
import 'package:idle_laboratory/features/home/data/data_sources/local_storage_data_source.dart';
import 'package:idle_laboratory/features/home/data/repositories/story_lore_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: StoryLoreRepository)
class StoryLoreRepositoryImpl implements StoryLoreRepository {
  const StoryLoreRepositoryImpl(this._dataSource);
  final LocalStorageDataSource _dataSource;

  @override
  bool isBeatSeen(StoryBeatId beat) => _dataSource.getBool(_keyForBeat(beat)) ?? false;

  @override
  bool isEndingSeen() => _dataSource.getBool(StorageKeys.endingCutsceneSeen) ?? false;

  @override
  bool isTutorialSegmentSeen(TutorialSegmentId segment) =>
      _dataSource.getBool(_keyForTutorial(segment)) ?? false;

  @override
  Future<void> saveBeatSeen(StoryBeatId beat) =>
      guardAsync(() => _dataSource.setBool(_keyForBeat(beat), value: true));

  @override
  Future<void> saveEndingSeen() =>
      guardAsync(() => _dataSource.setBool(StorageKeys.endingCutsceneSeen, value: true));

  @override
  Future<void> saveTutorialSegmentSeen(TutorialSegmentId segment) =>
      guardAsync(() => _dataSource.setBool(_keyForTutorial(segment), value: true));

  @override
  Future<void> clearBeat(StoryBeatId beat) =>
      guardAsync(() => _dataSource.remove(_keyForBeat(beat)));

  @override
  Future<void> clearEndingSeen() =>
      guardAsync(() => _dataSource.remove(StorageKeys.endingCutsceneSeen));

  @override
  Future<void> clearTutorialSegment(TutorialSegmentId segment) =>
      guardAsync(() => _dataSource.remove(_keyForTutorial(segment)));

  @override
  Future<void> clearAllTutorialSegments() => guardAsync(() async {
    for (final segment in TutorialSegmentId.values) {
      await _dataSource.remove(_keyForTutorial(segment));
    }
  });

  String _keyForBeat(StoryBeatId beat) => switch (beat) {
    StoryBeatId.darkMatterUnlocked => StorageKeys.storyBeatDarkMatterUnlocked,
    StoryBeatId.darkMatterProductionMaxed => StorageKeys.storyBeatDarkMatterProductionMax,
    StoryBeatId.firstBloodDrop => StorageKeys.storyBeatFirstBloodDrop,
    StoryBeatId.abyssalHeartCrafted => StorageKeys.storyBeatAbyssalHeart,
  };

  String _keyForTutorial(TutorialSegmentId segment) => switch (segment) {
    TutorialSegmentId.onboarding => StorageKeys.tutorialOnboardingSeen,
    TutorialSegmentId.production => StorageKeys.tutorialProductionSeen,
    TutorialSegmentId.crafting => StorageKeys.tutorialCraftingSeen,
    TutorialSegmentId.storage => StorageKeys.tutorialStorageSeen,
    TutorialSegmentId.research => StorageKeys.tutorialResearchSeen,
  };
}
