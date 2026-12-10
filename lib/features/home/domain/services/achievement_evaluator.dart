import 'package:idle_laboratory/core/constants/achievement_thresholds.dart';
import 'package:idle_laboratory/core/constants/achievements_catalog.dart';
import 'package:idle_laboratory/core/constants/game_balance.dart';
import 'package:idle_laboratory/core/enums/achievement_id.dart';
import 'package:idle_laboratory/core/enums/cell_id.dart';
import 'package:idle_laboratory/core/enums/main_navigation_tab.dart';
import 'package:idle_laboratory/core/enums/research_material_id.dart';
import 'package:idle_laboratory/core/extensions/research_material_meta_ext.dart';
import 'package:idle_laboratory/core/utils/big_number.dart';
import 'package:idle_laboratory/features/home/domain/models/achievements_progress_model/achievements_progress_model.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_model/cell_model.dart';
import 'package:idle_laboratory/features/home/domain/models/cell_production_entry/cell_production_entry.dart';
import 'package:idle_laboratory/features/home/domain/models/prestige_state_model/prestige_state_model.dart';
import 'package:idle_laboratory/features/home/domain/models/statistics_model/statistics_model.dart';

/// Live + persisted inputs for a pure achievement evaluation pass.
class AchievementEvaluationInput {
  const AchievementEvaluationInput({
    required this.stats,
    required this.cells,
    required this.production,
    required this.currentEps,
    required this.inventory,
    required this.prestige,
    required this.progress,
    required this.longestSessionSeconds,
    this.dedicatedApprenticeReady = false,
  });

  final StatisticsModel stats;
  final List<CellModel> cells;
  final Map<String, CellProductionEntry> production;
  final BigNumber currentEps;
  final Map<ResearchMaterialId, int> inventory;
  final PrestigeStateModel prestige;
  final AchievementsProgressModel progress;
  final int longestSessionSeconds;
  final bool dedicatedApprenticeReady;
}

/// Pure achievement progress computation (easy to unit-test).
///
/// Returns desired tier progress per catalog id (`0..tierCount`). The service
/// only raises stored tiers / unlock timestamps; it never lowers them.
abstract final class AchievementEvaluator {
  AchievementEvaluator._();

  static Map<AchievementId, int> evaluate(AchievementEvaluationInput input) {
    final out = <AchievementId, int>{};
    for (final definition in AchievementsCatalog.all) {
      out[definition.id] = _tierFor(definition.id, definition.tierCount, input).clamp(0, definition.tierCount);
    }
    return out;
  }

