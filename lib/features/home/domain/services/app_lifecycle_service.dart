import 'package:idle_laboratory/core/constants/persistence_labels.dart';
import 'package:idle_laboratory/core/exceptions/game_exceptions.dart';
import 'package:idle_laboratory/features/home/domain/services/achievements_service.dart';
import 'package:idle_laboratory/features/home/domain/services/audio_service.dart';
import 'package:idle_laboratory/features/home/domain/services/cells_service.dart';
import 'package:idle_laboratory/features/home/domain/services/energy_service.dart';
import 'package:idle_laboratory/features/home/domain/services/prestige_service.dart';
import 'package:idle_laboratory/features/home/domain/services/statistics_service.dart';
import 'package:idle_laboratory/features/home/domain/services/storage_service.dart';
import 'package:injectable/injectable.dart';

/// Flutter-free lifecycle coordinator: flush / playtime policy only.
/// Binding observation lives in `lib/app/app_lifecycle_observer.dart`.
@lazySingleton
class AppLifecycleService {
  AppLifecycleService(
    this._energyService,
    this._cellsService,
    this._prestigeService,
    this._statisticsService,
    this._storageService,
    this._achievementsService,
    this._audioService,
  ) {
    fireAndForget(_statisticsService.start(), label: PersistenceLabels.statisticsSessionStart);
  }

  final EnergyService _energyService;
  final CellsService _cellsService;
  final PrestigeService _prestigeService;
  final StatisticsService _statisticsService;
  final StorageService _storageService;
  final AchievementsService _achievementsService;
  final AudioService _audioService;

  /// Process still alive (minimized / covered) — persist, keep playtime segment.
  void handlePausedOrHidden() {
    _achievementsService.noteBackgrounded();
    fireAndForget(_audioService.handlePausedOrHidden(), label: PersistenceLabels.audioPause);
    fireAndForget(_saveAll(), label: PersistenceLabels.lifecycleFlush);
  }

  void handleResumed() {
    _achievementsService.noteResumed();
    _statisticsService.syncPlaytimeClock();
    fireAndForget(_audioService.handleResumed(), label: PersistenceLabels.audioResume);
  }

  /// Process ending — stop playtime segment and flush.
  void handleDetached() {
    _statisticsService.pausePlaytime();
    fireAndForget(_audioService.handlePausedOrHidden(), label: PersistenceLabels.audioPause);
    fireAndForget(_saveAll(), label: PersistenceLabels.lifecycleFlush);
  }

  /// Awaitable flush before a deliberate quit (Settings → Exit).
  Future<void> prepareForExit() async {
    _statisticsService.pausePlaytime();
    await _audioService.handlePausedOrHidden();
    await _saveAll();
  }

  Future<void> _saveAll() async {
    await Future.wait([
      _energyService.saveEnergy(),
      _cellsService.saveCells(),
      _cellsService.saveProduction(),
      _storageService.saveInventory(),
      _prestigeService.saveState(),
      _statisticsService.save(),
      _achievementsService.save(),
    ]);
  }

  @disposeMethod
  void dispose() {
    _statisticsService.pausePlaytime();
    fireAndForget(_saveAll(), label: PersistenceLabels.lifecycleFlush);
  }
}
