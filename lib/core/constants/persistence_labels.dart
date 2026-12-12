/// Log labels for fire-and-forget persistence failures (see `fireAndForget`).
class PersistenceLabels {
  const PersistenceLabels._();

  static const lifecycleFlush = 'lifecycle flush';
  static const audioPause = 'audio pause';
  static const audioResume = 'audio resume';

  static const energyAutosave = 'energy autosave';
  static const energyReset = 'energy reset save';
  static const energyDispose = 'energy dispose save';

  static const cellsAutosave = 'cells autosave';
  static const cellsReset = 'cells reset save';
  static const cellsDispose = 'cells dispose save';
  static const productionAutosave = 'production autosave';
  static const productionReset = 'production reset save';
  static const productionDispose = 'production dispose save';

  static const inventoryAutosave = 'inventory autosave';
  static const inventoryDispose = 'inventory dispose save';

  static const prestigeDispose = 'prestige dispose save';

  static const tutorialOnboardingMigrate = 'tutorial onboarding migrate';

  static const statisticsLoad = 'statistics load';
  static const statisticsSessionStart = 'statistics session start';
  static const statisticsSave = 'statistics save';
  static const statisticsAutosave = 'statistics autosave';
  static const statisticsDispose = 'statistics dispose save';

  static const achievementsLoad = 'achievements load';
  static const achievementsSave = 'achievements save';
  static const achievementsAutosave = 'achievements autosave';
  static const achievementsDispose = 'achievements dispose save';
}