  static int _tierFor(AchievementId id, int tierCount, AchievementEvaluationInput input) {
    final p = input.progress;
    final stats = input.stats;

    switch (id) {
      case AchievementId.apprenticeFirstSpark:
        return p.tutorialCompleted ? 1 : 0;
      case AchievementId.labHours:
        return _countTiersReached(stats.totalPlayTimeSeconds, AchievementThresholds.labHoursTiersSeconds);
      case AchievementId.stillBreathing:
        return p.launchDayKeys.length >= AchievementThresholds.stillBreathingLaunchDays ? 1 : 0;
      case AchievementId.nightShift:
        return p.nightShiftTriggered ? 1 : 0;
      case AchievementId.iKnowThisPlace:
        return p.tutorialReplayed ? 1 : 0;
      case AchievementId.sparkCollector:
        return _countBigTiersReached(stats.lifetimeEnergyGenerated, AchievementThresholds.sparkCollectorTiers);
      case AchievementId.riverOfEu:
        final peak = stats.peakEps > input.currentEps ? stats.peakEps : input.currentEps;
        return _countBigTiersReached(peak, AchievementThresholds.riverOfEuTiers);
      case AchievementId.emptyTheTank:
        return p.emptyTheTankTriggered ? 1 : 0;
      case AchievementId.powersOfTen:
        return p.scientificNotationEnabled ? 1 : 0;
      case AchievementId.sixteenChambers:
        return _unlockedCellCount(input.cells) >= CellId.values.length ? 1 : 0;
      case AchievementId.basicTraining:
        final level = _cellLevel(input.cells, CellId.basicEnergyCell);
        return _countTiersReached(level, AchievementThresholds.basicTrainingTiers);
      case AchievementId.boilingPoint:
        return _isUnlocked(input.cells, CellId.steamCell) ? 1 : 0;
      case AchievementId.livingCode:
        return _isUnlocked(input.cells, CellId.geneticCell) ? 1 : 0;
      case AchievementId.containmentBreach:
        return _isUnlocked(input.cells, CellId.radiationCell) ? 1 : 0;
      case AchievementId.intoTheDark:
        return _isUnlocked(input.cells, CellId.darkMatterCell) ? 1 : 0;
      case AchievementId.maxedOut:
        return _anyCellAtMax(input.cells) ? 1 : 0;
      case AchievementId.favoriteChild:
        return _hasFavoriteChild(input.cells) ? 1 : 0;
      case AchievementId.assemblyLine:
        return _countTiersReached(_unlockedCellCount(input.cells), AchievementThresholds.assemblyLineTiers);
      case AchievementId.overclocked:
        return _countTiersReached(_maxAcceleration(input), AchievementThresholds.overclockedTiers);
      case AchievementId.darkMatterFactory:
        final entry = input.production[CellId.darkMatterCell.id];
        final unlocked = _isUnlocked(input.cells, CellId.darkMatterCell);
        return unlocked && (entry?.accelerationLevel ?? 1) >= GameBalance.maxAccelerationLevel ? 1 : 0;
      case AchievementId.idleHands:
        return _maxMapValue(stats.lifetimeCellsProducedByType) >= AchievementThresholds.idleHandsAmount ? 1 : 0;
      case AchievementId.stockpile:
        return _maxStock(input) >= AchievementThresholds.stockpileAmount ? 1 : 0;
      case AchievementId.firstReaction:
        return stats.lifetimeCraftsCompleted >= 1 ? 1 : 0;
      case AchievementId.baseKit:
        return _baseMaterialsCraftedCount(stats) >= ResearchMaterialIdMeta.baseTierCount ? 1 : 0;
      case AchievementId.mergeAddict:
        return _countTiersReached(stats.lifetimeCraftsCompleted, AchievementThresholds.mergeAddictTiers);
      case AchievementId.payAsYouGo:
        return p.payAsYouGoTriggered ? 1 : 0;
      case AchievementId.coldFeet:
        return p.coldFeetTriggered ? 1 : 0;
      case AchievementId.elementalDiplomacy:
        final heat = (input.inventory[ResearchMaterialId.heatShard] ?? 0) > 0;
        final frost = (input.inventory[ResearchMaterialId.frostCrystal] ?? 0) > 0;
        return heat && frost ? 1 : 0;
      case AchievementId.firstFork:
        return p.hasCompletedMerge ? 1 : 0;
      case AchievementId.petriDishMarathon:
        final count = stats.lifetimeMaterialsCraftedByType[ResearchMaterialId.bacterialSample.name] ?? 0;
        return count >= AchievementThresholds.petriDishMarathonCount ? 1 : 0;
      case AchievementId.firstDrop:
        return p.firstDropTriggered ? 1 : 0;
      case AchievementId.heartOfTheDeep:
        return p.heartOfTheDeepTriggered ? 1 : 0;
      case AchievementId.theStone:
        final crafted = (stats.lifetimeMaterialsCraftedByType[ResearchMaterialId.bloodstoneOfDominion.name] ?? 0) > 0;
        final owned = (input.inventory[ResearchMaterialId.bloodstoneOfDominion] ?? 0) > 0;
        return crafted || owned ? 1 : 0;
      case AchievementId.treeClimber:
        final percent = _researchCompletionPercent(stats);
        return _countTiersReached(percent, AchievementThresholds.treeClimberTiersPercent);
      case AchievementId.hoarder:
        return _isHoarder(stats, input.inventory) ? 1 : 0;
      case AchievementId.wasteNot:
        return p.wasteNotTriggered ? 1 : 0;
      case AchievementId.speedrunReaction:
        return p.speedrunTriggered ? 1 : 0;
      case AchievementId.oneOfEverythingBase:
        final allBase = _baseMaterialsCraftedCount(stats) >= ResearchMaterialIdMeta.baseTierCount;
        return allBase && !p.hasCompletedMerge ? 1 : 0;
      case AchievementId.willingReset:
        return input.prestige.prestigeCount >= 1 ? 1 : 0;
      case AchievementId.secondChance:
        return _countTiersReached(input.prestige.prestigeCount, AchievementThresholds.secondChanceTiers);
      case AchievementId.multiplierMentality:
        return _countBigTiersReached(
          input.prestige.totalMultiplier,
          AchievementThresholds.multiplierMentalityTiers,
        );
      case AchievementId.bigSpenderBeforeTheFall:
        return stats.energyAtLastPrestige >= AchievementThresholds.bigSpenderRunEnergy ? 1 : 0;
      case AchievementId.quickLoop:
        return p.quickLoopTriggered ? 1 : 0;
      case AchievementId.efficientDestiny:
        return p.efficientDestinyTriggered ? 1 : 0;
      case AchievementId.bestRun:
        return p.bestRunTriggered ? 1 : 0;
      case AchievementId.dominion:
        return p.endingSequenceCompleted ? 1 : 0;
      case AchievementId.blueprintOfDominion:
        return p.openedBloodstoneBeforeOwned ? 1 : 0;
      case AchievementId.sidebarTourist:
        return p.visitedMainTabs.length >= MainNavigationTab.values.length ? 1 : 0;
      case AchievementId.fullLedger:
        return p.statisticsFullyScrolled ? 1 : 0;
      case AchievementId.oppositeElements:
        return p.firstMidTierMaterialId == ResearchMaterialId.thermalCore.name ? 1 : 0;
      case AchievementId.noShortcuts:
        return p.unlockedDarkMatterBeforeHalfResearch ? 1 : 0;
      case AchievementId.eyesElsewhere:
        return p.eyesElsewhereTriggered ? 1 : 0;
      case AchievementId.tenDistantPings:
        return p.tenDistantPingsTriggered ? 1 : 0;
      case AchievementId.precisionBulk:
        return p.precisionBulkTriggered ? 1 : 0;
      case AchievementId.labGhost:
        return p.labGhostTriggered ? 1 : 0;
      case AchievementId.dedicatedApprentice:
        final longest = input.longestSessionSeconds;
        final ready = input.dedicatedApprenticeReady;
        final need = AchievementThresholds.dedicatedApprenticeSession.inSeconds;
        return (ready || longest >= need) ? 1 : 0;
      case AchievementId.millionSparks:
        return stats.lifetimeCellsProduced >= AchievementThresholds.millionSparksCells ? 1 : 0;
      case AchievementId.reactionEconomy:
        return stats.lifetimeCraftEnergySpent >= AchievementThresholds.reactionEconomyCraftEnergy ? 1 : 0;
      case AchievementId.apexObsession:
        return p.bloodstoneDetailSessionCount >= AchievementThresholds.apexObsessionSessions ? 1 : 0;
      case AchievementId.debugToastProbe:
        // Driven only by [AchievementsService.debugTriggerTestAchievement].
        return 0;
    }
  }

