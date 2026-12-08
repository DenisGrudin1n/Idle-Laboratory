part of 'cells_bloc.dart';

@freezed
class CellsEvent with _$CellsEvent {
  const factory CellsEvent.cellsChanged(List<CellModel> cells) = _CellsChanged;
  const factory CellsEvent.cellEnergiesChanged(Map<String, BigNumber> cellEnergies) = _CellEnergiesChanged;
  const factory CellsEvent.productionChanged(Map<String, CellProductionEntry> productionByCellId) = _ProductionChanged;
  const factory CellsEvent.selectCell(String cellId) = _SelectCell;
  const factory CellsEvent.accelerateProduction(String cellId) = _AccelerateProduction;
  const factory CellsEvent.accelerateProductionMax(String cellId) = _AccelerateProductionMax;
  const factory CellsEvent.start() = _Start;
  const factory CellsEvent.setWatching({required bool watching}) = _SetWatching;
  /// One-shot production map sync for pickers while hot watching is off.
  const factory CellsEvent.syncProductionSnapshot() = _SyncProductionSnapshot;
}
