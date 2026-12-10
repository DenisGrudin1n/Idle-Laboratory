import 'package:idle_laboratory/core/constants/game_balance.dart';
import 'package:idle_laboratory/core/utils/big_number.dart';

/// Balance placeholders for achievement unlocks. Revisit progressive / large-N
/// thresholds after playtesting (see Roadmap §4).
abstract final class AchievementThresholds {
  AchievementThresholds._();

  // Lab Hours — total playtime seconds (1h / 10h / 50h).
  static const labHoursTiersSeconds = [3600, 36000, 180000];

  // Still Breathing — distinct calendar launch days.
  static const stillBreathingLaunchDays = 7;

  // Night Shift — local hour range [start, end).
  static const nightShiftHourStart = 2;
  static const nightShiftHourEnd = 5;

  // Spark Collector — lifetime energy earned.
  static final sparkCollectorTiers = [
    BigNumber(1, 6),
    BigNumber(1, 12),
    BigNumber(1, 18),
    BigNumber(1, 24),
  ];

  // River of EU — current EPS.
  static final riverOfEuTiers = [
    BigNumber(1, 2),
    BigNumber(1, 6),
    BigNumber(1, 12),
    BigNumber(1, 18),
  ];

  // Empty the Tank — EU spent in a single craft batch start.
  static final emptyTheTankEnergy = BigNumber(1, 6);

  // Basic Training — Basic Energy Cell levels.
  static const basicTrainingTiers = [10, 50, GameBalance.maxAllowedCellLevel];

  // Favorite Child — level gap vs every other unlocked cell.
  static const favoriteChildLevelGap = 20;

  // Assembly Line — unlocked cells with production (of 16).
  static const assemblyLineTiers = [1, 8, 16];

  // Overclocked — any production acceleration level.
  static const overclockedTiers = [25, 50, GameBalance.maxAccelerationLevel];

  // Idle Hands — lifetime cells produced of one type.
  static final idleHandsAmount = BigNumber(1, 6);

  // Stockpile — current stock of one cell type.
  static final stockpileAmount = BigNumber(1, 5);

  // Merge Addict — lifetime crafts completed.
  static const mergeAddictTiers = [10, 100, 1000];

  // Pay-As-You-Go / Cold Feet — bulk size.
  static const bulkCraftMinSize = 10;

  // Petri Dish Marathon — Bacterial Sample crafts.
  static const petriDishMarathonCount = 25;

  // First Drop — Blood Cell minimum level when crafting Blood Drop.
  static const firstDropBloodCellLevel = 10;

  // Tree Climber — research completion percent.
  static const treeClimberTiersPercent = [25, 50, 100];

  // Waste Not — crafts in one session with zero cancels.
  static const wasteNotSessionCrafts = 10;

  // Speedrun Reaction — craft within this many seconds of session start.
  static const speedrunReactionSeconds = 60;

  // Second Chance — prestige count.
  static const secondChanceTiers = [5, 25, 100];

  // Multiplier Mentality — total prestige multiplier.
  static final multiplierMentalityTiers = [
    BigNumber(2, 0),
    BigNumber(1, 1),
    BigNumber(1, 2),
  ];

  // Big Spender Before the Fall — energy at prestige.
  static final bigSpenderRunEnergy = BigNumber(1, 12);

  // Quick Loop — two prestiges within this window.
  static const quickLoopWindow = Duration(minutes: 30);

  // Efficient Destiny — max prestiges when crafting Bloodstone.
  static const efficientDestinyMaxPrestiges = 5;

  // Ten Distant Pings — storage badge pops while off Crafting.
  static const tenDistantPingsCount = 10;

  // Lab Ghost — away duration.
  static const labGhostAway = Duration(minutes: 15);

  // Dedicated Apprentice — continuous session length.
  static const dedicatedApprenticeSession = Duration(minutes: 30);

  // Million Sparks — lifetime cells produced.
  static final millionSparksCells = BigNumber(1, 9);

  // Reaction Economy — lifetime craft EU spent.
  static final reactionEconomyCraftEnergy = BigNumber(1, 9);

  // Apex Obsession — Bloodstone detail opens across sessions before owning.
  static const apexObsessionSessions = 3;

  // Research completion used by No Shortcuts.
  static const noShortcutsResearchPercentCap = 50;
}
