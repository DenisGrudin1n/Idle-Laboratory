import 'dart:async';
import 'dart:developer' as developer;

import 'package:idle_laboratory/core/constants/achievement_thresholds.dart';
import 'package:idle_laboratory/core/constants/achievements_catalog.dart';
import 'package:idle_laboratory/core/constants/game_balance.dart';
import 'package:idle_laboratory/core/constants/persistence_labels.dart';
import 'package:idle_laboratory/core/enums/cell_id.dart';
import 'package:idle_laboratory/core/enums/main_navigation_tab.dart';
import 'package:idle_laboratory/core/enums/research_material_id.dart';
import 'package:idle_laboratory/core/enums/tutorial_segment_id.dart';
import 'package:idle_laboratory/core/exceptions/game_exceptions.dart';
import 'package:idle_laboratory/core/extensions/research_material_meta_ext.dart';
import 'package:idle_laboratory/core/utils/big_number.dart';
import 'package:idle_laboratory/features/home/data/repositories/achievements_repository.dart';
import 'package:idle_laboratory/features/home/data/repositories/settings_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/achievement_toast_event.dart';
import 'package:idle_laboratory/features/home/domain/models/achievements_progress_model/achievements_progress_model.dart';
import 'package:idle_laboratory/features/home/domain/models/crafting_reaction_model/crafting_reaction_model.dart';
import 'package:idle_laboratory/features/home/domain/models/storage_inventory_model/storage_inventory_model.dart';
import 'package:idle_laboratory/features/home/domain/services/achievement_evaluator.dart';
import 'package:idle_laboratory/features/home/domain/services/cells_service.dart';
import 'package:idle_laboratory/features/home/domain/services/crafting_service.dart';
import 'package:idle_laboratory/features/home/domain/services/energy_service.dart';
import 'package:idle_laboratory/features/home/domain/services/prestige_service.dart';
import 'package:idle_laboratory/features/home/domain/services/statistics_service.dart';
import 'package:idle_laboratory/features/home/domain/services/storage_service.dart';
import 'package:idle_laboratory/features/home/domain/services/story_lore_service.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

