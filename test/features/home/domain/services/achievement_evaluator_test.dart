import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/constants/achievement_thresholds.dart';
import 'package:idle_laboratory/core/constants/default_cells.dart';
import 'package:idle_laboratory/core/constants/game_balance.dart';
import 'package:idle_laboratory/core/enums/achievement_id.dart';
import 'package:idle_laboratory/core/enums/cell_id.dart';
import 'package:idle_laboratory/core/enums/main_navigation_tab.dart';
import 'package:idle_laboratory/core/enums/research_material_id.dart';
import 'package:idle_laboratory/core/utils/big_number.dart';
import 'package:idle_laboratory/features/home/domain/models/achievements_progress_model/achievements_progress_model.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_model/cell_model.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_production_entry/cell_production_entry.dart';
import 'package:idle_laboratory/features/home/domain/models/prestige_state_model/prestige_state_model.dart';
import 'package:idle_laboratory/features/home/domain/models/statistics_model/statistics_model.dart';
import 'package:idle_laboratory/features/home/domain/services/achievement_evaluator.dart';

AchievementEvaluationInput _input({
  StatisticsModel? stats,
  List<CellModel>? cells,
  Map<String, CellProductionEntry>? production,
  BigNumber? currentEps,
  Map<ResearchMaterialId, int>? inventory,
  PrestigeStateModel? prestige,
  AchievementsProgressModel? progress,
  int longestSessionSeconds = 0,
  bool dedicatedApprenticeReady = false,
}) {
  return AchievementEvaluationInput(
    stats: stats ?? StatisticsModel.initial(),
    cells: cells ?? DefaultCells.create(),
    production: production ?? const {},
    currentEps: currentEps ?? BigNumber.zero(),
    inventory: inventory ?? const {},
    prestige: prestige ?? PrestigeStateModel.initial(),
    progress: progress ?? AchievementsProgressModel.initial(),
    longestSessionSeconds: longestSessionSeconds,
    dedicatedApprenticeReady: dedicatedApprenticeReady,
  );
}

int _tier(Map<AchievementId, int> result, AchievementId id) => result[id] ?? 0;

