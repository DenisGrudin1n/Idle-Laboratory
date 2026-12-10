import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/constants/achievement_thresholds.dart';
import 'package:idle_laboratory/core/constants/default_cells.dart';
import 'package:idle_laboratory/core/enums/main_navigation_tab.dart';
import 'package:idle_laboratory/core/enums/research_material_id.dart';
import 'package:idle_laboratory/core/enums/tutorial_segment_id.dart';
import 'package:idle_laboratory/core/utils/big_number.dart';
import 'package:idle_laboratory/features/home/data/repositories/achievements_repository.dart';
import 'package:idle_laboratory/features/home/data/repositories/settings_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/achievements_progress_model/achievements_progress_model.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_model/cell_model.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_production_entry/cell_production_entry.dart';
import 'package:idle_laboratory/features/home/domain/models/crafting_reaction_model/crafting_reaction_model.dart';
import 'package:idle_laboratory/features/home/domain/models/prestige_state_model/prestige_state_model.dart';
import 'package:idle_laboratory/features/home/domain/models/statistics_model/statistics_model.dart';
import 'package:idle_laboratory/features/home/domain/models/storage_inventory_model/storage_inventory_model.dart';
import 'package:idle_laboratory/features/home/domain/services/achievements_service.dart';
import 'package:idle_laboratory/features/home/domain/services/cells_service.dart';
import 'package:idle_laboratory/features/home/domain/services/crafting_service.dart';
import 'package:idle_laboratory/features/home/domain/services/energy_service.dart';
import 'package:idle_laboratory/features/home/domain/services/prestige_service.dart';
import 'package:idle_laboratory/features/home/domain/services/statistics_service.dart';
import 'package:idle_laboratory/features/home/domain/services/storage_service.dart';
import 'package:idle_laboratory/features/home/domain/services/story_lore_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

class _MockAchievementsRepository extends Mock implements AchievementsRepository {}

class _MockStatisticsService extends Mock implements StatisticsService {}

class _MockCellsService extends Mock implements CellsService {}

class _MockEnergyService extends Mock implements EnergyService {}

class _MockStorageService extends Mock implements StorageService {}

class _MockPrestigeService extends Mock implements PrestigeService {}

class _MockCraftingService extends Mock implements CraftingService {}

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockStoryLoreService extends Mock implements StoryLoreService {}

