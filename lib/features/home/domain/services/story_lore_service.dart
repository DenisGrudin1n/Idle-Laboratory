import 'dart:async';

import 'package:idle_laboratory/core/constants/game_balance.dart';
import 'package:idle_laboratory/core/constants/persistence_labels.dart';
import 'package:idle_laboratory/core/enums/cell_id.dart';
import 'package:idle_laboratory/core/enums/research_material_id.dart';
import 'package:idle_laboratory/core/enums/story_beat_id.dart';
import 'package:idle_laboratory/core/enums/tutorial_segment_id.dart';
import 'package:idle_laboratory/core/exceptions/game_exceptions.dart';
import 'package:idle_laboratory/core/extensions/cell_id_ext.dart';
import 'package:idle_laboratory/features/home/data/repositories/story_lore_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_model/cell_model.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_production_entry/cell_production_entry.dart';
import 'package:idle_laboratory/features/home/domain/models/storage_inventory_model/storage_inventory_model.dart';
import 'package:idle_laboratory/features/home/domain/services/cells_service.dart';
import 'package:idle_laboratory/features/home/domain/services/storage_service.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

@lazySingleton
class StoryLoreService {
  StoryLoreService(this._repository, this._storageService, this._cellsService) {
    _migrateLegacyOnboardingIfNeeded();
    _wireMilestones();
  }

  final StoryLoreRepository _repository;
  final StorageService _storageService;
  final CellsService _cellsService;

  final PublishSubject<StoryBeatId> _milestoneBeatsSubject = PublishSubject<StoryBeatId>();
  final PublishSubject<void> _endingTriggerSubject = PublishSubject<void>();

  final List<StreamSubscription<Object?>> _subscriptions = [];

  bool? _darkMatterWasLocked;
  var _darkMatterAcceleration = 1;
  int? _lastInventoryTimestamp;
  Map<ResearchMaterialId, int> _previousInventory = const {};

  /// After Overview "Replay Tutorial", ignore legacy story-progress heuristics.
  var _suppressLegacyOnboardingMigration = false;

  /// Mid-game lore beats detected from cells / production / inventory.
  Stream<StoryBeatId> get milestoneBeats$ => _milestoneBeatsSubject.stream;

  /// Ending cutscene trigger (bloodstone crafted / debug grant).
  Stream<void> get endingTrigger$ => _endingTriggerSubject.stream;

  bool isBeatSeen(StoryBeatId beat) => _repository.isBeatSeen(beat);

  bool isEndingSeen() => _repository.isEndingSeen();

  bool isTutorialSegmentSeen(TutorialSegmentId segment) {
    if (_repository.isTutorialSegmentSeen(segment)) return true;
    if (segment == TutorialSegmentId.onboarding &&
        !_suppressLegacyOnboardingMigration &&
        _hasLegacyStoryProgress) {
      return true;
    }
    return false;
  }

  bool get _hasLegacyStoryProgress =>
      _repository.isEndingSeen() || StoryBeatId.values.any(_repository.isBeatSeen);

  /// Older saves predate `tutorial_onboarding_seen`. Persist the flag when the
  /// player already has story progress so later cold starts stay quiet.
  void _migrateLegacyOnboardingIfNeeded() {
    if (_repository.isTutorialSegmentSeen(TutorialSegmentId.onboarding)) return;
    if (!_hasLegacyStoryProgress) return;
    fireAndForget(
      _repository.saveTutorialSegmentSeen(TutorialSegmentId.onboarding),
      label: PersistenceLabels.tutorialOnboardingMigrate,
    );
  }

  Future<void> markSeen(StoryBeatId beat) => _repository.saveBeatSeen(beat);

  Future<void> markEndingSeen() => _repository.saveEndingSeen();

  Future<void> markTutorialSegmentSeen(TutorialSegmentId segment) async {
    if (segment == TutorialSegmentId.onboarding) {
      _suppressLegacyOnboardingMigration = false;
    }
    await _repository.saveTutorialSegmentSeen(segment);
  }

  Future<void> resetBeat(StoryBeatId beat) => _repository.clearBeat(beat);

  Future<void> resetEndingSeen() => _repository.clearEndingSeen();

  /// Clears prologue/main tour + tab coach marks so Overview can replay them.
  Future<void> resetAllTutorialSegments() async {
    _suppressLegacyOnboardingMigration = true;
    await _repository.clearAllTutorialSegments();
  }

  /// Debug: clears the ending flag and grants the final material so the
  /// ending cutscene triggers again through the normal crafting path.
  Future<void> debugReplayEnding() async {
    await resetEndingSeen();
    _storageService.addMaterial(ResearchMaterialId.bloodstoneOfDominion);
  }

  void _wireMilestones() {
    _subscriptions.addAll([
      _cellsService.cells$.listen(_onCellsChanged),
      _cellsService.production$.map(_darkMatterAccelerationOf).distinct().listen(_onDarkMatterAcceleration),
      _storageService.inventoryModel$.listen(_onInventoryChanged),
    ]);
  }

  void _onCellsChanged(List<CellModel> cells) {
    final cell = CellId.darkMatterCell.findIn(cells);
    if (cell == null) return;
    final wasLocked = _darkMatterWasLocked;
    _darkMatterWasLocked = cell.isLocked;
    if ((wasLocked ?? false) && !cell.isLocked) {
      _milestoneBeatsSubject.add(StoryBeatId.darkMatterUnlocked);
    }
  }

  int _darkMatterAccelerationOf(Map<String, CellProductionEntry> production) =>
      production[CellId.darkMatterCell.id]?.accelerationLevel ?? 1;

  void _onDarkMatterAcceleration(int level) {
    final previous = _darkMatterAcceleration;
    _darkMatterAcceleration = level;
    if (previous < GameBalance.maxAccelerationLevel && level >= GameBalance.maxAccelerationLevel) {
      _milestoneBeatsSubject.add(StoryBeatId.darkMatterProductionMaxed);
    }
  }

  void _onInventoryChanged(StorageInventoryModel model) {
    final previousInventory = _previousInventory;
    final previousTimestamp = _lastInventoryTimestamp;
    _previousInventory = Map<ResearchMaterialId, int>.from(model.inventory);
    _lastInventoryTimestamp = model.lastAddedTimestamp;

    // Skip the initial seed / load snapshot — only react to real adds.
    if (previousTimestamp == null || model.lastAddedTimestamp == previousTimestamp) return;

    final material = model.lastAddedMaterial;
    if (material == null) return;

    if (material == ResearchMaterialId.bloodDrop && (previousInventory[material] ?? 0) == 0) {
      _milestoneBeatsSubject.add(StoryBeatId.firstBloodDrop);
    } else if (material == ResearchMaterialId.abyssalHeart && (previousInventory[material] ?? 0) == 0) {
      _milestoneBeatsSubject.add(StoryBeatId.abyssalHeartCrafted);
    } else if (material == ResearchMaterialId.bloodstoneOfDominion) {
      _endingTriggerSubject.add(null);
    }
  }

  @disposeMethod
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
    _milestoneBeatsSubject.close();
    _endingTriggerSubject.close();
  }
}