/// Owns achievement progress: evaluates catalog conditions, persists unlocks,
/// and exposes a throttled stream for the Achievements tab.
@lazySingleton
class AchievementsService {
  AchievementsService(
    this._repository,
    this._statisticsService,
    this._cellsService,
    this._energyService,
    this._storageService,
    this._prestigeService,
    this._craftingService,
    this._settingsRepository,
    this._storyLoreService, {
    @ignoreParam DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _prestigeService.registerPrestigeHook((energy) => notifyPrestige(energyAtPrestige: energy));
    _loadFuture = _initialize();
  }

  final AchievementsRepository _repository;
  final StatisticsService _statisticsService;
  final CellsService _cellsService;
  final EnergyService _energyService;
  final StorageService _storageService;
  final PrestigeService _prestigeService;
  final CraftingService _craftingService;
  final SettingsRepository _settingsRepository;
  final StoryLoreService _storyLoreService;
  final DateTime Function() _now;

  late final Future<void> _loadFuture;
  final BehaviorSubject<AchievementsProgressModel> _progressSubject =
      BehaviorSubject<AchievementsProgressModel>.seeded(AchievementsProgressModel.initial());
  final PublishSubject<AchievementToastEvent> _toastSubject = PublishSubject<AchievementToastEvent>();

  final List<StreamSubscription<Object?>> _subscriptions = [];
  Timer? _saveTimer;
  Timer? _evalTimer;
  Timer? _sessionTickTimer;
  bool _loaded = false;
  bool _disposed = false;

  /// Session-only tracking (not persisted until folded into progress flags).
  DateTime? _sessionStartedAt;
  var _sessionCraftCompletions = 0;
  var _sessionHadCancel = false;
  var _bloodstoneDetailOpenedThisSession = false;
  var _distantBadgePings = 0;
  MainNavigationTab _currentMainTab = MainNavigationTab.cells;
  DateTime? _backgroundedAt;
  DateTime? _lastPrestigeAt;
  BigNumber _trackedBestRunEnergy = BigNumber.zero();
  var _darkMatterWasLocked = true;
  CraftingReactionModel _lastReaction = const CraftingReactionModel();
  var _activeBulkStartedRemaining = 0;
  var _activeBulkIsMerge = false;
  ResearchMaterialId? _activeBulkOutput;
  var _dedicatedApprenticeReady = false;
  int? _lastInventoryAddedTimestamp;

  Stream<AchievementsProgressModel> get progress$ => _progressSubject.stream.distinct();
  Stream<AchievementToastEvent> get toast$ => _toastSubject.stream;
  AchievementsProgressModel get current => _progressSubject.value;

  Future<void> get ready => _loadFuture;

  Future<void> _initialize() async {
    AchievementsProgressModel loaded;
    try {
      loaded = await _repository.getProgress() ?? AchievementsProgressModel.initial();
    } catch (error, stackTrace) {
      developer.log(
        '${PersistenceLabels.achievementsLoad} failed, starting empty',
        name: 'idle_laboratory',
        error: error,
        stackTrace: stackTrace,
      );
      loaded = AchievementsProgressModel.initial();
    }

    final scientific = await _settingsRepository.getUseScientificNotation();
    if ((scientific ?? false) && !loaded.scientificNotationEnabled) {
      loaded = loaded.copyWith(scientificNotationEnabled: true);
    }
    if (!loaded.tutorialCompleted &&
        _storyLoreService.isTutorialSegmentSeen(TutorialSegmentId.onboarding)) {
      loaded = loaded.copyWith(tutorialCompleted: true);
    }
    if (!loaded.endingSequenceCompleted && _storyLoreService.isEndingSeen()) {
      loaded = loaded.copyWith(endingSequenceCompleted: true);
    }

    _progressSubject.add(loaded);
    _loaded = true;
    _trackedBestRunEnergy = _statisticsService.current.bestPrestigeRunEnergy;
    _darkMatterWasLocked = !_isCellUnlocked(CellId.darkMatterCell);
    _noteLaunchDay();
    _wireStreams();
    _startSession();
    _scheduleEvaluate(urgent: true);
  }

  void _wireStreams() {
    _subscriptions.addAll([
      Rx.merge<Object?>([
        _statisticsService.statistics$,
        _cellsService.cells$,
        _cellsService.production$,
        _energyService.eps$,
        _storageService.inventory$,
        _prestigeService.prestigeState$,
      ])
          .throttleTime(
            const Duration(milliseconds: GameBalance.statisticsUiEmitThrottleMs),
            trailing: true,
          )
          .listen((_) {
            _checkNightShift();
            _scheduleEvaluate();
          }),
      _craftingService.reactionStatus$.listen(_onReactionStatus),
      _cellsService.cells$.listen(_onCellsChanged),
      _storageService.inventoryModel$.listen(_onInventoryModel),
    ]);
  }

  void _onInventoryModel(StorageInventoryModel model) {
    final ts = model.lastAddedTimestamp;
    if (ts == 0 || ts == _lastInventoryAddedTimestamp) return;
    _lastInventoryAddedTimestamp = ts;
    notifyStorageBadgePing();
  }

  void _startSession() {
    _sessionStartedAt = _now();
    _sessionCraftCompletions = 0;
    _sessionHadCancel = false;
    _bloodstoneDetailOpenedThisSession = false;
    _distantBadgePings = 0;
    _dedicatedApprenticeReady = false;
    _sessionTickTimer?.cancel();
    _sessionTickTimer = Timer.periodic(const Duration(seconds: 30), (_) => _onSessionTick());
  }

  void _onSessionTick() {
    _checkNightShift();
    final started = _sessionStartedAt;
    if (started == null || _dedicatedApprenticeReady) return;
    if (_now().difference(started) >= AchievementThresholds.dedicatedApprenticeSession) {
      _dedicatedApprenticeReady = true;
      _scheduleEvaluate(urgent: true);
    }
  }

  void _noteLaunchDay() {
    final key = _dayKey(_now());
    final keys = List<String>.of(current.launchDayKeys);
    if (keys.contains(key)) return;
    keys.add(key);
    _commit(current.copyWith(launchDayKeys: keys), evaluateAfter: true);
  }

  static String _dayKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Night Shift on throttled evaluate / session tick — never on raw `energy$`.
  void _checkNightShift() {
    if (current.nightShiftTriggered) return;
    if (_energyService.currentEPS <= BigNumber.zero()) return;
    final hour = _now().hour;
    if (hour >= AchievementThresholds.nightShiftHourStart && hour < AchievementThresholds.nightShiftHourEnd) {
      _commit(current.copyWith(nightShiftTriggered: true), evaluateAfter: true);
    }
  }

  void _onCellsChanged(Object? _) {
    final locked = !_isCellUnlocked(CellId.darkMatterCell);
    if (_darkMatterWasLocked && !locked && !current.unlockedDarkMatterBeforeHalfResearch) {
      final percent = AchievementEvaluator.researchCompletionPercent(_statisticsService.current);
      if (percent < AchievementThresholds.noShortcutsResearchPercentCap) {
        _commit(current.copyWith(unlockedDarkMatterBeforeHalfResearch: true), evaluateAfter: true);
      }
    }
    _darkMatterWasLocked = locked;
  }

  bool _isCellUnlocked(CellId id) {
    for (final cell in _cellsService.currentCells) {
      if (cell.id == id.id) return !cell.isLocked;
    }
    return false;
  }

  void _onReactionStatus(CraftingReactionModel reaction) {
    final previous = _lastReaction;
    _lastReaction = reaction;

    // Craft started.
    if (!previous.isCrafting && reaction.isCrafting) {
      _activeBulkStartedRemaining = reaction.remaining;
      _activeBulkIsMerge = reaction.cellId == null && reaction.reagent1Id != null && reaction.reagent2Id != null;
      _activeBulkOutput = reaction.outputId;
      final energy = BigNumber(GameBalance.craftingEnergyCostPerUnit.toDouble(), 0) *
          BigNumber(reaction.remaining.toDouble(), 0);
      if (energy >= AchievementThresholds.emptyTheTankEnergy && !current.emptyTheTankTriggered) {
        _commit(current.copyWith(emptyTheTankTriggered: true), evaluateAfter: true);
      }
      final maxAffordable = _craftingService.maxAffordableQuantity(
        cellId: reaction.cellId,
        reagent1Id: reaction.reagent1Id,
        reagent2Id: reaction.reagent2Id,
      );
      if (reaction.remaining > 0 &&
          reaction.remaining == maxAffordable &&
          !current.precisionBulkTriggered) {
        _commit(current.copyWith(precisionBulkTriggered: true), evaluateAfter: true);
      }
      return;
    }

    // Units completed while the batch is still running.
    if (previous.isCrafting && reaction.isCrafting && reaction.remaining < previous.remaining) {
      final completed = previous.remaining - reaction.remaining;
      _onCraftUnitsCompleted(count: completed, output: previous.outputId ?? _activeBulkOutput);
      return;
    }

    // Cancelled / interrupted with units left.
    if (previous.isCrafting && !reaction.isCrafting && reaction.remaining > 0) {
      _sessionHadCancel = true;
      if (_activeBulkStartedRemaining >= AchievementThresholds.bulkCraftMinSize &&
          !current.coldFeetTriggered) {
        _commit(current.copyWith(coldFeetTriggered: true), evaluateAfter: true);
      }
      _activeBulkStartedRemaining = 0;
      _activeBulkOutput = null;
      return;
    }

    // Full batch finished (last unit just completed).
    if (previous.isCrafting && !reaction.isCrafting && reaction.remaining <= 0) {
      _onCraftUnitsCompleted(count: 1, output: previous.outputId ?? _activeBulkOutput);
      if (_activeBulkStartedRemaining >= AchievementThresholds.bulkCraftMinSize &&
          !current.payAsYouGoTriggered) {
        _commit(current.copyWith(payAsYouGoTriggered: true), evaluateAfter: true);
      }
      _activeBulkStartedRemaining = 0;
      _activeBulkOutput = null;
    }
  }

  void _onCraftUnitsCompleted({required int count, required ResearchMaterialId? output}) {
    if (count <= 0) return;

    if (output != null) {
      for (var i = 0; i < count; i++) {
        _onMaterialCrafted(output);
      }
    }

    if (!_sessionHadCancel) {
      _sessionCraftCompletions += count;
      if (_sessionCraftCompletions >= AchievementThresholds.wasteNotSessionCrafts &&
          !current.wasteNotTriggered) {
        _commit(current.copyWith(wasteNotTriggered: true), evaluateAfter: true);
      }
    }

    final started = _sessionStartedAt;
    if (started != null &&
        !current.speedrunTriggered &&
        _now().difference(started) <=
            const Duration(seconds: AchievementThresholds.speedrunReactionSeconds)) {
      _commit(current.copyWith(speedrunTriggered: true), evaluateAfter: true);
    }

    if (_currentMainTab != MainNavigationTab.crafting && !current.eyesElsewhereTriggered) {
      _commit(current.copyWith(eyesElsewhereTriggered: true), evaluateAfter: true);
    }

    if (_activeBulkIsMerge && !current.hasCompletedMerge) {
      _commit(current.copyWith(hasCompletedMerge: true), evaluateAfter: true);
    }
  }

  void _onMaterialCrafted(ResearchMaterialId material) {
    if (!material.isBaseTier && current.firstMidTierMaterialId == null) {
      _commit(current.copyWith(firstMidTierMaterialId: material.name), evaluateAfter: true);
    }

    if (material == ResearchMaterialId.bloodDrop && !current.firstDropTriggered) {
      final bloodLevel = _cellLevel(CellId.bloodCell);
      if (bloodLevel >= AchievementThresholds.firstDropBloodCellLevel) {
        _commit(current.copyWith(firstDropTriggered: true), evaluateAfter: true);
      }
    }

    if (material == ResearchMaterialId.abyssalHeart &&
        !current.heartOfTheDeepTriggered &&
        _prestigeService.currentState.prestigeCount >= 1) {
      _commit(current.copyWith(heartOfTheDeepTriggered: true), evaluateAfter: true);
    }

    if (material == ResearchMaterialId.bloodstoneOfDominion &&
        !current.efficientDestinyTriggered &&
        _prestigeService.currentState.prestigeCount <= AchievementThresholds.efficientDestinyMaxPrestiges) {
      _commit(current.copyWith(efficientDestinyTriggered: true), evaluateAfter: true);
    }
  }

  int _cellLevel(CellId id) {
    for (final cell in _cellsService.currentCells) {
      if (cell.id == id.id) return cell.isLocked ? 0 : cell.level;
    }
    return 0;
  }

  // --- UI / lifecycle hooks ---

  void notifyMainTabVisited(MainNavigationTab tab) {
    _currentMainTab = tab;
    if (tab == MainNavigationTab.crafting) {
      _distantBadgePings = 0;
    }
    final name = tab.name;
    if (current.visitedMainTabs.contains(name)) return;
    _commit(
      current.copyWith(visitedMainTabs: [...current.visitedMainTabs, name]),
      evaluateAfter: true,
    );
  }

  void notifyStatisticsScrolledToEnd() {
    if (current.statisticsFullyScrolled) return;
    _commit(current.copyWith(statisticsFullyScrolled: true), evaluateAfter: true);
  }

  void notifyTutorialCompleted() {
    if (current.tutorialCompleted) return;
    _commit(current.copyWith(tutorialCompleted: true), evaluateAfter: true);
  }

  void notifyTutorialReplayed() {
    if (current.tutorialReplayed) return;
    _commit(current.copyWith(tutorialReplayed: true), evaluateAfter: true);
  }

  void notifyScientificNotationEnabled() {
    if (current.scientificNotationEnabled) return;
    _commit(current.copyWith(scientificNotationEnabled: true), evaluateAfter: true);
  }

  void notifyBloodstoneDetailOpened() {
    final owns =
        (_storageService.currentInventory[ResearchMaterialId.bloodstoneOfDominion] ?? 0) > 0 ||
        (_statisticsService.current.lifetimeMaterialsCraftedByType[ResearchMaterialId.bloodstoneOfDominion.name] ??
                0) >
            0;

    var next = current;
    if (!owns && !next.openedBloodstoneBeforeOwned) {
      next = next.copyWith(openedBloodstoneBeforeOwned: true);
    }
    if (!owns && !_bloodstoneDetailOpenedThisSession) {
      _bloodstoneDetailOpenedThisSession = true;
      next = next.copyWith(bloodstoneDetailSessionCount: next.bloodstoneDetailSessionCount + 1);
    }
    if (!identical(next, current) && next != current) {
      _commit(next, evaluateAfter: true);
    }
  }

  void notifyEndingSequenceCompleted() {
    if (current.endingSequenceCompleted) return;
    _commit(current.copyWith(endingSequenceCompleted: true), evaluateAfter: true);
  }

  void notifyStorageBadgePing() {
    if (_currentMainTab == MainNavigationTab.crafting) {
      _distantBadgePings = 0;
      return;
    }
    _distantBadgePings++;
    if (_distantBadgePings >= AchievementThresholds.tenDistantPingsCount &&
        !current.tenDistantPingsTriggered) {
      _commit(current.copyWith(tenDistantPingsTriggered: true), evaluateAfter: true);
    }
  }

  void notifyPrestige({required BigNumber energyAtPrestige}) {
    final now = _now();
    if (_trackedBestRunEnergy > BigNumber.zero() &&
        energyAtPrestige > _trackedBestRunEnergy &&
        !current.bestRunTriggered) {
      _commit(current.copyWith(bestRunTriggered: true));
    }
    if (_trackedBestRunEnergy < energyAtPrestige) {
      _trackedBestRunEnergy = energyAtPrestige;
    }

    final previous = _lastPrestigeAt;
    _lastPrestigeAt = now;
    if (previous != null &&
        now.difference(previous) <= AchievementThresholds.quickLoopWindow &&
        !current.quickLoopTriggered) {
      _commit(current.copyWith(quickLoopTriggered: true));
    }
    _scheduleEvaluate(urgent: true);
    // Immediate flush — same pattern as StatisticsService._recordPrestige.
    fireAndForget(save(), label: PersistenceLabels.achievementsSave);
  }

  void noteBackgrounded() {
    _backgroundedAt = _now();
  }

  void noteResumed() {
    final away = _backgroundedAt;
    _backgroundedAt = null;
    if (away == null || current.labGhostTriggered) return;
    if (_now().difference(away) >= AchievementThresholds.labGhostAway) {
      _commit(current.copyWith(labGhostTriggered: true), evaluateAfter: true);
    }
  }

  /// Advances the toast-probe achievement (cycles after unlock).
  /// Gate from UI / BLoC with `kDebugMode` — keep this service Flutter-free.
  void debugTriggerTestAchievement() {
    const definition = AchievementsCatalog.debugToastProbe;
    final key = definition.id.name;
    final existing = current.entries[key] ?? const AchievementEntryModel();
    var tier = existing.tierProgress;
    var unlockedAt = existing.unlockedAtEpochMs;
    if (tier >= definition.tierCount) {
      tier = 0;
      unlockedAt = null;
    }
    tier += 1;
    final justUnlocked = tier >= definition.tierCount;
    if (justUnlocked) {
      tier = definition.tierCount;
      unlockedAt = _now().millisecondsSinceEpoch;
    }

    final entries = Map<String, AchievementEntryModel>.of(current.entries);
    entries[key] = AchievementEntryModel(unlockedAtEpochMs: unlockedAt, tierProgress: tier);
    _commit(current.copyWith(entries: entries));
    _emitToast(
      AchievementToastEvent(
        id: definition.id,
        kind: justUnlocked ? AchievementToastKind.unlocked : AchievementToastKind.progress,
        tierProgress: tier,
        tierCount: definition.tierCount,
      ),
    );
  }

  void _emitToast(AchievementToastEvent event) {
    if (_disposed || _toastSubject.isClosed) return;
    _toastSubject.add(event);
  }

  // --- evaluate / persist ---

  void _scheduleEvaluate({bool urgent = false}) {
    if (!_loaded || _disposed) return;
    if (urgent) {
      _evalTimer?.cancel();
      _evalTimer = null;
      _evaluate();
      return;
    }
    if (_evalTimer != null) return;
    _evalTimer = Timer(const Duration(milliseconds: GameBalance.statisticsUiEmitThrottleMs), () {
      _evalTimer = null;
      _evaluate();
    });
  }

  void _evaluate() {
    if (!_loaded || _disposed) return;
    final tiers = AchievementEvaluator.evaluate(
      AchievementEvaluationInput(
        stats: _statisticsService.current,
        cells: _cellsService.currentCells,
        production: _cellsService.currentProduction,
        currentEps: _energyService.currentEPS,
        inventory: _storageService.currentInventory,
        prestige: _prestigeService.currentState,
        progress: current,
        longestSessionSeconds: _statisticsService.current.longestSessionSeconds,
        dedicatedApprenticeReady: _dedicatedApprenticeReady,
      ),
    );

    final nowMs = _now().millisecondsSinceEpoch;
    final entries = Map<String, AchievementEntryModel>.of(current.entries);
    final toastQueue = <AchievementToastEvent>[];
    var changed = false;

    for (final definition in AchievementsCatalog.all) {
      final desired = tiers[definition.id] ?? 0;
      final key = definition.id.name;
      final existing = entries[key] ?? const AchievementEntryModel();
      final previousTier = existing.tierProgress;
      var tierProgress = previousTier;
      var unlockedAt = existing.unlockedAtEpochMs;
      final wasUnlocked = unlockedAt != null;

      if (desired > tierProgress) {
        tierProgress = desired;
        changed = true;
      }
      if (tierProgress >= definition.tierCount && unlockedAt == null) {
        unlockedAt = nowMs;
        tierProgress = definition.tierCount;
        changed = true;
      }

      if (existing.tierProgress != tierProgress || existing.unlockedAtEpochMs != unlockedAt) {
        entries[key] = AchievementEntryModel(unlockedAtEpochMs: unlockedAt, tierProgress: tierProgress);
        changed = true;
      }

      final justUnlocked = !wasUnlocked && unlockedAt != null;
      if (justUnlocked) {
        toastQueue.add(
          AchievementToastEvent(
            id: definition.id,
            kind: AchievementToastKind.unlocked,
            tierProgress: tierProgress,
            tierCount: definition.tierCount,
          ),
        );
      } else if (definition.isProgressive && desired > previousTier) {
        toastQueue.add(
          AchievementToastEvent(
            id: definition.id,
            kind: AchievementToastKind.progress,
            tierProgress: tierProgress,
            tierCount: definition.tierCount,
          ),
        );
      }
    }

    if (!changed) return;
    _commit(current.copyWith(entries: entries));
    for (final toast in toastQueue) {
      _emitToast(toast);
    }
  }

  void _commit(
    AchievementsProgressModel next, {
    bool evaluateAfter = false,
    bool persist = true,
  }) {
    if (_disposed) return;
    if (next == current && !evaluateAfter) return;
    _progressSubject.add(next);
    if (persist) _scheduleSave();
    if (evaluateAfter) _scheduleEvaluate(urgent: true);
  }

  void _scheduleSave() {
    if (_saveTimer != null) return;
    _saveTimer = Timer(const Duration(milliseconds: GameBalance.energyAutoSaveDurationMs), () {
      _saveTimer = null;
      fireAndForget(save(), label: PersistenceLabels.achievementsAutosave);
    });
  }

  Future<void> save() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    if (!_loaded) return;
    await _repository.saveProgress(current);
  }

  @disposeMethod
  void dispose() {
    _disposed = true;
    _evalTimer?.cancel();
    _saveTimer?.cancel();
    _sessionTickTimer?.cancel();
    for (final sub in _subscriptions) {
      unawaited(sub.cancel());
    }
    _subscriptions.clear();
    fireAndForget(save(), label: PersistenceLabels.achievementsDispose);
    _progressSubject.close();
    _toastSubject.close();
  }
}
