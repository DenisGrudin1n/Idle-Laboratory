import 'package:idle_laboratory/core/constants/game_balance.dart';
import 'package:idle_laboratory/core/enums/cell_id.dart';
import 'package:idle_laboratory/core/enums/cell_name.dart';
import 'package:idle_laboratory/core/enums/cell_type.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_model/cell_model.dart';

/// Initial cell catalog (game rules). Used by [CellsService], not repositories.
abstract final class DefaultCells {
  DefaultCells._();

  static List<CellModel> create() => [
        _cell(CellId.basicEnergyCell, CellName.basicEnergyCell, isLocked: false),
        _cell(CellId.heatCell, CellName.heatCell),
        _cell(CellId.iceCell, CellName.iceCell),
        _cell(CellId.steamCell, CellName.steamCell),
        _cell(CellId.magneticCell, CellName.magneticCell),
        _cell(CellId.lightCell, CellName.lightCell),
        _cell(CellId.crystallineCell, CellName.crystallineCell),
        _cell(CellId.molecularCell, CellName.molecularCell),
        _cell(CellId.bacterialCell, CellName.bacterialCell),
        _cell(CellId.geneticCell, CellName.geneticCell),
        _cell(CellId.bloodCell, CellName.bloodCell),
        _cell(CellId.bioCell, CellName.bioCell),
        _cell(CellId.radiationCell, CellName.radiationCell),
        _cell(CellId.nuclearCell, CellName.nuclearCell),
        _cell(CellId.plasmaCell, CellName.plasmaCell),
        _cell(CellId.darkMatterCell, CellName.darkMatterCell),
      ];

  static CellModel _cell(CellId id, CellName name, {bool isLocked = true}) {
    const initialLevel = 1;
    final initialEPS = GameBalance.calculateLevelEPS(id.order, initialLevel);
    return CellModel(
      id: id.id,
      name: name,
      type: CellType.energy,
      level: initialLevel,
      isLocked: isLocked,
      energyPerSecond: initialEPS.format(),
    );
  }
}