void main() {
  late _MockAchievementsRepository repository;
  late _MockStatisticsService statistics;
  late _MockCellsService cells;
  late _MockEnergyService energy;
  late _MockStorageService storage;
  late _MockPrestigeService prestige;
  late _MockCraftingService crafting;
  late _MockSettingsRepository settings;
  late _MockStoryLoreService storyLore;

  late BehaviorSubject<StatisticsModel> statsSubject;
  late BehaviorSubject<List<CellModel>> cellsSubject;
  late BehaviorSubject<Map<String, CellProductionEntry>> productionSubject;
  late BehaviorSubject<BigNumber> energySubject;
  late BehaviorSubject<BigNumber> epsSubject;
  late BehaviorSubject<Map<ResearchMaterialId, int>> inventorySubject;
  late BehaviorSubject<StorageInventoryModel> inventoryModelSubject;
  late BehaviorSubject<PrestigeStateModel> prestigeSubject;
  late BehaviorSubject<CraftingReactionModel> reactionSubject;

  var now = DateTime(2026, 3, 9, 12);

  setUpAll(() {
    registerFallbackValue(AchievementsProgressModel.initial());
    registerFallbackValue(BigNumber.zero());
    registerFallbackValue(TutorialSegmentId.onboarding);
    registerFallbackValue((BigNumber _) {});
  });

  setUp(() {
    repository = _MockAchievementsRepository();
    statistics = _MockStatisticsService();
    cells = _MockCellsService();
    energy = _MockEnergyService();
    storage = _MockStorageService();
    prestige = _MockPrestigeService();
    crafting = _MockCraftingService();
    settings = _MockSettingsRepository();
    storyLore = _MockStoryLoreService();

    statsSubject = BehaviorSubject.seeded(StatisticsModel.initial());
    cellsSubject = BehaviorSubject.seeded(DefaultCells.create());
    productionSubject = BehaviorSubject.seeded(<String, CellProductionEntry>{});
    energySubject = BehaviorSubject.seeded(BigNumber.zero());
    epsSubject = BehaviorSubject.seeded(BigNumber.zero());
    inventorySubject = BehaviorSubject.seeded(<ResearchMaterialId, int>{});
    inventoryModelSubject = BehaviorSubject.seeded(StorageInventoryModel.empty());
    prestigeSubject = BehaviorSubject.seeded(PrestigeStateModel.initial());
    reactionSubject = BehaviorSubject.seeded(const CraftingReactionModel());

    when(() => repository.getProgress()).thenAnswer((_) async => null);
    when(() => repository.saveProgress(any())).thenAnswer((_) async {});
    when(() => settings.getUseScientificNotation()).thenAnswer((_) async => null);
    when(() => storyLore.isTutorialSegmentSeen(any())).thenReturn(false);
    when(() => storyLore.isEndingSeen()).thenReturn(false);

    when(() => statistics.statistics$).thenAnswer((_) => statsSubject.stream);
    when(() => statistics.current).thenAnswer((_) => statsSubject.value);
    when(() => cells.cells$).thenAnswer((_) => cellsSubject.stream);
    when(() => cells.currentCells).thenAnswer((_) => cellsSubject.value);
    when(() => cells.production$).thenAnswer((_) => productionSubject.stream);
    when(() => cells.currentProduction).thenAnswer((_) => productionSubject.value);
    when(() => energy.energy$).thenAnswer((_) => energySubject.stream);
    when(() => energy.eps$).thenAnswer((_) => epsSubject.stream);
    when(() => energy.currentEnergy).thenAnswer((_) => energySubject.value);
    when(() => energy.currentEPS).thenAnswer((_) => epsSubject.value);
    when(() => storage.inventory$).thenAnswer((_) => inventorySubject.stream);
    when(() => storage.inventoryModel$).thenAnswer((_) => inventoryModelSubject.stream);
    when(() => storage.currentInventory).thenAnswer((_) => inventorySubject.value);
    when(() => prestige.prestigeState$).thenAnswer((_) => prestigeSubject.stream);
    when(() => prestige.currentState).thenAnswer((_) => prestigeSubject.value);
    when(() => prestige.registerPrestigeHook(any())).thenReturn(null);
    when(() => crafting.reactionStatus$).thenAnswer((_) => reactionSubject.stream);
    when(
      () => crafting.maxAffordableQuantity(
        cellId: any(named: 'cellId'),
        reagent1Id: any(named: 'reagent1Id'),
        reagent2Id: any(named: 'reagent2Id'),
      ),
    ).thenReturn(10);
  });

  tearDown(() async {
    await statsSubject.close();
    await cellsSubject.close();
    await productionSubject.close();
    await energySubject.close();
    await epsSubject.close();
    await inventorySubject.close();
    await inventoryModelSubject.close();
    await prestigeSubject.close();
    await reactionSubject.close();
  });

  AchievementsService buildService() => AchievementsService(
    repository,
    statistics,
    cells,
    energy,
    storage,
    prestige,
    crafting,
    settings,
    storyLore,
    now: () => now,
  );

  test('seeds launch day and unlocks tutorial from story lore on load', () async {
    when(() => storyLore.isTutorialSegmentSeen(TutorialSegmentId.onboarding)).thenReturn(true);

    final service = buildService();
    addTearDown(service.dispose);
    await service.ready;

    expect(service.current.launchDayKeys, contains('2026-03-09'));
    expect(service.current.tutorialCompleted, isTrue);
    expect(service.current.entries['apprenticeFirstSpark']?.unlockedAtEpochMs, isNotNull);
  });

  test('sidebar tourist unlocks after every main tab visit', () async {
    final service = buildService();
    addTearDown(service.dispose);
    await service.ready;

    for (final tab in MainNavigationTab.values) {
      service.notifyMainTabVisited(tab);
    }

    expect(service.current.visitedMainTabs.length, MainNavigationTab.values.length);
    expect(service.current.entries['sidebarTourist']?.unlockedAtEpochMs, isNotNull);
  });

  test('lab ghost unlocks after long background', () {
    fakeAsync((async) {
      final service = buildService();
      addTearDown(service.dispose);
      async.flushMicrotasks();

      service.noteBackgrounded();
      now = now.add(AchievementThresholds.labGhostAway + const Duration(minutes: 1));
      service.noteResumed();
      async.flushMicrotasks();

      expect(service.current.labGhostTriggered, isTrue);
      expect(service.current.entries['labGhost']?.unlockedAtEpochMs, isNotNull);
    });
  });

  test('cold feet unlocks when a bulk craft is cancelled mid-queue', () async {
    final service = buildService();
    addTearDown(service.dispose);
    await service.ready;

    reactionSubject.add(
      const CraftingReactionModel(isCrafting: true, remaining: 12, outputId: ResearchMaterialId.energyCore),
    );
    await Future<void>.delayed(Duration.zero);
    reactionSubject.add(const CraftingReactionModel(remaining: 7, outputId: ResearchMaterialId.energyCore));
    await Future<void>.delayed(Duration.zero);

    expect(service.current.coldFeetTriggered, isTrue);
    expect(service.current.entries['coldFeet']?.unlockedAtEpochMs, isNotNull);
  });

  test('lifetime unlocks survive prestige (achievements are not run-scoped)', () async {
    when(() => storyLore.isTutorialSegmentSeen(TutorialSegmentId.onboarding)).thenReturn(true);

    final service = buildService();
    addTearDown(service.dispose);
    await service.ready;

    expect(service.current.entries['apprenticeFirstSpark']?.unlockedAtEpochMs, isNotNull);
    final before = Map<String, AchievementEntryModel>.of(service.current.entries);
    clearInteractions(repository);

    service.notifyPrestige(energyAtPrestige: BigNumber(1, 6));
    await Future<void>.delayed(Duration.zero);

    expect(service.current.entries['apprenticeFirstSpark']?.unlockedAtEpochMs, before['apprenticeFirstSpark']?.unlockedAtEpochMs);
    expect(service.current.tutorialCompleted, isTrue);
    expect(service.current.entries.length, greaterThanOrEqualTo(before.length));
    // Immediate flush on prestige (not only debounced autosave).
    verify(() => repository.saveProgress(any())).called(greaterThanOrEqualTo(1));
  });
}
