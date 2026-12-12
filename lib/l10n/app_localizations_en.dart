// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Idle Laboratory';

  @override
  String get energyUnits => 'Energy Units (EU)';

  @override
  String get eu => 'EU';

  @override
  String get perSecond => 'EU/s';

  @override
  String get scientificNotation => 'Scientific Notation';

  @override
  String get settingsSectionAudio => 'Audio';

  @override
  String get settingsSectionGameplay => 'Gameplay';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsSectionDebug => 'Debug';

  @override
  String get settingsBack => 'Back';

  @override
  String get settingsMusicThemeTitle => 'Main theme';

  @override
  String get settingsMusicThemeChill => 'Chill';

  @override
  String get settingsMusicThemeFocus => 'Focus';

  @override
  String get settingsVolumesTitle => 'Volumes';

  @override
  String get settingsMusicVolume => 'Music';

  @override
  String get settingsSfxVolume => 'Sound effects';

  @override
  String get settingsVoiceVolume => 'Voice';

  @override
  String get settingsExitGame => 'Exit Game';

  @override
  String get settingsExitTitle => 'Exit Game';

  @override
  String get settingsExitConfirm => 'Save progress and close Idle Laboratory?';

  @override
  String get settingsExitConfirmAction => 'Exit';

  @override
  String get settingsNotificationOfflineReady => 'Offline progress ready';

  @override
  String get settingsNotificationCraftFinished => 'Craft queue finished';

  @override
  String get settingsNotificationPrestigeAvailable => 'Prestige available';

  @override
  String get settingsNotificationStoryBeat => 'New story beat';

  @override
  String get settingsNotificationIdleReminder => 'Lab idle reminder';

  @override
  String get on => 'ON';

  @override
  String get off => 'OFF';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get cancel => 'Cancel';

  @override
  String get reset => 'Reset';

  @override
  String get valueUnavailable => '—';

  @override
  String amountWithUnit(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String signedAmountWithUnit(String amount, String unit) {
    return '+$amount $unit';
  }

  @override
  String labeledValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String spacedLabelValue(String label, String value) {
    return '$label $value';
  }

  @override
  String fieldLabel(String label) {
    return '$label:';
  }

  @override
  String quantityDelta(int count) {
    return '+$count';
  }

  @override
  String get plusSign => '+';

  @override
  String multiplierValue(String value) {
    return '${value}x';
  }

  @override
  String prestigeBonusLine(String multiplier, String bonusLabel) {
    return '+ $multiplier $bonusLabel';
  }

  @override
  String ratePerUnit(String amount, String unit) {
    return '$amount / $unit';
  }

  @override
  String productionRatePerSecond(String rate) {
    return '$rate/s';
  }

  @override
  String currentOverPeak(String current, String peak) {
    return '$current / $peak';
  }

  @override
  String durationStatMinutesSeconds(String minutes, String seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String durationStatHoursMinutes(String hours, String minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String durationStatDaysHours(String days, String hours) {
    return '${days}d ${hours}h';
  }

  @override
  String durationClockMinutesSeconds(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String durationClockHoursMinutes(String hours, String minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String durationClockDaysHours(String days, String hours) {
    return '${days}d ${hours}h';
  }

  @override
  String get cells => 'Cells';

  @override
  String get crafting => 'Crafting';

  @override
  String get craftingInterfaceTitle => 'Crafting interface';

  @override
  String get craftingInterfaceOverview => 'Combine reagents and a cell to craft new materials.';

  @override
  String craftingReagentSlot(int index) {
    return 'Reagent $index';
  }

  @override
  String get craftingCellSlotTitle => 'Cell';

  @override
  String get craftingMainOutputSlot => 'Main output';

  @override
  String get craftingSlotEmpty => 'Empty';

  @override
  String craftingQuantityMultiplier(int count) {
    return '$count×';
  }

  @override
  String craftingCostWithAmount(String amount) {
    return 'Crafting cost: $amount';
  }

  @override
  String craftingTimeWithDuration(String duration) {
    return 'Craft time: $duration';
  }

  @override
  String get craftingStartReaction => 'Start reaction';

  @override
  String get craftingStopReaction => 'Stop reaction';

  @override
  String get craftingClearInputs => 'Clear inputs';

  @override
  String get craftingNotEnoughMaterials => 'Not enough materials';

  @override
  String get craftingNotEnoughEnergy => 'Not enough energy';

  @override
  String get craftingTargetAmount => 'Amount';

  @override
  String get craftingSelectCellTitle => 'Select cell';

  @override
  String get craftingSelectCellOverview => 'Choose a production cell for the bottom crafting slot.';

  @override
  String get craftingClearCellSelection => 'Clear cell slot';

  @override
  String craftingCellAmount(String amount) {
    return '$amount';
  }

  @override
  String get settings => 'Settings';

  @override
  String get statistics => 'Statistics';

  @override
  String get achievements => 'Achievements';

  @override
  String get support => 'Support';

  @override
  String get supportTitle => 'Support the Lab';

  @override
  String get supportBody =>
      'Idle Laboratory is free and local-first — no ads, no account wall. If the grind clicked for you, a one-time tip on Ko-fi helps fund more cells, lore, and polish. Totally optional; thank you either way.';

  @override
  String get supportTipCta => 'Tip on Ko-fi';

  @override
  String get supportOpenFailed => 'Couldn’t open Ko-fi. Check your connection and try again.';

  @override
  String get feedback => 'Feedback';

  @override
  String get feedbackTitle => 'Send beta feedback';

  @override
  String get feedbackBody =>
      'Found a bug, awkward UX, or balance oddity? Send a note (and optional screenshots). It goes to the developer — no account required.';

  @override
  String get feedbackPrivacyNote =>
      'We attach app version, platform, OS, and device model. Name, email, and screenshots are optional. Screenshots are uploaded to a temporary public host so we can review them; your save is not uploaded.';

  @override
  String get feedbackCategoryLabel => 'Category';

  @override
  String get feedbackCategoryBug => 'Bug';

  @override
  String get feedbackCategoryBalance => 'Balance';

  @override
  String get feedbackCategoryUx => 'UX';

  @override
  String get feedbackCategoryOther => 'Other';

  @override
  String get feedbackNameLabel => 'Name (optional)';

  @override
  String get feedbackNameHint => 'How should we call you?';

  @override
  String get feedbackEmailLabel => 'Email (optional)';

  @override
  String get feedbackEmailHint => 'Only if you want a reply';

  @override
  String get feedbackMessageLabel => 'Message';

  @override
  String get feedbackMessageHint => 'What happened? Steps to reproduce help a lot.';

  @override
  String get feedbackNameTooLong => 'Name is too long.';

  @override
  String get feedbackEmailInvalid => 'Enter a valid email, or leave it blank.';

  @override
  String get feedbackAttachmentsLabel => 'Screenshots (optional, up to 3)';

  @override
  String get feedbackAddImage => 'Add image';

  @override
  String get feedbackSend => 'Send feedback';

  @override
  String get feedbackSending => 'Sending…';

  @override
  String get feedbackSendSuccess => 'Thanks — feedback sent.';

  @override
  String get feedbackSendFailed => 'Couldn’t send feedback. Check your connection and try again.';

  @override
  String get feedbackSendFailedQueued =>
      'Couldn’t send right now. Your message is queued — tap Retry when you’re online.';

  @override
  String get feedbackRetryQueued => 'Retry queued send';

  @override
  String get feedbackNotConfigured => 'Feedback endpoint isn’t configured for this build (FEEDBACK_FORM_URL).';

  @override
  String get feedbackMessageTooShort => 'Please write a bit more detail (at least a short sentence).';

  @override
  String get feedbackMessageTooLong => 'Message is too long — try shortening it.';

  @override
  String get feedbackTooManyAttachments => 'You can attach up to 3 images.';

  @override
  String get feedbackAttachmentTooLarge => 'That image is too large (max 2 MB each).';

  @override
  String get feedbackAttachmentUploadFailed =>
      'Couldn’t upload screenshots, so nothing was sent. Check your connection and try again.';

  @override
  String get feedbackCooldown => 'Please wait a moment before sending again.';

  @override
  String get energyCells => 'Energy Cells';

  @override
  String get production => 'Production';

  @override
  String get storage => 'Storage';

  @override
  String get storageInventoryTitle => 'Material storage';

  @override
  String get storageInventoryOverview => 'Crafted materials are kept here for research merges and future reactions.';

  @override
  String get research => 'Research';

  @override
  String get overview => 'Overview';

  @override
  String get overviewLoreTitle => 'Laboratory Lore';

  @override
  String get overviewLoreBody =>
      'You are an apprentice alchemist in a hidden laboratory, taken under the magician\'s wing. Beyond these walls the world grows thin and brittle — storms of energy crack where they should not, and light fades from places that once thrived.\n\nYour craft is steady work: grow energy cells, refine reagents, and climb the Research Tree one careful reaction at a time. Prestige when you must; each reset sharpens the laboratory\'s permanent power.\n\nTrust the process. Every spark you farm and every merge you complete brings the magician\'s great work — and hope for the world — closer to completion.';

  @override
  String get overviewQuestTitle => 'Quest: Craft the Bloodstone of Dominion';

  @override
  String get overviewQuestDesc =>
      'Reach the summit of the Research Tree and forge the legendary Bloodstone — the relic the magician claims will restore balance to the world.';

  @override
  String get overviewTutorialTitle => 'Tutorial Access';

  @override
  String get overviewTutorialDesc => 'Need a refresher? Replay the prologue and the guided tour of your laboratory.';

  @override
  String get overviewReplayTutorial => 'Replay Tutorial';

  @override
  String get basicEnergyCell => 'Basic Energy Cell';

  @override
  String get heatCell => 'Heat Cell';

  @override
  String get iceCell => 'Ice Cell';

  @override
  String get steamCell => 'Steam Cell';

  @override
  String get magneticCell => 'Magnetic Cell';

  @override
  String get lightCell => 'Light Cell';

  @override
  String get crystallineCell => 'Crystalline Cell';

  @override
  String get molecularCell => 'Molecular Cell';

  @override
  String get bacterialCell => 'Bacterial Cell';

  @override
  String get geneticCell => 'Genetic Cell';

  @override
  String get bloodCell => 'Blood Cell';

  @override
  String get bioCell => 'Bio Cell';

  @override
  String get radiationCell => 'Radiation Cell';

  @override
  String get nuclearCell => 'Nuclear Cell';

  @override
  String get plasmaCell => 'Plasma Cell';

  @override
  String get darkMatterCell => 'Dark Matter Cell';

  @override
  String get energyType => 'Energy';

  @override
  String get type => 'Type';

  @override
  String get select => 'Select';

  @override
  String get level => 'Level';

  @override
  String get required => 'Required';

  @override
  String get unlockMoreCells => 'Unlock more cells by\nupgrading further.';

  @override
  String get sec => 'sec';

  @override
  String get s => 's';

  @override
  String get unlockAt => 'Unlock at';

  @override
  String get maxLvl => 'Max Lvl';

  @override
  String get nextLvl => 'Next Lvl';

  @override
  String get prestige => 'Prestige';

  @override
  String get prestigeMultiplier => 'Prestige Multiplier';

  @override
  String get currentMultiplier => 'Current';

  @override
  String get nextPrestige => 'Next Prestige';

  @override
  String get totalEnergy => 'Total Energy';

  @override
  String get prestigeRequirement => 'Requirement';

  @override
  String get prestigeBonus => 'Bonus Multiplier';

  @override
  String get prestigeButton => 'Prestige Now';

  @override
  String prestigeLocked(Object requirement) {
    return 'Reach $requirement to unlock';
  }

  @override
  String get prestigeDescription => 'Reset progress for permanent EPS multiplier';

  @override
  String get prestigeResetTitle => 'Reset Prestige';

  @override
  String get prestigeResetConfirm => 'This will reset all prestige progress to zero. Continue?';

  @override
  String get tutorialWelcomeTitle => 'Welcome to Idle Laboratory!';

  @override
  String get tutorialWelcomeDesc =>
      'You are an apprentice alchemist in this laboratory. Produce energy, craft materials, and follow the magician\'s guidance — every spark matters.';

  @override
  String get prologueStep1Title => 'A New Laboratory';

  @override
  String get prologueStep1Desc =>
      'Welcome, apprentice. I am the keeper of this place — titles matter less than the work ahead.\n\nI have searched long for someone with steady hands and a curious mind. Beyond these walls the world grows thin and brittle: storms of energy crack where they should not, and light fades from places that once thrived.\n\nTogether, I believe we can mend it.';

  @override
  String get prologueStep2Title => 'Our Shared Purpose';

  @override
  String get prologueStep2Desc =>
      'Here you will grow energy cells, craft reagents, and climb the Research Tree — one careful reaction at a time.\n\nAt its summit sleeps a relic of immense promise: the Bloodstone of Dominion. Legends say it can restore balance — seal wounds in the land, quiet chaos, and open a kinder age.\n\nI will guide you. Trust the process. Every spark you farm, every merge you complete, brings that stone — and hope — closer.';

  @override
  String get prologueNext => 'NEXT';

  @override
  String get prologueBegin => 'BEGIN';

  @override
  String get tutorialEnergyTitle => 'Energy & EPS';

  @override
  String get tutorialEnergyDesc =>
      'This section shows your total Energy Units (EU) and your current Energy Per Second (EPS). Energy is the lifeblood of your laboratory.';

  @override
  String get tutorialMainNavTitle => 'Main Navigation';

  @override
  String get tutorialMainNavDesc =>
      'Use this sidebar to switch between different areas of your laboratory: Cells, Crafting, Storage, and more.';

  @override
  String get tutorialSubTabsTitle => 'Sub-Tabs';

  @override
  String get tutorialSubTabsDesc =>
      'Each main section has sub-tabs. For example, in the Cells section, you can switch between Energy Cells, Production, and Overview.';

  @override
  String get tutorialCellsListTitle => 'Energy Cells';

  @override
  String get tutorialCellsListDesc =>
      'Here you can see your energy cells. Level them up to increase your EPS. Each cell type has unique properties.';

  @override
  String get tutorialPrestigeTitle => 'Prestige';

  @override
  String get tutorialPrestigeDesc =>
      'When you reach enough energy, you can Prestige. This resets your progress but gives you a permanent multiplier to your EPS.';

  @override
  String get tutorialNext => 'NEXT';

  @override
  String get tutorialSkip => 'SKIP';

  @override
  String get tutorialProductionTitle => 'Production';

  @override
  String get tutorialProductionDesc =>
      'In this tab, your cells automatically generate more of themselves over time. You can accelerate this process by spending energy to upgrade each cell\'s level.';

  @override
  String get tutorialCraftingTitle => 'Crafting Interface';

  @override
  String get tutorialCraftingDesc =>
      'This is where you combine your resources to create advanced materials. You can use cells and other materials as reagents to run powerful reactions.';

  @override
  String get tutorialCraftingCellSlotTitle => 'Cell Slot';

  @override
  String get tutorialCraftingCellSlotDesc =>
      'The bottom slot is specifically for energy cells. Some recipes require a certain amount of a specific cell type to proceed.';

  @override
  String get tutorialCraftingMaterialSlotsTitle => 'Material Slots';

  @override
  String get tutorialCraftingMaterialSlotsDesc =>
      'The two upper slots are for research materials. Combine different materials here to discover higher-tier resources.';

  @override
  String get tutorialCraftingOutputSlotTitle => 'Output Slot';

  @override
  String get tutorialCraftingOutputSlotDesc =>
      'The result of your crafting reaction will appear here. Tap it to start the reaction once all reagents are placed.';

  @override
  String get tutorialCraftingInfoTitle => 'Reaction Info';

  @override
  String get tutorialCraftingInfoDesc =>
      'Here you can see the energy cost, time required, and the target amount for your reaction. Use the \'Start reaction\' button to begin.';

  @override
  String get tutorialStorageTitle => 'Material Storage';

  @override
  String get tutorialStorageDesc =>
      'All your crafted materials are stored here. You can see your current inventory and use these materials for further research and crafting.';

  @override
  String get tutorialResearchTitle => 'Research Tree';

  @override
  String get tutorialResearchDesc =>
      'The Research Tree shows the path to the ultimate alchemical goals. Discover new materials by merging lower-tier ones in the crafting interface.';

  @override
  String get tutorialResearchGoalTitle => 'The Ultimate Goal';

  @override
  String get tutorialResearchGoalDesc =>
      'At the peak of the Research Tree waits the Bloodstone of Dominion. With it, the magician believes we can reshape the world — heal what is broken, open paths once closed, and finally achieve what ordinary power never could. Your journey leads here.';

  @override
  String get endingRevealTitle => 'The Mask Falls';

  @override
  String get endingRevealDesc =>
      'Ah… at last. You have done it. The Bloodstone of Dominion is mine!\n\nDid you truly think I sought this gem to mend the world? How charming. While you farmed, merged, and trusted me, I only needed a willing pair of hands.\n\nNow the stone answers to me — and with it, I shall bend kingdoms, silence rivals, and claim dominion over all. Your laboratory was never a sanctuary.\n\nIt was my forge.';

  @override
  String get endingRevealContinue => 'CONTINUE';

  @override
  String get endingToBeContinuedTitle => 'To Be Continued';

  @override
  String get endingToBeContinuedDesc =>
      'The Bloodstone has awakened a darker chapter… but that tale belongs to another time.\n\nThank you for playing Idle Laboratory.';

  @override
  String get endingToBeContinuedClose => 'CLOSE';

  @override
  String get storyBeatDarkMatterUnlockTitle => 'An Unusual Curiosity';

  @override
  String get storyBeatDarkMatterUnlockDesc =>
      'Dark matter… remarkable. You have opened the final frontier of the cell lattice — and I confess, this energy intrigues me personally.\n\nNot merely as your guide, but as one who has studied the hidden currents of the world. Press on. I wish to see what this curious power reveals.';

  @override
  String get storyBeatDarkMatterProductionMaxTitle => 'Pushed to the Limit';

  @override
  String get storyBeatDarkMatterProductionMaxDesc =>
      'Maximum acceleration on the dark matter line — excellent. The throughput you have coaxed from it is… satisfying.\n\nDo not mistake my enthusiasm for mere mentorship. There is a hunger in this work that suits us both. More. Always more.';

  @override
  String get storyBeatBloodDropTitle => 'Crimson Reagent';

  @override
  String get storyBeatBloodDropDesc =>
      'Blood drop… life distilled into reagent. You have crossed a threshold few laboratories ever reach.\n\nI feel it — a thread of vital force, answerable to the right will. Continue your craft. We are gathering something far greater than raw materials.';

  @override
  String get storyBeatAbyssalHeartTitle => 'The Depths Answer';

  @override
  String get storyBeatAbyssalHeartDesc =>
      'The Abyssal Heart… at last it beats in your vault. Can you sense it? Power no longer distant — close enough to taste.\n\nI am… pleased. More than pleased. Stay the course, partner. What we are building will soon be within my — our grasp.';

  @override
  String get storyLoreContinue => 'CONTINUE';

  @override
  String get prologueDialogBarrierLabel => 'Prologue';

  @override
  String get storyLoreDialogBarrierLabel => 'Story lore';

  @override
  String get endingRevealDialogBarrierLabel => 'Ending reveal';

  @override
  String get debugCraftBloodstone => 'Debug: Craft Bloodstone';

  @override
  String get debugTriggerTestAchievement => 'Debug: Trigger Test Achievement';

  @override
  String get debugTriggerFeedbackToast => 'Debug: Trigger Feedback Toast';

  @override
  String get debugStoryBeatDarkMatterUnlock => 'Debug: Lore — Dark Matter Unlock';

  @override
  String get debugStoryBeatDarkMatterProductionMax => 'Debug: Lore — Dark Matter Prod Max';

  @override
  String get debugStoryBeatBloodDrop => 'Debug: Lore — First Blood Drop';

  @override
  String get debugStoryBeatAbyssalHeart => 'Debug: Lore — Abyssal Heart';

  @override
  String get amount => 'Amount';

  @override
  String get productionRate => 'Production Rate';

  @override
  String get cellsPerSec => 'cells/s';

  @override
  String get energyPerSec => 'EU/s';

  @override
  String get totalProduction => 'Total Production';

  @override
  String get productionOverview => 'Overview of automated cell generation';

  @override
  String totalContribution(Object amount, Object unit) {
    return 'Total contribution from production: $amount $unit';
  }

  @override
  String get accelerate => 'Accelerate';

  @override
  String get accelerateMax => 'Accelerate max';

  @override
  String accelerationCost(Object amount) {
    return 'Cost: $amount';
  }

  @override
  String cellProductionRate(Object amount, Object unit) {
    return '$amount $unit';
  }

  @override
  String get lvl => 'lvl';

  @override
  String get researchMaterialCraftSection => 'How to craft';

  @override
  String researchMaterialCraftFromCell(String amount, String cellName) {
    return 'Place $amount $cellName in the bottom crafting slot (Cell). Leave the two upper reagent slots empty.';
  }

  @override
  String researchMaterialCraftMerge(String leftMaterial, String rightMaterial) {
    return 'Place $leftMaterial and $rightMaterial in the two upper reagent slots, then run the reaction.';
  }

  @override
  String get researchMaterialCellCost => 'Cell cost';

  @override
  String get researchMaterialClose => 'Close';

  @override
  String get researchEnergyCore => 'Energy Core';

  @override
  String get researchEnergyCoreDesc => 'Stabilized EU crystallized from a basic energy cell reaction.';

  @override
  String get researchHeatShard => 'Heat Shard';

  @override
  String get researchHeatShardDesc => 'Obsidian shard forged from concentrated thermal cell output.';

  @override
  String get researchFrostCrystal => 'Frost Crystal';

  @override
  String get researchFrostCrystalDesc => 'Permafrost lattice distilled from ice cell emissions.';

  @override
  String get researchSteamEssence => 'Steam Essence';

  @override
  String get researchSteamEssenceDesc => 'Condensed vapor orb captured from steam cell exhaust.';

  @override
  String get researchMagneticOre => 'Magnetic Ore';

  @override
  String get researchMagneticOreDesc => 'Ferromagnetic chunks aligned by a magnetic cell field.';

  @override
  String get researchLightFragment => 'Light Fragment';

  @override
  String get researchLightFragmentDesc => 'Prismatic shard refracted from a light cell beam.';

  @override
  String get researchCrystalChunk => 'Crystal Chunk';

  @override
  String get researchCrystalChunkDesc => 'Violet geometric mass grown inside a crystalline cell.';

  @override
  String get researchMolecularGel => 'Molecular Gel';

  @override
  String get researchMolecularGelDesc => 'Neon gel lattice synthesized in a molecular cell.';

  @override
  String get researchBacterialSample => 'Bacterial Sample';

  @override
  String get researchBacterialSampleDesc => 'Sterile colony disc cultured in a bacterial cell.';

  @override
  String get researchDnaStrand => 'DNA Strand';

  @override
  String get researchDnaStrandDesc => 'Bioluminescent helix extracted from a genetic cell.';

  @override
  String get researchBloodDrop => 'Blood Drop';

  @override
  String get researchBloodDropDesc => 'Viscous crimson sample drawn from a blood cell core.';

  @override
  String get researchBioMass => 'Bio Mass';

  @override
  String get researchBioMassDesc => 'Organic tissue lump harvested from a bio cell chamber.';

  @override
  String get researchRadiationDust => 'Radiation Dust';

  @override
  String get researchRadiationDustDesc => 'Hazardous powder collected from a radiation cell leak.';

  @override
  String get researchUraniumCore => 'Uranium Core';

  @override
  String get researchUraniumCoreDesc => 'Dense radioactive sphere refined in a nuclear cell.';

  @override
  String get researchPlasmaOrb => 'Plasma Orb';

  @override
  String get researchPlasmaOrbDesc => 'Arcing plasma sphere contained by a plasma cell.';

  @override
  String get researchDarkMatterFragment => 'Dark Matter Fragment';

  @override
  String get researchDarkMatterFragmentDesc => 'Light-bending shard isolated in a dark matter cell.';

  @override
  String get researchThermalCore => 'Thermal Core';

  @override
  String get researchThermalCoreDesc => 'Hybrid hot-cold core merged from heat and frost reagents.';

  @override
  String get researchPhaseCrystal => 'Phase Crystal';

  @override
  String get researchPhaseCrystalDesc => 'Matter that shifts between solid, liquid, and gas states.';

  @override
  String get researchPhotonCore => 'Photon Core';

  @override
  String get researchPhotonCoreDesc => 'White-gold luminous core woven from light and crystal reagents.';

  @override
  String get researchStructuredMatter => 'Structured Matter';

  @override
  String get researchStructuredMatterDesc => 'Nanoscale lattice block from molecular and bacterial samples.';

  @override
  String get researchSynapticLattice => 'Synaptic Lattice';

  @override
  String get researchSynapticLatticeDesc => 'Neural energy mesh grown from genetic and blood reagents.';

  @override
  String get researchOrganicCore => 'Organic Core';

  @override
  String get researchOrganicCoreDesc => 'Seed-like organic sphere from bio and radiation materials.';

  @override
  String get researchNuclearMass => 'Nuclear Mass';

  @override
  String get researchNuclearMassDesc => 'Unstable dense mass fused from uranium and plasma cores.';

  @override
  String get researchVoidPlasma => 'Void Plasma';

  @override
  String get researchVoidPlasmaDesc => 'Void-touched plasma orb from dark matter and thermal reagents.';

  @override
  String get researchEntropyCore => 'Entropy Core';

  @override
  String get researchEntropyCoreDesc => 'Crumbling geometric solid decaying through phase and photon matter.';

  @override
  String get researchQuantumMatrix => 'Quantum Matrix';

  @override
  String get researchQuantumMatrixDesc => 'Probability lattice woven from structured and synaptic matter.';

  @override
  String get researchPrimalOrganism => 'Primal Organism';

  @override
  String get researchPrimalOrganismDesc => 'Ancient micro-organism preserved from organic and nuclear mass.';

  @override
  String get researchAnnihilationCore => 'Annihilation Core';

  @override
  String get researchAnnihilationCoreDesc => 'Matter-antimatter seam forged from void plasma and entropy.';

  @override
  String get researchRealityEngine => 'Reality Engine';

  @override
  String get researchRealityEngineDesc => 'Cosmic mechanism built from quantum and primal reagents.';

  @override
  String get researchAbyssalHeart => 'Abyssal Heart';

  @override
  String get researchAbyssalHeartDesc => 'Dark pulsing heart merged from annihilation and reality cores.';

  @override
  String get researchBloodstoneOfDominion => 'Bloodstone of Dominion';

  @override
  String get researchBloodstoneOfDominionDesc =>
      'A legendary crowned gem at the apex of the research tree — said to grant the power to reshape destiny itself.';

  @override
  String get statsSectionTime => 'Time & Sessions';

  @override
  String get statsSectionEnergy => 'Energy';

  @override
  String get statsSectionCells => 'Cells';

  @override
  String get statsSectionProduction => 'Production';

  @override
  String get statsSectionCrafting => 'Crafting & Research';

  @override
  String get statsSectionPrestige => 'Prestige';

  @override
  String get statsTotalPlayTime => 'Total play time';

  @override
  String get statsSessionsStarted => 'Sessions started';

  @override
  String get statsLongestSession => 'Longest continuous session';

  @override
  String get statsFirstLaunchDate => 'First launch date';

  @override
  String get statsDaysSinceFirstLaunch => 'Days since first launch';

  @override
  String get statsLifetimeEnergyGenerated => 'Lifetime energy generated';

  @override
  String get statsLifetimeEnergySpent => 'Lifetime energy spent';

  @override
  String get statsPeakEnergy => 'Peak energy held';

  @override
  String get statsPeakEps => 'Peak EPS';

  @override
  String get statsCurrentEnergy => 'Current energy';

  @override
  String get statsCurrentEps => 'Current EPS';

  @override
  String get statsEnergyThisPrestigeRun => 'Energy earned this prestige run';

  @override
  String get statsLifetimeCellsProduced => 'Lifetime cells produced';

  @override
  String get statsLifetimeCellLevelUps => 'Lifetime cell level-ups';

  @override
  String get statsTotalCellLevels => 'Total cell levels (current / peak)';

  @override
  String get statsLifetimeProductionLevelUps => 'Lifetime production level-ups';

  @override
  String get statsTotalProductionLevels => 'Current production levels (current / peak)';

  @override
  String get statsLifetimeCraftsCompleted => 'Lifetime crafting reactions completed';

  @override
  String get statsLifetimeMaterialsCrafted => 'Lifetime materials crafted';

  @override
  String get statsLifetimeCraftEnergySpent => 'Lifetime EU spent on crafting';

  @override
  String get statsLifetimeCraftTime => 'Lifetime craft time spent';

  @override
  String get statsResearchTreeCompletion => 'Research tree completion';

  @override
  String get statsPrestigeCount => 'Prestige count';

  @override
  String get statsCurrentPrestigeMultiplier => 'Current prestige multiplier';

  @override
  String get statsHighestPrestigeMultiplier => 'Highest prestige multiplier';

  @override
  String get statsEnergyAtLastPrestige => 'Energy at last prestige';

  @override
  String get statsBestPrestigeRun => 'Best prestige run energy';

  @override
  String achievementsUnlockedCount(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String achievementUnlockedOn(String date) {
    return 'Unlocked on $date';
  }

  @override
  String achievementGlobalPercent(String percent) {
    return '$percent% of players have this achievement';
  }

  @override
  String achievementProgressLabel(int current, int target) {
    return '$current / $target';
  }

  @override
  String get achievementApprenticeFirstSparkTitle => 'Apprentice\'s First Spark';

  @override
  String get achievementApprenticeFirstSparkDesc => 'Complete the laboratory tutorial.';

  @override
  String get achievementLabHoursTitle => 'Lab Hours';

  @override
  String get achievementLabHoursDesc => 'Accumulate total playtime across sessions.';

  @override
  String get achievementStillBreathingTitle => 'Still Breathing';

  @override
  String get achievementStillBreathingDesc => 'Launch the app on 7 different calendar days.';

  @override
  String get achievementNightShiftTitle => 'Night Shift';

  @override
  String get achievementNightShiftDesc => 'Generate energy between 2:00 and 5:00 AM local time.';

  @override
  String get achievementIKnowThisPlaceTitle => 'I Know This Place';

  @override
  String get achievementIKnowThisPlaceDesc => 'Replay the tutorial from the Overview tab.';

  @override
  String get achievementSparkCollectorTitle => 'Spark Collector';

  @override
  String get achievementSparkCollectorDesc => 'Earn lifetime energy across rising tiers.';

  @override
  String get achievementRiverOfEuTitle => 'River of EU';

  @override
  String get achievementRiverOfEuDesc => 'Reach rising current EPS milestones.';

  @override
  String get achievementEmptyTheTankTitle => 'Empty the Tank';

  @override
  String get achievementEmptyTheTankDesc => 'Spend a huge amount of energy in a single craft reaction.';

  @override
  String get achievementPowersOfTenTitle => 'Powers of Ten';

  @override
  String get achievementPowersOfTenDesc => 'Enable Scientific Notation in Settings.';

  @override
  String get achievementSixteenChambersTitle => 'Sixteen Chambers';

  @override
  String get achievementSixteenChambersDesc => 'Unlock every energy cell.';

  @override
  String get achievementBasicTrainingTitle => 'Basic Training';

  @override
  String get achievementBasicTrainingDesc => 'Level up the Basic Energy Cell through rising tiers.';

  @override
  String get achievementBoilingPointTitle => 'Boiling Point';

  @override
  String get achievementBoilingPointDesc => 'Unlock the Steam Cell.';

  @override
  String get achievementLivingCodeTitle => 'Living Code';

  @override
  String get achievementLivingCodeDesc => 'Unlock the Genetic Cell.';

  @override
  String get achievementContainmentBreachTitle => 'Containment Breach';

  @override
  String get achievementContainmentBreachDesc => 'Unlock the Radiation Cell.';

  @override
  String get achievementIntoTheDarkTitle => 'Into the Dark';

  @override
  String get achievementIntoTheDarkDesc => 'Unlock the Dark Matter Cell.';

  @override
  String get achievementMaxedOutTitle => 'Maxed Out';

  @override
  String get achievementMaxedOutDesc => 'Raise any one energy cell to its maximum level.';

  @override
  String get achievementFavoriteChildTitle => 'Favorite Child';

  @override
  String get achievementFavoriteChildDesc => 'Have one unlocked cell at least 20 levels above every other.';

  @override
  String get achievementAssemblyLineTitle => 'Assembly Line';

  @override
  String get achievementAssemblyLineDesc => 'Unlock production for more of your cells.';

  @override
  String get achievementOverclockedTitle => 'Overclocked';

  @override
  String get achievementOverclockedDesc => 'Raise any production acceleration through rising tiers.';

  @override
  String get achievementDarkMatterFactoryTitle => 'Dark Matter Factory';

  @override
  String get achievementDarkMatterFactoryDesc => 'Max out Dark Matter production acceleration.';

  @override
  String get achievementIdleHandsTitle => 'Idle Hands';

  @override
  String get achievementIdleHandsDesc => 'Accumulate a large stock of one cell type from production alone.';

  @override
  String get achievementStockpileTitle => 'Stockpile';

  @override
  String get achievementStockpileDesc => 'Hold a large stock of a single cell type.';

  @override
  String get achievementFirstReactionTitle => 'First Reaction';

  @override
  String get achievementFirstReactionDesc => 'Complete any crafting reaction.';

  @override
  String get achievementBaseKitTitle => 'Base Kit';

  @override
  String get achievementBaseKitDesc => 'Craft each of the 16 base research materials at least once.';

  @override
  String get achievementMergeAddictTitle => 'Merge Addict';

  @override
  String get achievementMergeAddictDesc => 'Complete many crafting reactions over your lifetime.';

  @override
  String get achievementPayAsYouGoTitle => 'Pay-As-You-Go';

  @override
  String get achievementPayAsYouGoDesc => 'Finish a bulk craft of size 10 or more without cancelling.';

  @override
  String get achievementColdFeetTitle => 'Cold Feet';

  @override
  String get achievementColdFeetDesc => 'Cancel a bulk craft while it is still running.';

  @override
  String get achievementElementalDiplomacyTitle => 'Elemental Diplomacy';

  @override
  String get achievementElementalDiplomacyDesc => 'Have Heat Shard and Frost Crystal in storage at the same time.';

  @override
  String get achievementFirstForkTitle => 'First Fork';

  @override
  String get achievementFirstForkDesc => 'Complete your first merge that uses both reagent slots.';

  @override
  String get achievementPetriDishMarathonTitle => 'Petri Dish Marathon';

  @override
  String get achievementPetriDishMarathonDesc => 'Craft Bacterial Sample 25 times.';

  @override
  String get achievementFirstDropTitle => 'First Drop';

  @override
  String get achievementFirstDropDesc => 'Craft Blood Drop while your Blood Cell is at least level 10.';

  @override
  String get achievementHeartOfTheDeepTitle => 'Heart of the Deep';

  @override
  String get achievementHeartOfTheDeepDesc => 'Craft Abyssal Heart after prestigating at least once.';

  @override
  String get achievementTheStoneTitle => 'The Stone';

  @override
  String get achievementTheStoneDesc => 'Craft the Bloodstone of Dominion.';

  @override
  String get achievementTreeClimberTitle => 'Tree Climber';

  @override
  String get achievementTreeClimberDesc => 'Raise research tree completion through rising tiers.';

  @override
  String get achievementHoarderTitle => 'Hoarder';

  @override
  String get achievementHoarderDesc => 'Have at least one of every unlocked material in storage at once.';

  @override
  String get achievementWasteNotTitle => 'Waste Not';

  @override
  String get achievementWasteNotDesc => 'Complete several crafts in one session with no cancellations.';

  @override
  String get achievementSpeedrunReactionTitle => 'Speedrun Reaction';

  @override
  String get achievementSpeedrunReactionDesc => 'Complete a craft within the first minute of a session.';

  @override
  String get achievementOneOfEverythingBaseTitle => 'One of Everything Base';

  @override
  String get achievementOneOfEverythingBaseDesc => 'Craft all 16 base materials before performing any merge.';

  @override
  String get achievementWillingResetTitle => 'Willing Reset';

  @override
  String get achievementWillingResetDesc => 'Prestige for the first time.';

  @override
  String get achievementSecondChanceTitle => 'Second Chance';

  @override
  String get achievementSecondChanceDesc => 'Prestige many times across rising tiers.';

  @override
  String get achievementMultiplierMentalityTitle => 'Multiplier Mentality';

  @override
  String get achievementMultiplierMentalityDesc => 'Reach rising prestige multiplier milestones.';

  @override
  String get achievementBigSpenderBeforeTheFallTitle => 'Big Spender Before the Fall';

  @override
  String get achievementBigSpenderBeforeTheFallDesc => 'Prestige with a huge amount of run energy.';

  @override
  String get achievementQuickLoopTitle => 'Quick Loop';

  @override
  String get achievementQuickLoopDesc => 'Prestige twice within 30 minutes.';

  @override
  String get achievementEfficientDestinyTitle => 'Efficient Destiny';

  @override
  String get achievementEfficientDestinyDesc => 'Craft the Bloodstone with only a few lifetime prestiges.';

  @override
  String get achievementBestRunTitle => 'Best Run';

  @override
  String get achievementBestRunDesc => 'Beat your previous best prestige-run energy.';

  @override
  String get achievementDominionTitle => 'Dominion';

  @override
  String get achievementDominionDesc => 'Craft the Bloodstone and watch the ending through to the epilogue.';

  @override
  String get achievementBlueprintOfDominionTitle => 'Blueprint of Dominion';

  @override
  String get achievementBlueprintOfDominionDesc => 'Open the Bloodstone detail dialog before you own one.';

  @override
  String get achievementSidebarTouristTitle => 'Sidebar Tourist';

  @override
  String get achievementSidebarTouristDesc => 'Visit every main tab at least once.';

  @override
  String get achievementFullLedgerTitle => 'Full Ledger';

  @override
  String get achievementFullLedgerDesc => 'Scroll the Statistics screen all the way to the bottom.';

  @override
  String get achievementOppositeElementsTitle => 'Opposite Elements';

  @override
  String get achievementOppositeElementsDesc => 'Make Thermal Core your first mid-tier merge.';

  @override
  String get achievementNoShortcutsTitle => 'No Shortcuts';

  @override
  String get achievementNoShortcutsDesc => 'Unlock Dark Matter before research completion reaches 50%.';

  @override
  String get achievementEyesElsewhereTitle => 'Eyes Elsewhere';

  @override
  String get achievementEyesElsewhereDesc => 'Complete a craft while not on the Crafting main tab.';

  @override
  String get achievementTenDistantPingsTitle => 'Ten Distant Pings';

  @override
  String get achievementTenDistantPingsDesc => 'Let the storage badge reach 10 while staying off the Crafting tab.';

  @override
  String get achievementPrecisionBulkTitle => 'Precision Bulk';

  @override
  String get achievementPrecisionBulkDesc => 'Start a bulk craft at the exact maximum affordable quantity.';

  @override
  String get achievementLabGhostTitle => 'Lab Ghost';

  @override
  String get achievementLabGhostDesc => 'Return to the lab after being away for at least 15 minutes.';

  @override
  String get achievementDedicatedApprenticeTitle => 'Dedicated Apprentice';

  @override
  String get achievementDedicatedApprenticeDesc => 'Keep a continuous session running for at least 30 minutes.';

  @override
  String get achievementMillionSparksTitle => 'Million Sparks';

  @override
  String get achievementMillionSparksDesc => 'Produce a huge lifetime total of cells.';

  @override
  String get achievementReactionEconomyTitle => 'Reaction Economy';

  @override
  String get achievementReactionEconomyDesc => 'Spend a huge lifetime total of EU on crafting.';

  @override
  String get achievementApexObsessionTitle => 'Apex Obsession';

  @override
  String get achievementApexObsessionDesc =>
      'Open the Bloodstone detail dialog in three different sessions before crafting it.';

  @override
  String get achievementToastUnlocked => 'Achievement Unlocked';

  @override
  String get achievementToastProgress => 'Achievement Progress';

  @override
  String get achievementDebugToastProbeTitle => '[DEBUG] Toast Probe';

  @override
  String get achievementDebugToastProbeDesc =>
      'Debug-only progressive achievement for testing unlock toasts. Not in release builds.';
}
