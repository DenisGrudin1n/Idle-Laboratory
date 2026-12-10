import 'dart:async';
import 'dart:developer' as developer;

import 'package:idle_laboratory/core/constants/game_balance.dart';
import 'package:idle_laboratory/core/constants/persistence_labels.dart';
import 'package:idle_laboratory/core/exceptions/game_exceptions.dart';
import 'package:idle_laboratory/core/utils/big_number.dart';
import 'package:idle_laboratory/features/home/data/repositories/prestige_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/prestige_state_model/prestige_state_model.dart';
import 'package:idle_laboratory/features/home/domain/services/energy_service.dart';
import 'package:idle_laboratory/features/home/domain/services/statistics_service.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

@lazySingleton
class PrestigeService {
  PrestigeService(this._energyService, this._prestigeRepository, this._statisticsService) {
    _initializeState();
  }

  final EnergyService _energyService;
  final PrestigeRepository _prestigeRepository;
  final StatisticsService _statisticsService;
  final BehaviorSubject<PrestigeStateModel> _prestigeStateSubject = BehaviorSubject<PrestigeStateModel>.seeded(
    PrestigeStateModel.initial(),
  );
  final PublishSubject<void> _runResetSubject = PublishSubject<void>();
  StreamSubscription<BigNumber>? _energySubscription;

  /// Optional awaited handlers for run-scoped services that cannot depend on this
  /// service directly (DI cycle). Registered by [CellsService] after construction.
  final List<Future<void> Function()> _runResetHandlers = [];

  /// Optional hooks for observers that already depend on this service (DI cycle).
  final List<void Function(BigNumber energyAtPrestige)> _prestigeHooks = [];

  Stream<PrestigeStateModel> get prestigeState$ => _prestigeStateSubject.stream;

  /// Fires after prestige or a full prestige reset; run-scoped services that
  /// cannot depend on [PrestigeService] directly (cycle) reset on it.
  Stream<void> get runReset$ => _runResetSubject.stream;
  PrestigeStateModel get currentState => _prestigeStateSubject.value;

  void registerRunResetHandler(Future<void> Function() handler) => _runResetHandlers.add(handler);

  void registerPrestigeHook(void Function(BigNumber energyAtPrestige) hook) => _prestigeHooks.add(hook);

  void _initializeState() => _loadState().then(_prestigeStateSubject.add).catchError((Object error, StackTrace stackTrace) {
        developer.log(
          'Prestige state load failed; using initial state',
          name: 'idle_laboratory',
          error: error,
          stackTrace: stackTrace,
        );
        _prestigeStateSubject.add(PrestigeStateModel.initial());
      });

  void start() {
    _energySubscription?.cancel();
    _energySubscription = _energyService.energy$.listen(_onEnergyChanged);
  }

  void _onEnergyChanged(BigNumber totalEnergy) {
    final state = currentState;
    final newMultiplier = GameBalance.calculatePrestigeMultiplier(totalEnergy, state.currentThreshold);
    final newIsUnlocked = newMultiplier >= GameBalance.prestigeMinimumGain;

    if (newMultiplier != state.currentMultiplier || newIsUnlocked != state.isUnlocked) {
      _prestigeStateSubject.add(state.copyWith(currentMultiplier: newMultiplier, isUnlocked: newIsUnlocked));
    }
  }

  Future<void> performPrestige() async {
    if (!currentState.isUnlocked) return;
    final currentEnergy = _energyService.currentEnergy;
    final oldState = currentState;
    final newState = oldState.copyWith(
      totalMultiplier: oldState.totalMultiplier + oldState.currentMultiplier,
      currentThreshold: currentEnergy,
      currentMultiplier: BigNumber.zero(),
      isUnlocked: false,
      prestigeCount: oldState.prestigeCount + 1,
    );
    _statisticsService.recordPrestige(
      energyAtPrestige: currentEnergy,
      newTotalMultiplier: newState.totalMultiplier,
    );
    for (final hook in _prestigeHooks) {
      hook(currentEnergy);
    }
    _prestigeStateSubject.add(newState);
    await _resetRun();
    await Future.wait([
      saveState(newState),
      _statisticsService.save(),
    ]);
  }

  BigNumber getEffectiveMultiplier() => currentState.totalMultiplier;

  Future<PrestigeStateModel> _loadState() async {
    final results = await Future.wait([
      _prestigeRepository.getTotalMultiplier(),
      _prestigeRepository.getCurrentThreshold(),
      _prestigeRepository.getPrestigeCount(),
    ]);

    final totalMultiplier = results[0] as BigNumber?;
    final threshold = results[1] as BigNumber?;
    final count = results[2] as int?;

    return totalMultiplier != null && threshold != null && count != null
        ? PrestigeStateModel(
            totalMultiplier: totalMultiplier,
            currentThreshold: threshold,
            currentMultiplier: BigNumber.zero(),
            isUnlocked: false,
            prestigeCount: count,
          )
        : PrestigeStateModel.initial();
  }

  Future<void> saveState([PrestigeStateModel? state]) => guardAsync(() async {
        final s = state ?? currentState;
        await _prestigeRepository.saveTotalMultiplier(s.totalMultiplier);
        await _prestigeRepository.saveCurrentThreshold(s.currentThreshold);
        await _prestigeRepository.savePrestigeCount(s.prestigeCount);
      });

  Future<void> reset() => guardAsync(() async {
        final initialState = PrestigeStateModel.initial();
        _prestigeStateSubject.add(initialState);
        await _resetRun();
        await Future.wait([
          saveState(initialState),
          _statisticsService.save(),
        ]);
      });

  Future<void> _resetRun() async {
    await _energyService.reset();
    _statisticsService.resetRun();
    if (_runResetHandlers.isNotEmpty) {
      await Future.wait(_runResetHandlers.map((handler) => handler()));
    }
    _runResetSubject.add(null);
  }

  @disposeMethod
  void dispose() {
    _energySubscription?.cancel();
    fireAndForget(saveState(), label: PersistenceLabels.prestigeDispose);
    _prestigeStateSubject.close();
    _runResetSubject.close();
  }
}
