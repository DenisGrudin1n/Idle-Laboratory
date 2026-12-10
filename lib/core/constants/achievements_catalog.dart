import 'package:flutter/foundation.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:idle_laboratory/core/enums/achievement_id.dart';

/// Static achievement definitions. Numeric unlock thresholds live in
/// [AchievementThresholds] (balance placeholders until the Roadmap §4 pass).
///
/// [estimatedGlobalUnlockPercent] is a curated rarity estimate (Steam-like display)
/// until platform analytics / Game Center / Play Games can replace it.
///
/// Icons use [HugeIcons] (`List<List<dynamic>>` path data for [HugeIcon]).
class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.icon,
    required this.estimatedGlobalUnlockPercent,
    this.tierCount = 1,
    this.isDebug = false,
  });

  final AchievementId id;

  /// Hugeicons stroke-rounded glyph (pass to [HugeIcon.icon]).
  final List<List<dynamic>> icon;

  /// 0–100, shown with one decimal place in the UI.
  final double estimatedGlobalUnlockPercent;

  /// Progressive achievements use multiple tiers (Steam progress bar).
  final int tierCount;

  /// When true, only included in [all] under `kDebugMode`.
  final bool isDebug;

  bool get isProgressive => tierCount > 1;
}

abstract final class AchievementsCatalog {
  AchievementsCatalog._();