void main() {
  group('AchievementEvaluator', () {
    test('apprenticeFirstSpark unlocks when tutorialCompleted flag is set', () {
      final locked = AchievementEvaluator.evaluate(_input());
      expect(_tier(locked, AchievementId.apprenticeFirstSpark), 0);

      final unlocked = AchievementEvaluator.evaluate(
        _input(progress: const AchievementsProgressModel(tutorialCompleted: true)),
      );
      expect(_tier(unlocked, AchievementId.apprenticeFirstSpark), 1);
    });

    test('labHours progressive tiers follow playtime thresholds', () {
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(stats: StatisticsModel.initial().copyWith(totalPlayTimeSeconds: 3599)),
          ),
          AchievementId.labHours,
        ),
        0,
      );
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(stats: StatisticsModel.initial().copyWith(totalPlayTimeSeconds: 3600)),
          ),
          AchievementId.labHours,
        ),
        1,
      );
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(stats: StatisticsModel.initial().copyWith(totalPlayTimeSeconds: 180000)),
          ),
          AchievementId.labHours,
        ),
        3,
      );
    });

    test('stillBreathing requires distinct launch days', () {
      final days = List.generate(AchievementThresholds.stillBreathingLaunchDays, (i) => '2026-01-0${i + 1}');
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(progress: AchievementsProgressModel(launchDayKeys: days)),
          ),
          AchievementId.stillBreathing,
        ),
        1,
      );
    });

    test('sparkCollector and riverOfEu climb BigNumber tiers', () {
      final spark = AchievementEvaluator.evaluate(
        _input(stats: StatisticsModel.initial().copyWith(lifetimeEnergyGenerated: BigNumber(1, 12))),
      );
      expect(_tier(spark, AchievementId.sparkCollector), 2);

      final river = AchievementEvaluator.evaluate(
        _input(currentEps: BigNumber(1, 6)),
      );
      expect(_tier(river, AchievementId.riverOfEu), 2);

      final peak = AchievementEvaluator.evaluate(
        _input(
          currentEps: BigNumber(1, 0),
          stats: StatisticsModel.initial().copyWith(peakEps: BigNumber(1, 18)),
        ),
      );
      expect(_tier(peak, AchievementId.riverOfEu), 4);
    });

    test('cell unlock milestones', () {
      final cells = DefaultCells.create().map((cell) {
        if (cell.id == CellId.steamCell.id ||
            cell.id == CellId.geneticCell.id ||
            cell.id == CellId.radiationCell.id ||
            cell.id == CellId.darkMatterCell.id) {
          return cell.copyWith(isLocked: false);
        }
        return cell;
      }).toList();

      final result = AchievementEvaluator.evaluate(_input(cells: cells));
      expect(_tier(result, AchievementId.boilingPoint), 1);
      expect(_tier(result, AchievementId.livingCode), 1);
      expect(_tier(result, AchievementId.containmentBreach), 1);
      expect(_tier(result, AchievementId.intoTheDark), 1);
      expect(_tier(result, AchievementId.sixteenChambers), 0);
    });

    test('sixteenChambers when every cell is unlocked', () {
      final cells = DefaultCells.create().map((c) => c.copyWith(isLocked: false)).toList();
      expect(
        _tier(AchievementEvaluator.evaluate(_input(cells: cells)), AchievementId.sixteenChambers),
        1,
      );
    });

    test('basicTraining and maxedOut use cell levels', () {
      final cells = DefaultCells.create().map((cell) {
        if (cell.id == CellId.basicEnergyCell.id) {
          return cell.copyWith(isLocked: false, level: 50);
        }
        return cell;
      }).toList();
      expect(
        _tier(AchievementEvaluator.evaluate(_input(cells: cells)), AchievementId.basicTraining),
        2,
      );

      final maxed = DefaultCells.create().map((cell) {
        if (cell.id == CellId.heatCell.id) {
          return cell.copyWith(isLocked: false, level: GameBalance.maxAllowedCellLevel);
        }
        return cell.copyWith(isLocked: false);
      }).toList();
      expect(
        _tier(AchievementEvaluator.evaluate(_input(cells: maxed)), AchievementId.maxedOut),
        1,
      );
    });

    test('favoriteChild requires a 20-level gap over every other unlocked cell', () {
      final cells = DefaultCells.create().map((cell) {
        if (cell.id == CellId.basicEnergyCell.id) {
          return cell.copyWith(isLocked: false, level: 40);
        }
        if (cell.id == CellId.heatCell.id) {
          return cell.copyWith(isLocked: false, level: 20);
        }
        return cell;
      }).toList();
      expect(
        _tier(AchievementEvaluator.evaluate(_input(cells: cells)), AchievementId.favoriteChild),
        1,
      );

      final close = DefaultCells.create().map((cell) {
        if (cell.id == CellId.basicEnergyCell.id) {
          return cell.copyWith(isLocked: false, level: 30);
        }
        if (cell.id == CellId.heatCell.id) {
          return cell.copyWith(isLocked: false, level: 15);
        }
        return cell;
      }).toList();
      expect(
        _tier(AchievementEvaluator.evaluate(_input(cells: close)), AchievementId.favoriteChild),
        0,
      );
    });

    test('assemblyLine and overclocked progressive production tiers', () {
      final unlocked = DefaultCells.create().take(8).map((c) => c.copyWith(isLocked: false)).toList()
        ..addAll(DefaultCells.create().skip(8));
      expect(
        _tier(AchievementEvaluator.evaluate(_input(cells: unlocked)), AchievementId.assemblyLine),
        2,
      );

      final production = {
        CellId.basicEnergyCell.id: CellProductionEntry(
          cellId: CellId.basicEnergyCell.id,
          amount: BigNumber.zero(),
          accelerationLevel: 50,
        ),
      };
      final cells = DefaultCells.create()
          .map((c) => c.id == CellId.basicEnergyCell.id ? c.copyWith(isLocked: false) : c)
          .toList();
      expect(
        _tier(
          AchievementEvaluator.evaluate(_input(cells: cells, production: production)),
          AchievementId.overclocked,
        ),
        2,
      );
    });

    test('darkMatterFactory requires max dark matter acceleration', () {
      final cells = DefaultCells.create()
          .map((c) => c.id == CellId.darkMatterCell.id ? c.copyWith(isLocked: false) : c)
          .toList();
      final production = {
        CellId.darkMatterCell.id: CellProductionEntry(
          cellId: CellId.darkMatterCell.id,
          amount: BigNumber.zero(),
          accelerationLevel: GameBalance.maxAccelerationLevel,
        ),
      };
      expect(
        _tier(
          AchievementEvaluator.evaluate(_input(cells: cells, production: production)),
          AchievementId.darkMatterFactory,
        ),
        1,
      );
    });

    test('crafting catalog milestones', () {
      final byType = {
        for (var i = 0; i < 16; i++) ResearchMaterialId.values[i].name: 1,
        ResearchMaterialId.bacterialSample.name: 25,
        ResearchMaterialId.bloodstoneOfDominion.name: 1,
      };
      final stats = StatisticsModel.initial().copyWith(
        lifetimeCraftsCompleted: 100,
        lifetimeMaterialsCraftedByType: byType,
      );
      final result = AchievementEvaluator.evaluate(
        _input(
          stats: stats,
          progress: const AchievementsProgressModel(hasCompletedMerge: true),
          inventory: {ResearchMaterialId.heatShard: 1, ResearchMaterialId.frostCrystal: 1},
        ),
      );
      expect(_tier(result, AchievementId.firstReaction), 1);
      expect(_tier(result, AchievementId.baseKit), 1);
      expect(_tier(result, AchievementId.mergeAddict), 2);
      expect(_tier(result, AchievementId.elementalDiplomacy), 1);
      expect(_tier(result, AchievementId.firstFork), 1);
      expect(_tier(result, AchievementId.petriDishMarathon), 1);
      expect(_tier(result, AchievementId.theStone), 1);
      expect(_tier(result, AchievementId.treeClimber), greaterThanOrEqualTo(1));
    });

    test('oneOfEverythingBase requires all base crafts before any merge', () {
      final byType = {for (var i = 0; i < 16; i++) ResearchMaterialId.values[i].name: 1};
      final ok = AchievementEvaluator.evaluate(
        _input(stats: StatisticsModel.initial().copyWith(lifetimeMaterialsCraftedByType: byType)),
      );
      expect(_tier(ok, AchievementId.oneOfEverythingBase), 1);

      final missed = AchievementEvaluator.evaluate(
        _input(
          stats: StatisticsModel.initial().copyWith(lifetimeMaterialsCraftedByType: byType),
          progress: const AchievementsProgressModel(hasCompletedMerge: true),
        ),
      );
      expect(_tier(missed, AchievementId.oneOfEverythingBase), 0);
    });

    test('oppositeElements unlocks only when first mid-tier is Thermal Core', () {
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(
              progress: AchievementsProgressModel(
                firstMidTierMaterialId: ResearchMaterialId.thermalCore.name,
              ),
            ),
          ),
          AchievementId.oppositeElements,
        ),
        1,
      );
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(
              progress: AchievementsProgressModel(
                firstMidTierMaterialId: ResearchMaterialId.phaseCrystal.name,
              ),
            ),
          ),
          AchievementId.oppositeElements,
        ),
        0,
      );
    });

    test('prestige milestones', () {
      final result = AchievementEvaluator.evaluate(
        _input(
          prestige: PrestigeStateModel.initial().copyWith(
            prestigeCount: 25,
            totalMultiplier: BigNumber(1, 1),
          ),
          stats: StatisticsModel.initial().copyWith(energyAtLastPrestige: BigNumber(1, 12)),
          progress: const AchievementsProgressModel(
            quickLoopTriggered: true,
            bestRunTriggered: true,
            efficientDestinyTriggered: true,
          ),
        ),
      );
      expect(_tier(result, AchievementId.willingReset), 1);
      expect(_tier(result, AchievementId.secondChance), 2);
      expect(_tier(result, AchievementId.multiplierMentality), 2);
      expect(_tier(result, AchievementId.bigSpenderBeforeTheFall), 1);
      expect(_tier(result, AchievementId.quickLoop), 1);
      expect(_tier(result, AchievementId.bestRun), 1);
      expect(_tier(result, AchievementId.efficientDestiny), 1);
    });

    test('sidebarTourist needs every main tab visited', () {
      final tabs = MainNavigationTab.values.map((t) => t.name).toList();
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(progress: AchievementsProgressModel(visitedMainTabs: tabs)),
          ),
          AchievementId.sidebarTourist,
        ),
        1,
      );
    });

    test('hoarder requires at least one of every discovered material in storage', () {
      final stats = StatisticsModel.initial().copyWith(
        lifetimeMaterialsCraftedByType: {
          ResearchMaterialId.energyCore.name: 3,
          ResearchMaterialId.heatShard.name: 1,
        },
      );
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(
              stats: stats,
              inventory: {
                ResearchMaterialId.energyCore: 1,
                ResearchMaterialId.heatShard: 1,
              },
            ),
          ),
          AchievementId.hoarder,
        ),
        1,
      );
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(
              stats: stats,
              inventory: {ResearchMaterialId.energyCore: 1},
            ),
          ),
          AchievementId.hoarder,
        ),
        0,
      );
    });

    test('dedicatedApprentice uses longest session or live ready flag', () {
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(longestSessionSeconds: AchievementThresholds.dedicatedApprenticeSession.inSeconds),
          ),
          AchievementId.dedicatedApprentice,
        ),
        1,
      );
      expect(
        _tier(
          AchievementEvaluator.evaluate(_input(dedicatedApprenticeReady: true)),
          AchievementId.dedicatedApprentice,
        ),
        1,
      );
    });

    test('apexObsession counts bloodstone detail sessions', () {
      expect(
        _tier(
          AchievementEvaluator.evaluate(
            _input(
              progress: const AchievementsProgressModel(
                bloodstoneDetailSessionCount: AchievementThresholds.apexObsessionSessions,
              ),
            ),
          ),
          AchievementId.apexObsession,
        ),
        1,
      );
    });

    test('event flags map to unlocks', () {
      final result = AchievementEvaluator.evaluate(
        _input(
          progress: const AchievementsProgressModel(
            nightShiftTriggered: true,
            tutorialReplayed: true,
            emptyTheTankTriggered: true,
            scientificNotationEnabled: true,
            payAsYouGoTriggered: true,
            coldFeetTriggered: true,
            wasteNotTriggered: true,
            speedrunTriggered: true,
            eyesElsewhereTriggered: true,
            tenDistantPingsTriggered: true,
            precisionBulkTriggered: true,
            labGhostTriggered: true,
            statisticsFullyScrolled: true,
            openedBloodstoneBeforeOwned: true,
            endingSequenceCompleted: true,
            unlockedDarkMatterBeforeHalfResearch: true,
            firstDropTriggered: true,
            heartOfTheDeepTriggered: true,
          ),
        ),
      );

      expect(_tier(result, AchievementId.nightShift), 1);
      expect(_tier(result, AchievementId.iKnowThisPlace), 1);
      expect(_tier(result, AchievementId.emptyTheTank), 1);
      expect(_tier(result, AchievementId.powersOfTen), 1);
      expect(_tier(result, AchievementId.payAsYouGo), 1);
      expect(_tier(result, AchievementId.coldFeet), 1);
      expect(_tier(result, AchievementId.wasteNot), 1);
      expect(_tier(result, AchievementId.speedrunReaction), 1);
      expect(_tier(result, AchievementId.eyesElsewhere), 1);
      expect(_tier(result, AchievementId.tenDistantPings), 1);
      expect(_tier(result, AchievementId.precisionBulk), 1);
      expect(_tier(result, AchievementId.labGhost), 1);
      expect(_tier(result, AchievementId.fullLedger), 1);
      expect(_tier(result, AchievementId.blueprintOfDominion), 1);
      expect(_tier(result, AchievementId.dominion), 1);
      expect(_tier(result, AchievementId.noShortcuts), 1);
      expect(_tier(result, AchievementId.firstDrop), 1);
      expect(_tier(result, AchievementId.heartOfTheDeep), 1);
    });

    test('idleHands stockpile millionSparks reactionEconomy use large thresholds', () {
      final stats = StatisticsModel.initial().copyWith(
        lifetimeCellsProducedByType: {CellId.basicEnergyCell.id: BigNumber(1, 6)},
        lifetimeCellsProduced: BigNumber(1, 9),
        lifetimeCraftEnergySpent: BigNumber(1, 9),
      );
      final cells = DefaultCells.create()
          .map((c) => c.id == CellId.basicEnergyCell.id ? c.copyWith(isLocked: false) : c)
          .toList();
      final production = {
        CellId.basicEnergyCell.id: CellProductionEntry(
          cellId: CellId.basicEnergyCell.id,
          amount: BigNumber(1, 5),
        ),
      };
      final result = AchievementEvaluator.evaluate(
        _input(stats: stats, cells: cells, production: production),
      );
      expect(_tier(result, AchievementId.idleHands), 1);
      expect(_tier(result, AchievementId.stockpile), 1);
      expect(_tier(result, AchievementId.millionSparks), 1);
      expect(_tier(result, AchievementId.reactionEconomy), 1);
    });
  });
}
