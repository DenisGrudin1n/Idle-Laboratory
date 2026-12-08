import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/core/constants/game_balance.dart';
import 'package:idle_laboratory/core/utils/big_number.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_model/cell_model.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_production_entry/cell_production_entry.dart';
import 'package:idle_laboratory/features/home/domain/services/cells_service.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

part 'cells_event.dart';
part 'cells_state.dart';
part 'cells_bloc.freezed.dart';

@injectable
class CellsBloc extends SafeBloc<CellsEvent, CellsState> {
  CellsBloc(this._cellsService) : super(const CellsState()) {
    on<_CellsChanged>(_onCellsChanged);
    on<_CellEnergiesChanged>(_onCellEnergiesChanged);
    on<_ProductionChanged>(_onProductionChanged);
    on<_SelectCell>(_onSelectCell);
    on<_AccelerateProduction>(_onAccelerateProduction);
    on<_AccelerateProductionMax>(_onAccelerateProductionMax);
    on<_Start>(_onStart);
    on<_SetWatching>(_onSetWatching);
    on<_SyncProductionSnapshot>(_onSyncProductionSnapshot);
    _subscribeCatalog();
  }

  final CellsService _cellsService;

  StreamSubscription<List<CellModel>>? _cellsSubscription;
  final List<StreamSubscription<Object?>> _hotSubscriptions = [];

  bool _watching = false;

  /// Coalesce hot service ticks before mirroring into BLoC state (service `.current` stays live).
  static const _hotUiThrottle = GameBalance.streamDistinctThrottle;

  /// Catalog / unlock changes stay always-on (thin UI consumers may still need unlock list).
  void _subscribeCatalog() {
    _cellsSubscription = _cellsService.cells$.listen((cells) => add(CellsEvent.cellsChanged(cells)));
  }

  Future<void> _onSetWatching(_SetWatching event, Emitter<CellsState> emit) async {
    if (event.watching) {
      if (_watching) return;
      _watching = true;
      emit(
        state.copyWith(
          cellEnergies: _cellsService.currentCellEnergies,
          productionByCellId: _cellsService.currentProduction,
        ),
      );
      _subscribeHot();
      return;
    }
    if (!_watching) return;
    _watching = false;
    await _unsubscribeHot();
  }

  void _subscribeHot() {
    _hotSubscriptions.addAll([
      _cellsService.cellEnergies$
          .throttleTime(_hotUiThrottle, trailing: true)
          .listen((cellEnergies) => add(CellsEvent.cellEnergiesChanged(cellEnergies))),
      _cellsService.production$
          .throttleTime(_hotUiThrottle, trailing: true)
          .listen((production) => add(CellsEvent.productionChanged(production))),
    ]);
  }

  Future<void> _unsubscribeHot() async {
    final detached = List.of(_hotSubscriptions);
    _hotSubscriptions.clear();
    await Future.wait(detached.map((sub) => sub.cancel()));
  }

  void _onCellsChanged(_CellsChanged event, Emitter<CellsState> emit) => emit(
        state.copyWith(
          cells: event.cells,
          selectedCellId: state.selectedCellId ?? (event.cells.isNotEmpty ? event.cells.first.id : null),
        ),
      );

  void _onCellEnergiesChanged(_CellEnergiesChanged event, Emitter<CellsState> emit) {
    if (!_watching) return;
    emit(state.copyWith(cellEnergies: event.cellEnergies));
  }

  void _onProductionChanged(_ProductionChanged event, Emitter<CellsState> emit) {
    if (!_watching) return;
    emit(state.copyWith(productionByCellId: event.productionByCellId));
  }

  void _onSelectCell(_SelectCell event, Emitter<CellsState> emit) => emit(state.copyWith(selectedCellId: event.cellId));

  void _onAccelerateProduction(_AccelerateProduction event, Emitter<CellsState> emit) =>
      _cellsService.accelerateProduction(event.cellId);

  void _onAccelerateProductionMax(_AccelerateProductionMax event, Emitter<CellsState> emit) =>
      _cellsService.accelerateProductionMax(event.cellId);

  void _onStart(_Start event, Emitter<CellsState> emit) => _cellsService.start();

  void _onSyncProductionSnapshot(_SyncProductionSnapshot event, Emitter<CellsState> emit) =>
      emit(state.copyWith(productionByCellId: _cellsService.currentProduction));

  double getFillLevel(String? cellId) => cellId == null ? 0.0 : _cellsService.getFillLevel(cellId);

  @override
  Future<void> close() async {
    await _cellsSubscription?.cancel();
    await _unsubscribeHot();
    return super.close();
  }
}