  static const List<AchievementDefinition> _release = [
    // Onboarding & habit
    AchievementDefinition(
      id: AchievementId.apprenticeFirstSpark,
      icon: HugeIcons.strokeRoundedStudent,
      estimatedGlobalUnlockPercent: 78.4,
    ),
    AchievementDefinition(
      id: AchievementId.labHours,
      icon: HugeIcons.strokeRoundedHourglass,
      estimatedGlobalUnlockPercent: 41.2,
      tierCount: 3,
    ),
    AchievementDefinition(
      id: AchievementId.stillBreathing,
      icon: HugeIcons.strokeRoundedCalendar01,
      estimatedGlobalUnlockPercent: 36.8,
    ),
    AchievementDefinition(
      id: AchievementId.nightShift,
      icon: HugeIcons.strokeRoundedMoon,
      estimatedGlobalUnlockPercent: 22.5,
    ),
    AchievementDefinition(
      id: AchievementId.iKnowThisPlace,
      icon: HugeIcons.strokeRoundedArrowReloadHorizontal,
      estimatedGlobalUnlockPercent: 18.1,
    ),

    // Energy & EPS
    AchievementDefinition(
      id: AchievementId.sparkCollector,
      icon: HugeIcons.strokeRoundedEnergy,
      estimatedGlobalUnlockPercent: 55,
      tierCount: 4,
    ),
    AchievementDefinition(
      id: AchievementId.riverOfEu,
      icon: HugeIcons.strokeRoundedBolt,
      estimatedGlobalUnlockPercent: 48.6,
      tierCount: 4,
    ),
    AchievementDefinition(
      id: AchievementId.emptyTheTank,
      icon: HugeIcons.strokeRoundedFire03,
      estimatedGlobalUnlockPercent: 27.3,
    ),
    AchievementDefinition(
      id: AchievementId.powersOfTen,
      icon: HugeIcons.strokeRoundedAbsolute,
      estimatedGlobalUnlockPercent: 44.9,
    ),

    // Cells
    AchievementDefinition(
      id: AchievementId.sixteenChambers,
      icon: HugeIcons.strokeRoundedPackage,
      estimatedGlobalUnlockPercent: 19.7,
    ),
    AchievementDefinition(
      id: AchievementId.basicTraining,
      icon: HugeIcons.strokeRoundedSchool,
      estimatedGlobalUnlockPercent: 52.1,
      tierCount: 3,
    ),
    AchievementDefinition(
      id: AchievementId.boilingPoint,
      icon: HugeIcons.strokeRoundedCloud,
      estimatedGlobalUnlockPercent: 61.4,
    ),
    AchievementDefinition(
      id: AchievementId.livingCode,
      icon: HugeIcons.strokeRoundedAiDna,
      estimatedGlobalUnlockPercent: 38.2,
    ),
    AchievementDefinition(
      id: AchievementId.containmentBreach,
      icon: HugeIcons.strokeRoundedRadiation,
      estimatedGlobalUnlockPercent: 29.6,
    ),
    AchievementDefinition(
      id: AchievementId.intoTheDark,
      icon: HugeIcons.strokeRoundedAtomicPower,
      estimatedGlobalUnlockPercent: 16.8,
    ),
    AchievementDefinition(
      id: AchievementId.maxedOut,
      icon: HugeIcons.strokeRoundedAward01,
      estimatedGlobalUnlockPercent: 24,
    ),
    AchievementDefinition(
      id: AchievementId.favoriteChild,
      icon: HugeIcons.strokeRoundedStar,
      estimatedGlobalUnlockPercent: 21.4,
    ),

    // Production
    AchievementDefinition(
      id: AchievementId.assemblyLine,
      icon: HugeIcons.strokeRoundedFactory01,
      estimatedGlobalUnlockPercent: 57.5,
      tierCount: 3,
    ),
    AchievementDefinition(
      id: AchievementId.overclocked,
      icon: HugeIcons.strokeRoundedAcceleration,
      estimatedGlobalUnlockPercent: 33.9,
      tierCount: 3,
    ),
    AchievementDefinition(
      id: AchievementId.darkMatterFactory,
      icon: HugeIcons.strokeRoundedAiSparkles,
      estimatedGlobalUnlockPercent: 9.4,
    ),
    AchievementDefinition(
      id: AchievementId.idleHands,
      icon: HugeIcons.strokeRoundedHand,
      estimatedGlobalUnlockPercent: 40.1,
    ),
    AchievementDefinition(
      id: AchievementId.stockpile,
      icon: HugeIcons.strokeRoundedWarehouse,
      estimatedGlobalUnlockPercent: 35.7,
    ),

    // Crafting & research
    AchievementDefinition(
      id: AchievementId.firstReaction,
      icon: HugeIcons.strokeRoundedFlaskConical,
      estimatedGlobalUnlockPercent: 72.8,
    ),
    AchievementDefinition(
      id: AchievementId.baseKit,
      icon: HugeIcons.strokeRoundedTestTube,
      estimatedGlobalUnlockPercent: 28.5,
    ),
    AchievementDefinition(
      id: AchievementId.mergeAddict,
      icon: HugeIcons.strokeRoundedGitMerge,
      estimatedGlobalUnlockPercent: 31.2,
      tierCount: 3,
    ),
    AchievementDefinition(
      id: AchievementId.payAsYouGo,
      icon: HugeIcons.strokeRoundedCheckList,
      estimatedGlobalUnlockPercent: 26.9,
    ),
    AchievementDefinition(
      id: AchievementId.coldFeet,
      icon: HugeIcons.strokeRoundedCancelCircle,
      estimatedGlobalUnlockPercent: 34.6,
    ),
    AchievementDefinition(
      id: AchievementId.elementalDiplomacy,
      icon: HugeIcons.strokeRoundedFire,
      estimatedGlobalUnlockPercent: 42,
    ),
    AchievementDefinition(
      id: AchievementId.firstFork,
      icon: HugeIcons.strokeRoundedHierarchy,
      estimatedGlobalUnlockPercent: 58.3,
    ),
    AchievementDefinition(
      id: AchievementId.petriDishMarathon,
      icon: HugeIcons.strokeRoundedBacteria,
      estimatedGlobalUnlockPercent: 23.8,
    ),
    AchievementDefinition(
      id: AchievementId.firstDrop,
      icon: HugeIcons.strokeRoundedBlood,
      estimatedGlobalUnlockPercent: 25.1,
    ),
    AchievementDefinition(
      id: AchievementId.heartOfTheDeep,
      icon: HugeIcons.strokeRoundedFavourite,
      estimatedGlobalUnlockPercent: 11.6,
    ),
    AchievementDefinition(
      id: AchievementId.theStone,
      icon: HugeIcons.strokeRoundedDiamond,
      estimatedGlobalUnlockPercent: 7.2,
    ),
    AchievementDefinition(
      id: AchievementId.treeClimber,
      icon: HugeIcons.strokeRoundedFolderTree,
      estimatedGlobalUnlockPercent: 14.5,
      tierCount: 3,
    ),
    AchievementDefinition(
      id: AchievementId.hoarder,
      icon: HugeIcons.strokeRoundedInbox,
      estimatedGlobalUnlockPercent: 12.9,
    ),
    AchievementDefinition(
      id: AchievementId.wasteNot,
      icon: HugeIcons.strokeRoundedTick02,
      estimatedGlobalUnlockPercent: 20.3,
    ),
    AchievementDefinition(
      id: AchievementId.speedrunReaction,
      icon: HugeIcons.strokeRoundedTimer01,
      estimatedGlobalUnlockPercent: 17.8,
    ),
    AchievementDefinition(
      id: AchievementId.oneOfEverythingBase,
      icon: HugeIcons.strokeRoundedTickDouble02,
      estimatedGlobalUnlockPercent: 15.4,
    ),

    // Prestige
    AchievementDefinition(
      id: AchievementId.willingReset,
      icon: HugeIcons.strokeRoundedReload,
      estimatedGlobalUnlockPercent: 46.7,
    ),
    AchievementDefinition(
      id: AchievementId.secondChance,
      icon: HugeIcons.strokeRoundedGlobalRefresh,
      estimatedGlobalUnlockPercent: 29,
      tierCount: 3,
    ),
    AchievementDefinition(
      id: AchievementId.multiplierMentality,
      icon: HugeIcons.strokeRoundedChartIncrease,
      estimatedGlobalUnlockPercent: 22.2,
      tierCount: 3,
    ),
    AchievementDefinition(
      id: AchievementId.bigSpenderBeforeTheFall,
      icon: HugeIcons.strokeRoundedMoneyBag01,
      estimatedGlobalUnlockPercent: 18.6,
    ),
    AchievementDefinition(
      id: AchievementId.quickLoop,
      icon: HugeIcons.strokeRoundedRepeat,
      estimatedGlobalUnlockPercent: 13.1,
    ),
    AchievementDefinition(
      id: AchievementId.efficientDestiny,
      icon: HugeIcons.strokeRoundedFlag01,
      estimatedGlobalUnlockPercent: 5.8,
    ),
    AchievementDefinition(
      id: AchievementId.bestRun,
      icon: HugeIcons.strokeRoundedAward05,
      estimatedGlobalUnlockPercent: 27.4,
    ),

    // Story
    AchievementDefinition(
      id: AchievementId.dominion,
      icon: HugeIcons.strokeRoundedBookOpen01,
      estimatedGlobalUnlockPercent: 6.5,
    ),

    // Quirky / flavor
    AchievementDefinition(
      id: AchievementId.blueprintOfDominion,
      icon: HugeIcons.strokeRoundedBookBookmark01,
      estimatedGlobalUnlockPercent: 39.5,
    ),
    AchievementDefinition(
      id: AchievementId.sidebarTourist,
      icon: HugeIcons.strokeRoundedMapsGlobal01,
      estimatedGlobalUnlockPercent: 63.2,
    ),
    AchievementDefinition(
      id: AchievementId.fullLedger,
      icon: HugeIcons.strokeRoundedInvoice,
      estimatedGlobalUnlockPercent: 24.7,
    ),
    AchievementDefinition(
      id: AchievementId.oppositeElements,
      icon: HugeIcons.strokeRoundedFirePit,
      estimatedGlobalUnlockPercent: 19.9,
    ),
    AchievementDefinition(
      id: AchievementId.noShortcuts,
      icon: HugeIcons.strokeRoundedRoute01,
      estimatedGlobalUnlockPercent: 8.7,
    ),
    AchievementDefinition(
      id: AchievementId.eyesElsewhere,
      icon: HugeIcons.strokeRoundedEye,
      estimatedGlobalUnlockPercent: 30.4,
    ),
    AchievementDefinition(
      id: AchievementId.tenDistantPings,
      icon: HugeIcons.strokeRoundedNotification03,
      estimatedGlobalUnlockPercent: 16.2,
    ),
    AchievementDefinition(
      id: AchievementId.precisionBulk,
      icon: HugeIcons.strokeRoundedSlidersHorizontal,
      estimatedGlobalUnlockPercent: 21.8,
    ),
    AchievementDefinition(
      id: AchievementId.labGhost,
      icon: HugeIcons.strokeRoundedGhost,
      estimatedGlobalUnlockPercent: 45.3,
    ),
    AchievementDefinition(
      id: AchievementId.dedicatedApprentice,
      icon: HugeIcons.strokeRoundedEcoLab,
      estimatedGlobalUnlockPercent: 37.9,
    ),
    AchievementDefinition(
      id: AchievementId.millionSparks,
      icon: HugeIcons.strokeRoundedActivitySpark,
      estimatedGlobalUnlockPercent: 26,
    ),
    AchievementDefinition(
      id: AchievementId.reactionEconomy,
      icon: HugeIcons.strokeRoundedCoins01,
      estimatedGlobalUnlockPercent: 23.1,
    ),
    AchievementDefinition(
      id: AchievementId.apexObsession,
      icon: HugeIcons.strokeRoundedAiMagic,
      estimatedGlobalUnlockPercent: 11,
    ),
  ];

  static const AchievementDefinition debugToastProbe = AchievementDefinition(
    id: AchievementId.debugToastProbe,
    icon: HugeIcons.strokeRoundedBug02,
    estimatedGlobalUnlockPercent: 0.1,
    tierCount: 3,
    isDebug: true,
  );

  /// Release catalog, plus debug-only entries when running a debug build.
  static List<AchievementDefinition> get all => [
        ..._release,
        if (kDebugMode) debugToastProbe,
      ];

  static AchievementDefinition byId(AchievementId id) => all.firstWhere((e) => e.id == id);
}
