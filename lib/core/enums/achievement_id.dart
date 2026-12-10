/// Catalog ids for Steam-style achievements (local-first; no hidden entries).
enum AchievementId {
  // Onboarding & habit
  apprenticeFirstSpark,
  labHours,
  stillBreathing,
  nightShift,
  iKnowThisPlace,

  // Energy & EPS
  sparkCollector,
  riverOfEu,
  emptyTheTank,
  powersOfTen,

  // Cells
  sixteenChambers,
  basicTraining,
  boilingPoint,
  livingCode,
  containmentBreach,
  intoTheDark,
  maxedOut,
  favoriteChild,

  // Production
  assemblyLine,
  overclocked,
  darkMatterFactory,
  idleHands,
  stockpile,

  // Crafting & research
  firstReaction,
  baseKit,
  mergeAddict,
  payAsYouGo,
  coldFeet,
  elementalDiplomacy,
  firstFork,
  petriDishMarathon,
  firstDrop,
  heartOfTheDeep,
  theStone,
  treeClimber,
  hoarder,
  wasteNot,
  speedrunReaction,
  oneOfEverythingBase,

  // Prestige
  willingReset,
  secondChance,
  multiplierMentality,
  bigSpenderBeforeTheFall,
  quickLoop,
  efficientDestiny,
  bestRun,

  // Story
  dominion,

  // Quirky / flavor
  blueprintOfDominion,
  sidebarTourist,
  fullLedger,
  oppositeElements,
  noShortcuts,
  eyesElsewhere,
  tenDistantPings,
  precisionBulk,
  labGhost,
  dedicatedApprentice,
  millionSparks,
  reactionEconomy,
  apexObsession,

  /// Debug-only toast probe (excluded from release catalog).
  debugToastProbe,
}
