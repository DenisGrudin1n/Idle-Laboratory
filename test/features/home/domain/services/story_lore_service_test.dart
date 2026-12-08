import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/enums/research_material_id.dart';
import 'package:idle_laboratory/core/enums/story_beat_id.dart';
import 'package:idle_laboratory/features/home/data/repositories/story_lore_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_model/cell_model.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_production_entry/cell_production_entry.dart';
import 'package:idle_laboratory/features/home/domain/models/storage_inventory_model/storage_inventory_model.dart';
import 'package:idle_laboratory/features/home/domain/services/cells_service.dart';
import 'package:idle_laboratory/features/home/domain/services/storage_service.dart';
import 'package:idle_laboratory/features/home/domain/services/story_lore_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

class _MockStoryLoreRepository extends Mock implements StoryLoreRepository {}

class _MockStorageService extends Mock implements StorageService {}

class _MockCellsService extends Mock implements CellsService {}

void main() {
  late _MockStoryLoreRepository repository;
  late _MockStorageService storageService;
  late _MockCellsService cellsService;
  late BehaviorSubject<List<CellModel>> cellsSubject;
  late BehaviorSubject<Map<String, CellProductionEntry>> productionSubject;
  late BehaviorSubject<StorageInventoryModel> inventorySubject;
  late StoryLoreService service;

  setUpAll(() {
    registerFallbackValue(StoryBeatId.darkMatterUnlocked);
  });

  setUp(() {
    repository = _MockStoryLoreRepository();
    storageService = _MockStorageService();
    cellsService = _MockCellsService();
    cellsSubject = BehaviorSubject<List<CellModel>>.seeded(const []);
    productionSubject = BehaviorSubject<Map<String, CellProductionEntry>>.seeded({});
    inventorySubject = BehaviorSubject<StorageInventoryModel>.seeded(StorageInventoryModel.empty());

    when(() => cellsService.cells$).thenAnswer((_) => cellsSubject.stream);
    when(() => cellsService.production$).thenAnswer((_) => productionSubject.stream);
    when(() => storageService.inventoryModel$).thenAnswer((_) => inventorySubject.stream);

    service = StoryLoreService(repository, storageService, cellsService);
  });

  tearDown(() async {
    service.dispose();
    await cellsSubject.close();
    await productionSubject.close();
    await inventorySubject.close();
  });

  test('isBeatSeen delegates to repository', () {
    when(() => repository.isBeatSeen(StoryBeatId.darkMatterUnlocked)).thenReturn(true);
    expect(service.isBeatSeen(StoryBeatId.darkMatterUnlocked), isTrue);
  });

  test('markSeen persists beat flag', () async {
    when(() => repository.saveBeatSeen(any())).thenAnswer((_) async {});

    await service.markSeen(StoryBeatId.firstBloodDrop);

    verify(() => repository.saveBeatSeen(StoryBeatId.firstBloodDrop)).called(1);
  });

  test('resetBeat clears beat flag', () async {
    when(() => repository.clearBeat(any())).thenAnswer((_) async {});

    await service.resetBeat(StoryBeatId.abyssalHeartCrafted);

    verify(() => repository.clearBeat(StoryBeatId.abyssalHeartCrafted)).called(1);
  });

  test('debugReplayEnding resets ending flag and grants bloodstone', () async {
    when(() => repository.clearEndingSeen()).thenAnswer((_) async {});

    await service.debugReplayEnding();

    verify(() => repository.clearEndingSeen()).called(1);
    verify(() => storageService.addMaterial(ResearchMaterialId.bloodstoneOfDominion)).called(1);
  });
}