  static int _countTiersReached(int value, List<int> tiers) {
    var count = 0;
    for (final tier in tiers) {
      if (value >= tier) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  static int _countBigTiersReached(BigNumber value, List<BigNumber> tiers) {
    var count = 0;
    for (final tier in tiers) {
      if (value >= tier) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  static int _unlockedCellCount(List<CellModel> cells) => cells.where((c) => !c.isLocked).length;

  static bool _isUnlocked(List<CellModel> cells, CellId id) {
    for (final cell in cells) {
      if (cell.id == id.id) return !cell.isLocked;
    }
    return false;
  }

  static int _cellLevel(List<CellModel> cells, CellId id) {
    for (final cell in cells) {
      if (cell.id == id.id) return cell.isLocked ? 0 : cell.level;
    }
    return 0;
  }

  static bool _anyCellAtMax(List<CellModel> cells) {
    for (final cell in cells) {
      if (!cell.isLocked && cell.level >= GameBalance.maxAllowedCellLevel) return true;
    }
    return false;
  }

  static bool _hasFavoriteChild(List<CellModel> cells) {
    final unlocked = cells.where((c) => !c.isLocked).toList(growable: false);
    if (unlocked.length < 2) return false;
    for (final candidate in unlocked) {
      final allOthersLower = unlocked.every(
        (other) =>
            other.id == candidate.id ||
            candidate.level >= other.level + AchievementThresholds.favoriteChildLevelGap,
      );
      if (allOthersLower) return true;
    }
    return false;
  }

  static int _maxAcceleration(AchievementEvaluationInput input) {
    var max = 0;
    for (final cell in input.cells) {
      if (cell.isLocked) continue;
      final level = input.production[cell.id]?.accelerationLevel ?? 1;
      if (level > max) max = level;
    }
    return max;
  }

  static BigNumber _maxMapValue(Map<String, BigNumber> map) {
    var max = BigNumber.zero();
    for (final value in map.values) {
      if (value > max) max = value;
    }
    return max;
  }

  static BigNumber _maxStock(AchievementEvaluationInput input) {
    var max = BigNumber.zero();
    for (final cell in input.cells) {
      if (cell.isLocked) continue;
      final amount = input.production[cell.id]?.amount ?? BigNumber.zero();
      if (amount > max) max = amount;
    }
    return max;
  }

  static int _baseMaterialsCraftedCount(StatisticsModel stats) {
    var count = 0;
    for (var i = 0; i < ResearchMaterialIdMeta.baseTierCount; i++) {
      final id = ResearchMaterialId.values[i];
      if ((stats.lifetimeMaterialsCraftedByType[id.name] ?? 0) > 0) count++;
    }
    return count;
  }

  static int _researchCompletionPercent(StatisticsModel stats) {
    final discovered = stats.researchMaterialsDiscovered;
    final total = stats.researchMaterialsTotal;
    if (total <= 0) return 0;
    return ((discovered * 100) / total).floor();
  }

  static bool _isHoarder(StatisticsModel stats, Map<ResearchMaterialId, int> inventory) {
    var any = false;
    for (final material in ResearchMaterialId.values) {
      final crafted = stats.lifetimeMaterialsCraftedByType[material.name] ?? 0;
      if (crafted <= 0) continue;
      any = true;
      if ((inventory[material] ?? 0) < 1) return false;
    }
    return any;
  }

  /// Research completion percent used by missable checks outside evaluate.
  static int researchCompletionPercent(StatisticsModel stats) => _researchCompletionPercent(stats);
}

