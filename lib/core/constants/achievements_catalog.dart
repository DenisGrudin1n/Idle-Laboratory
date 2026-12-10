import 'package:idle_laboratory/core/enums/achievement_id.dart';

/// Pure achievement definitions (ids + tier counts). Numeric unlock thresholds
/// live in [AchievementThresholds]. Presentation (icons, curated global %) lives
/// in `achievement_presentation_ext.dart` — keep this file Flutter-free.
class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    this.tierCount = 1,
    this.isDebug = false,
  });

  final AchievementId id;

  /// Progressive achievements use multiple tiers (Steam progress bar).
  final int tierCount;

  /// Debug-only probe; never part of [AchievementsCatalog.all].
  final bool isDebug;

  bool get isProgressive => tierCount > 1;
}

/// Release catalog used by evaluator / service. Debug probe is separate.
abstract final class AchievementsCatalog {
  AchievementsCatalog._();

  static const List<AchievementDefinition> all = [
    // Onboarding & habit
    AchievementDefinition(id: AchievementId.apprenticeFirstSpark),
    AchievementDefinition(id: AchievementId.labHours, tierCount: 3),
    AchievementDefinition(id: AchievementId.stillBreathing),
    AchievementDefinition(id: AchievementId.nightShift),
    AchievementDefinition(id: AchievementId.iKnowThisPlace),

    // Energy & EPS
    AchievementDefinition(id: AchievementId.sparkCollector, tierCount: 4),
    AchievementDefinition(id: AchievementId.riverOfEu, tierCount: 4),
    AchievementDefinition(id: AchievementId.emptyTheTank),
    AchievementDefinition(id: AchievementId.powersOfTen),

    // Cells
    AchievementDefinition(id: AchievementId.sixteenChambers),
    AchievementDefinition(id: AchievementId.basicTraining, tierCount: 3),
    AchievementDefinition(id: AchievementId.boilingPoint),
    AchievementDefinition(id: AchievementId.livingCode),
    AchievementDefinition(id: AchievementId.containmentBreach),
    AchievementDefinition(id: AchievementId.intoTheDark),
    AchievementDefinition(id: AchievementId.maxedOut),
    AchievementDefinition(id: AchievementId.favoriteChild),

    // Production
    AchievementDefinition(id: AchievementId.assemblyLine, tierCount: 3),
    AchievementDefinition(id: AchievementId.overclocked, tierCount: 3),
    AchievementDefinition(id: AchievementId.darkMatterFactory),
    AchievementDefinition(id: AchievementId.idleHands),
    AchievementDefinition(id: AchievementId.stockpile),

    // Crafting & research
    AchievementDefinition(id: AchievementId.firstReaction),
    AchievementDefinition(id: AchievementId.baseKit),
    AchievementDefinition(id: AchievementId.mergeAddict, tierCount: 3),
    AchievementDefinition(id: AchievementId.payAsYouGo),
    AchievementDefinition(id: AchievementId.coldFeet),
    AchievementDefinition(id: AchievementId.elementalDiplomacy),
    AchievementDefinition(id: AchievementId.firstFork),
    AchievementDefinition(id: AchievementId.petriDishMarathon),
    AchievementDefinition(id: AchievementId.firstDrop),
    AchievementDefinition(id: AchievementId.heartOfTheDeep),
    AchievementDefinition(id: AchievementId.theStone),
    AchievementDefinition(id: AchievementId.treeClimber, tierCount: 3),
    AchievementDefinition(id: AchievementId.hoarder),
    AchievementDefinition(id: AchievementId.wasteNot),
    AchievementDefinition(id: AchievementId.speedrunReaction),
    AchievementDefinition(id: AchievementId.oneOfEverythingBase),

    // Prestige
    AchievementDefinition(id: AchievementId.willingReset),
    AchievementDefinition(id: AchievementId.secondChance, tierCount: 3),
    AchievementDefinition(id: AchievementId.multiplierMentality, tierCount: 3),
    AchievementDefinition(id: AchievementId.bigSpenderBeforeTheFall),
    AchievementDefinition(id: AchievementId.quickLoop),
    AchievementDefinition(id: AchievementId.efficientDestiny),
    AchievementDefinition(id: AchievementId.bestRun),

    // Story
    AchievementDefinition(id: AchievementId.dominion),

    // Quirky / flavor
    AchievementDefinition(id: AchievementId.blueprintOfDominion),
    AchievementDefinition(id: AchievementId.sidebarTourist),
    AchievementDefinition(id: AchievementId.fullLedger),
    AchievementDefinition(id: AchievementId.oppositeElements),
    AchievementDefinition(id: AchievementId.noShortcuts),
    AchievementDefinition(id: AchievementId.eyesElsewhere),
    AchievementDefinition(id: AchievementId.tenDistantPings),
    AchievementDefinition(id: AchievementId.precisionBulk),
    AchievementDefinition(id: AchievementId.labGhost),
    AchievementDefinition(id: AchievementId.dedicatedApprentice),
    AchievementDefinition(id: AchievementId.millionSparks),
    AchievementDefinition(id: AchievementId.reactionEconomy),
    AchievementDefinition(id: AchievementId.apexObsession),
  ];

  /// Debug-only toast probe (gated from BLoC / UI with `kDebugMode`).
  static const AchievementDefinition debugToastProbe = AchievementDefinition(
    id: AchievementId.debugToastProbe,
    tierCount: 3,
    isDebug: true,
  );

  static AchievementDefinition byId(AchievementId id) {
    if (id == AchievementId.debugToastProbe) return debugToastProbe;
    return all.firstWhere((e) => e.id == id);
  }

  /// Release catalog, optionally plus [debugToastProbe] (UI / BLoC only).
  static List<AchievementDefinition> visible({required bool includeDebug}) => [
        ...all,
        if (includeDebug) debugToastProbe,
      ];
}
