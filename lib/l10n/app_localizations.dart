import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Idle Laboratory'**
  String get appTitle;

  /// No description provided for @energyUnits.
  ///
  /// In en, this message translates to:
  /// **'Energy Units (EU)'**
  String get energyUnits;

  /// No description provided for @eu.
  ///
  /// In en, this message translates to:
  /// **'EU'**
  String get eu;

  /// No description provided for @perSecond.
  ///
  /// In en, this message translates to:
  /// **'EU/s'**
  String get perSecond;

  /// No description provided for @scientificNotation.
  ///
  /// In en, this message translates to:
  /// **'Scientific Notation'**
  String get scientificNotation;

  /// No description provided for @settingsSectionAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get settingsSectionAudio;

  /// No description provided for @settingsSectionGameplay.
  ///
  /// In en, this message translates to:
  /// **'Gameplay'**
  String get settingsSectionGameplay;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsSectionDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get settingsSectionDebug;

  /// No description provided for @settingsBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get settingsBack;

  /// No description provided for @settingsMusicThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Main theme'**
  String get settingsMusicThemeTitle;

  /// No description provided for @settingsMusicThemeChill.
  ///
  /// In en, this message translates to:
  /// **'Chill'**
  String get settingsMusicThemeChill;

  /// No description provided for @settingsMusicThemeFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get settingsMusicThemeFocus;

  /// No description provided for @settingsVolumesTitle.
  ///
  /// In en, this message translates to:
  /// **'Volumes'**
  String get settingsVolumesTitle;

  /// No description provided for @settingsMusicVolume.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsMusicVolume;

  /// No description provided for @settingsSfxVolume.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSfxVolume;

  /// No description provided for @settingsVoiceVolume.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get settingsVoiceVolume;

  /// No description provided for @settingsExitGame.
  ///
  /// In en, this message translates to:
  /// **'Exit Game'**
  String get settingsExitGame;

  /// No description provided for @settingsExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit Game'**
  String get settingsExitTitle;

  /// No description provided for @settingsExitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Save progress and close Idle Laboratory?'**
  String get settingsExitConfirm;

  /// No description provided for @settingsExitConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get settingsExitConfirmAction;

  /// No description provided for @settingsNotificationOfflineReady.
  ///
  /// In en, this message translates to:
  /// **'Offline progress ready'**
  String get settingsNotificationOfflineReady;

  /// No description provided for @settingsNotificationCraftFinished.
  ///
  /// In en, this message translates to:
  /// **'Craft queue finished'**
  String get settingsNotificationCraftFinished;

  /// No description provided for @settingsNotificationPrestigeAvailable.
  ///
  /// In en, this message translates to:
  /// **'Prestige available'**
  String get settingsNotificationPrestigeAvailable;

  /// No description provided for @settingsNotificationStoryBeat.
  ///
  /// In en, this message translates to:
  /// **'New story beat'**
  String get settingsNotificationStoryBeat;

  /// No description provided for @settingsNotificationIdleReminder.
  ///
  /// In en, this message translates to:
  /// **'Lab idle reminder'**
  String get settingsNotificationIdleReminder;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get off;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @valueUnavailable.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get valueUnavailable;

  /// No description provided for @amountWithUnit.
  ///
  /// In en, this message translates to:
  /// **'{amount} {unit}'**
  String amountWithUnit(String amount, String unit);

  /// No description provided for @signedAmountWithUnit.
  ///
  /// In en, this message translates to:
  /// **'+{amount} {unit}'**
  String signedAmountWithUnit(String amount, String unit);

  /// No description provided for @labeledValue.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String labeledValue(String label, String value);

  /// No description provided for @spacedLabelValue.
  ///
  /// In en, this message translates to:
  /// **'{label} {value}'**
  String spacedLabelValue(String label, String value);

  /// No description provided for @fieldLabel.
  ///
  /// In en, this message translates to:
  /// **'{label}:'**
  String fieldLabel(String label);

  /// No description provided for @quantityDelta.
  ///
  /// In en, this message translates to:
  /// **'+{count}'**
  String quantityDelta(int count);

  /// No description provided for @plusSign.
  ///
  /// In en, this message translates to:
  /// **'+'**
  String get plusSign;

  /// No description provided for @multiplierValue.
  ///
  /// In en, this message translates to:
  /// **'{value}x'**
  String multiplierValue(String value);

  /// No description provided for @prestigeBonusLine.
  ///
  /// In en, this message translates to:
  /// **'+ {multiplier} {bonusLabel}'**
  String prestigeBonusLine(String multiplier, String bonusLabel);

  /// No description provided for @ratePerUnit.
  ///
  /// In en, this message translates to:
  /// **'{amount} / {unit}'**
  String ratePerUnit(String amount, String unit);

  /// No description provided for @productionRatePerSecond.
  ///
  /// In en, this message translates to:
  /// **'{rate}/s'**
  String productionRatePerSecond(String rate);

  /// No description provided for @currentOverPeak.
  ///
  /// In en, this message translates to:
  /// **'{current} / {peak}'**
  String currentOverPeak(String current, String peak);

  /// No description provided for @durationStatMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String durationStatMinutesSeconds(String minutes, String seconds);

  /// No description provided for @durationStatHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationStatHoursMinutes(String hours, String minutes);

  /// No description provided for @durationStatDaysHours.
  ///
  /// In en, this message translates to:
  /// **'{days}d {hours}h'**
  String durationStatDaysHours(String days, String hours);

  /// No description provided for @durationClockMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes}:{seconds}'**
  String durationClockMinutesSeconds(String minutes, String seconds);

  /// No description provided for @durationClockHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationClockHoursMinutes(String hours, String minutes);

  /// No description provided for @durationClockDaysHours.
  ///
  /// In en, this message translates to:
  /// **'{days}d {hours}h'**
  String durationClockDaysHours(String days, String hours);

  /// No description provided for @cells.
  ///
  /// In en, this message translates to:
  /// **'Cells'**
  String get cells;

  /// No description provided for @crafting.
  ///
  /// In en, this message translates to:
  /// **'Crafting'**
  String get crafting;

  /// No description provided for @craftingInterfaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Crafting interface'**
  String get craftingInterfaceTitle;

  /// No description provided for @craftingInterfaceOverview.
  ///
  /// In en, this message translates to:
  /// **'Combine reagents and a cell to craft new materials.'**
  String get craftingInterfaceOverview;

  /// No description provided for @craftingReagentSlot.
  ///
  /// In en, this message translates to:
  /// **'Reagent {index}'**
  String craftingReagentSlot(int index);

  /// No description provided for @craftingCellSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Cell'**
  String get craftingCellSlotTitle;

  /// No description provided for @craftingMainOutputSlot.
  ///
  /// In en, this message translates to:
  /// **'Main output'**
  String get craftingMainOutputSlot;

  /// No description provided for @craftingSlotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get craftingSlotEmpty;

  /// No description provided for @craftingQuantityMultiplier.
  ///
  /// In en, this message translates to:
  /// **'{count}×'**
  String craftingQuantityMultiplier(int count);

  /// No description provided for @craftingCostWithAmount.
  ///
  /// In en, this message translates to:
  /// **'Crafting cost: {amount}'**
  String craftingCostWithAmount(String amount);

  /// No description provided for @craftingTimeWithDuration.
  ///
  /// In en, this message translates to:
  /// **'Craft time: {duration}'**
  String craftingTimeWithDuration(String duration);

  /// No description provided for @craftingStartReaction.
  ///
  /// In en, this message translates to:
  /// **'Start reaction'**
  String get craftingStartReaction;

  /// No description provided for @craftingStopReaction.
  ///
  /// In en, this message translates to:
  /// **'Stop reaction'**
  String get craftingStopReaction;

  /// No description provided for @craftingClearInputs.
  ///
  /// In en, this message translates to:
  /// **'Clear inputs'**
  String get craftingClearInputs;

  /// No description provided for @craftingNotEnoughMaterials.
  ///
  /// In en, this message translates to:
  /// **'Not enough materials'**
  String get craftingNotEnoughMaterials;

  /// No description provided for @craftingNotEnoughEnergy.
  ///
  /// In en, this message translates to:
  /// **'Not enough energy'**
  String get craftingNotEnoughEnergy;

  /// No description provided for @craftingTargetAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get craftingTargetAmount;

  /// No description provided for @craftingSelectCellTitle.
  ///
  /// In en, this message translates to:
  /// **'Select cell'**
  String get craftingSelectCellTitle;

  /// No description provided for @craftingSelectCellOverview.
  ///
  /// In en, this message translates to:
  /// **'Choose a production cell for the bottom crafting slot.'**
  String get craftingSelectCellOverview;

  /// No description provided for @craftingClearCellSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear cell slot'**
  String get craftingClearCellSelection;

  /// No description provided for @craftingCellAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount}'**
  String craftingCellAmount(String amount);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support the Lab'**
  String get supportTitle;

  /// No description provided for @supportBody.
  ///
  /// In en, this message translates to:
  /// **'Idle Laboratory is free and local-first — no ads, no account wall. If the grind clicked for you, a one-time tip on Ko-fi helps fund more cells, lore, and polish. Totally optional; thank you either way.'**
  String get supportBody;

  /// No description provided for @supportTipCta.
  ///
  /// In en, this message translates to:
  /// **'Tip on Ko-fi'**
  String get supportTipCta;

  /// No description provided for @supportOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open Ko-fi. Check your connection and try again.'**
  String get supportOpenFailed;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send beta feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackBody.
  ///
  /// In en, this message translates to:
  /// **'Found a bug, awkward UX, or balance oddity? Send a note (and optional screenshots). It goes to the developer — no account required.'**
  String get feedbackBody;

  /// No description provided for @feedbackPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'We attach app version, platform, OS, and device model. Name, email, and screenshots are optional. Screenshots are uploaded to a temporary public host so we can review them; your save is not uploaded.'**
  String get feedbackPrivacyNote;

  /// No description provided for @feedbackCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get feedbackCategoryLabel;

  /// No description provided for @feedbackCategoryBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get feedbackCategoryBug;

  /// No description provided for @feedbackCategoryBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get feedbackCategoryBalance;

  /// No description provided for @feedbackCategoryUx.
  ///
  /// In en, this message translates to:
  /// **'UX'**
  String get feedbackCategoryUx;

  /// No description provided for @feedbackCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackCategoryOther;

  /// No description provided for @feedbackNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get feedbackNameLabel;

  /// No description provided for @feedbackNameHint.
  ///
  /// In en, this message translates to:
  /// **'How should we call you?'**
  String get feedbackNameHint;

  /// No description provided for @feedbackEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get feedbackEmailLabel;

  /// No description provided for @feedbackEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Only if you want a reply'**
  String get feedbackEmailHint;

  /// No description provided for @feedbackMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get feedbackMessageLabel;

  /// No description provided for @feedbackMessageHint.
  ///
  /// In en, this message translates to:
  /// **'What happened? Steps to reproduce help a lot.'**
  String get feedbackMessageHint;

  /// No description provided for @feedbackNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name is too long.'**
  String get feedbackNameTooLong;

  /// No description provided for @feedbackEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email, or leave it blank.'**
  String get feedbackEmailInvalid;

  /// No description provided for @feedbackAttachmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Screenshots (optional, up to 3)'**
  String get feedbackAttachmentsLabel;

  /// No description provided for @feedbackAddImage.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get feedbackAddImage;

  /// No description provided for @feedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackSend;

  /// No description provided for @feedbackSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get feedbackSending;

  /// No description provided for @feedbackSendSuccess.
  ///
  /// In en, this message translates to:
  /// **'Thanks — feedback sent.'**
  String get feedbackSendSuccess;

  /// No description provided for @feedbackSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send feedback. Check your connection and try again.'**
  String get feedbackSendFailed;

  /// No description provided for @feedbackSendFailedQueued.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send right now. Your message is queued — tap Retry when you’re online.'**
  String get feedbackSendFailedQueued;

  /// No description provided for @feedbackRetryQueued.
  ///
  /// In en, this message translates to:
  /// **'Retry queued send'**
  String get feedbackRetryQueued;

  /// No description provided for @feedbackNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Feedback endpoint isn’t configured for this build (FEEDBACK_FORM_URL).'**
  String get feedbackNotConfigured;

  /// No description provided for @feedbackMessageTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please write a bit more detail (at least a short sentence).'**
  String get feedbackMessageTooShort;

  /// No description provided for @feedbackMessageTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message is too long — try shortening it.'**
  String get feedbackMessageTooLong;

  /// No description provided for @feedbackTooManyAttachments.
  ///
  /// In en, this message translates to:
  /// **'You can attach up to 3 images.'**
  String get feedbackTooManyAttachments;

  /// No description provided for @feedbackAttachmentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That image is too large (max 2 MB each).'**
  String get feedbackAttachmentTooLarge;

  /// No description provided for @feedbackAttachmentUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t upload screenshots, so nothing was sent. Check your connection and try again.'**
  String get feedbackAttachmentUploadFailed;

  /// No description provided for @feedbackCooldown.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment before sending again.'**
  String get feedbackCooldown;

  /// No description provided for @energyCells.
  ///
  /// In en, this message translates to:
  /// **'Energy Cells'**
  String get energyCells;

  /// No description provided for @production.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get production;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @storageInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Material storage'**
  String get storageInventoryTitle;

  /// No description provided for @storageInventoryOverview.
  ///
  /// In en, this message translates to:
  /// **'Crafted materials are kept here for research merges and future reactions.'**
  String get storageInventoryOverview;

  /// No description provided for @research.
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get research;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @overviewLoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Laboratory Lore'**
  String get overviewLoreTitle;

  /// No description provided for @overviewLoreBody.
  ///
  /// In en, this message translates to:
  /// **'You are an apprentice alchemist in a hidden laboratory, taken under the magician\'s wing. Beyond these walls the world grows thin and brittle — storms of energy crack where they should not, and light fades from places that once thrived.\n\nYour craft is steady work: grow energy cells, refine reagents, and climb the Research Tree one careful reaction at a time. Prestige when you must; each reset sharpens the laboratory\'s permanent power.\n\nTrust the process. Every spark you farm and every merge you complete brings the magician\'s great work — and hope for the world — closer to completion.'**
  String get overviewLoreBody;

  /// No description provided for @overviewQuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Quest: Craft the Bloodstone of Dominion'**
  String get overviewQuestTitle;

  /// No description provided for @overviewQuestDesc.
  ///
  /// In en, this message translates to:
  /// **'Reach the summit of the Research Tree and forge the legendary Bloodstone — the relic the magician claims will restore balance to the world.'**
  String get overviewQuestDesc;

  /// No description provided for @overviewTutorialTitle.
  ///
  /// In en, this message translates to:
  /// **'Tutorial Access'**
  String get overviewTutorialTitle;

  /// No description provided for @overviewTutorialDesc.
  ///
  /// In en, this message translates to:
  /// **'Need a refresher? Replay the prologue and the guided tour of your laboratory.'**
  String get overviewTutorialDesc;

  /// No description provided for @overviewReplayTutorial.
  ///
  /// In en, this message translates to:
  /// **'Replay Tutorial'**
  String get overviewReplayTutorial;

  /// No description provided for @basicEnergyCell.
  ///
  /// In en, this message translates to:
  /// **'Basic Energy Cell'**
  String get basicEnergyCell;

  /// No description provided for @heatCell.
  ///
  /// In en, this message translates to:
  /// **'Heat Cell'**
  String get heatCell;

  /// No description provided for @iceCell.
  ///
  /// In en, this message translates to:
  /// **'Ice Cell'**
  String get iceCell;

  /// No description provided for @steamCell.
  ///
  /// In en, this message translates to:
  /// **'Steam Cell'**
  String get steamCell;

  /// No description provided for @magneticCell.
  ///
  /// In en, this message translates to:
  /// **'Magnetic Cell'**
  String get magneticCell;

  /// No description provided for @lightCell.
  ///
  /// In en, this message translates to:
  /// **'Light Cell'**
  String get lightCell;

  /// No description provided for @crystallineCell.
  ///
  /// In en, this message translates to:
  /// **'Crystalline Cell'**
  String get crystallineCell;

  /// No description provided for @molecularCell.
  ///
  /// In en, this message translates to:
  /// **'Molecular Cell'**
  String get molecularCell;

  /// No description provided for @bacterialCell.
  ///
  /// In en, this message translates to:
  /// **'Bacterial Cell'**
  String get bacterialCell;

  /// No description provided for @geneticCell.
  ///
  /// In en, this message translates to:
  /// **'Genetic Cell'**
  String get geneticCell;

  /// No description provided for @bloodCell.
  ///
  /// In en, this message translates to:
  /// **'Blood Cell'**
  String get bloodCell;

  /// No description provided for @bioCell.
  ///
  /// In en, this message translates to:
  /// **'Bio Cell'**
  String get bioCell;

  /// No description provided for @radiationCell.
  ///
  /// In en, this message translates to:
  /// **'Radiation Cell'**
  String get radiationCell;

  /// No description provided for @nuclearCell.
  ///
  /// In en, this message translates to:
  /// **'Nuclear Cell'**
  String get nuclearCell;

  /// No description provided for @plasmaCell.
  ///
  /// In en, this message translates to:
  /// **'Plasma Cell'**
  String get plasmaCell;

  /// No description provided for @darkMatterCell.
  ///
  /// In en, this message translates to:
  /// **'Dark Matter Cell'**
  String get darkMatterCell;

  /// No description provided for @energyType.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get energyType;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @unlockMoreCells.
  ///
  /// In en, this message translates to:
  /// **'Unlock more cells by\nupgrading further.'**
  String get unlockMoreCells;

  /// No description provided for @sec.
  ///
  /// In en, this message translates to:
  /// **'sec'**
  String get sec;

  /// No description provided for @s.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get s;

  /// No description provided for @unlockAt.
  ///
  /// In en, this message translates to:
  /// **'Unlock at'**
  String get unlockAt;

  /// No description provided for @maxLvl.
  ///
  /// In en, this message translates to:
  /// **'Max Lvl'**
  String get maxLvl;

  /// No description provided for @nextLvl.
  ///
  /// In en, this message translates to:
  /// **'Next Lvl'**
  String get nextLvl;

  /// No description provided for @prestige.
  ///
  /// In en, this message translates to:
  /// **'Prestige'**
  String get prestige;

  /// No description provided for @prestigeMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Prestige Multiplier'**
  String get prestigeMultiplier;

  /// No description provided for @currentMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentMultiplier;

  /// No description provided for @nextPrestige.
  ///
  /// In en, this message translates to:
  /// **'Next Prestige'**
  String get nextPrestige;

  /// No description provided for @totalEnergy.
  ///
  /// In en, this message translates to:
  /// **'Total Energy'**
  String get totalEnergy;

  /// No description provided for @prestigeRequirement.
  ///
  /// In en, this message translates to:
  /// **'Requirement'**
  String get prestigeRequirement;

  /// No description provided for @prestigeBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus Multiplier'**
  String get prestigeBonus;

  /// No description provided for @prestigeButton.
  ///
  /// In en, this message translates to:
  /// **'Prestige Now'**
  String get prestigeButton;

  /// No description provided for @prestigeLocked.
  ///
  /// In en, this message translates to:
  /// **'Reach {requirement} to unlock'**
  String prestigeLocked(Object requirement);

  /// No description provided for @prestigeDescription.
  ///
  /// In en, this message translates to:
  /// **'Reset progress for permanent EPS multiplier'**
  String get prestigeDescription;

  /// No description provided for @prestigeResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Prestige'**
  String get prestigeResetTitle;

  /// No description provided for @prestigeResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will reset all prestige progress to zero. Continue?'**
  String get prestigeResetConfirm;

  /// No description provided for @tutorialWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Idle Laboratory!'**
  String get tutorialWelcomeTitle;

  /// No description provided for @tutorialWelcomeDesc.
  ///
  /// In en, this message translates to:
  /// **'You are an apprentice alchemist in this laboratory. Produce energy, craft materials, and follow the magician\'s guidance — every spark matters.'**
  String get tutorialWelcomeDesc;

  /// No description provided for @prologueStep1Title.
  ///
  /// In en, this message translates to:
  /// **'A New Laboratory'**
  String get prologueStep1Title;

  /// No description provided for @prologueStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Welcome, apprentice. I am the keeper of this place — titles matter less than the work ahead.\n\nI have searched long for someone with steady hands and a curious mind. Beyond these walls the world grows thin and brittle: storms of energy crack where they should not, and light fades from places that once thrived.\n\nTogether, I believe we can mend it.'**
  String get prologueStep1Desc;

  /// No description provided for @prologueStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Our Shared Purpose'**
  String get prologueStep2Title;

  /// No description provided for @prologueStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Here you will grow energy cells, craft reagents, and climb the Research Tree — one careful reaction at a time.\n\nAt its summit sleeps a relic of immense promise: the Bloodstone of Dominion. Legends say it can restore balance — seal wounds in the land, quiet chaos, and open a kinder age.\n\nI will guide you. Trust the process. Every spark you farm, every merge you complete, brings that stone — and hope — closer.'**
  String get prologueStep2Desc;

  /// No description provided for @prologueNext.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get prologueNext;

  /// No description provided for @prologueBegin.
  ///
  /// In en, this message translates to:
  /// **'BEGIN'**
  String get prologueBegin;

  /// No description provided for @tutorialEnergyTitle.
  ///
  /// In en, this message translates to:
  /// **'Energy & EPS'**
  String get tutorialEnergyTitle;

  /// No description provided for @tutorialEnergyDesc.
  ///
  /// In en, this message translates to:
  /// **'This section shows your total Energy Units (EU) and your current Energy Per Second (EPS). Energy is the lifeblood of your laboratory.'**
  String get tutorialEnergyDesc;

  /// No description provided for @tutorialMainNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Main Navigation'**
  String get tutorialMainNavTitle;

  /// No description provided for @tutorialMainNavDesc.
  ///
  /// In en, this message translates to:
  /// **'Use this sidebar to switch between different areas of your laboratory: Cells, Crafting, Storage, and more.'**
  String get tutorialMainNavDesc;

  /// No description provided for @tutorialSubTabsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sub-Tabs'**
  String get tutorialSubTabsTitle;

  /// No description provided for @tutorialSubTabsDesc.
  ///
  /// In en, this message translates to:
  /// **'Each main section has sub-tabs. For example, in the Cells section, you can switch between Energy Cells, Production, and Overview.'**
  String get tutorialSubTabsDesc;

  /// No description provided for @tutorialCellsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Energy Cells'**
  String get tutorialCellsListTitle;

  /// No description provided for @tutorialCellsListDesc.
  ///
  /// In en, this message translates to:
  /// **'Here you can see your energy cells. Level them up to increase your EPS. Each cell type has unique properties.'**
  String get tutorialCellsListDesc;

  /// No description provided for @tutorialPrestigeTitle.
  ///
  /// In en, this message translates to:
  /// **'Prestige'**
  String get tutorialPrestigeTitle;

  /// No description provided for @tutorialPrestigeDesc.
  ///
  /// In en, this message translates to:
  /// **'When you reach enough energy, you can Prestige. This resets your progress but gives you a permanent multiplier to your EPS.'**
  String get tutorialPrestigeDesc;

  /// No description provided for @tutorialNext.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get tutorialNext;

  /// No description provided for @tutorialSkip.
  ///
  /// In en, this message translates to:
  /// **'SKIP'**
  String get tutorialSkip;

  /// No description provided for @tutorialProductionTitle.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get tutorialProductionTitle;

  /// No description provided for @tutorialProductionDesc.
  ///
  /// In en, this message translates to:
  /// **'In this tab, your cells automatically generate more of themselves over time. You can accelerate this process by spending energy to upgrade each cell\'s level.'**
  String get tutorialProductionDesc;

  /// No description provided for @tutorialCraftingTitle.
  ///
  /// In en, this message translates to:
  /// **'Crafting Interface'**
  String get tutorialCraftingTitle;

  /// No description provided for @tutorialCraftingDesc.
  ///
  /// In en, this message translates to:
  /// **'This is where you combine your resources to create advanced materials. You can use cells and other materials as reagents to run powerful reactions.'**
  String get tutorialCraftingDesc;

  /// No description provided for @tutorialCraftingCellSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Cell Slot'**
  String get tutorialCraftingCellSlotTitle;

  /// No description provided for @tutorialCraftingCellSlotDesc.
  ///
  /// In en, this message translates to:
  /// **'The bottom slot is specifically for energy cells. Some recipes require a certain amount of a specific cell type to proceed.'**
  String get tutorialCraftingCellSlotDesc;

  /// No description provided for @tutorialCraftingMaterialSlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Material Slots'**
  String get tutorialCraftingMaterialSlotsTitle;

  /// No description provided for @tutorialCraftingMaterialSlotsDesc.
  ///
  /// In en, this message translates to:
  /// **'The two upper slots are for research materials. Combine different materials here to discover higher-tier resources.'**
  String get tutorialCraftingMaterialSlotsDesc;

  /// No description provided for @tutorialCraftingOutputSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Output Slot'**
  String get tutorialCraftingOutputSlotTitle;

  /// No description provided for @tutorialCraftingOutputSlotDesc.
  ///
  /// In en, this message translates to:
  /// **'The result of your crafting reaction will appear here. Tap it to start the reaction once all reagents are placed.'**
  String get tutorialCraftingOutputSlotDesc;

  /// No description provided for @tutorialCraftingInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Reaction Info'**
  String get tutorialCraftingInfoTitle;

  /// No description provided for @tutorialCraftingInfoDesc.
  ///
  /// In en, this message translates to:
  /// **'Here you can see the energy cost, time required, and the target amount for your reaction. Use the \'Start reaction\' button to begin.'**
  String get tutorialCraftingInfoDesc;

  /// No description provided for @tutorialStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Material Storage'**
  String get tutorialStorageTitle;

  /// No description provided for @tutorialStorageDesc.
  ///
  /// In en, this message translates to:
  /// **'All your crafted materials are stored here. You can see your current inventory and use these materials for further research and crafting.'**
  String get tutorialStorageDesc;

  /// No description provided for @tutorialResearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Research Tree'**
  String get tutorialResearchTitle;

  /// No description provided for @tutorialResearchDesc.
  ///
  /// In en, this message translates to:
  /// **'The Research Tree shows the path to the ultimate alchemical goals. Discover new materials by merging lower-tier ones in the crafting interface.'**
  String get tutorialResearchDesc;

  /// No description provided for @tutorialResearchGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'The Ultimate Goal'**
  String get tutorialResearchGoalTitle;

  /// No description provided for @tutorialResearchGoalDesc.
  ///
  /// In en, this message translates to:
  /// **'At the peak of the Research Tree waits the Bloodstone of Dominion. With it, the magician believes we can reshape the world — heal what is broken, open paths once closed, and finally achieve what ordinary power never could. Your journey leads here.'**
  String get tutorialResearchGoalDesc;

  /// No description provided for @endingRevealTitle.
  ///
  /// In en, this message translates to:
  /// **'The Mask Falls'**
  String get endingRevealTitle;

  /// No description provided for @endingRevealDesc.
  ///
  /// In en, this message translates to:
  /// **'Ah… at last. You have done it. The Bloodstone of Dominion is mine!\n\nDid you truly think I sought this gem to mend the world? How charming. While you farmed, merged, and trusted me, I only needed a willing pair of hands.\n\nNow the stone answers to me — and with it, I shall bend kingdoms, silence rivals, and claim dominion over all. Your laboratory was never a sanctuary.\n\nIt was my forge.'**
  String get endingRevealDesc;

  /// No description provided for @endingRevealContinue.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE'**
  String get endingRevealContinue;

  /// No description provided for @endingToBeContinuedTitle.
  ///
  /// In en, this message translates to:
  /// **'To Be Continued'**
  String get endingToBeContinuedTitle;

  /// No description provided for @endingToBeContinuedDesc.
  ///
  /// In en, this message translates to:
  /// **'The Bloodstone has awakened a darker chapter… but that tale belongs to another time.\n\nThank you for playing Idle Laboratory.'**
  String get endingToBeContinuedDesc;

  /// No description provided for @endingToBeContinuedClose.
  ///
  /// In en, this message translates to:
  /// **'CLOSE'**
  String get endingToBeContinuedClose;

  /// No description provided for @storyBeatDarkMatterUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'An Unusual Curiosity'**
  String get storyBeatDarkMatterUnlockTitle;

  /// No description provided for @storyBeatDarkMatterUnlockDesc.
  ///
  /// In en, this message translates to:
  /// **'Dark matter… remarkable. You have opened the final frontier of the cell lattice — and I confess, this energy intrigues me personally.\n\nNot merely as your guide, but as one who has studied the hidden currents of the world. Press on. I wish to see what this curious power reveals.'**
  String get storyBeatDarkMatterUnlockDesc;

  /// No description provided for @storyBeatDarkMatterProductionMaxTitle.
  ///
  /// In en, this message translates to:
  /// **'Pushed to the Limit'**
  String get storyBeatDarkMatterProductionMaxTitle;

  /// No description provided for @storyBeatDarkMatterProductionMaxDesc.
  ///
  /// In en, this message translates to:
  /// **'Maximum acceleration on the dark matter line — excellent. The throughput you have coaxed from it is… satisfying.\n\nDo not mistake my enthusiasm for mere mentorship. There is a hunger in this work that suits us both. More. Always more.'**
  String get storyBeatDarkMatterProductionMaxDesc;

  /// No description provided for @storyBeatBloodDropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crimson Reagent'**
  String get storyBeatBloodDropTitle;

  /// No description provided for @storyBeatBloodDropDesc.
  ///
  /// In en, this message translates to:
  /// **'Blood drop… life distilled into reagent. You have crossed a threshold few laboratories ever reach.\n\nI feel it — a thread of vital force, answerable to the right will. Continue your craft. We are gathering something far greater than raw materials.'**
  String get storyBeatBloodDropDesc;

  /// No description provided for @storyBeatAbyssalHeartTitle.
  ///
  /// In en, this message translates to:
  /// **'The Depths Answer'**
  String get storyBeatAbyssalHeartTitle;

  /// No description provided for @storyBeatAbyssalHeartDesc.
  ///
  /// In en, this message translates to:
  /// **'The Abyssal Heart… at last it beats in your vault. Can you sense it? Power no longer distant — close enough to taste.\n\nI am… pleased. More than pleased. Stay the course, partner. What we are building will soon be within my — our grasp.'**
  String get storyBeatAbyssalHeartDesc;

  /// No description provided for @storyLoreContinue.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE'**
  String get storyLoreContinue;

  /// No description provided for @prologueDialogBarrierLabel.
  ///
  /// In en, this message translates to:
  /// **'Prologue'**
  String get prologueDialogBarrierLabel;

  /// No description provided for @storyLoreDialogBarrierLabel.
  ///
  /// In en, this message translates to:
  /// **'Story lore'**
  String get storyLoreDialogBarrierLabel;

  /// No description provided for @endingRevealDialogBarrierLabel.
  ///
  /// In en, this message translates to:
  /// **'Ending reveal'**
  String get endingRevealDialogBarrierLabel;

  /// No description provided for @debugCraftBloodstone.
  ///
  /// In en, this message translates to:
  /// **'Debug: Craft Bloodstone'**
  String get debugCraftBloodstone;

  /// No description provided for @debugTriggerTestAchievement.
  ///
  /// In en, this message translates to:
  /// **'Debug: Trigger Test Achievement'**
  String get debugTriggerTestAchievement;

  /// No description provided for @debugTriggerFeedbackToast.
  ///
  /// In en, this message translates to:
  /// **'Debug: Trigger Feedback Toast'**
  String get debugTriggerFeedbackToast;

  /// No description provided for @debugStoryBeatDarkMatterUnlock.
  ///
  /// In en, this message translates to:
  /// **'Debug: Lore — Dark Matter Unlock'**
  String get debugStoryBeatDarkMatterUnlock;

  /// No description provided for @debugStoryBeatDarkMatterProductionMax.
  ///
  /// In en, this message translates to:
  /// **'Debug: Lore — Dark Matter Prod Max'**
  String get debugStoryBeatDarkMatterProductionMax;

  /// No description provided for @debugStoryBeatBloodDrop.
  ///
  /// In en, this message translates to:
  /// **'Debug: Lore — First Blood Drop'**
  String get debugStoryBeatBloodDrop;

  /// No description provided for @debugStoryBeatAbyssalHeart.
  ///
  /// In en, this message translates to:
  /// **'Debug: Lore — Abyssal Heart'**
  String get debugStoryBeatAbyssalHeart;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @productionRate.
  ///
  /// In en, this message translates to:
  /// **'Production Rate'**
  String get productionRate;

  /// No description provided for @cellsPerSec.
  ///
  /// In en, this message translates to:
  /// **'cells/s'**
  String get cellsPerSec;

  /// No description provided for @energyPerSec.
  ///
  /// In en, this message translates to:
  /// **'EU/s'**
  String get energyPerSec;

  /// No description provided for @totalProduction.
  ///
  /// In en, this message translates to:
  /// **'Total Production'**
  String get totalProduction;

  /// No description provided for @productionOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview of automated cell generation'**
  String get productionOverview;

  /// No description provided for @totalContribution.
  ///
  /// In en, this message translates to:
  /// **'Total contribution from production: {amount} {unit}'**
  String totalContribution(Object amount, Object unit);

  /// No description provided for @accelerate.
  ///
  /// In en, this message translates to:
  /// **'Accelerate'**
  String get accelerate;

  /// No description provided for @accelerateMax.
  ///
  /// In en, this message translates to:
  /// **'Accelerate max'**
  String get accelerateMax;

  /// No description provided for @accelerationCost.
  ///
  /// In en, this message translates to:
  /// **'Cost: {amount}'**
  String accelerationCost(Object amount);

  /// No description provided for @cellProductionRate.
  ///
  /// In en, this message translates to:
  /// **'{amount} {unit}'**
  String cellProductionRate(Object amount, Object unit);

  /// No description provided for @lvl.
  ///
  /// In en, this message translates to:
  /// **'lvl'**
  String get lvl;

  /// No description provided for @researchMaterialCraftSection.
  ///
  /// In en, this message translates to:
  /// **'How to craft'**
  String get researchMaterialCraftSection;

  /// No description provided for @researchMaterialCraftFromCell.
  ///
  /// In en, this message translates to:
  /// **'Place {amount} {cellName} in the bottom crafting slot (Cell). Leave the two upper reagent slots empty.'**
  String researchMaterialCraftFromCell(String amount, String cellName);

  /// No description provided for @researchMaterialCraftMerge.
  ///
  /// In en, this message translates to:
  /// **'Place {leftMaterial} and {rightMaterial} in the two upper reagent slots, then run the reaction.'**
  String researchMaterialCraftMerge(String leftMaterial, String rightMaterial);

  /// No description provided for @researchMaterialCellCost.
  ///
  /// In en, this message translates to:
  /// **'Cell cost'**
  String get researchMaterialCellCost;

  /// No description provided for @researchMaterialClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get researchMaterialClose;

  /// No description provided for @researchEnergyCore.
  ///
  /// In en, this message translates to:
  /// **'Energy Core'**
  String get researchEnergyCore;

  /// No description provided for @researchEnergyCoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Stabilized EU crystallized from a basic energy cell reaction.'**
  String get researchEnergyCoreDesc;

  /// No description provided for @researchHeatShard.
  ///
  /// In en, this message translates to:
  /// **'Heat Shard'**
  String get researchHeatShard;

  /// No description provided for @researchHeatShardDesc.
  ///
  /// In en, this message translates to:
  /// **'Obsidian shard forged from concentrated thermal cell output.'**
  String get researchHeatShardDesc;

  /// No description provided for @researchFrostCrystal.
  ///
  /// In en, this message translates to:
  /// **'Frost Crystal'**
  String get researchFrostCrystal;

  /// No description provided for @researchFrostCrystalDesc.
  ///
  /// In en, this message translates to:
  /// **'Permafrost lattice distilled from ice cell emissions.'**
  String get researchFrostCrystalDesc;

  /// No description provided for @researchSteamEssence.
  ///
  /// In en, this message translates to:
  /// **'Steam Essence'**
  String get researchSteamEssence;

  /// No description provided for @researchSteamEssenceDesc.
  ///
  /// In en, this message translates to:
  /// **'Condensed vapor orb captured from steam cell exhaust.'**
  String get researchSteamEssenceDesc;

  /// No description provided for @researchMagneticOre.
  ///
  /// In en, this message translates to:
  /// **'Magnetic Ore'**
  String get researchMagneticOre;

  /// No description provided for @researchMagneticOreDesc.
  ///
  /// In en, this message translates to:
  /// **'Ferromagnetic chunks aligned by a magnetic cell field.'**
  String get researchMagneticOreDesc;

  /// No description provided for @researchLightFragment.
  ///
  /// In en, this message translates to:
  /// **'Light Fragment'**
  String get researchLightFragment;

  /// No description provided for @researchLightFragmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Prismatic shard refracted from a light cell beam.'**
  String get researchLightFragmentDesc;

  /// No description provided for @researchCrystalChunk.
  ///
  /// In en, this message translates to:
  /// **'Crystal Chunk'**
  String get researchCrystalChunk;

  /// No description provided for @researchCrystalChunkDesc.
  ///
  /// In en, this message translates to:
  /// **'Violet geometric mass grown inside a crystalline cell.'**
  String get researchCrystalChunkDesc;

  /// No description provided for @researchMolecularGel.
  ///
  /// In en, this message translates to:
  /// **'Molecular Gel'**
  String get researchMolecularGel;

  /// No description provided for @researchMolecularGelDesc.
  ///
  /// In en, this message translates to:
  /// **'Neon gel lattice synthesized in a molecular cell.'**
  String get researchMolecularGelDesc;

  /// No description provided for @researchBacterialSample.
  ///
  /// In en, this message translates to:
  /// **'Bacterial Sample'**
  String get researchBacterialSample;

  /// No description provided for @researchBacterialSampleDesc.
  ///
  /// In en, this message translates to:
  /// **'Sterile colony disc cultured in a bacterial cell.'**
  String get researchBacterialSampleDesc;

  /// No description provided for @researchDnaStrand.
  ///
  /// In en, this message translates to:
  /// **'DNA Strand'**
  String get researchDnaStrand;

  /// No description provided for @researchDnaStrandDesc.
  ///
  /// In en, this message translates to:
  /// **'Bioluminescent helix extracted from a genetic cell.'**
  String get researchDnaStrandDesc;

  /// No description provided for @researchBloodDrop.
  ///
  /// In en, this message translates to:
  /// **'Blood Drop'**
  String get researchBloodDrop;

  /// No description provided for @researchBloodDropDesc.
  ///
  /// In en, this message translates to:
  /// **'Viscous crimson sample drawn from a blood cell core.'**
  String get researchBloodDropDesc;

  /// No description provided for @researchBioMass.
  ///
  /// In en, this message translates to:
  /// **'Bio Mass'**
  String get researchBioMass;

  /// No description provided for @researchBioMassDesc.
  ///
  /// In en, this message translates to:
  /// **'Organic tissue lump harvested from a bio cell chamber.'**
  String get researchBioMassDesc;

  /// No description provided for @researchRadiationDust.
  ///
  /// In en, this message translates to:
  /// **'Radiation Dust'**
  String get researchRadiationDust;

  /// No description provided for @researchRadiationDustDesc.
  ///
  /// In en, this message translates to:
  /// **'Hazardous powder collected from a radiation cell leak.'**
  String get researchRadiationDustDesc;

  /// No description provided for @researchUraniumCore.
  ///
  /// In en, this message translates to:
  /// **'Uranium Core'**
  String get researchUraniumCore;

  /// No description provided for @researchUraniumCoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Dense radioactive sphere refined in a nuclear cell.'**
  String get researchUraniumCoreDesc;

  /// No description provided for @researchPlasmaOrb.
  ///
  /// In en, this message translates to:
  /// **'Plasma Orb'**
  String get researchPlasmaOrb;

  /// No description provided for @researchPlasmaOrbDesc.
  ///
  /// In en, this message translates to:
  /// **'Arcing plasma sphere contained by a plasma cell.'**
  String get researchPlasmaOrbDesc;

  /// No description provided for @researchDarkMatterFragment.
  ///
  /// In en, this message translates to:
  /// **'Dark Matter Fragment'**
  String get researchDarkMatterFragment;

  /// No description provided for @researchDarkMatterFragmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Light-bending shard isolated in a dark matter cell.'**
  String get researchDarkMatterFragmentDesc;

  /// No description provided for @researchThermalCore.
  ///
  /// In en, this message translates to:
  /// **'Thermal Core'**
  String get researchThermalCore;

  /// No description provided for @researchThermalCoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Hybrid hot-cold core merged from heat and frost reagents.'**
  String get researchThermalCoreDesc;

  /// No description provided for @researchPhaseCrystal.
  ///
  /// In en, this message translates to:
  /// **'Phase Crystal'**
  String get researchPhaseCrystal;

  /// No description provided for @researchPhaseCrystalDesc.
  ///
  /// In en, this message translates to:
  /// **'Matter that shifts between solid, liquid, and gas states.'**
  String get researchPhaseCrystalDesc;

  /// No description provided for @researchPhotonCore.
  ///
  /// In en, this message translates to:
  /// **'Photon Core'**
  String get researchPhotonCore;

  /// No description provided for @researchPhotonCoreDesc.
  ///
  /// In en, this message translates to:
  /// **'White-gold luminous core woven from light and crystal reagents.'**
  String get researchPhotonCoreDesc;

  /// No description provided for @researchStructuredMatter.
  ///
  /// In en, this message translates to:
  /// **'Structured Matter'**
  String get researchStructuredMatter;

  /// No description provided for @researchStructuredMatterDesc.
  ///
  /// In en, this message translates to:
  /// **'Nanoscale lattice block from molecular and bacterial samples.'**
  String get researchStructuredMatterDesc;

  /// No description provided for @researchSynapticLattice.
  ///
  /// In en, this message translates to:
  /// **'Synaptic Lattice'**
  String get researchSynapticLattice;

  /// No description provided for @researchSynapticLatticeDesc.
  ///
  /// In en, this message translates to:
  /// **'Neural energy mesh grown from genetic and blood reagents.'**
  String get researchSynapticLatticeDesc;

  /// No description provided for @researchOrganicCore.
  ///
  /// In en, this message translates to:
  /// **'Organic Core'**
  String get researchOrganicCore;

  /// No description provided for @researchOrganicCoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Seed-like organic sphere from bio and radiation materials.'**
  String get researchOrganicCoreDesc;

  /// No description provided for @researchNuclearMass.
  ///
  /// In en, this message translates to:
  /// **'Nuclear Mass'**
  String get researchNuclearMass;

  /// No description provided for @researchNuclearMassDesc.
  ///
  /// In en, this message translates to:
  /// **'Unstable dense mass fused from uranium and plasma cores.'**
  String get researchNuclearMassDesc;

  /// No description provided for @researchVoidPlasma.
  ///
  /// In en, this message translates to:
  /// **'Void Plasma'**
  String get researchVoidPlasma;

  /// No description provided for @researchVoidPlasmaDesc.
  ///
  /// In en, this message translates to:
  /// **'Void-touched plasma orb from dark matter and thermal reagents.'**
  String get researchVoidPlasmaDesc;

  /// No description provided for @researchEntropyCore.
  ///
  /// In en, this message translates to:
  /// **'Entropy Core'**
  String get researchEntropyCore;

  /// No description provided for @researchEntropyCoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Crumbling geometric solid decaying through phase and photon matter.'**
  String get researchEntropyCoreDesc;

  /// No description provided for @researchQuantumMatrix.
  ///
  /// In en, this message translates to:
  /// **'Quantum Matrix'**
  String get researchQuantumMatrix;

  /// No description provided for @researchQuantumMatrixDesc.
  ///
  /// In en, this message translates to:
  /// **'Probability lattice woven from structured and synaptic matter.'**
  String get researchQuantumMatrixDesc;

  /// No description provided for @researchPrimalOrganism.
  ///
  /// In en, this message translates to:
  /// **'Primal Organism'**
  String get researchPrimalOrganism;

  /// No description provided for @researchPrimalOrganismDesc.
  ///
  /// In en, this message translates to:
  /// **'Ancient micro-organism preserved from organic and nuclear mass.'**
  String get researchPrimalOrganismDesc;

  /// No description provided for @researchAnnihilationCore.
  ///
  /// In en, this message translates to:
  /// **'Annihilation Core'**
  String get researchAnnihilationCore;

  /// No description provided for @researchAnnihilationCoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Matter-antimatter seam forged from void plasma and entropy.'**
  String get researchAnnihilationCoreDesc;

  /// No description provided for @researchRealityEngine.
  ///
  /// In en, this message translates to:
  /// **'Reality Engine'**
  String get researchRealityEngine;

  /// No description provided for @researchRealityEngineDesc.
  ///
  /// In en, this message translates to:
  /// **'Cosmic mechanism built from quantum and primal reagents.'**
  String get researchRealityEngineDesc;

  /// No description provided for @researchAbyssalHeart.
  ///
  /// In en, this message translates to:
  /// **'Abyssal Heart'**
  String get researchAbyssalHeart;

  /// No description provided for @researchAbyssalHeartDesc.
  ///
  /// In en, this message translates to:
  /// **'Dark pulsing heart merged from annihilation and reality cores.'**
  String get researchAbyssalHeartDesc;

  /// No description provided for @researchBloodstoneOfDominion.
  ///
  /// In en, this message translates to:
  /// **'Bloodstone of Dominion'**
  String get researchBloodstoneOfDominion;

  /// No description provided for @researchBloodstoneOfDominionDesc.
  ///
  /// In en, this message translates to:
  /// **'A legendary crowned gem at the apex of the research tree — said to grant the power to reshape destiny itself.'**
  String get researchBloodstoneOfDominionDesc;

  /// No description provided for @statsSectionTime.
  ///
  /// In en, this message translates to:
  /// **'Time & Sessions'**
  String get statsSectionTime;

  /// No description provided for @statsSectionEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get statsSectionEnergy;

  /// No description provided for @statsSectionCells.
  ///
  /// In en, this message translates to:
  /// **'Cells'**
  String get statsSectionCells;

  /// No description provided for @statsSectionProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get statsSectionProduction;

  /// No description provided for @statsSectionCrafting.
  ///
  /// In en, this message translates to:
  /// **'Crafting & Research'**
  String get statsSectionCrafting;

  /// No description provided for @statsSectionPrestige.
  ///
  /// In en, this message translates to:
  /// **'Prestige'**
  String get statsSectionPrestige;

  /// No description provided for @statsTotalPlayTime.
  ///
  /// In en, this message translates to:
  /// **'Total play time'**
  String get statsTotalPlayTime;

  /// No description provided for @statsSessionsStarted.
  ///
  /// In en, this message translates to:
  /// **'Sessions started'**
  String get statsSessionsStarted;

  /// No description provided for @statsLongestSession.
  ///
  /// In en, this message translates to:
  /// **'Longest continuous session'**
  String get statsLongestSession;

  /// No description provided for @statsFirstLaunchDate.
  ///
  /// In en, this message translates to:
  /// **'First launch date'**
  String get statsFirstLaunchDate;

  /// No description provided for @statsDaysSinceFirstLaunch.
  ///
  /// In en, this message translates to:
  /// **'Days since first launch'**
  String get statsDaysSinceFirstLaunch;

  /// No description provided for @statsLifetimeEnergyGenerated.
  ///
  /// In en, this message translates to:
  /// **'Lifetime energy generated'**
  String get statsLifetimeEnergyGenerated;

  /// No description provided for @statsLifetimeEnergySpent.
  ///
  /// In en, this message translates to:
  /// **'Lifetime energy spent'**
  String get statsLifetimeEnergySpent;

  /// No description provided for @statsPeakEnergy.
  ///
  /// In en, this message translates to:
  /// **'Peak energy held'**
  String get statsPeakEnergy;

  /// No description provided for @statsPeakEps.
  ///
  /// In en, this message translates to:
  /// **'Peak EPS'**
  String get statsPeakEps;

  /// No description provided for @statsCurrentEnergy.
  ///
  /// In en, this message translates to:
  /// **'Current energy'**
  String get statsCurrentEnergy;

  /// No description provided for @statsCurrentEps.
  ///
  /// In en, this message translates to:
  /// **'Current EPS'**
  String get statsCurrentEps;

  /// No description provided for @statsEnergyThisPrestigeRun.
  ///
  /// In en, this message translates to:
  /// **'Energy earned this prestige run'**
  String get statsEnergyThisPrestigeRun;

  /// No description provided for @statsLifetimeCellsProduced.
  ///
  /// In en, this message translates to:
  /// **'Lifetime cells produced'**
  String get statsLifetimeCellsProduced;

  /// No description provided for @statsLifetimeCellLevelUps.
  ///
  /// In en, this message translates to:
  /// **'Lifetime cell level-ups'**
  String get statsLifetimeCellLevelUps;

  /// No description provided for @statsTotalCellLevels.
  ///
  /// In en, this message translates to:
  /// **'Total cell levels (current / peak)'**
  String get statsTotalCellLevels;

  /// No description provided for @statsLifetimeProductionLevelUps.
  ///
  /// In en, this message translates to:
  /// **'Lifetime production level-ups'**
  String get statsLifetimeProductionLevelUps;

  /// No description provided for @statsTotalProductionLevels.
  ///
  /// In en, this message translates to:
  /// **'Current production levels (current / peak)'**
  String get statsTotalProductionLevels;

  /// No description provided for @statsLifetimeCraftsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Lifetime crafting reactions completed'**
  String get statsLifetimeCraftsCompleted;

  /// No description provided for @statsLifetimeMaterialsCrafted.
  ///
  /// In en, this message translates to:
  /// **'Lifetime materials crafted'**
  String get statsLifetimeMaterialsCrafted;

  /// No description provided for @statsLifetimeCraftEnergySpent.
  ///
  /// In en, this message translates to:
  /// **'Lifetime EU spent on crafting'**
  String get statsLifetimeCraftEnergySpent;

  /// No description provided for @statsLifetimeCraftTime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime craft time spent'**
  String get statsLifetimeCraftTime;

  /// No description provided for @statsResearchTreeCompletion.
  ///
  /// In en, this message translates to:
  /// **'Research tree completion'**
  String get statsResearchTreeCompletion;

  /// No description provided for @statsPrestigeCount.
  ///
  /// In en, this message translates to:
  /// **'Prestige count'**
  String get statsPrestigeCount;

  /// No description provided for @statsCurrentPrestigeMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Current prestige multiplier'**
  String get statsCurrentPrestigeMultiplier;

  /// No description provided for @statsHighestPrestigeMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Highest prestige multiplier'**
  String get statsHighestPrestigeMultiplier;

  /// No description provided for @statsEnergyAtLastPrestige.
  ///
  /// In en, this message translates to:
  /// **'Energy at last prestige'**
  String get statsEnergyAtLastPrestige;

  /// No description provided for @statsBestPrestigeRun.
  ///
  /// In en, this message translates to:
  /// **'Best prestige run energy'**
  String get statsBestPrestigeRun;

  /// No description provided for @achievementsUnlockedCount.
  ///
  /// In en, this message translates to:
  /// **'{unlocked} of {total} unlocked'**
  String achievementsUnlockedCount(int unlocked, int total);

  /// No description provided for @achievementUnlockedOn.
  ///
  /// In en, this message translates to:
  /// **'Unlocked on {date}'**
  String achievementUnlockedOn(String date);

  /// No description provided for @achievementGlobalPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of players have this achievement'**
  String achievementGlobalPercent(String percent);

  /// No description provided for @achievementProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'{current} / {target}'**
  String achievementProgressLabel(int current, int target);

  /// No description provided for @achievementApprenticeFirstSparkTitle.
  ///
  /// In en, this message translates to:
  /// **'Apprentice\'s First Spark'**
  String get achievementApprenticeFirstSparkTitle;

  /// No description provided for @achievementApprenticeFirstSparkDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete the laboratory tutorial.'**
  String get achievementApprenticeFirstSparkDesc;

  /// No description provided for @achievementLabHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab Hours'**
  String get achievementLabHoursTitle;

  /// No description provided for @achievementLabHoursDesc.
  ///
  /// In en, this message translates to:
  /// **'Accumulate total playtime across sessions.'**
  String get achievementLabHoursDesc;

  /// No description provided for @achievementStillBreathingTitle.
  ///
  /// In en, this message translates to:
  /// **'Still Breathing'**
  String get achievementStillBreathingTitle;

  /// No description provided for @achievementStillBreathingDesc.
  ///
  /// In en, this message translates to:
  /// **'Launch the app on 7 different calendar days.'**
  String get achievementStillBreathingDesc;

  /// No description provided for @achievementNightShiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Night Shift'**
  String get achievementNightShiftTitle;

  /// No description provided for @achievementNightShiftDesc.
  ///
  /// In en, this message translates to:
  /// **'Generate energy between 2:00 and 5:00 AM local time.'**
  String get achievementNightShiftDesc;

  /// No description provided for @achievementIKnowThisPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'I Know This Place'**
  String get achievementIKnowThisPlaceTitle;

  /// No description provided for @achievementIKnowThisPlaceDesc.
  ///
  /// In en, this message translates to:
  /// **'Replay the tutorial from the Overview tab.'**
  String get achievementIKnowThisPlaceDesc;

  /// No description provided for @achievementSparkCollectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Spark Collector'**
  String get achievementSparkCollectorTitle;

  /// No description provided for @achievementSparkCollectorDesc.
  ///
  /// In en, this message translates to:
  /// **'Earn lifetime energy across rising tiers.'**
  String get achievementSparkCollectorDesc;

  /// No description provided for @achievementRiverOfEuTitle.
  ///
  /// In en, this message translates to:
  /// **'River of EU'**
  String get achievementRiverOfEuTitle;

  /// No description provided for @achievementRiverOfEuDesc.
  ///
  /// In en, this message translates to:
  /// **'Reach rising current EPS milestones.'**
  String get achievementRiverOfEuDesc;

  /// No description provided for @achievementEmptyTheTankTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty the Tank'**
  String get achievementEmptyTheTankTitle;

  /// No description provided for @achievementEmptyTheTankDesc.
  ///
  /// In en, this message translates to:
  /// **'Spend a huge amount of energy in a single craft reaction.'**
  String get achievementEmptyTheTankDesc;

  /// No description provided for @achievementPowersOfTenTitle.
  ///
  /// In en, this message translates to:
  /// **'Powers of Ten'**
  String get achievementPowersOfTenTitle;

  /// No description provided for @achievementPowersOfTenDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable Scientific Notation in Settings.'**
  String get achievementPowersOfTenDesc;

  /// No description provided for @achievementSixteenChambersTitle.
  ///
  /// In en, this message translates to:
  /// **'Sixteen Chambers'**
  String get achievementSixteenChambersTitle;

  /// No description provided for @achievementSixteenChambersDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlock every energy cell.'**
  String get achievementSixteenChambersDesc;

  /// No description provided for @achievementBasicTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Basic Training'**
  String get achievementBasicTrainingTitle;

  /// No description provided for @achievementBasicTrainingDesc.
  ///
  /// In en, this message translates to:
  /// **'Level up the Basic Energy Cell through rising tiers.'**
  String get achievementBasicTrainingDesc;

  /// No description provided for @achievementBoilingPointTitle.
  ///
  /// In en, this message translates to:
  /// **'Boiling Point'**
  String get achievementBoilingPointTitle;

  /// No description provided for @achievementBoilingPointDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlock the Steam Cell.'**
  String get achievementBoilingPointDesc;

  /// No description provided for @achievementLivingCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Living Code'**
  String get achievementLivingCodeTitle;

  /// No description provided for @achievementLivingCodeDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlock the Genetic Cell.'**
  String get achievementLivingCodeDesc;

  /// No description provided for @achievementContainmentBreachTitle.
  ///
  /// In en, this message translates to:
  /// **'Containment Breach'**
  String get achievementContainmentBreachTitle;

  /// No description provided for @achievementContainmentBreachDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlock the Radiation Cell.'**
  String get achievementContainmentBreachDesc;

  /// No description provided for @achievementIntoTheDarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Into the Dark'**
  String get achievementIntoTheDarkTitle;

  /// No description provided for @achievementIntoTheDarkDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlock the Dark Matter Cell.'**
  String get achievementIntoTheDarkDesc;

  /// No description provided for @achievementMaxedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Maxed Out'**
  String get achievementMaxedOutTitle;

  /// No description provided for @achievementMaxedOutDesc.
  ///
  /// In en, this message translates to:
  /// **'Raise any one energy cell to its maximum level.'**
  String get achievementMaxedOutDesc;

  /// No description provided for @achievementFavoriteChildTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorite Child'**
  String get achievementFavoriteChildTitle;

  /// No description provided for @achievementFavoriteChildDesc.
  ///
  /// In en, this message translates to:
  /// **'Have one unlocked cell at least 20 levels above every other.'**
  String get achievementFavoriteChildDesc;

  /// No description provided for @achievementAssemblyLineTitle.
  ///
  /// In en, this message translates to:
  /// **'Assembly Line'**
  String get achievementAssemblyLineTitle;

  /// No description provided for @achievementAssemblyLineDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlock production for more of your cells.'**
  String get achievementAssemblyLineDesc;

  /// No description provided for @achievementOverclockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Overclocked'**
  String get achievementOverclockedTitle;

  /// No description provided for @achievementOverclockedDesc.
  ///
  /// In en, this message translates to:
  /// **'Raise any production acceleration through rising tiers.'**
  String get achievementOverclockedDesc;

  /// No description provided for @achievementDarkMatterFactoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Dark Matter Factory'**
  String get achievementDarkMatterFactoryTitle;

  /// No description provided for @achievementDarkMatterFactoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Max out Dark Matter production acceleration.'**
  String get achievementDarkMatterFactoryDesc;

  /// No description provided for @achievementIdleHandsTitle.
  ///
  /// In en, this message translates to:
  /// **'Idle Hands'**
  String get achievementIdleHandsTitle;

  /// No description provided for @achievementIdleHandsDesc.
  ///
  /// In en, this message translates to:
  /// **'Accumulate a large stock of one cell type from production alone.'**
  String get achievementIdleHandsDesc;

  /// No description provided for @achievementStockpileTitle.
  ///
  /// In en, this message translates to:
  /// **'Stockpile'**
  String get achievementStockpileTitle;

  /// No description provided for @achievementStockpileDesc.
  ///
  /// In en, this message translates to:
  /// **'Hold a large stock of a single cell type.'**
  String get achievementStockpileDesc;

  /// No description provided for @achievementFirstReactionTitle.
  ///
  /// In en, this message translates to:
  /// **'First Reaction'**
  String get achievementFirstReactionTitle;

  /// No description provided for @achievementFirstReactionDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete any crafting reaction.'**
  String get achievementFirstReactionDesc;

  /// No description provided for @achievementBaseKitTitle.
  ///
  /// In en, this message translates to:
  /// **'Base Kit'**
  String get achievementBaseKitTitle;

  /// No description provided for @achievementBaseKitDesc.
  ///
  /// In en, this message translates to:
  /// **'Craft each of the 16 base research materials at least once.'**
  String get achievementBaseKitDesc;

  /// No description provided for @achievementMergeAddictTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge Addict'**
  String get achievementMergeAddictTitle;

  /// No description provided for @achievementMergeAddictDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete many crafting reactions over your lifetime.'**
  String get achievementMergeAddictDesc;

  /// No description provided for @achievementPayAsYouGoTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay-As-You-Go'**
  String get achievementPayAsYouGoTitle;

  /// No description provided for @achievementPayAsYouGoDesc.
  ///
  /// In en, this message translates to:
  /// **'Finish a bulk craft of size 10 or more without cancelling.'**
  String get achievementPayAsYouGoDesc;

  /// No description provided for @achievementColdFeetTitle.
  ///
  /// In en, this message translates to:
  /// **'Cold Feet'**
  String get achievementColdFeetTitle;

  /// No description provided for @achievementColdFeetDesc.
  ///
  /// In en, this message translates to:
  /// **'Cancel a bulk craft while it is still running.'**
  String get achievementColdFeetDesc;

  /// No description provided for @achievementElementalDiplomacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Elemental Diplomacy'**
  String get achievementElementalDiplomacyTitle;

  /// No description provided for @achievementElementalDiplomacyDesc.
  ///
  /// In en, this message translates to:
  /// **'Have Heat Shard and Frost Crystal in storage at the same time.'**
  String get achievementElementalDiplomacyDesc;

  /// No description provided for @achievementFirstForkTitle.
  ///
  /// In en, this message translates to:
  /// **'First Fork'**
  String get achievementFirstForkTitle;

  /// No description provided for @achievementFirstForkDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete your first merge that uses both reagent slots.'**
  String get achievementFirstForkDesc;

  /// No description provided for @achievementPetriDishMarathonTitle.
  ///
  /// In en, this message translates to:
  /// **'Petri Dish Marathon'**
  String get achievementPetriDishMarathonTitle;

  /// No description provided for @achievementPetriDishMarathonDesc.
  ///
  /// In en, this message translates to:
  /// **'Craft Bacterial Sample 25 times.'**
  String get achievementPetriDishMarathonDesc;

  /// No description provided for @achievementFirstDropTitle.
  ///
  /// In en, this message translates to:
  /// **'First Drop'**
  String get achievementFirstDropTitle;

  /// No description provided for @achievementFirstDropDesc.
  ///
  /// In en, this message translates to:
  /// **'Craft Blood Drop while your Blood Cell is at least level 10.'**
  String get achievementFirstDropDesc;

  /// No description provided for @achievementHeartOfTheDeepTitle.
  ///
  /// In en, this message translates to:
  /// **'Heart of the Deep'**
  String get achievementHeartOfTheDeepTitle;

  /// No description provided for @achievementHeartOfTheDeepDesc.
  ///
  /// In en, this message translates to:
  /// **'Craft Abyssal Heart after prestigating at least once.'**
  String get achievementHeartOfTheDeepDesc;

  /// No description provided for @achievementTheStoneTitle.
  ///
  /// In en, this message translates to:
  /// **'The Stone'**
  String get achievementTheStoneTitle;

  /// No description provided for @achievementTheStoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Craft the Bloodstone of Dominion.'**
  String get achievementTheStoneDesc;

  /// No description provided for @achievementTreeClimberTitle.
  ///
  /// In en, this message translates to:
  /// **'Tree Climber'**
  String get achievementTreeClimberTitle;

  /// No description provided for @achievementTreeClimberDesc.
  ///
  /// In en, this message translates to:
  /// **'Raise research tree completion through rising tiers.'**
  String get achievementTreeClimberDesc;

  /// No description provided for @achievementHoarderTitle.
  ///
  /// In en, this message translates to:
  /// **'Hoarder'**
  String get achievementHoarderTitle;

  /// No description provided for @achievementHoarderDesc.
  ///
  /// In en, this message translates to:
  /// **'Have at least one of every unlocked material in storage at once.'**
  String get achievementHoarderDesc;

  /// No description provided for @achievementWasteNotTitle.
  ///
  /// In en, this message translates to:
  /// **'Waste Not'**
  String get achievementWasteNotTitle;

  /// No description provided for @achievementWasteNotDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete several crafts in one session with no cancellations.'**
  String get achievementWasteNotDesc;

  /// No description provided for @achievementSpeedrunReactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Speedrun Reaction'**
  String get achievementSpeedrunReactionTitle;

  /// No description provided for @achievementSpeedrunReactionDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete a craft within the first minute of a session.'**
  String get achievementSpeedrunReactionDesc;

  /// No description provided for @achievementOneOfEverythingBaseTitle.
  ///
  /// In en, this message translates to:
  /// **'One of Everything Base'**
  String get achievementOneOfEverythingBaseTitle;

  /// No description provided for @achievementOneOfEverythingBaseDesc.
  ///
  /// In en, this message translates to:
  /// **'Craft all 16 base materials before performing any merge.'**
  String get achievementOneOfEverythingBaseDesc;

  /// No description provided for @achievementWillingResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Willing Reset'**
  String get achievementWillingResetTitle;

  /// No description provided for @achievementWillingResetDesc.
  ///
  /// In en, this message translates to:
  /// **'Prestige for the first time.'**
  String get achievementWillingResetDesc;

  /// No description provided for @achievementSecondChanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Second Chance'**
  String get achievementSecondChanceTitle;

  /// No description provided for @achievementSecondChanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Prestige many times across rising tiers.'**
  String get achievementSecondChanceDesc;

  /// No description provided for @achievementMultiplierMentalityTitle.
  ///
  /// In en, this message translates to:
  /// **'Multiplier Mentality'**
  String get achievementMultiplierMentalityTitle;

  /// No description provided for @achievementMultiplierMentalityDesc.
  ///
  /// In en, this message translates to:
  /// **'Reach rising prestige multiplier milestones.'**
  String get achievementMultiplierMentalityDesc;

  /// No description provided for @achievementBigSpenderBeforeTheFallTitle.
  ///
  /// In en, this message translates to:
  /// **'Big Spender Before the Fall'**
  String get achievementBigSpenderBeforeTheFallTitle;

  /// No description provided for @achievementBigSpenderBeforeTheFallDesc.
  ///
  /// In en, this message translates to:
  /// **'Prestige with a huge amount of run energy.'**
  String get achievementBigSpenderBeforeTheFallDesc;

  /// No description provided for @achievementQuickLoopTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Loop'**
  String get achievementQuickLoopTitle;

  /// No description provided for @achievementQuickLoopDesc.
  ///
  /// In en, this message translates to:
  /// **'Prestige twice within 30 minutes.'**
  String get achievementQuickLoopDesc;

  /// No description provided for @achievementEfficientDestinyTitle.
  ///
  /// In en, this message translates to:
  /// **'Efficient Destiny'**
  String get achievementEfficientDestinyTitle;

  /// No description provided for @achievementEfficientDestinyDesc.
  ///
  /// In en, this message translates to:
  /// **'Craft the Bloodstone with only a few lifetime prestiges.'**
  String get achievementEfficientDestinyDesc;

  /// No description provided for @achievementBestRunTitle.
  ///
  /// In en, this message translates to:
  /// **'Best Run'**
  String get achievementBestRunTitle;

  /// No description provided for @achievementBestRunDesc.
  ///
  /// In en, this message translates to:
  /// **'Beat your previous best prestige-run energy.'**
  String get achievementBestRunDesc;

  /// No description provided for @achievementDominionTitle.
  ///
  /// In en, this message translates to:
  /// **'Dominion'**
  String get achievementDominionTitle;

  /// No description provided for @achievementDominionDesc.
  ///
  /// In en, this message translates to:
  /// **'Craft the Bloodstone and watch the ending through to the epilogue.'**
  String get achievementDominionDesc;

  /// No description provided for @achievementBlueprintOfDominionTitle.
  ///
  /// In en, this message translates to:
  /// **'Blueprint of Dominion'**
  String get achievementBlueprintOfDominionTitle;

  /// No description provided for @achievementBlueprintOfDominionDesc.
  ///
  /// In en, this message translates to:
  /// **'Open the Bloodstone detail dialog before you own one.'**
  String get achievementBlueprintOfDominionDesc;

  /// No description provided for @achievementSidebarTouristTitle.
  ///
  /// In en, this message translates to:
  /// **'Sidebar Tourist'**
  String get achievementSidebarTouristTitle;

  /// No description provided for @achievementSidebarTouristDesc.
  ///
  /// In en, this message translates to:
  /// **'Visit every main tab at least once.'**
  String get achievementSidebarTouristDesc;

  /// No description provided for @achievementFullLedgerTitle.
  ///
  /// In en, this message translates to:
  /// **'Full Ledger'**
  String get achievementFullLedgerTitle;

  /// No description provided for @achievementFullLedgerDesc.
  ///
  /// In en, this message translates to:
  /// **'Scroll the Statistics screen all the way to the bottom.'**
  String get achievementFullLedgerDesc;

  /// No description provided for @achievementOppositeElementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Opposite Elements'**
  String get achievementOppositeElementsTitle;

  /// No description provided for @achievementOppositeElementsDesc.
  ///
  /// In en, this message translates to:
  /// **'Make Thermal Core your first mid-tier merge.'**
  String get achievementOppositeElementsDesc;

  /// No description provided for @achievementNoShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Shortcuts'**
  String get achievementNoShortcutsTitle;

  /// No description provided for @achievementNoShortcutsDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlock Dark Matter before research completion reaches 50%.'**
  String get achievementNoShortcutsDesc;

  /// No description provided for @achievementEyesElsewhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Eyes Elsewhere'**
  String get achievementEyesElsewhereTitle;

  /// No description provided for @achievementEyesElsewhereDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete a craft while not on the Crafting main tab.'**
  String get achievementEyesElsewhereDesc;

  /// No description provided for @achievementTenDistantPingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ten Distant Pings'**
  String get achievementTenDistantPingsTitle;

  /// No description provided for @achievementTenDistantPingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Let the storage badge reach 10 while staying off the Crafting tab.'**
  String get achievementTenDistantPingsDesc;

  /// No description provided for @achievementPrecisionBulkTitle.
  ///
  /// In en, this message translates to:
  /// **'Precision Bulk'**
  String get achievementPrecisionBulkTitle;

  /// No description provided for @achievementPrecisionBulkDesc.
  ///
  /// In en, this message translates to:
  /// **'Start a bulk craft at the exact maximum affordable quantity.'**
  String get achievementPrecisionBulkDesc;

  /// No description provided for @achievementLabGhostTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab Ghost'**
  String get achievementLabGhostTitle;

  /// No description provided for @achievementLabGhostDesc.
  ///
  /// In en, this message translates to:
  /// **'Return to the lab after being away for at least 15 minutes.'**
  String get achievementLabGhostDesc;

  /// No description provided for @achievementDedicatedApprenticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dedicated Apprentice'**
  String get achievementDedicatedApprenticeTitle;

  /// No description provided for @achievementDedicatedApprenticeDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep a continuous session running for at least 30 minutes.'**
  String get achievementDedicatedApprenticeDesc;

  /// No description provided for @achievementMillionSparksTitle.
  ///
  /// In en, this message translates to:
  /// **'Million Sparks'**
  String get achievementMillionSparksTitle;

  /// No description provided for @achievementMillionSparksDesc.
  ///
  /// In en, this message translates to:
  /// **'Produce a huge lifetime total of cells.'**
  String get achievementMillionSparksDesc;

  /// No description provided for @achievementReactionEconomyTitle.
  ///
  /// In en, this message translates to:
  /// **'Reaction Economy'**
  String get achievementReactionEconomyTitle;

  /// No description provided for @achievementReactionEconomyDesc.
  ///
  /// In en, this message translates to:
  /// **'Spend a huge lifetime total of EU on crafting.'**
  String get achievementReactionEconomyDesc;

  /// No description provided for @achievementApexObsessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Apex Obsession'**
  String get achievementApexObsessionTitle;

  /// No description provided for @achievementApexObsessionDesc.
  ///
  /// In en, this message translates to:
  /// **'Open the Bloodstone detail dialog in three different sessions before crafting it.'**
  String get achievementApexObsessionDesc;

  /// No description provided for @achievementToastUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Achievement Unlocked'**
  String get achievementToastUnlocked;

  /// No description provided for @achievementToastProgress.
  ///
  /// In en, this message translates to:
  /// **'Achievement Progress'**
  String get achievementToastProgress;

  /// No description provided for @achievementDebugToastProbeTitle.
  ///
  /// In en, this message translates to:
  /// **'[DEBUG] Toast Probe'**
  String get achievementDebugToastProbeTitle;

  /// No description provided for @achievementDebugToastProbeDesc.
  ///
  /// In en, this message translates to:
  /// **'Debug-only progressive achievement for testing unlock toasts. Not in release builds.'**
  String get achievementDebugToastProbeDesc;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
