import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Bug Champ'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get navCollect;

  /// No description provided for @navStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get navStorage;

  /// No description provided for @navStorageShort.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get navStorageShort;

  /// No description provided for @navBattle.
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get navBattle;

  /// No description provided for @battleTitle.
  ///
  /// In en, this message translates to:
  /// **'Bug Duel'**
  String get battleTitle;

  /// No description provided for @battleTrophies.
  ///
  /// In en, this message translates to:
  /// **'Stars {n}'**
  String battleTrophies(int n);

  /// No description provided for @battleMyTeam.
  ///
  /// In en, this message translates to:
  /// **'My Team (3)'**
  String get battleMyTeam;

  /// No description provided for @autoBattleRunning.
  ///
  /// In en, this message translates to:
  /// **'Auto battle in progress'**
  String get autoBattleRunning;

  /// No description provided for @battleStart.
  ///
  /// In en, this message translates to:
  /// **'Start Battle'**
  String get battleStart;

  /// No description provided for @battleNeedBugs.
  ///
  /// In en, this message translates to:
  /// **'You need adult bugs to duel'**
  String get battleNeedBugs;

  /// No description provided for @battlePickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a bug (adult)'**
  String get battlePickTitle;

  /// No description provided for @battleEmptySlot.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get battleEmptySlot;

  /// No description provided for @battleWin.
  ///
  /// In en, this message translates to:
  /// **'Victory!'**
  String get battleWin;

  /// No description provided for @battleLose.
  ///
  /// In en, this message translates to:
  /// **'Defeat…'**
  String get battleLose;

  /// No description provided for @battleDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get battleDraw;

  /// No description provided for @battleReward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get battleReward;

  /// No description provided for @battleVs.
  ///
  /// In en, this message translates to:
  /// **'VS'**
  String get battleVs;

  /// No description provided for @battleRestrain.
  ///
  /// In en, this message translates to:
  /// **'Super effective!'**
  String get battleRestrain;

  /// No description provided for @battleFoe.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get battleFoe;

  /// No description provided for @battleLog.
  ///
  /// In en, this message translates to:
  /// **'Battle log'**
  String get battleLog;

  /// No description provided for @battleAgain.
  ///
  /// In en, this message translates to:
  /// **'Duel again'**
  String get battleAgain;

  /// No description provided for @battleTeamEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add bugs to your team'**
  String get battleTeamEmpty;

  /// No description provided for @battleSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get battleSkip;

  /// No description provided for @battleHpPct.
  ///
  /// In en, this message translates to:
  /// **'HP {v}%'**
  String battleHpPct(String v);

  /// No description provided for @battleAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto Battle'**
  String get battleAuto;

  /// No description provided for @battleManual.
  ///
  /// In en, this message translates to:
  /// **'Manual Battle'**
  String get battleManual;

  /// No description provided for @battleManualDesc.
  ///
  /// In en, this message translates to:
  /// **'Mind games — pick every move'**
  String get battleManualDesc;

  /// No description provided for @battleYourMove.
  ///
  /// In en, this message translates to:
  /// **'Choose your move'**
  String get battleYourMove;

  /// No description provided for @battleEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get battleEnergy;

  /// No description provided for @battleClashWin.
  ///
  /// In en, this message translates to:
  /// **'You read them!'**
  String get battleClashWin;

  /// No description provided for @battleClashLose.
  ///
  /// In en, this message translates to:
  /// **'Caught off guard'**
  String get battleClashLose;

  /// No description provided for @battleClashEven.
  ///
  /// In en, this message translates to:
  /// **'Feeling it out'**
  String get battleClashEven;

  /// No description provided for @injuryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovering'**
  String get injuryTitle;

  /// No description provided for @injuryDesc.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be fielded in a duel until healed'**
  String get injuryDesc;

  /// No description provided for @injuryHealJelly.
  ///
  /// In en, this message translates to:
  /// **'Heal now for {n} jelly'**
  String injuryHealJelly(int n);

  /// No description provided for @notEnoughJelly.
  ///
  /// In en, this message translates to:
  /// **'Not enough jelly'**
  String get notEnoughJelly;

  /// No description provided for @scoutBoard.
  ///
  /// In en, this message translates to:
  /// **'Scout Board'**
  String get scoutBoard;

  /// No description provided for @scoutRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get scoutRefresh;

  /// No description provided for @scoutRefreshFree.
  ///
  /// In en, this message translates to:
  /// **'Refresh (free)'**
  String get scoutRefreshFree;

  /// No description provided for @scoutRefreshJelly.
  ///
  /// In en, this message translates to:
  /// **'Refresh ({n} jelly)'**
  String scoutRefreshJelly(int n);

  /// No description provided for @scoutRefreshDone.
  ///
  /// In en, this message translates to:
  /// **'No refreshes left'**
  String get scoutRefreshDone;

  /// No description provided for @scoutEasy.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get scoutEasy;

  /// No description provided for @scoutEven.
  ///
  /// In en, this message translates to:
  /// **'Even'**
  String get scoutEven;

  /// No description provided for @scoutHard.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get scoutHard;

  /// No description provided for @leagueBronze.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get leagueBronze;

  /// No description provided for @leagueSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get leagueSilver;

  /// No description provided for @leagueGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get leagueGold;

  /// No description provided for @leaguePlatinum.
  ///
  /// In en, this message translates to:
  /// **'Platinum'**
  String get leaguePlatinum;

  /// No description provided for @leagueDiamond.
  ///
  /// In en, this message translates to:
  /// **'Diamond'**
  String get leagueDiamond;

  /// No description provided for @leagueToNext.
  ///
  /// In en, this message translates to:
  /// **'{n}🏆 to {name}'**
  String leagueToNext(int n, String name);

  /// No description provided for @leagueMaxRank.
  ///
  /// In en, this message translates to:
  /// **'Top rank'**
  String get leagueMaxRank;

  /// No description provided for @leagueClaimReward.
  ///
  /// In en, this message translates to:
  /// **'Claim promotion'**
  String get leagueClaimReward;

  /// No description provided for @leaguePromoTitle.
  ///
  /// In en, this message translates to:
  /// **'Promotion Reward'**
  String get leaguePromoTitle;

  /// No description provided for @seasonEndTitle.
  ///
  /// In en, this message translates to:
  /// **'Season Over!'**
  String get seasonEndTitle;

  /// No description provided for @seasonPeak.
  ///
  /// In en, this message translates to:
  /// **'Rank at close: {name}'**
  String seasonPeak(String name);

  /// No description provided for @seasonTrophyReset.
  ///
  /// In en, this message translates to:
  /// **'Stars {from} → {to}'**
  String seasonTrophyReset(int from, int to);

  /// No description provided for @seasonEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Season {time} left'**
  String seasonEndsIn(String time);

  /// No description provided for @synergyLabel.
  ///
  /// In en, this message translates to:
  /// **'Synergy'**
  String get synergyLabel;

  /// No description provided for @synergyHint.
  ///
  /// In en, this message translates to:
  /// **'Place 2+ bugs · when a bug powers up the one behind it your team gets stronger (order matters)'**
  String get synergyHint;

  /// No description provided for @teamReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get teamReorderHint;

  /// No description provided for @leagueSeasonTitle.
  ///
  /// In en, this message translates to:
  /// **'League · Season'**
  String get leagueSeasonTitle;

  /// No description provided for @modeManual.
  ///
  /// In en, this message translates to:
  /// **'Throw'**
  String get modeManual;

  /// No description provided for @modeAuto.
  ///
  /// In en, this message translates to:
  /// **'Quick'**
  String get modeAuto;

  /// No description provided for @opponentWild.
  ///
  /// In en, this message translates to:
  /// **'Wild'**
  String get opponentWild;

  /// No description provided for @opponentPick.
  ///
  /// In en, this message translates to:
  /// **'Pick Opponent'**
  String get opponentPick;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountAnonymous.
  ///
  /// In en, this message translates to:
  /// **'You\'re on a temporary device account'**
  String get accountAnonymous;

  /// No description provided for @accountSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String accountSignedIn(String email);

  /// No description provided for @accountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get accountSignIn;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'All bugs, currency, duel records and pairing records will be gone for good.\n\nType «{word}» below to confirm.'**
  String accountDeleteBody(String word);

  /// No description provided for @accountDeleteWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get accountDeleteWord;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeleteDone.
  ///
  /// In en, this message translates to:
  /// **'Your account and data were deleted'**
  String get accountDeleteDone;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete. Please try again shortly'**
  String get accountDeleteFailed;

  /// No description provided for @accountDeleteOffline.
  ///
  /// In en, this message translates to:
  /// **'Can\'t delete without an online connection'**
  String get accountDeleteOffline;

  /// No description provided for @accountDeleteWarnPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchases are not refunded and cannot be restored afterwards.'**
  String get accountDeleteWarnPurchase;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get accountSignedOut;

  /// No description provided for @accountSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get accountSignOutTitle;

  /// No description provided for @accountSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved to your account. After signing out this device starts fresh; sign in with the same account to get your progress back.'**
  String get accountSignOutBody;

  /// No description provided for @accountSignOutUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save to the server, so sign-out was cancelled. Please try again shortly'**
  String get accountSignOutUploadFailed;

  /// No description provided for @accountSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed'**
  String get accountSignInFailed;

  /// No description provided for @accountWhy.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your progress when you change phones.'**
  String get accountWhy;

  /// No description provided for @accountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign-in isn\'t available in this build'**
  String get accountUnavailable;

  /// No description provided for @accountAnonRisk.
  ///
  /// In en, this message translates to:
  /// **'Without signing in, your progress can\'t be recovered if you switch devices or delete the app.'**
  String get accountAnonRisk;

  /// No description provided for @loginNudge.
  ///
  /// In en, this message translates to:
  /// **'Guest · Log in'**
  String get loginNudge;

  /// No description provided for @accountSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Which progress do you want?'**
  String get accountSyncTitle;

  /// No description provided for @accountSyncBody.
  ///
  /// In en, this message translates to:
  /// **'This account already has saved progress. Choose which one to keep.'**
  String get accountSyncBody;

  /// No description provided for @accountKeepDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get accountKeepDevice;

  /// No description provided for @accountUseCloud.
  ///
  /// In en, this message translates to:
  /// **'Load saved'**
  String get accountUseCloud;

  /// No description provided for @cloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Backup'**
  String get cloudTitle;

  /// No description provided for @cloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Back up'**
  String get cloudBackup;

  /// No description provided for @cloudRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get cloudRestore;

  /// No description provided for @cloudBackupDone.
  ///
  /// In en, this message translates to:
  /// **'Backed up to the cloud'**
  String get cloudBackupDone;

  /// No description provided for @cloudRestoreDone.
  ///
  /// In en, this message translates to:
  /// **'Restored from backup'**
  String get cloudRestoreDone;

  /// No description provided for @cloudRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'This overwrites your current progress with the backup. It cannot be undone.'**
  String get cloudRestoreConfirm;

  /// No description provided for @cloudFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed. Please try again in a moment'**
  String get cloudFailed;

  /// No description provided for @cloudNoBackup.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get cloudNoBackup;

  /// No description provided for @cloudLastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {when}'**
  String cloudLastBackup(String when);

  /// No description provided for @cloudUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Backup unavailable — no online connection'**
  String get cloudUnavailable;

  /// No description provided for @cloudAnonWarning.
  ///
  /// In en, this message translates to:
  /// **'You\'re on a temporary device account, so deleting the app also loses the backup. Sign in to keep your progress across devices.'**
  String get cloudAnonWarning;

  /// No description provided for @tabCraft.
  ///
  /// In en, this message translates to:
  /// **'Craft'**
  String get tabCraft;

  /// No description provided for @tabStore.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get tabStore;

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'No ad is ready right now. Please try again in a moment'**
  String get adNotReady;

  /// No description provided for @adDismissed.
  ///
  /// In en, this message translates to:
  /// **'Watch the full ad to get the reward'**
  String get adDismissed;

  /// No description provided for @adFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the ad'**
  String get adFailed;

  /// No description provided for @adLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading ad…'**
  String get adLoading;

  /// No description provided for @storeOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get storeOwned;

  /// No description provided for @storeRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get storeRestore;

  /// No description provided for @storeRestoreDone.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored'**
  String get storeRestoreDone;

  /// No description provided for @storeBought.
  ///
  /// In en, this message translates to:
  /// **'{name} purchased!'**
  String storeBought(String name);

  /// No description provided for @storeFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed'**
  String get storeFailed;

  /// No description provided for @storeCanceled.
  ///
  /// In en, this message translates to:
  /// **'Purchase canceled'**
  String get storeCanceled;

  /// No description provided for @storePending.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment. It will be granted automatically. If it hasn\'t arrived in a few minutes, tap Restore purchases in the shop'**
  String get storePending;

  /// No description provided for @storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'In-app purchases aren\'t available on this device'**
  String get storeUnavailable;

  /// No description provided for @storeNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'This item isn\'t on sale yet'**
  String get storeNotRegistered;

  /// No description provided for @storeDevMode.
  ///
  /// In en, this message translates to:
  /// **'Dev mode — no real payment; items are granted immediately'**
  String get storeDevMode;

  /// No description provided for @storePassLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String storePassLeft(int days);

  /// No description provided for @storePurchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get storePurchased;

  /// No description provided for @storeStorageFull.
  ///
  /// In en, this message translates to:
  /// **'Your storage is full, so the bonus egg can\'t be added. Free up a slot before buying.'**
  String get storeStorageFull;

  /// No description provided for @storeWeeklyDone.
  ///
  /// In en, this message translates to:
  /// **'Done this week'**
  String get storeWeeklyDone;

  /// No description provided for @storeWeeklyNext.
  ///
  /// In en, this message translates to:
  /// **'Available again next Monday at 09:00 (KST)'**
  String get storeWeeklyNext;

  /// No description provided for @biomeForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get biomeForest;

  /// No description provided for @biomeVolcano.
  ///
  /// In en, this message translates to:
  /// **'Lava Cave'**
  String get biomeVolcano;

  /// No description provided for @biomeBadlands.
  ///
  /// In en, this message translates to:
  /// **'Badlands'**
  String get biomeBadlands;

  /// No description provided for @biomeCity.
  ///
  /// In en, this message translates to:
  /// **'Ruined City'**
  String get biomeCity;

  /// No description provided for @biomeDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep Sea'**
  String get biomeDeep;

  /// No description provided for @locationAffinity.
  ///
  /// In en, this message translates to:
  /// **'{element} bugs boosted'**
  String locationAffinity(String element);

  /// No description provided for @breedingTitle.
  ///
  /// In en, this message translates to:
  /// **'Breeding'**
  String get breedingTitle;

  /// No description provided for @breedingSlotsLabel.
  ///
  /// In en, this message translates to:
  /// **'{used}/{cap}'**
  String breedingSlotsLabel(int used, int cap);

  /// No description provided for @breedingNew.
  ///
  /// In en, this message translates to:
  /// **'New breeding'**
  String get breedingNew;

  /// No description provided for @breedingPickMother.
  ///
  /// In en, this message translates to:
  /// **'Pick mother (♀ adult)'**
  String get breedingPickMother;

  /// No description provided for @breedingPickFather.
  ///
  /// In en, this message translates to:
  /// **'Pick father (♂ · same species)'**
  String get breedingPickFather;

  /// No description provided for @breedingNoFemales.
  ///
  /// In en, this message translates to:
  /// **'No breedable ♀ adults'**
  String get breedingNoFemales;

  /// No description provided for @breedingNoMate.
  ///
  /// In en, this message translates to:
  /// **'No same-species ♂ adult'**
  String get breedingNoMate;

  /// No description provided for @breedingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Laying eggs'**
  String get breedingInProgress;

  /// No description provided for @breedCooldownLeft.
  ///
  /// In en, this message translates to:
  /// **'Ready in {time}'**
  String breedCooldownLeft(Object time);

  /// No description provided for @breedingGotEgg.
  ///
  /// In en, this message translates to:
  /// **'Got an egg! Raise it in the incubator'**
  String get breedingGotEgg;

  /// No description provided for @leaderboardLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Local ranking · online sync coming'**
  String get leaderboardLocalNote;

  /// No description provided for @leaderboardOnlineNote.
  ///
  /// In en, this message translates to:
  /// **'Online ranking · live'**
  String get leaderboardOnlineNote;

  /// No description provided for @backendOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get backendOnline;

  /// No description provided for @backendLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get backendLocal;

  /// No description provided for @backendServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get backendServer;

  /// No description provided for @settingsBuildLabel.
  ///
  /// In en, this message translates to:
  /// **'Build {label}'**
  String settingsBuildLabel(String label);

  /// No description provided for @rankKindTrophies.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get rankKindTrophies;

  /// No description provided for @leaderboardUnranked.
  ///
  /// In en, this message translates to:
  /// **'Unranked'**
  String get leaderboardUnranked;

  /// No description provided for @rankKindLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get rankKindLevel;

  /// No description provided for @rankKindStage.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get rankKindStage;

  /// No description provided for @leaderboardMyRank.
  ///
  /// In en, this message translates to:
  /// **'My rank #{n}'**
  String leaderboardMyRank(int n);

  /// No description provided for @stanceAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get stanceAttack;

  /// No description provided for @stanceDefend.
  ///
  /// In en, this message translates to:
  /// **'Defend'**
  String get stanceDefend;

  /// No description provided for @stanceHeal.
  ///
  /// In en, this message translates to:
  /// **'Heal'**
  String get stanceHeal;

  /// No description provided for @elementFire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get elementFire;

  /// No description provided for @elementWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get elementWater;

  /// No description provided for @elementWood.
  ///
  /// In en, this message translates to:
  /// **'Wood'**
  String get elementWood;

  /// No description provided for @elementMetal.
  ///
  /// In en, this message translates to:
  /// **'Metal'**
  String get elementMetal;

  /// No description provided for @elementEarth.
  ///
  /// In en, this message translates to:
  /// **'Earth'**
  String get elementEarth;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Traps'**
  String get homeTitle;

  /// No description provided for @homeMaterialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get homeMaterialsTitle;

  /// No description provided for @slotLabel.
  ///
  /// In en, this message translates to:
  /// **'Slot {index}'**
  String slotLabel(int index);

  /// No description provided for @slotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get slotEmpty;

  /// No description provided for @slotInstallCta.
  ///
  /// In en, this message translates to:
  /// **'Install a trap'**
  String get slotInstallCta;

  /// No description provided for @elapsedLabel.
  ///
  /// In en, this message translates to:
  /// **'Elapsed {duration} / max 8h'**
  String elapsedLabel(String duration);

  /// No description provided for @collectButton.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get collectButton;

  /// No description provided for @collectResultSnack.
  ///
  /// In en, this message translates to:
  /// **'Got {materialCount} materials, {bugCount} bugs!'**
  String collectResultSnack(int materialCount, int bugCount);

  /// No description provided for @collectNothingSnack.
  ///
  /// In en, this message translates to:
  /// **'Nothing to collect yet'**
  String get collectNothingSnack;

  /// No description provided for @homeYard.
  ///
  /// In en, this message translates to:
  /// **'My Yard'**
  String get homeYard;

  /// No description provided for @collecting.
  ///
  /// In en, this message translates to:
  /// **'Collecting'**
  String get collecting;

  /// No description provided for @readyLabel.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get readyLabel;

  /// No description provided for @collectAll.
  ///
  /// In en, this message translates to:
  /// **'Collect all'**
  String get collectAll;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Welcome back! {materialCount} materials, {bugCount} bugs waiting'**
  String offlineBanner(int materialCount, int bugCount);

  /// No description provided for @chapterTitle.
  ///
  /// In en, this message translates to:
  /// **'Chapter {n}'**
  String chapterTitle(int n);

  /// No description provided for @chapterRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} more bugs to the next chapter'**
  String chapterRemaining(int count);

  /// No description provided for @statusForaging.
  ///
  /// In en, this message translates to:
  /// **'Foraging…'**
  String get statusForaging;

  /// No description provided for @statusIdle.
  ///
  /// In en, this message translates to:
  /// **'Install a trap to start foraging'**
  String get statusIdle;

  /// No description provided for @navUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get navUpgrade;

  /// No description provided for @navShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get navShop;

  /// No description provided for @navEquip.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get navEquip;

  /// No description provided for @navSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get navSkills;

  /// No description provided for @navFairy.
  ///
  /// In en, this message translates to:
  /// **'Fairy'**
  String get navFairy;

  /// No description provided for @navResearch.
  ///
  /// In en, this message translates to:
  /// **'Lab'**
  String get navResearch;

  /// No description provided for @navSwitch.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navSwitch;

  /// No description provided for @upgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrades'**
  String get upgradeTitle;

  /// No description provided for @retreat.
  ///
  /// In en, this message translates to:
  /// **'Retreat!'**
  String get retreat;

  /// No description provided for @offlineReward.
  ///
  /// In en, this message translates to:
  /// **'Welcome back! +{gold} gold, +{xp} XP'**
  String offlineReward(String gold, String xp);

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get offlineTitle;

  /// No description provided for @offlineBugsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your storage is full —\nnew eggs couldn\'t come in'**
  String offlineBugsBlocked(int count);

  /// No description provided for @fairyRerollPending.
  ///
  /// In en, this message translates to:
  /// **'Pick reroll result'**
  String get fairyRerollPending;

  /// No description provided for @offlineBugs.
  ///
  /// In en, this message translates to:
  /// **'🥚 Collected {count, plural, =1{1 bug egg} other{{count} bug eggs}}'**
  String offlineBugs(int count);

  /// No description provided for @offlineElapsed.
  ///
  /// In en, this message translates to:
  /// **'Idle rewards earned over {time}'**
  String offlineElapsed(String time);

  /// No description provided for @offlineGoldLabel.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get offlineGoldLabel;

  /// No description provided for @offlineColNoBuffGot.
  ///
  /// In en, this message translates to:
  /// **'Got without buffs'**
  String get offlineColNoBuffGot;

  /// No description provided for @offlineColBuffWould.
  ///
  /// In en, this message translates to:
  /// **'With buffs'**
  String get offlineColBuffWould;

  /// No description provided for @offlineColNoBuffWould.
  ///
  /// In en, this message translates to:
  /// **'Without buffs'**
  String get offlineColNoBuffWould;

  /// No description provided for @offlineColBuffGot.
  ///
  /// In en, this message translates to:
  /// **'Got with buffs'**
  String get offlineColBuffGot;

  /// No description provided for @offlineApprox.
  ///
  /// In en, this message translates to:
  /// **'~{value}'**
  String offlineApprox(String value);

  /// No description provided for @offlineRowEggs.
  ///
  /// In en, this message translates to:
  /// **'Bug eggs'**
  String get offlineRowEggs;

  /// No description provided for @offlineRowMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get offlineRowMaterials;

  /// No description provided for @offlineRowFairyStone.
  ///
  /// In en, this message translates to:
  /// **'Attribute Stone'**
  String get offlineRowFairyStone;

  /// No description provided for @offlineRowDuelStone.
  ///
  /// In en, this message translates to:
  /// **'Duel stone'**
  String get offlineRowDuelStone;

  /// No description provided for @offlineRowPotion.
  ///
  /// In en, this message translates to:
  /// **'Growth potion'**
  String get offlineRowPotion;

  /// No description provided for @buffWaitTitle.
  ///
  /// In en, this message translates to:
  /// **'Activating {name}…'**
  String buffWaitTitle(String name);

  /// No description provided for @buffWaitHint.
  ///
  /// In en, this message translates to:
  /// **'Wait until the end to turn it on for free.\nClosing this or leaving the app cancels it.'**
  String get buffWaitHint;

  /// No description provided for @buffWaitJelly.
  ///
  /// In en, this message translates to:
  /// **'Turn on now for {cost} jelly'**
  String buffWaitJelly(int cost);

  /// No description provided for @offlineRareBuffOnly.
  ///
  /// In en, this message translates to:
  /// **'Buff only'**
  String get offlineRareBuffOnly;

  /// No description provided for @offlineRareNote.
  ///
  /// In en, this message translates to:
  /// **'Attribute stones, duel stones and growth potions drop while idle only with Gatherer\'s Touch on · a day = {hours} idle hours'**
  String offlineRareNote(int hours);

  /// No description provided for @offlineRareDaily.
  ///
  /// In en, this message translates to:
  /// **'~{count}/day'**
  String offlineRareDaily(String count);

  /// No description provided for @offlineXpLabel.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get offlineXpLabel;

  /// No description provided for @offlineRareLine.
  ///
  /// In en, this message translates to:
  /// **'✨ From elites: {items}'**
  String offlineRareLine(String items);

  /// No description provided for @offlineRareFairyStone.
  ///
  /// In en, this message translates to:
  /// **'Attribute Stone {count}'**
  String offlineRareFairyStone(int count);

  /// No description provided for @offlineRareDuelStone.
  ///
  /// In en, this message translates to:
  /// **'Duel stone {count}'**
  String offlineRareDuelStone(int count);

  /// No description provided for @offlineRarePotion.
  ///
  /// In en, this message translates to:
  /// **'Growth potion {count}'**
  String offlineRarePotion(int count);

  /// No description provided for @offlineBuffBonusTitle.
  ///
  /// In en, this message translates to:
  /// **'Extra from your buffs'**
  String get offlineBuffBonusTitle;

  /// No description provided for @offlineBuffMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'With buffs on, you\'d have earned more'**
  String get offlineBuffMissedTitle;

  /// No description provided for @offlineBuffMissedButton.
  ///
  /// In en, this message translates to:
  /// **'Turn on buffs'**
  String get offlineBuffMissedButton;

  /// No description provided for @offlineGainGold.
  ///
  /// In en, this message translates to:
  /// **'Gold +{amount}'**
  String offlineGainGold(String amount);

  /// No description provided for @offlineGainXp.
  ///
  /// In en, this message translates to:
  /// **'XP +{amount}'**
  String offlineGainXp(String amount);

  /// No description provided for @offlineGainMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials ~+{count}'**
  String offlineGainMaterials(String count);

  /// No description provided for @offlineGainBugs.
  ///
  /// In en, this message translates to:
  /// **'~{count} bugs'**
  String offlineGainBugs(int count);

  /// No description provided for @offlineGainBugsRare.
  ///
  /// In en, this message translates to:
  /// **'~{count} bugs (~{rare} Rare+)'**
  String offlineGainBugsRare(int count, int rare);

  /// No description provided for @offlineGainFairyStones.
  ///
  /// In en, this message translates to:
  /// **'Attribute Stones ~+{count}'**
  String offlineGainFairyStones(int count);

  /// No description provided for @offlineGainDuelStones.
  ///
  /// In en, this message translates to:
  /// **'Duel stones ~+{count}'**
  String offlineGainDuelStones(int count);

  /// No description provided for @offlineGainPotions.
  ///
  /// In en, this message translates to:
  /// **'Growth potions ~+{count}'**
  String offlineGainPotions(int count);

  /// No description provided for @durationHm.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String durationHm(int h, int m);

  /// No description provided for @durationH.
  ///
  /// In en, this message translates to:
  /// **'{h}h'**
  String durationH(int h);

  /// No description provided for @durationM.
  ///
  /// In en, this message translates to:
  /// **'{m}m'**
  String durationM(int m);

  /// No description provided for @durationS.
  ///
  /// In en, this message translates to:
  /// **'{s}s'**
  String durationS(int s);

  /// No description provided for @upAttack.
  ///
  /// In en, this message translates to:
  /// **'Harvest Power'**
  String get upAttack;

  /// No description provided for @upAttackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Swift Hands'**
  String get upAttackSpeed;

  /// No description provided for @upCrit.
  ///
  /// In en, this message translates to:
  /// **'Weak Point'**
  String get upCrit;

  /// No description provided for @upCritDamage.
  ///
  /// In en, this message translates to:
  /// **'Heavy Blow'**
  String get upCritDamage;

  /// No description provided for @upBossDamage.
  ///
  /// In en, this message translates to:
  /// **'Fighting Spirit'**
  String get upBossDamage;

  /// No description provided for @upMaxHp.
  ///
  /// In en, this message translates to:
  /// **'Vitality'**
  String get upMaxHp;

  /// No description provided for @upDefense.
  ///
  /// In en, this message translates to:
  /// **'Toughness'**
  String get upDefense;

  /// No description provided for @upRegen.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get upRegen;

  /// No description provided for @upReward.
  ///
  /// In en, this message translates to:
  /// **'Merchant Skill'**
  String get upReward;

  /// No description provided for @upXp.
  ///
  /// In en, this message translates to:
  /// **'Foraging Lore'**
  String get upXp;

  /// No description provided for @upBugFind.
  ///
  /// In en, this message translates to:
  /// **'Bug Sense'**
  String get upBugFind;

  /// No description provided for @upMaterialFind.
  ///
  /// In en, this message translates to:
  /// **'Careful Harvest'**
  String get upMaterialFind;

  /// No description provided for @upEvade.
  ///
  /// In en, this message translates to:
  /// **'Evasion'**
  String get upEvade;

  /// No description provided for @upBoost.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get upBoost;

  /// No description provided for @upBugBuff.
  ///
  /// In en, this message translates to:
  /// **'Codex Mastery'**
  String get upBugBuff;

  /// No description provided for @statAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get statAttack;

  /// No description provided for @statAttackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Attack Speed'**
  String get statAttackSpeed;

  /// No description provided for @statReward.
  ///
  /// In en, this message translates to:
  /// **'Gold Bonus'**
  String get statReward;

  /// No description provided for @notEnoughGold.
  ///
  /// In en, this message translates to:
  /// **'Not enough gold'**
  String get notEnoughGold;

  /// No description provided for @curGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get curGold;

  /// No description provided for @rewardGained.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewardGained;

  /// No description provided for @bossLabel.
  ///
  /// In en, this message translates to:
  /// **'BOSS'**
  String get bossLabel;

  /// No description provided for @zoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Hunting Ground {n}'**
  String zoneLabel(int n);

  /// No description provided for @zoneFinalLabel.
  ///
  /// In en, this message translates to:
  /// **'Final Ground'**
  String get zoneFinalLabel;

  /// No description provided for @bossChallenge.
  ///
  /// In en, this message translates to:
  /// **'Boss Fight'**
  String get bossChallenge;

  /// No description provided for @bossChallengeLocked.
  ///
  /// In en, this message translates to:
  /// **'{n} to boss'**
  String bossChallengeLocked(int n);

  /// No description provided for @bossChallengeFailed.
  ///
  /// In en, this message translates to:
  /// **'The boss pushed you back. Grow stronger and try again'**
  String get bossChallengeFailed;

  /// No description provided for @bossAutoCountdown.
  ///
  /// In en, this message translates to:
  /// **'Auto in {n}s'**
  String bossAutoCountdown(int n);

  /// No description provided for @bossIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'A boss appeared!'**
  String get bossIntroTitle;

  /// No description provided for @bossIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Defeat it to move on to the next hunting ground.'**
  String get bossIntroBody;

  /// No description provided for @bossIntroAuto.
  ///
  /// In en, this message translates to:
  /// **'Keep auto challenge on? When the gauge fills, the boss fight starts by itself after a moment. You can change this anytime in Settings.'**
  String get bossIntroAuto;

  /// No description provided for @bossIntroOk.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get bossIntroOk;

  /// No description provided for @settingsGameplay.
  ///
  /// In en, this message translates to:
  /// **'Gameplay'**
  String get settingsGameplay;

  /// No description provided for @settingsAutoBoss.
  ///
  /// In en, this message translates to:
  /// **'Auto boss challenge'**
  String get settingsAutoBoss;

  /// Boss fight - retreat button
  ///
  /// In en, this message translates to:
  /// **'Flee'**
  String get bossFlee;

  /// Flee confirm dialog title
  ///
  /// In en, this message translates to:
  /// **'Flee the boss?'**
  String get bossFleeTitle;

  /// Flee confirm dialog body
  ///
  /// In en, this message translates to:
  /// **'Your hunting ground gauge resets.\nSame as being defeated.'**
  String get bossFleeDesc;

  /// Toast right after fleeing
  ///
  /// In en, this message translates to:
  /// **'Fled - gauge reset'**
  String get bossFled;

  /// No description provided for @bossChallengeFailedHp.
  ///
  /// In en, this message translates to:
  /// **'The boss pushed you back · Boss HP {pct}% left'**
  String bossChallengeFailedHp(int pct);

  /// No description provided for @bossAutoPaused.
  ///
  /// In en, this message translates to:
  /// **'The boss is still too strong — Boss HP {pct}% left. Tap to challenge once you\'re stronger'**
  String bossAutoPaused(int pct);

  /// No description provided for @bossAutoPausedShort.
  ///
  /// In en, this message translates to:
  /// **'Auto paused'**
  String get bossAutoPausedShort;

  /// No description provided for @bossIntroKeepOn.
  ///
  /// In en, this message translates to:
  /// **'Keep on'**
  String get bossIntroKeepOn;

  /// No description provided for @bossIntroTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get bossIntroTurnOff;

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s New'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Changes in v{version}'**
  String whatsNewSubtitle(String version);

  /// No description provided for @whatsNewOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get whatsNewOk;

  /// No description provided for @whatsNewAvatar.
  ///
  /// In en, this message translates to:
  /// **'Profile pictures — tap your portrait (top-left), then the picture on your card, and pick from 21 (shown in chat, rankings, duels, contests)'**
  String get whatsNewAvatar;

  /// No description provided for @whatsNewDuelPower.
  ///
  /// In en, this message translates to:
  /// **'Duel combat power now reflects every stat — real win chances'**
  String get whatsNewDuelPower;

  /// No description provided for @whatsNewPolish.
  ///
  /// In en, this message translates to:
  /// **'Gear refining — pick the option type and keep the old or new value'**
  String get whatsNewPolish;

  /// No description provided for @whatsNewStar.
  ///
  /// In en, this message translates to:
  /// **'Star upgrade — feed same-slot gear to add stars and boost options (up to 5)'**
  String get whatsNewStar;

  /// No description provided for @whatsNewTranscend.
  ///
  /// In en, this message translates to:
  /// **'Forge Transcend — at max forge grade, raise every option’s max'**
  String get whatsNewTranscend;

  /// No description provided for @whatsNewHuntDefense.
  ///
  /// In en, this message translates to:
  /// **'Hunting HP, defense and regen upgrades now clearly reduce damage (zone monsters changed)'**
  String get whatsNewHuntDefense;

  /// No description provided for @whatsNewMissionSwap.
  ///
  /// In en, this message translates to:
  /// **'Mission goals are capped · rewards = 10 min of hunting here · swap a mission for 5 jelly'**
  String get whatsNewMissionSwap;

  /// No description provided for @whatsNewTrainEqual.
  ///
  /// In en, this message translates to:
  /// **'Training points now follow the same rule for every bug (up to 102)'**
  String get whatsNewTrainEqual;

  /// No description provided for @whatsNewSkillUnlock.
  ///
  /// In en, this message translates to:
  /// **'Wild shards unlock skills · Pupa Guard lasts longer each level'**
  String get whatsNewSkillUnlock;

  /// No description provided for @zoneKillsLabel.
  ///
  /// In en, this message translates to:
  /// **'Kills {n}/{m}'**
  String zoneKillsLabel(int n, int m);

  /// No description provided for @tapBoostHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to boost!'**
  String get tapBoostHint;

  /// No description provided for @levelBadge.
  ///
  /// In en, this message translates to:
  /// **'Lv {n}'**
  String levelBadge(int n);

  /// No description provided for @collectTitle.
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get collectTitle;

  /// No description provided for @collectPickTrap.
  ///
  /// In en, this message translates to:
  /// **'Choose a trap'**
  String get collectPickTrap;

  /// No description provided for @collectPickSlot.
  ///
  /// In en, this message translates to:
  /// **'Choose a slot'**
  String get collectPickSlot;

  /// No description provided for @collectInstalledSnack.
  ///
  /// In en, this message translates to:
  /// **'Installed {trap} at {field}'**
  String collectInstalledSnack(String trap, String field);

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @install.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get install;

  /// No description provided for @storageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storageTitle;

  /// No description provided for @storageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bugs yet.\nGather some from the fields!'**
  String get storageEmpty;

  /// No description provided for @storageCount.
  ///
  /// In en, this message translates to:
  /// **'{count} bugs'**
  String storageCount(int count);

  /// No description provided for @storageCapacityCount.
  ///
  /// In en, this message translates to:
  /// **'{used}/{cap}'**
  String storageCapacityCount(int used, int cap);

  /// No description provided for @storageCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Storage {used} / {cap} slots'**
  String storageCapacityLabel(int used, int cap);

  /// No description provided for @storageFullBanner.
  ///
  /// In en, this message translates to:
  /// **'Your storage is full\nNo new bugs will be added'**
  String get storageFullBanner;

  /// No description provided for @storageFullSnack.
  ///
  /// In en, this message translates to:
  /// **'Storage is full. Release a bug or expand your storage.'**
  String get storageFullSnack;

  /// No description provided for @storageExpand.
  ///
  /// In en, this message translates to:
  /// **'+{n} slots · {jelly} jelly'**
  String storageExpand(int n, int jelly);

  /// No description provided for @dexTitle.
  ///
  /// In en, this message translates to:
  /// **'Bug Dex'**
  String get dexTitle;

  /// No description provided for @dexDiscovered.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get dexDiscovered;

  /// No description provided for @dexConquered.
  ///
  /// In en, this message translates to:
  /// **'Raised'**
  String get dexConquered;

  /// No description provided for @dexVariant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get dexVariant;

  /// No description provided for @dexComplete.
  ///
  /// In en, this message translates to:
  /// **'This species is complete'**
  String get dexComplete;

  /// No description provided for @dexCompleteShort.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get dexCompleteShort;

  /// No description provided for @dexConqueredYes.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dexConqueredYes;

  /// No description provided for @dexConqueredNo.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get dexConqueredNo;

  /// No description provided for @dexConquerNeed.
  ///
  /// In en, this message translates to:
  /// **'Needs Lv{need} (now {now})'**
  String dexConquerNeed(int need, int now);

  /// No description provided for @dexMaxSize.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get dexMaxSize;

  /// No description provided for @dexMaxSizeFemale.
  ///
  /// In en, this message translates to:
  /// **'Female max {mm}mm'**
  String dexMaxSizeFemale(String mm);

  /// No description provided for @dexMaxPotential.
  ///
  /// In en, this message translates to:
  /// **'Best potential'**
  String get dexMaxPotential;

  /// No description provided for @dexNotFound.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t met this bug yet. Go find one!'**
  String get dexNotFound;

  /// No description provided for @dexClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim dex rewards ({n})'**
  String dexClaim(Object n);

  /// No description provided for @dexClaimedSnack.
  ///
  /// In en, this message translates to:
  /// **'Dex reward! {gold} gold · {jelly} jelly'**
  String dexClaimedSnack(Object gold, Object jelly);

  /// No description provided for @dexTabBugs.
  ///
  /// In en, this message translates to:
  /// **'Bugs'**
  String get dexTabBugs;

  /// No description provided for @dexTabBosses.
  ///
  /// In en, this message translates to:
  /// **'Bosses'**
  String get dexTabBosses;

  /// No description provided for @dexBosses.
  ///
  /// In en, this message translates to:
  /// **'Bosses'**
  String get dexBosses;

  /// No description provided for @dexBossNotFound.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t defeated this boss yet. Beat it in this difficulty\'s hunting ground to record it.'**
  String get dexBossNotFound;

  /// No description provided for @dexBossHint.
  ///
  /// In en, this message translates to:
  /// **'Each difficulty counts separately. Beating one after moving down still counts.'**
  String get dexBossHint;

  /// No description provided for @dexClaimedFossil.
  ///
  /// In en, this message translates to:
  /// **'Plus {fossil} fossils'**
  String dexClaimedFossil(Object fossil);

  /// No description provided for @dexBonusSummary.
  ///
  /// In en, this message translates to:
  /// **'Dex bonus — ATK +{atk}% · HP +{hp}% · Gold +{gold}%'**
  String dexBonusSummary(String atk, String hp, String gold);

  /// No description provided for @speciesPassiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Species ability'**
  String get speciesPassiveTitle;

  /// No description provided for @speciesPassiveHint.
  ///
  /// In en, this message translates to:
  /// **'Applies while this bug is equipped as a pet. Equipping several bugs with the same passive type stacks it.'**
  String get speciesPassiveHint;

  /// No description provided for @storageFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get storageFilterLabel;

  /// No description provided for @storageFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get storageFilterAll;

  /// No description provided for @storageFilterSnack.
  ///
  /// In en, this message translates to:
  /// **'Below {grade} is released automatically and turned into materials'**
  String storageFilterSnack(Object grade);

  /// No description provided for @autoSynthTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto fuse'**
  String get autoSynthTitle;

  /// No description provided for @autoSynthHint.
  ///
  /// In en, this message translates to:
  /// **'Fuses automatically whenever {n} of the same species pile up. Equipped and incubating bugs are never used.'**
  String autoSynthHint(Object n);

  /// No description provided for @autoSynthNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing can be fused right now'**
  String get autoSynthNone;

  /// No description provided for @autoSynthPreview.
  ///
  /// In en, this message translates to:
  /// **'{count} will be fused (uses {used})'**
  String autoSynthPreview(Object count, Object used);

  /// No description provided for @autoSynthDone.
  ///
  /// In en, this message translates to:
  /// **'Fused {count} time(s) ({used} used)'**
  String autoSynthDone(Object count, Object used);

  /// No description provided for @autoSynthRun.
  ///
  /// In en, this message translates to:
  /// **'Auto fuse'**
  String get autoSynthRun;

  /// No description provided for @eventIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'What is the Bug King Trials?'**
  String get eventIntroTitle;

  /// No description provided for @eventIntroStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get eventIntroStart;

  /// No description provided for @eventHelp.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get eventHelp;

  /// No description provided for @eventCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Wave {n} cleared!\nChoose one'**
  String eventCardTitle(Object n);

  /// No description provided for @eventCardHint.
  ///
  /// In en, this message translates to:
  /// **'The boost lasts for the rest of this run'**
  String get eventCardHint;

  /// No description provided for @cardHeal_s.
  ///
  /// In en, this message translates to:
  /// **'First Aid'**
  String get cardHeal_s;

  /// No description provided for @cardHeal_sDesc.
  ///
  /// In en, this message translates to:
  /// **'Restore 30% HP'**
  String get cardHeal_sDesc;

  /// No description provided for @cardHeal_l.
  ///
  /// In en, this message translates to:
  /// **'Full Recovery'**
  String get cardHeal_l;

  /// No description provided for @cardHeal_lDesc.
  ///
  /// In en, this message translates to:
  /// **'Restore 70% HP'**
  String get cardHeal_lDesc;

  /// No description provided for @cardAtk_s.
  ///
  /// In en, this message translates to:
  /// **'Sharp Mandibles'**
  String get cardAtk_s;

  /// No description provided for @cardAtk_sDesc.
  ///
  /// In en, this message translates to:
  /// **'Attack +12%'**
  String get cardAtk_sDesc;

  /// No description provided for @cardAtk_l.
  ///
  /// In en, this message translates to:
  /// **'Onslaught'**
  String get cardAtk_l;

  /// No description provided for @cardAtk_lDesc.
  ///
  /// In en, this message translates to:
  /// **'Attack +28%'**
  String get cardAtk_lDesc;

  /// No description provided for @cardDef_s.
  ///
  /// In en, this message translates to:
  /// **'Hardened Shell'**
  String get cardDef_s;

  /// No description provided for @cardDef_sDesc.
  ///
  /// In en, this message translates to:
  /// **'Defense +18%'**
  String get cardDef_sDesc;

  /// No description provided for @cardHp_s.
  ///
  /// In en, this message translates to:
  /// **'Sturdy Build'**
  String get cardHp_s;

  /// No description provided for @cardHp_sDesc.
  ///
  /// In en, this message translates to:
  /// **'Max HP +15%'**
  String get cardHp_sDesc;

  /// No description provided for @cardRevive.
  ///
  /// In en, this message translates to:
  /// **'Dew of Life'**
  String get cardRevive;

  /// No description provided for @cardReviveDesc.
  ///
  /// In en, this message translates to:
  /// **'When HP runs out, get back up once at 50% HP and retry the same wave'**
  String get cardReviveDesc;

  /// No description provided for @cardSkip.
  ///
  /// In en, this message translates to:
  /// **'Detour'**
  String get cardSkip;

  /// No description provided for @cardSkipDesc.
  ///
  /// In en, this message translates to:
  /// **'Skip the next wave without fighting'**
  String get cardSkipDesc;

  /// No description provided for @eventFlyerPeriod.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String eventFlyerPeriod(String start, String end);

  /// No description provided for @eventPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Contest period'**
  String get eventPeriodLabel;

  /// No description provided for @eventFlyerHeadline.
  ///
  /// In en, this message translates to:
  /// **'Looking for the bug handler who goes furthest'**
  String get eventFlyerHeadline;

  /// No description provided for @eventFlyerPrize.
  ///
  /// In en, this message translates to:
  /// **'1st place gets a real live beetle'**
  String get eventFlyerPrize;

  /// No description provided for @eventFlyerPrizeNote.
  ///
  /// In en, this message translates to:
  /// **'Ships within Korea, sent directly by the seller'**
  String get eventFlyerPrizeNote;

  /// No description provided for @eventFlyerHow.
  ///
  /// In en, this message translates to:
  /// **'How to enter'**
  String get eventFlyerHow;

  /// No description provided for @eventFlyerHow1.
  ///
  /// In en, this message translates to:
  /// **'Enter with your single best-raised adult bug'**
  String get eventFlyerHow1;

  /// No description provided for @eventFlyerHow2.
  ///
  /// In en, this message translates to:
  /// **'Choose one boost card after each wave'**
  String get eventFlyerHow2;

  /// No description provided for @eventFlyerHow3.
  ///
  /// In en, this message translates to:
  /// **'The further you get, the higher you rank'**
  String get eventFlyerHow3;

  /// No description provided for @eventFlyerRules.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get eventFlyerRules;

  /// No description provided for @eventFlyerRule1.
  ///
  /// In en, this message translates to:
  /// **'Your bug fights **as raised** — potential, train levels, breakthroughs and training points all count (same stats as Duels)'**
  String get eventFlyerRule1;

  /// No description provided for @eventFlyerRule2.
  ///
  /// In en, this message translates to:
  /// **'Enemy elements change every wave — waves your bug is weak to are the hard ones'**
  String get eventFlyerRule2;

  /// No description provided for @eventFlyerRule3.
  ///
  /// In en, this message translates to:
  /// **'Your bug gets injured and must rest in the recovery room — jelly heals it instantly'**
  String get eventFlyerRule3;

  /// No description provided for @eventFlyerRule4.
  ///
  /// In en, this message translates to:
  /// **'You get {daily} tickets every morning, and can top up with {jelly} jelly each, up to {extra} more per day'**
  String eventFlyerRule4(int daily, int jelly, int extra);

  /// No description provided for @eventFlyerLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in to appear in the ranking (guests can still play)'**
  String get eventFlyerLogin;

  /// No description provided for @eventTitle.
  ///
  /// In en, this message translates to:
  /// **'Bug King Trials'**
  String get eventTitle;

  /// No description provided for @eventBanner.
  ///
  /// In en, this message translates to:
  /// **'Bug King Trials · {n} tickets'**
  String eventBanner(Object n);

  /// No description provided for @eventClosed.
  ///
  /// In en, this message translates to:
  /// **'No contest is running'**
  String get eventClosed;

  /// No description provided for @battleNeedServer.
  ///
  /// In en, this message translates to:
  /// **'Duels need an online connection'**
  String get battleNeedServer;

  /// No description provided for @eventQuitFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t quit — check your connection and try again'**
  String get eventQuitFailed;

  /// No description provided for @eventBugUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That bug can\'t enter — please pick another one'**
  String get eventBugUnavailable;

  /// No description provided for @injuryHealConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Heal now'**
  String get injuryHealConfirmTitle;

  /// No description provided for @injuryHealConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {n} Jelly to heal now?'**
  String injuryHealConfirm(int n);

  /// No description provided for @trainingInstantTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish training now'**
  String get trainingInstantTitle;

  /// No description provided for @squadTrainingBadge.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get squadTrainingBadge;

  /// No description provided for @eventNeedServer.
  ///
  /// In en, this message translates to:
  /// **'The contest needs an online connection'**
  String get eventNeedServer;

  /// No description provided for @eventTickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets {n}/{max}'**
  String eventTickets(int n, int max);

  /// No description provided for @eventBestRecord.
  ///
  /// In en, this message translates to:
  /// **'Your best'**
  String get eventBestRecord;

  /// No description provided for @eventNoRecord.
  ///
  /// In en, this message translates to:
  /// **'No attempt yet'**
  String get eventNoRecord;

  /// No description provided for @eventWaveRecord.
  ///
  /// In en, this message translates to:
  /// **'Wave {n}'**
  String eventWaveRecord(String n);

  /// No description provided for @eventScore.
  ///
  /// In en, this message translates to:
  /// **'{n} pts'**
  String eventScore(Object n);

  /// No description provided for @eventMyRank.
  ///
  /// In en, this message translates to:
  /// **'Your rank #{n}'**
  String eventMyRank(Object n);

  /// No description provided for @eventPickTeam.
  ///
  /// In en, this message translates to:
  /// **'Pick 1 bug to enter'**
  String get eventPickTeam;

  /// No description provided for @eventPickOrder.
  ///
  /// In en, this message translates to:
  /// **'Face enemies one after another · throw gauge every bout · HP is your life'**
  String get eventPickOrder;

  /// No description provided for @eventNormalizeTitle.
  ///
  /// In en, this message translates to:
  /// **'The better you raise it, the stronger it is'**
  String get eventNormalizeTitle;

  /// No description provided for @eventNormalizeBody.
  ///
  /// In en, this message translates to:
  /// **'Fights with the same stats as Duels — potential, train levels, breakthroughs, training points and traits all count. Losing by ring-out or flip costs {pct}% HP and you retry the same wave. When HP runs out, the run ends.'**
  String eventNormalizeBody(int pct);

  /// No description provided for @eventFatigueLeft.
  ///
  /// In en, this message translates to:
  /// **'Ready in {time}'**
  String eventFatigueLeft(Object time);

  /// No description provided for @eventRestHours.
  ///
  /// In en, this message translates to:
  /// **'⏳{h}h'**
  String eventRestHours(Object h);

  /// No description provided for @eventRestMinutes.
  ///
  /// In en, this message translates to:
  /// **'⏳{m}m'**
  String eventRestMinutes(Object m);

  /// No description provided for @eventChallenge.
  ///
  /// In en, this message translates to:
  /// **'Enter (1 ticket)'**
  String get eventChallenge;

  /// No description provided for @eventNoTicket.
  ///
  /// In en, this message translates to:
  /// **'No tickets left'**
  String get eventNoTicket;

  /// No description provided for @eventAdTicket.
  ///
  /// In en, this message translates to:
  /// **'Claim free ticket'**
  String get eventAdTicket;

  /// No description provided for @eventJellyTicket.
  ///
  /// In en, this message translates to:
  /// **'Buy ticket'**
  String get eventJellyTicket;

  /// No description provided for @eventNoJelly.
  ///
  /// In en, this message translates to:
  /// **'Not enough jelly'**
  String get eventNoJelly;

  /// No description provided for @eventAdLimit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s free rewards are used up'**
  String get eventAdLimit;

  /// No description provided for @eventTicketFull.
  ///
  /// In en, this message translates to:
  /// **'Tickets are full'**
  String get eventTicketFull;

  /// No description provided for @eventResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Reached wave {n}!'**
  String eventResultTitle(Object n);

  /// No description provided for @eventLeadStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get eventLeadStrong;

  /// No description provided for @eventLeadWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get eventLeadWeak;

  /// No description provided for @eventTicketBought.
  ///
  /// In en, this message translates to:
  /// **'Charged {n} entry ticket(s)'**
  String eventTicketBought(int n);

  /// No description provided for @eventTicketDaily.
  ///
  /// In en, this message translates to:
  /// **'today {used}/{max}'**
  String eventTicketDaily(int used, int max);

  /// No description provided for @eventStopWipe.
  ///
  /// In en, this message translates to:
  /// **'Your team was wiped out, so the run ends here.'**
  String get eventStopWipe;

  /// No description provided for @eventStopJudge.
  ///
  /// In en, this message translates to:
  /// **'Round 20 passed, so the wave was decided on remaining HP and you came up short. The run ends here even with bugs still standing.'**
  String get eventStopJudge;

  /// No description provided for @eventStopMax.
  ///
  /// In en, this message translates to:
  /// **'You cleared every wave to the last one!'**
  String get eventStopMax;

  /// No description provided for @eventNewBest.
  ///
  /// In en, this message translates to:
  /// **'New best!'**
  String get eventNewBest;

  /// No description provided for @eventKeptBest.
  ///
  /// In en, this message translates to:
  /// **'Your best is wave {n}'**
  String eventKeptBest(Object n);

  /// No description provided for @eventWaveCleared.
  ///
  /// In en, this message translates to:
  /// **'Wave {n} cleared!'**
  String eventWaveCleared(Object n);

  /// No description provided for @eventFastForward.
  ///
  /// In en, this message translates to:
  /// **'Fast forward'**
  String get eventFastForward;

  /// No description provided for @eventNextWave.
  ///
  /// In en, this message translates to:
  /// **'Next enemy'**
  String get eventNextWave;

  /// No description provided for @eventLead.
  ///
  /// In en, this message translates to:
  /// **'Lead'**
  String get eventLead;

  /// No description provided for @eventSetLead.
  ///
  /// In en, this message translates to:
  /// **'Set lead'**
  String get eventSetLead;

  /// No description provided for @eventLeadHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a bug to send it in first'**
  String get eventLeadHint;

  /// No description provided for @eventRanking.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get eventRanking;

  /// No description provided for @eventRankEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get eventRankEmpty;

  /// No description provided for @eventAnonWarn.
  ///
  /// In en, this message translates to:
  /// **'Guest accounts don\'t appear in the ranking. Sign in to take part.'**
  String get eventAnonWarn;

  /// No description provided for @eventKoreaOnly.
  ///
  /// In en, this message translates to:
  /// **'Physical prizes ship within Korea only. Rankings and in-game rewards are open to everyone.'**
  String get eventKoreaOnly;

  /// No description provided for @eventRules.
  ///
  /// In en, this message translates to:
  /// **'Contest rules'**
  String get eventRules;

  /// No description provided for @storageFilterButton.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get storageFilterButton;

  /// No description provided for @storageFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose minimum grade'**
  String get storageFilterTitle;

  /// No description provided for @autoReleaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto release'**
  String get autoReleaseTitle;

  /// No description provided for @autoReleaseHint.
  ///
  /// In en, this message translates to:
  /// **'Releases every bug matching the filter at once and turns it into materials. Equipped, incubating and trained bugs (training, breakthrough, enhancement) are never touched.'**
  String get autoReleaseHint;

  /// No description provided for @autoReleaseNone.
  ///
  /// In en, this message translates to:
  /// **'No bugs match the filter'**
  String get autoReleaseNone;

  /// No description provided for @autoReleaseDone.
  ///
  /// In en, this message translates to:
  /// **'Released {count} bugs for {mats} materials'**
  String autoReleaseDone(Object count, Object mats);

  /// 자동 분해 결과 창 부제목 — 아래에 받은 재료가 아이콘과 함께 나온다
  ///
  /// In en, this message translates to:
  /// **'Dismantled {count}'**
  String autoReleaseDoneCount(int count);

  /// No description provided for @autoReleasePreview.
  ///
  /// In en, this message translates to:
  /// **'{count} bugs will be released for {mats} materials'**
  String autoReleasePreview(Object count, Object mats);

  /// No description provided for @autoReleaseRun.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get autoReleaseRun;

  /// No description provided for @autoFilterGrades.
  ///
  /// In en, this message translates to:
  /// **'Target grades'**
  String get autoFilterGrades;

  /// No description provided for @autoFilterPotential.
  ///
  /// In en, this message translates to:
  /// **'Potential {n}★ or lower'**
  String autoFilterPotential(Object n);

  /// No description provided for @autoFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one grade'**
  String get autoFilterEmpty;

  /// No description provided for @autoPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Bugs that will be gone'**
  String get autoPreviewTitle;

  /// No description provided for @autoPreviewMore.
  ///
  /// In en, this message translates to:
  /// **'and {n} more'**
  String autoPreviewMore(Object n);

  /// No description provided for @autoPreviewLine.
  ///
  /// In en, this message translates to:
  /// **'{name} ×{count}'**
  String autoPreviewLine(String name, int count);

  /// No description provided for @storageExpandMaxed.
  ///
  /// In en, this message translates to:
  /// **'Max size'**
  String get storageExpandMaxed;

  /// No description provided for @storageExpandedSnack.
  ///
  /// In en, this message translates to:
  /// **'Storage expanded!'**
  String get storageExpandedSnack;

  /// No description provided for @bugSize.
  ///
  /// In en, this message translates to:
  /// **'{mm}mm'**
  String bugSize(String mm);

  /// No description provided for @bugPotential.
  ///
  /// In en, this message translates to:
  /// **'{stars}★'**
  String bugPotential(int stars);

  /// No description provided for @gradeCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get gradeCommon;

  /// No description provided for @gradeUncommon.
  ///
  /// In en, this message translates to:
  /// **'Uncommon'**
  String get gradeUncommon;

  /// No description provided for @gradeRare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get gradeRare;

  /// No description provided for @gradeEpic.
  ///
  /// In en, this message translates to:
  /// **'Epic'**
  String get gradeEpic;

  /// No description provided for @gradeLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get gradeLegendary;

  /// No description provided for @specialtyStrike.
  ///
  /// In en, this message translates to:
  /// **'Strike'**
  String get specialtyStrike;

  /// No description provided for @specialtyGrip.
  ///
  /// In en, this message translates to:
  /// **'Grip'**
  String get specialtyGrip;

  /// No description provided for @specialtyToss.
  ///
  /// In en, this message translates to:
  /// **'Toss'**
  String get specialtyToss;

  /// No description provided for @temperamentAggressive.
  ///
  /// In en, this message translates to:
  /// **'Aggressive'**
  String get temperamentAggressive;

  /// No description provided for @temperamentCautious.
  ///
  /// In en, this message translates to:
  /// **'Cautious'**
  String get temperamentCautious;

  /// No description provided for @temperamentCunning.
  ///
  /// In en, this message translates to:
  /// **'Cunning'**
  String get temperamentCunning;

  /// No description provided for @temperamentSteadfast.
  ///
  /// In en, this message translates to:
  /// **'Steadfast'**
  String get temperamentSteadfast;

  /// No description provided for @temperamentFickle.
  ///
  /// In en, this message translates to:
  /// **'Fickle'**
  String get temperamentFickle;

  /// No description provided for @traitFierce.
  ///
  /// In en, this message translates to:
  /// **'Fierce'**
  String get traitFierce;

  /// No description provided for @traitSturdy.
  ///
  /// In en, this message translates to:
  /// **'Sturdy'**
  String get traitSturdy;

  /// No description provided for @traitVital.
  ///
  /// In en, this message translates to:
  /// **'Vital'**
  String get traitVital;

  /// No description provided for @traitNoble.
  ///
  /// In en, this message translates to:
  /// **'Noble'**
  String get traitNoble;

  /// No description provided for @traitTitle.
  ///
  /// In en, this message translates to:
  /// **'Bloodline trait'**
  String get traitTitle;

  /// No description provided for @traitHint.
  ///
  /// In en, this message translates to:
  /// **'Only bred bugs can have one. Matching parents always pass it on.'**
  String get traitHint;

  /// No description provided for @breedInheritTitle.
  ///
  /// In en, this message translates to:
  /// **'Inherited'**
  String get breedInheritTitle;

  /// No description provided for @breedInheritHint.
  ///
  /// In en, this message translates to:
  /// **'Element, temperament and bloodline trait pass from the parents. Pair parents that match to lock it in.'**
  String get breedInheritHint;

  /// No description provided for @sexMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get sexMale;

  /// No description provided for @sexFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get sexFemale;

  /// No description provided for @materialChitin.
  ///
  /// In en, this message translates to:
  /// **'Chitin'**
  String get materialChitin;

  /// No description provided for @materialMineral.
  ///
  /// In en, this message translates to:
  /// **'Mineral'**
  String get materialMineral;

  /// No description provided for @materialSap.
  ///
  /// In en, this message translates to:
  /// **'Sap Crystal'**
  String get materialSap;

  /// No description provided for @materialJelly.
  ///
  /// In en, this message translates to:
  /// **'Bug Jelly'**
  String get materialJelly;

  /// No description provided for @combatPowerLabel.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get combatPowerLabel;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Global chat'**
  String get chatTitle;

  /// No description provided for @chatPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Global chat — tap to open'**
  String get chatPlaceholder;

  /// No description provided for @characterTitle.
  ///
  /// In en, this message translates to:
  /// **'My Character'**
  String get characterTitle;

  /// No description provided for @statCombatPower.
  ///
  /// In en, this message translates to:
  /// **'Combat Power'**
  String get statCombatPower;

  /// No description provided for @statCrit.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get statCrit;

  /// No description provided for @statMaxHp.
  ///
  /// In en, this message translates to:
  /// **'Max HP'**
  String get statMaxHp;

  /// No description provided for @statDefense.
  ///
  /// In en, this message translates to:
  /// **'Defense'**
  String get statDefense;

  /// No description provided for @rankingTitle.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get rankingTitle;

  /// No description provided for @roadmapTitle.
  ///
  /// In en, this message translates to:
  /// **'Roadmap'**
  String get roadmapTitle;

  /// No description provided for @roadmapStageRange.
  ///
  /// In en, this message translates to:
  /// **'STAGE {start}–{end}'**
  String roadmapStageRange(int start, int end);

  /// No description provided for @roadmapProgress.
  ///
  /// In en, this message translates to:
  /// **'{cur} / {total}'**
  String roadmapProgress(int cur, int total);

  /// No description provided for @roadmapCleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get roadmapCleared;

  /// No description provided for @roadmapCurrent.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get roadmapCurrent;

  /// No description provided for @roadmapLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get roadmapLocked;

  /// No description provided for @roadmapFinalBoss.
  ///
  /// In en, this message translates to:
  /// **'Final boss'**
  String get roadmapFinalBoss;

  /// No description provided for @roadmapEnter.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get roadmapEnter;

  /// No description provided for @roadmapReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get roadmapReplay;

  /// No description provided for @chapterClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Hunting ground cleared! 🎉'**
  String get chapterClearTitle;

  /// 사냥터 1~10 클리어 창(마지막 사냥터는 chapterClearMsg — 난이도 정복)
  ///
  /// In en, this message translates to:
  /// **'Hunting Ground {zone} boss {boss} defeated! The next one is open.'**
  String chapterClearZoneMsg(int zone, String boss);

  /// No description provided for @chapterClearMsg.
  ///
  /// In en, this message translates to:
  /// **'Conquered {difficulty}! Final boss {boss} defeated!'**
  String chapterClearMsg(String difficulty, String boss);

  /// No description provided for @chapterClearReward.
  ///
  /// In en, this message translates to:
  /// **'Clear reward'**
  String get chapterClearReward;

  /// No description provided for @mailTitle.
  ///
  /// In en, this message translates to:
  /// **'Mailbox'**
  String get mailTitle;

  /// No description provided for @mailEmpty.
  ///
  /// In en, this message translates to:
  /// **'No new mail'**
  String get mailEmpty;

  /// No description provided for @mailDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reward (twice a day)'**
  String get mailDailyTitle;

  /// No description provided for @dailyLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch reward'**
  String get dailyLunch;

  /// No description provided for @dailyDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner reward'**
  String get dailyDinner;

  /// No description provided for @dailyClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get dailyClaim;

  /// No description provided for @dailyClaimedToday.
  ///
  /// In en, this message translates to:
  /// **'Claimed today'**
  String get dailyClaimedToday;

  /// No description provided for @dailyClaimMore.
  ///
  /// In en, this message translates to:
  /// **'Claim again'**
  String get dailyClaimMore;

  /// No description provided for @dailyMoreBody.
  ///
  /// In en, this message translates to:
  /// **'You can claim the same reward one more time.'**
  String get dailyMoreBody;

  /// No description provided for @dailyLockedUntil.
  ///
  /// In en, this message translates to:
  /// **'from {hour}:00'**
  String dailyLockedUntil(int hour);

  /// No description provided for @dailyRewardSnack.
  ///
  /// In en, this message translates to:
  /// **'Daily reward claimed!'**
  String get dailyRewardSnack;

  /// No description provided for @giftSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Surprise gifts (claim within 3h)'**
  String get giftSectionTitle;

  /// No description provided for @giftClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get giftClaim;

  /// No description provided for @giftClaimAd.
  ///
  /// In en, this message translates to:
  /// **'Claim x2'**
  String get giftClaimAd;

  /// No description provided for @giftExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'expires in {time}'**
  String giftExpiresIn(String time);

  /// No description provided for @giftClaimedSnack.
  ///
  /// In en, this message translates to:
  /// **'Gift claimed!'**
  String get giftClaimedSnack;

  /// No description provided for @giftDoubledSnack.
  ///
  /// In en, this message translates to:
  /// **'Double reward claimed!'**
  String get giftDoubledSnack;

  /// No description provided for @giftDoubledMult.
  ///
  /// In en, this message translates to:
  /// **'Reward x{n}!'**
  String giftDoubledMult(String n);

  /// No description provided for @giftAdMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s free double!'**
  String get giftAdMoreTitle;

  /// No description provided for @giftAdMoreBody.
  ///
  /// In en, this message translates to:
  /// **'Take this gift at double value.'**
  String get giftAdMoreBody;

  /// No description provided for @giftAdMoreYes.
  ///
  /// In en, this message translates to:
  /// **'Claim double'**
  String get giftAdMoreYes;

  /// No description provided for @giftAdMoreLater.
  ///
  /// In en, this message translates to:
  /// **'Claim as is'**
  String get giftAdMoreLater;

  /// No description provided for @notifLunchTitle.
  ///
  /// In en, this message translates to:
  /// **'Lunch reward is ready 🍱'**
  String get notifLunchTitle;

  /// No description provided for @notifDinnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Dinner reward is ready 🌙'**
  String get notifDinnerTitle;

  /// No description provided for @notifRewardBody.
  ///
  /// In en, this message translates to:
  /// **'Hop in and claim it!'**
  String get notifRewardBody;

  /// No description provided for @notifOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Idle rewards are full 🐛'**
  String get notifOfflineTitle;

  /// No description provided for @notifOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours\' worth has piled up. Come collect it!'**
  String notifOfflineBody(String hours);

  /// No description provided for @giftNone.
  ///
  /// In en, this message translates to:
  /// **'No gifts yet. Keep playing and they\'ll arrive!'**
  String get giftNone;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// No description provided for @settingsBgm.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsBgm;

  /// No description provided for @settingsSfx.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSfx;

  /// No description provided for @settingsHaptic.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsHaptic;

  /// No description provided for @chatNewBadge.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get chatNewBadge;

  /// No description provided for @avatarPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get avatarPickTitle;

  /// No description provided for @avatarPickHint.
  ///
  /// In en, this message translates to:
  /// **'Shown in chat, rankings, duels and the Bug King Trials'**
  String get avatarPickHint;

  /// No description provided for @avatarChanged.
  ///
  /// In en, this message translates to:
  /// **'Profile picture changed'**
  String get avatarChanged;

  /// No description provided for @settingsNickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get settingsNickname;

  /// No description provided for @settingsNicknameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get settingsNicknameHint;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @exitTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit game'**
  String get exitTitle;

  /// No description provided for @exitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Quit the game?'**
  String get exitConfirm;

  /// No description provided for @exitAction.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get exitAction;

  /// No description provided for @settingsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset game data'**
  String get settingsReset;

  /// No description provided for @settingsResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'All progress (bugs, currency, upgrades, zones) will be deleted. Reset for real?'**
  String get settingsResetConfirm;

  /// No description provided for @settingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Game data reset'**
  String get settingsResetDone;

  /// No description provided for @questHunt.
  ///
  /// In en, this message translates to:
  /// **'Monster Hunt'**
  String get questHunt;

  /// No description provided for @buffTitle.
  ///
  /// In en, this message translates to:
  /// **'Buffs'**
  String get buffTitle;

  /// No description provided for @buffSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Activate a buff'**
  String get buffSheetTitle;

  /// No description provided for @buffSheetOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'Also applies while the app is closed (idle rewards)'**
  String get buffSheetOfflineNote;

  /// No description provided for @buffWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Activate free'**
  String get buffWatchAd;

  /// No description provided for @buffMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String buffMinutes(int minutes);

  /// No description provided for @buffActivatedSnack.
  ///
  /// In en, this message translates to:
  /// **'{buff} active! ({minutes}m)'**
  String buffActivatedSnack(String buff, int minutes);

  /// No description provided for @buffGoldRush.
  ///
  /// In en, this message translates to:
  /// **'Gold Rush'**
  String get buffGoldRush;

  /// No description provided for @buffGoldRushDesc.
  ///
  /// In en, this message translates to:
  /// **'Gold gain ×2'**
  String get buffGoldRushDesc;

  /// No description provided for @buffXpBoost.
  ///
  /// In en, this message translates to:
  /// **'XP Boost'**
  String get buffXpBoost;

  /// No description provided for @buffXpBoostDesc.
  ///
  /// In en, this message translates to:
  /// **'XP gain ×2'**
  String get buffXpBoostDesc;

  /// No description provided for @buffFrenzy.
  ///
  /// In en, this message translates to:
  /// **'Frenzy'**
  String get buffFrenzy;

  /// No description provided for @buffFrenzyDesc.
  ///
  /// In en, this message translates to:
  /// **'Attack & attack speed up'**
  String get buffFrenzyDesc;

  /// No description provided for @buffGatherer.
  ///
  /// In en, this message translates to:
  /// **'Gatherer\'s Touch'**
  String get buffGatherer;

  /// No description provided for @buffGathererDesc.
  ///
  /// In en, this message translates to:
  /// **'Material gain ×2 · stone & potion drop rate ×2'**
  String get buffGathererDesc;

  /// No description provided for @buffLuckyWind.
  ///
  /// In en, this message translates to:
  /// **'Lucky Wind'**
  String get buffLuckyWind;

  /// No description provided for @buffLuckyWindDesc.
  ///
  /// In en, this message translates to:
  /// **'Bug find rate ×2'**
  String get buffLuckyWindDesc;

  /// No description provided for @enhanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Enhance Parts'**
  String get enhanceTitle;

  /// No description provided for @partHornJaw.
  ///
  /// In en, this message translates to:
  /// **'Horn/Jaw'**
  String get partHornJaw;

  /// No description provided for @partCuticle.
  ///
  /// In en, this message translates to:
  /// **'Cuticle'**
  String get partCuticle;

  /// No description provided for @partWing.
  ///
  /// In en, this message translates to:
  /// **'Wings'**
  String get partWing;

  /// No description provided for @partBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get partBuild;

  /// No description provided for @enhanceAction.
  ///
  /// In en, this message translates to:
  /// **'Enhance'**
  String get enhanceAction;

  /// No description provided for @enhanceMaxed.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get enhanceMaxed;

  /// No description provided for @enhanceCap.
  ///
  /// In en, this message translates to:
  /// **'Enhance {cur}/{max}'**
  String enhanceCap(int cur, int max);

  /// No description provided for @enhancePerLevel.
  ///
  /// In en, this message translates to:
  /// **'+{pct}%/Lv'**
  String enhancePerLevel(String pct);

  /// No description provided for @equipTitle.
  ///
  /// In en, this message translates to:
  /// **'Equipped Pets'**
  String get equipTitle;

  /// No description provided for @equipEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get equipEmpty;

  /// No description provided for @equipAction.
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get equipAction;

  /// No description provided for @unequipAction.
  ///
  /// In en, this message translates to:
  /// **'Unequip'**
  String get unequipAction;

  /// No description provided for @equipFull.
  ///
  /// In en, this message translates to:
  /// **'Equip slots are full'**
  String get equipFull;

  /// No description provided for @equippedBadge.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get equippedBadge;

  /// No description provided for @petBonus.
  ///
  /// In en, this message translates to:
  /// **'Pet bonus · ATK +{atk}% · HP +{hp}%'**
  String petBonus(String atk, String hp);

  /// No description provided for @stageEgg.
  ///
  /// In en, this message translates to:
  /// **'Egg'**
  String get stageEgg;

  /// No description provided for @stageLarva.
  ///
  /// In en, this message translates to:
  /// **'Larva'**
  String get stageLarva;

  /// No description provided for @stagePupa.
  ///
  /// In en, this message translates to:
  /// **'Pupa'**
  String get stagePupa;

  /// No description provided for @stageNymph.
  ///
  /// In en, this message translates to:
  /// **'Nymph'**
  String get stageNymph;

  /// No description provided for @stageMolting.
  ///
  /// In en, this message translates to:
  /// **'Molting'**
  String get stageMolting;

  /// No description provided for @stageAdult.
  ///
  /// In en, this message translates to:
  /// **'Adult'**
  String get stageAdult;

  /// No description provided for @bugDuelPower.
  ///
  /// In en, this message translates to:
  /// **'Duel power {power}'**
  String bugDuelPower(String power);

  /// No description provided for @evolveTitle.
  ///
  /// In en, this message translates to:
  /// **'Evolve'**
  String get evolveTitle;

  /// No description provided for @evolveNext.
  ///
  /// In en, this message translates to:
  /// **'{time} to {next}'**
  String evolveNext(String time, String next);

  /// No description provided for @evolveReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to evolve'**
  String get evolveReady;

  /// No description provided for @evolveMaxed.
  ///
  /// In en, this message translates to:
  /// **'Fully evolved (Adult)'**
  String get evolveMaxed;

  /// No description provided for @accelerateAction.
  ///
  /// In en, this message translates to:
  /// **'Speed up'**
  String get accelerateAction;

  /// No description provided for @synthTitle.
  ///
  /// In en, this message translates to:
  /// **'Synthesis (★ up)'**
  String get synthTitle;

  /// No description provided for @synthConfirm.
  ///
  /// In en, this message translates to:
  /// **'These bugs will be consumed'**
  String get synthConfirm;

  /// No description provided for @synthConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm fusion'**
  String get synthConfirmTitle;

  /// No description provided for @synthDo.
  ///
  /// In en, this message translates to:
  /// **'Synthesize'**
  String get synthDo;

  /// No description provided for @synthDesc.
  ///
  /// In en, this message translates to:
  /// **'Same species {have}/{need} · Potential +1'**
  String synthDesc(int have, int need);

  /// No description provided for @synthMaxed.
  ///
  /// In en, this message translates to:
  /// **'Max potential'**
  String get synthMaxed;

  /// No description provided for @synthSnack.
  ///
  /// In en, this message translates to:
  /// **'Synthesis complete! Potential +1'**
  String get synthSnack;

  /// No description provided for @petEffectTitle.
  ///
  /// In en, this message translates to:
  /// **'Equip effect'**
  String get petEffectTitle;

  /// No description provided for @petAtkBonus.
  ///
  /// In en, this message translates to:
  /// **'Pet ATK +{v}%'**
  String petAtkBonus(String v);

  /// No description provided for @petHpBonus.
  ///
  /// In en, this message translates to:
  /// **'Pet HP +{v}%'**
  String petHpBonus(String v);

  /// No description provided for @trainTitle.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get trainTitle;

  /// No description provided for @trainLevel.
  ///
  /// In en, this message translates to:
  /// **'Train level'**
  String get trainLevel;

  /// No description provided for @trainAction.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get trainAction;

  /// No description provided for @trainMaxed.
  ///
  /// In en, this message translates to:
  /// **'Max level'**
  String get trainMaxed;

  /// No description provided for @trainFailed.
  ///
  /// In en, this message translates to:
  /// **'Can\'t train right now — check the level cap or an ongoing breakthrough'**
  String get trainFailed;

  /// No description provided for @trainSnack.
  ///
  /// In en, this message translates to:
  /// **'Trained! Level +1'**
  String get trainSnack;

  /// No description provided for @trainJelly.
  ///
  /// In en, this message translates to:
  /// **'{n} jelly'**
  String trainJelly(int n);

  /// No description provided for @trainJellySnack.
  ///
  /// In en, this message translates to:
  /// **'Instant training! Level +{lv}'**
  String trainJellySnack(int lv);

  /// No description provided for @breakthroughTitle.
  ///
  /// In en, this message translates to:
  /// **'Breakthrough'**
  String get breakthroughTitle;

  /// No description provided for @breakthroughTier.
  ///
  /// In en, this message translates to:
  /// **'Tier {n}'**
  String breakthroughTier(int n);

  /// No description provided for @breakthroughReady.
  ///
  /// In en, this message translates to:
  /// **'Breakthrough ready · cap ↑'**
  String get breakthroughReady;

  /// No description provided for @breakthroughProgress.
  ///
  /// In en, this message translates to:
  /// **'Breaking through · {time}'**
  String breakthroughProgress(String time);

  /// No description provided for @breakthroughDone.
  ///
  /// In en, this message translates to:
  /// **'Done! Collect it'**
  String get breakthroughDone;

  /// No description provided for @breakthroughMaxed.
  ///
  /// In en, this message translates to:
  /// **'Max tier reached'**
  String get breakthroughMaxed;

  /// No description provided for @breakthroughDo.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get breakthroughDo;

  /// No description provided for @breakthroughCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get breakthroughCollect;

  /// No description provided for @breakthroughInstant.
  ///
  /// In en, this message translates to:
  /// **'Finish now · {n} jelly'**
  String breakthroughInstant(int n);

  /// No description provided for @breakthroughStartedSnack.
  ///
  /// In en, this message translates to:
  /// **'Breakthrough started!'**
  String get breakthroughStartedSnack;

  /// No description provided for @breakthroughDoneSnack.
  ///
  /// In en, this message translates to:
  /// **'Breakthrough done! Level cap raised'**
  String get breakthroughDoneSnack;

  /// No description provided for @incubatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Incubator'**
  String get incubatorTitle;

  /// No description provided for @incubatorSlots.
  ///
  /// In en, this message translates to:
  /// **'Slots {cur}/{max}'**
  String incubatorSlots(int cur, int max);

  /// No description provided for @incubatorPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get incubatorPlace;

  /// No description provided for @incubatorHatching.
  ///
  /// In en, this message translates to:
  /// **'Hatching · {time}'**
  String incubatorHatching(String time);

  /// No description provided for @incubatorReady.
  ///
  /// In en, this message translates to:
  /// **'Hatched!'**
  String get incubatorReady;

  /// No description provided for @incubatorCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get incubatorCollect;

  /// No description provided for @incubatorFull.
  ///
  /// In en, this message translates to:
  /// **'Incubator full'**
  String get incubatorFull;

  /// No description provided for @incubatorExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand slot · {n} jelly'**
  String incubatorExpand(int n);

  /// No description provided for @incubatorPlacedSnack.
  ///
  /// In en, this message translates to:
  /// **'Incubation started!'**
  String get incubatorPlacedSnack;

  /// No description provided for @incubatorCollectedSnack.
  ///
  /// In en, this message translates to:
  /// **'Hatched into a larva!'**
  String get incubatorCollectedSnack;

  /// No description provided for @incubatorCollectedNymphSnack.
  ///
  /// In en, this message translates to:
  /// **'Hatched into a nymph!'**
  String get incubatorCollectedNymphSnack;

  /// No description provided for @incubatorExpandedSnack.
  ///
  /// In en, this message translates to:
  /// **'Incubator slot added!'**
  String get incubatorExpandedSnack;

  /// No description provided for @incubatorEmptySlot.
  ///
  /// In en, this message translates to:
  /// **'Empty slot'**
  String get incubatorEmptySlot;

  /// No description provided for @incubatorWaitingEggs.
  ///
  /// In en, this message translates to:
  /// **'Waiting eggs ({n})'**
  String incubatorWaitingEggs(int n);

  /// No description provided for @incubatorNoEggs.
  ///
  /// In en, this message translates to:
  /// **'No eggs to hatch'**
  String get incubatorNoEggs;

  /// No description provided for @incubatorIdleFullTidy.
  ///
  /// In en, this message translates to:
  /// **'Your storage is full, so no eggs can come in.\nTap \'Tidy up\' below to get the incubator going again.'**
  String get incubatorIdleFullTidy;

  /// No description provided for @incubatorIdleFull.
  ///
  /// In en, this message translates to:
  /// **'Your storage is full, so no eggs can come in.\nExtract or dismantle bugs, or add more slots.'**
  String get incubatorIdleFull;

  /// No description provided for @incubatorIdleFilter.
  ///
  /// In en, this message translates to:
  /// **'Your rarity filter is set to \'{f}\', so very few eggs come in.'**
  String incubatorIdleFilter(String f);

  /// No description provided for @incubatorIdleFilterBtn.
  ///
  /// In en, this message translates to:
  /// **'Change filter'**
  String get incubatorIdleFilterBtn;

  /// No description provided for @incubatorIdleNoEgg.
  ///
  /// In en, this message translates to:
  /// **'No eggs are waiting.\nEggs come in faster while the game is open.'**
  String get incubatorIdleNoEgg;

  /// No description provided for @storageFullIncubatorIdle.
  ///
  /// In en, this message translates to:
  /// **'Your storage is full\nNo eggs can come in, so the incubator is idle'**
  String get storageFullIncubatorIdle;

  /// No description provided for @incubatorHint.
  ///
  /// In en, this message translates to:
  /// **'Eggs go in automatically when a slot is free and hatch on their own.\nWant one sooner? Open the egg in storage and tap \'Hatch this first\'.'**
  String get incubatorHint;

  /// No description provided for @hatchNewView.
  ///
  /// In en, this message translates to:
  /// **'See {n} newly hatched'**
  String hatchNewView(String n);

  /// No description provided for @hatchTidyBtn.
  ///
  /// In en, this message translates to:
  /// **'Tidy up ({n})'**
  String hatchTidyBtn(String n);

  /// No description provided for @hatchTidyTitle.
  ///
  /// In en, this message translates to:
  /// **'Tidy up'**
  String get hatchTidyTitle;

  /// No description provided for @hatchTidyBody.
  ///
  /// In en, this message translates to:
  /// **'Feeds {n} bugs to the rarest bug of the same species.\nEquipped, locked, defense-team, trained, gacha, variant and bred bugs are kept.\nLock any bug you want to breed first.'**
  String hatchTidyBody(String n);

  /// No description provided for @hatchTidyDone.
  ///
  /// In en, this message translates to:
  /// **'Tidied {n} · {ups} went up in rarity'**
  String hatchTidyDone(String n, String ups);

  /// No description provided for @hatchTidyAuto.
  ///
  /// In en, this message translates to:
  /// **'Tidy up automatically on hatch'**
  String get hatchTidyAuto;

  /// No description provided for @hatchTidyAutoSub.
  ///
  /// In en, this message translates to:
  /// **'Entomologist Pass perk'**
  String get hatchTidyAutoSub;

  /// No description provided for @hatchAutoSwitch.
  ///
  /// In en, this message translates to:
  /// **'Auto-hatch'**
  String get hatchAutoSwitch;

  /// No description provided for @hatchTidyAutoPassBody.
  ///
  /// In en, this message translates to:
  /// **'Newly hatched bugs are fed to the rarest bug of the same species automatically.\nYou can turn this on with the Entomologist Pass.'**
  String get hatchTidyAutoPassBody;

  /// No description provided for @incubatorHintManual.
  ///
  /// In en, this message translates to:
  /// **'Tap an empty capsule to add an egg; tap a ready one to collect.'**
  String get incubatorHintManual;

  /// No description provided for @newbieTitle.
  ///
  /// In en, this message translates to:
  /// **'7-Day Starter'**
  String get newbieTitle;

  /// No description provided for @newbieSub.
  ///
  /// In en, this message translates to:
  /// **'One set opens each day. No deadline, so take your time'**
  String get newbieSub;

  /// No description provided for @newbieDayN.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String newbieDayN(String n);

  /// No description provided for @newbieGot.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get newbieGot;

  /// No description provided for @newbieLocked.
  ///
  /// In en, this message translates to:
  /// **'Not open yet'**
  String get newbieLocked;

  /// No description provided for @tierKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'You keep'**
  String get tierKeepTitle;

  /// No description provided for @tierKeepBugs.
  ///
  /// In en, this message translates to:
  /// **'{n} bugs (training and grades too)'**
  String tierKeepBugs(int n);

  /// No description provided for @tierKeepGear.
  ///
  /// In en, this message translates to:
  /// **'{n} equipped gear'**
  String tierKeepGear(int n);

  /// No description provided for @tierKeepDex.
  ///
  /// In en, this message translates to:
  /// **'{n} species in your dex'**
  String tierKeepDex(int n);

  /// No description provided for @tierKeepSkill.
  ///
  /// In en, this message translates to:
  /// **'{n} unlocked skills'**
  String tierKeepSkill(int n);

  /// No description provided for @tierKeepResearch.
  ///
  /// In en, this message translates to:
  /// **'{n} total research levels'**
  String tierKeepResearch(int n);

  /// No description provided for @tierKeepRest.
  ///
  /// In en, this message translates to:
  /// **'Jelly, fossils and fairies'**
  String get tierKeepRest;

  /// No description provided for @tierResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Starts over'**
  String get tierResetTitle;

  /// No description provided for @tierResetBody.
  ///
  /// In en, this message translates to:
  /// **'Level, stat upgrades, gold, materials (chitin, mineral, sap) and hunting ground.\n\nMonsters get tougher, but rewards grow too. Rankings look at difficulty first, so you move up even at a low level.'**
  String get tierResetBody;

  /// No description provided for @breedPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'What the egg may get'**
  String get breedPreviewTitle;

  /// No description provided for @breedPreviewTrait.
  ///
  /// In en, this message translates to:
  /// **'Trait'**
  String get breedPreviewTrait;

  /// No description provided for @breedPreviewNewTrait.
  ///
  /// In en, this message translates to:
  /// **'New trait {p}'**
  String breedPreviewNewTrait(String p);

  /// No description provided for @breedPreviewShiny.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get breedPreviewShiny;

  /// No description provided for @breedPreviewSize.
  ///
  /// In en, this message translates to:
  /// **'Around the parents\' average'**
  String get breedPreviewSize;

  /// No description provided for @breedPreviewRarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get breedPreviewRarity;

  /// No description provided for @breedPreviewRandom.
  ///
  /// In en, this message translates to:
  /// **'Rolled fresh, not inherited'**
  String get breedPreviewRandom;

  /// No description provided for @upgradeLockedMore.
  ///
  /// In en, this message translates to:
  /// **'Beat bosses to unlock {n} more upgrades'**
  String upgradeLockedMore(int n);

  /// No description provided for @unlockedNew.
  ///
  /// In en, this message translates to:
  /// **'Newly unlocked!'**
  String get unlockedNew;

  /// No description provided for @tabLocked.
  ///
  /// In en, this message translates to:
  /// **'Opens after more hunting-ground bosses: {n} to go'**
  String tabLocked(int n);

  /// No description provided for @badgeNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get badgeNew;

  /// No description provided for @duelChestTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily duel chest'**
  String get duelChestTitle;

  /// No description provided for @duelChestClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get duelChestClaim;

  /// No description provided for @duelChestGot.
  ///
  /// In en, this message translates to:
  /// **'Duel chest opened!'**
  String get duelChestGot;

  /// No description provided for @duelChestDone.
  ///
  /// In en, this message translates to:
  /// **'You already opened today\'s chest. Come back tomorrow.'**
  String get duelChestDone;

  /// No description provided for @duelChestHint.
  ///
  /// In en, this message translates to:
  /// **'Finish {n} duels today to open it. Losses count too.'**
  String duelChestHint(int n);

  /// No description provided for @defenseLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Defense log'**
  String get defenseLogTitle;

  /// No description provided for @defenseLogSub.
  ///
  /// In en, this message translates to:
  /// **'The last 20 times others challenged your defense team. Your duel squad is your defense team.'**
  String get defenseLogSub;

  /// No description provided for @defenseLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one has challenged you yet.'**
  String get defenseLogEmpty;

  /// No description provided for @defenseHeld.
  ///
  /// In en, this message translates to:
  /// **'Defended'**
  String get defenseHeld;

  /// No description provided for @defenseLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get defenseLost;

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n}m ago'**
  String agoMinutes(int n);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{n}h ago'**
  String agoHours(int n);

  /// No description provided for @agoDays.
  ///
  /// In en, this message translates to:
  /// **'{n}d ago'**
  String agoDays(int n);

  /// No description provided for @gachaPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'This week\'s bug · {name}'**
  String gachaPickupTitle(String name);

  /// No description provided for @gachaPickupSub.
  ///
  /// In en, this message translates to:
  /// **'{p}% chance on every draw · changes in {left}'**
  String gachaPickupSub(String p, String left);

  /// No description provided for @eggOddsRarityHead.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get eggOddsRarityHead;

  /// No description provided for @eggOddsKindHead.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get eggOddsKindHead;

  /// No description provided for @eggOddsPickup.
  ///
  /// In en, this message translates to:
  /// **'This week\'s bug {name} {p}%'**
  String eggOddsPickup(String name, String p);

  /// No description provided for @eggOddsPickupRest.
  ///
  /// In en, this message translates to:
  /// **'Each of the other {n} species {p}%'**
  String eggOddsPickupRest(int n, String p);

  /// No description provided for @eggOddsPickupNote.
  ///
  /// In en, this message translates to:
  /// **'This week\'s bug changes every Monday at 9 AM (KST). Rarity, grade and variant odds stay the same.'**
  String get eggOddsPickupNote;

  /// No description provided for @dexTabSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get dexTabSets;

  /// No description provided for @dexSetsHint.
  ///
  /// In en, this message translates to:
  /// **'Complete a set\'s goals with every bug in it for a permanent hunting bonus. Each stage makes it bigger.'**
  String get dexSetsHint;

  /// No description provided for @festivalTitle.
  ///
  /// In en, this message translates to:
  /// **'Forest Festival'**
  String get festivalTitle;

  /// No description provided for @festivalLeft.
  ///
  /// In en, this message translates to:
  /// **'Days left: {n}'**
  String festivalLeft(int n);

  /// No description provided for @festivalShopOnly.
  ///
  /// In en, this message translates to:
  /// **'Tasks are over · Days left to exchange: {n}'**
  String festivalShopOnly(int n);

  /// No description provided for @festivalSub.
  ///
  /// In en, this message translates to:
  /// **'Finish tasks to earn acorns, then trade them in the exchange. Tasks reset daily at midnight (KST). Leftover acorns don\'t carry over to the next festival.'**
  String get festivalSub;

  /// No description provided for @festivalTasks.
  ///
  /// In en, this message translates to:
  /// **'Festival tasks'**
  String get festivalTasks;

  /// No description provided for @festivalShop.
  ///
  /// In en, this message translates to:
  /// **'Acorn exchange'**
  String get festivalShop;

  /// No description provided for @festivalStock.
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String festivalStock(int n);

  /// No description provided for @festivalSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get festivalSoldOut;

  /// No description provided for @festivalGot.
  ///
  /// In en, this message translates to:
  /// **'Acorns received'**
  String get festivalGot;

  /// No description provided for @festivalBought.
  ///
  /// In en, this message translates to:
  /// **'Received {name}'**
  String festivalBought(String name);

  /// No description provided for @upgradeFxBossDps.
  ///
  /// In en, this message translates to:
  /// **'Boss DPS {from} → {to}'**
  String upgradeFxBossDps(String from, String to);

  /// No description provided for @offlineShort.
  ///
  /// In en, this message translates to:
  /// **'While you were away: gold +{gold} · XP +{xp}'**
  String offlineShort(String gold, String xp);

  /// No description provided for @worldBossProgress.
  ///
  /// In en, this message translates to:
  /// **'Goal {goal} · {pct}% reached · {damage} dealt'**
  String worldBossProgress(String goal, String pct, String damage);

  /// No description provided for @festivalBuyAsk.
  ///
  /// In en, this message translates to:
  /// **'Trade {n} acorns for this?'**
  String festivalBuyAsk(int n);

  /// No description provided for @festivalBuy.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get festivalBuy;

  /// No description provided for @seasonGoldToast.
  ///
  /// In en, this message translates to:
  /// **'Last duel season reward · Gold +{gold}'**
  String seasonGoldToast(String gold);

  /// No description provided for @festivalNeed.
  ///
  /// In en, this message translates to:
  /// **'Not enough acorns'**
  String get festivalNeed;

  /// No description provided for @festivalEggNote.
  ///
  /// In en, this message translates to:
  /// **'Boss eggs arrive when your storage has room'**
  String get festivalEggNote;

  /// No description provided for @tierMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Better in the new difficulty'**
  String get tierMoreTitle;

  /// No description provided for @tierMoreRarity.
  ///
  /// In en, this message translates to:
  /// **'Legendary rarity from found eggs {a}% → {b}%'**
  String tierMoreRarity(String a, String b);

  /// No description provided for @tierMoreHatch.
  ///
  /// In en, this message translates to:
  /// **'Hatching takes {p}% less time'**
  String tierMoreHatch(String p);

  /// No description provided for @guideRarityTier.
  ///
  /// In en, this message translates to:
  /// **'Higher difficulties drop rarer eggs, and the higher you\'ve reached, the faster eggs hatch.\n{rows}'**
  String guideRarityTier(String rows);

  /// No description provided for @dexSetStage.
  ///
  /// In en, this message translates to:
  /// **'Stage {n}'**
  String dexSetStage(int n);

  /// No description provided for @dexSetGoal1.
  ///
  /// In en, this message translates to:
  /// **'raised to training Lv{level}'**
  String dexSetGoal1(int level);

  /// No description provided for @dexSetGoal.
  ///
  /// In en, this message translates to:
  /// **'grade {grade} or higher · {wins} duel wins each'**
  String dexSetGoal(String grade, int wins);

  /// No description provided for @dexSetGoalMax.
  ///
  /// In en, this message translates to:
  /// **'grade {grade} · {wins} duel wins each'**
  String dexSetGoalMax(String grade, int wins);

  /// No description provided for @dexSetNext.
  ///
  /// In en, this message translates to:
  /// **'Next stage: every bug {goal}'**
  String dexSetNext(String goal);

  /// No description provided for @dexSetWins.
  ///
  /// In en, this message translates to:
  /// **'{now}/{need} wins'**
  String dexSetWins(int now, int need);

  /// No description provided for @dexSetDone.
  ///
  /// In en, this message translates to:
  /// **'All stages complete!'**
  String get dexSetDone;

  /// No description provided for @dexDuelWins.
  ///
  /// In en, this message translates to:
  /// **'Duel rounds won'**
  String get dexDuelWins;

  /// No description provided for @dexBig.
  ///
  /// In en, this message translates to:
  /// **'Giant'**
  String get dexBig;

  /// No description provided for @dexBigStamp.
  ///
  /// In en, this message translates to:
  /// **'Giant stamp'**
  String get dexBigStamp;

  /// No description provided for @dexBigNeed.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of max size or more'**
  String dexBigNeed(int pct);

  /// No description provided for @dexNotFoundLater.
  ///
  /// In en, this message translates to:
  /// **'You have not met this bug yet. It appears in the wild once you reach Normal, and you can already find it in the Egg Draw.'**
  String get dexNotFoundLater;

  /// No description provided for @tierNewBugs.
  ///
  /// In en, this message translates to:
  /// **'New species now appear in the wild'**
  String get tierNewBugs;

  /// No description provided for @worldBossTitle.
  ///
  /// In en, this message translates to:
  /// **'World Boss'**
  String get worldBossTitle;

  /// No description provided for @worldBossOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the World Boss. Please check your connection.'**
  String get worldBossOffline;

  /// No description provided for @worldBossRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get worldBossRetry;

  /// No description provided for @worldBossGot.
  ///
  /// In en, this message translates to:
  /// **'Chests claimed!'**
  String get worldBossGot;

  /// No description provided for @worldBossClosed.
  ///
  /// In en, this message translates to:
  /// **'This week\'s boss is over · New boss on Monday'**
  String get worldBossClosed;

  /// No description provided for @worldBossBadBug.
  ///
  /// In en, this message translates to:
  /// **'One of these bugs can\'t join right now'**
  String get worldBossBadBug;

  /// No description provided for @worldBossPick.
  ///
  /// In en, this message translates to:
  /// **'Choose bugs (up to {n})'**
  String worldBossPick(int n);

  /// No description provided for @worldBossWeakTag.
  ///
  /// In en, this message translates to:
  /// **'Weakness'**
  String get worldBossWeakTag;

  /// No description provided for @worldBossWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak to {element}'**
  String worldBossWeak(String element);

  /// No description provided for @worldBossLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String worldBossLeft(String time);

  /// No description provided for @worldBossTeam.
  ///
  /// In en, this message translates to:
  /// **'Your team'**
  String get worldBossTeam;

  /// No description provided for @worldBossNoAdult.
  ///
  /// In en, this message translates to:
  /// **'You need an adult bug to fight. Raise one from the incubator.'**
  String get worldBossNoAdult;

  /// No description provided for @worldBossAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack ({left}/{max} left today)'**
  String worldBossAttack(int left, int max);

  /// No description provided for @worldBossNote.
  ///
  /// In en, this message translates to:
  /// **'Each attack gives {n} fossils. Your bugs won\'t get hurt.'**
  String worldBossNote(int n);

  /// No description provided for @worldBossBoxTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared chests'**
  String get worldBossBoxTitle;

  /// No description provided for @worldBossBoxNote.
  ///
  /// In en, this message translates to:
  /// **'Chests open as everyone\'s damage adds up. Attack at least once this week to get every opened chest.'**
  String get worldBossBoxNote;

  /// No description provided for @worldBossClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim opened chests'**
  String get worldBossClaim;

  /// No description provided for @worldBossRank.
  ///
  /// In en, this message translates to:
  /// **'Damage ranking ({n} players)'**
  String worldBossRank(int n);

  /// No description provided for @worldBossRankEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one has attacked yet. Be the first!'**
  String get worldBossRankEmpty;

  /// No description provided for @comebackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get comebackTitle;

  /// No description provided for @comebackBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ve been waiting for over {days} days. Here\'s a gift to get you going again.'**
  String comebackBody(int days);

  /// No description provided for @comebackEggNote.
  ///
  /// In en, this message translates to:
  /// **'Eggs go to your storage. Half the time they\'re the same as gacha eggs'**
  String get comebackEggNote;

  /// No description provided for @comebackClaimed.
  ///
  /// In en, this message translates to:
  /// **'Welcome-back gift received!'**
  String get comebackClaimed;

  /// No description provided for @newbieClaimed.
  ///
  /// In en, this message translates to:
  /// **'Starter mission reward received!'**
  String get newbieClaimed;

  /// No description provided for @hatchCompareFirst.
  ///
  /// In en, this message translates to:
  /// **'No other of this species to compare'**
  String get hatchCompareFirst;

  /// No description provided for @hatchCompareRarer.
  ///
  /// In en, this message translates to:
  /// **'Rarer than yours (best so far: {g})'**
  String hatchCompareRarer(String g);

  /// No description provided for @hatchCompareLessRare.
  ///
  /// In en, this message translates to:
  /// **'You own a rarer one ({g})'**
  String hatchCompareLessRare(String g);

  /// No description provided for @hatchCompareBetter.
  ///
  /// In en, this message translates to:
  /// **'Better than yours (avg {a} → {b})'**
  String hatchCompareBetter(String a, String b);

  /// No description provided for @hatchCompareWorse.
  ///
  /// In en, this message translates to:
  /// **'Yours is as good or better (avg {a})'**
  String hatchCompareWorse(String a);

  /// No description provided for @bossEggGot.
  ///
  /// In en, this message translates to:
  /// **'You got a boss egg!'**
  String get bossEggGot;

  /// No description provided for @bossEggWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your storage is full — boss eggs waiting: {n}\nThey come in when there\'s room'**
  String bossEggWaiting(String n);

  /// No description provided for @hatchOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto-hatch order'**
  String get hatchOrderLabel;

  /// No description provided for @hatchOrderFast.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get hatchOrderFast;

  /// No description provided for @hatchOrderRare.
  ///
  /// In en, this message translates to:
  /// **'Rarest'**
  String get hatchOrderRare;

  /// No description provided for @hatchFirstPick.
  ///
  /// In en, this message translates to:
  /// **'Hatch this first'**
  String get hatchFirstPick;

  /// No description provided for @hatchFirstSub.
  ///
  /// In en, this message translates to:
  /// **'Goes in as soon as a slot frees up'**
  String get hatchFirstSub;

  /// No description provided for @hatchFirstOn.
  ///
  /// In en, this message translates to:
  /// **'Queued to hatch first'**
  String get hatchFirstOn;

  /// No description provided for @hatchFirstCancel.
  ///
  /// In en, this message translates to:
  /// **'Tap to cancel'**
  String get hatchFirstCancel;

  /// No description provided for @incubatorCollectAll.
  ///
  /// In en, this message translates to:
  /// **'Collect all ({n})'**
  String incubatorCollectAll(int n);

  /// No description provided for @incubatorCollectAllDone.
  ///
  /// In en, this message translates to:
  /// **'Collected {n} bugs'**
  String incubatorCollectAllDone(int n);

  /// No description provided for @incubatorPick.
  ///
  /// In en, this message translates to:
  /// **'Choose an egg'**
  String get incubatorPick;

  /// No description provided for @disassembleTitle.
  ///
  /// In en, this message translates to:
  /// **'Disassemble'**
  String get disassembleTitle;

  /// No description provided for @disassembleDesc.
  ///
  /// In en, this message translates to:
  /// **'Convert to {n} jelly'**
  String disassembleDesc(int n);

  /// No description provided for @disassembleConfirm.
  ///
  /// In en, this message translates to:
  /// **'This bug is hard to get back. Disassemble it?'**
  String get disassembleConfirm;

  /// No description provided for @disassembleAction.
  ///
  /// In en, this message translates to:
  /// **'Disassemble'**
  String get disassembleAction;

  /// No description provided for @incubatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Incubating'**
  String get incubatingLabel;

  /// No description provided for @hatchRevealGreat.
  ///
  /// In en, this message translates to:
  /// **'Excellent stats!'**
  String get hatchRevealGreat;

  /// No description provided for @hatchRevealAvg.
  ///
  /// In en, this message translates to:
  /// **'Stat average {avg}'**
  String hatchRevealAvg(String avg);

  /// No description provided for @hatchRevealOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get hatchRevealOk;

  /// No description provided for @hatchRevealNext.
  ///
  /// In en, this message translates to:
  /// **'Next ({n} left)'**
  String hatchRevealNext(String n);

  /// No description provided for @hatchRevealSkipAll.
  ///
  /// In en, this message translates to:
  /// **'Skip all'**
  String get hatchRevealSkipAll;

  /// No description provided for @hatchRevealGreatEssenceWarn.
  ///
  /// In en, this message translates to:
  /// **'This bug has excellent stats (average {avg}).\nConvert it to essence anyway?'**
  String hatchRevealGreatEssenceWarn(String avg);

  /// No description provided for @hatchRevealTitle.
  ///
  /// In en, this message translates to:
  /// **'Hatched!'**
  String get hatchRevealTitle;

  /// No description provided for @disassembleSnack.
  ///
  /// In en, this message translates to:
  /// **'Disassembled'**
  String get disassembleSnack;

  /// No description provided for @disassembleEquipped.
  ///
  /// In en, this message translates to:
  /// **'Equipped bugs cannot be disassembled'**
  String get disassembleEquipped;

  /// No description provided for @disassembleIncubating.
  ///
  /// In en, this message translates to:
  /// **'Eggs in the incubator cannot be disassembled'**
  String get disassembleIncubating;

  /// No description provided for @disassembleFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot disassemble'**
  String get disassembleFailed;

  /// No description provided for @bugDescTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get bugDescTitle;

  /// No description provided for @onlyAdultTrain.
  ///
  /// In en, this message translates to:
  /// **'Only adults can be trained'**
  String get onlyAdultTrain;

  /// No description provided for @craftTitle.
  ///
  /// In en, this message translates to:
  /// **'Craft'**
  String get craftTitle;

  /// No description provided for @craftMake.
  ///
  /// In en, this message translates to:
  /// **'Craft'**
  String get craftMake;

  /// No description provided for @craftPotion.
  ///
  /// In en, this message translates to:
  /// **'{buff} Potion'**
  String craftPotion(String buff);

  /// No description provided for @craftAllPotion.
  ///
  /// In en, this message translates to:
  /// **'All-in-One Potion'**
  String get craftAllPotion;

  /// No description provided for @craftedSnack.
  ///
  /// In en, this message translates to:
  /// **'Crafted {name}!'**
  String craftedSnack(String name);

  /// No description provided for @missionJellyDoneToday.
  ///
  /// In en, this message translates to:
  /// **'You got all {n} mission jelly rewards today — moved on to the next mission without jelly (more tomorrow)'**
  String missionJellyDoneToday(String n);

  /// No description provided for @missionJellyDoneShort.
  ///
  /// In en, this message translates to:
  /// **'Jelly done today · more tomorrow'**
  String get missionJellyDoneShort;

  /// No description provided for @missionSwapTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Mission'**
  String get missionSwapTitle;

  /// No description provided for @missionSwapBody.
  ///
  /// In en, this message translates to:
  /// **'Swap the {current} mission\nfor {next}?\n\nNo reward, and current progress will be lost.'**
  String missionSwapBody(String current, String next);

  /// No description provided for @missionSwapImpossible.
  ///
  /// In en, this message translates to:
  /// **'If the upgrade mission is too hard,\nyou can swap it for {next} for free.\n\nNo reward, and current progress will be lost.'**
  String missionSwapImpossible(String next);

  /// No description provided for @missionSwapFreeShort.
  ///
  /// In en, this message translates to:
  /// **'Tap to swap free'**
  String get missionSwapFreeShort;

  /// No description provided for @missionSwapAction.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get missionSwapAction;

  /// No description provided for @missionSwapFree.
  ///
  /// In en, this message translates to:
  /// **'Swap free'**
  String get missionSwapFree;

  /// No description provided for @missionSwapped.
  ///
  /// In en, this message translates to:
  /// **'Mission changed'**
  String get missionSwapped;

  /// No description provided for @missionSwapFailed.
  ///
  /// In en, this message translates to:
  /// **'Can\'t change the mission right now'**
  String get missionSwapFailed;

  /// No description provided for @missionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Missions'**
  String get missionsTitle;

  /// No description provided for @missionKillMonsters.
  ///
  /// In en, this message translates to:
  /// **'Hunt Monsters'**
  String get missionKillMonsters;

  /// No description provided for @missionKillBosses.
  ///
  /// In en, this message translates to:
  /// **'Defeat Bosses'**
  String get missionKillBosses;

  /// No description provided for @missionBuyUpgrades.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Stats'**
  String get missionBuyUpgrades;

  /// No description provided for @missionForgeItems.
  ///
  /// In en, this message translates to:
  /// **'Forge Gear'**
  String get missionForgeItems;

  /// No description provided for @missionReachStage.
  ///
  /// In en, this message translates to:
  /// **'Reach Stage'**
  String get missionReachStage;

  /// No description provided for @missionClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get missionClaim;

  /// No description provided for @missionComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete! Tap to claim'**
  String get missionComplete;

  /// No description provided for @missionClaimedSnack.
  ///
  /// In en, this message translates to:
  /// **'Mission reward claimed!'**
  String get missionClaimedSnack;

  /// No description provided for @upAttackDesc.
  ///
  /// In en, this message translates to:
  /// **'Increases damage dealt per hit.'**
  String get upAttackDesc;

  /// No description provided for @upAttackSpeedDesc.
  ///
  /// In en, this message translates to:
  /// **'More attacks per second; faster hunting.'**
  String get upAttackSpeedDesc;

  /// No description provided for @upCritDesc.
  ///
  /// In en, this message translates to:
  /// **'Increases critical hit chance.'**
  String get upCritDesc;

  /// No description provided for @upCritDamageDesc.
  ///
  /// In en, this message translates to:
  /// **'Increases the critical hit damage multiplier.'**
  String get upCritDamageDesc;

  /// No description provided for @upBossDamageDesc.
  ///
  /// In en, this message translates to:
  /// **'Extra damage dealt to bosses.'**
  String get upBossDamageDesc;

  /// No description provided for @upMaxHpDesc.
  ///
  /// In en, this message translates to:
  /// **'Increases max HP so you last longer.'**
  String get upMaxHpDesc;

  /// No description provided for @upDefenseDesc.
  ///
  /// In en, this message translates to:
  /// **'Reduces damage taken from enemies.'**
  String get upDefenseDesc;

  /// No description provided for @upRegenDesc.
  ///
  /// In en, this message translates to:
  /// **'Recover a share of max HP every second. Lets you outlast hits.'**
  String get upRegenDesc;

  /// No description provided for @upRewardDesc.
  ///
  /// In en, this message translates to:
  /// **'More gold earned per monster kill.'**
  String get upRewardDesc;

  /// No description provided for @upXpDesc.
  ///
  /// In en, this message translates to:
  /// **'More XP earned per monster kill.'**
  String get upXpDesc;

  /// No description provided for @upBugFindDesc.
  ///
  /// In en, this message translates to:
  /// **'Increases the chance to find bugs.'**
  String get upBugFindDesc;

  /// No description provided for @upMaterialFindDesc.
  ///
  /// In en, this message translates to:
  /// **'Increases enhancement materials gained.'**
  String get upMaterialFindDesc;

  /// No description provided for @upEvadeDesc.
  ///
  /// In en, this message translates to:
  /// **'Chance to dodge a monster\'s attack and take no damage. Works on bosses too.'**
  String get upEvadeDesc;

  /// No description provided for @upBoostDesc.
  ///
  /// In en, this message translates to:
  /// **'Each tap fills the boost more, so you keep max boost with fewer taps.'**
  String get upBoostDesc;

  /// No description provided for @upBugBuffDesc.
  ///
  /// In en, this message translates to:
  /// **'Gold bonus grows with bugs owned + species discovered in the Codex (up to 50 combined).'**
  String get upBugBuffDesc;

  /// No description provided for @tagCommonMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get tagCommonMaterial;

  /// No description provided for @tagPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get tagPremium;

  /// No description provided for @materialChitinDesc.
  ///
  /// In en, this message translates to:
  /// **'A hard exoskeleton shard. Used for advanced upgrade costs, training points and breakthroughs.'**
  String get materialChitinDesc;

  /// No description provided for @materialMineralDesc.
  ///
  /// In en, this message translates to:
  /// **'A hard mined mineral. Used for advanced upgrade costs, training points and breakthroughs.'**
  String get materialMineralDesc;

  /// No description provided for @materialSapDesc.
  ///
  /// In en, this message translates to:
  /// **'Hardened crystallized tree sap. Used for advanced upgrade costs, training points and breakthroughs.'**
  String get materialSapDesc;

  /// No description provided for @materialJellyDesc.
  ///
  /// In en, this message translates to:
  /// **'A special currency for egg and skill draws, extra slots, and skipping waits.'**
  String get materialJellyDesc;

  /// No description provided for @materialFossil.
  ///
  /// In en, this message translates to:
  /// **'Fossil Shard'**
  String get materialFossil;

  /// No description provided for @materialFossilDesc.
  ///
  /// In en, this message translates to:
  /// **'A shard of petrified insect. One is spent per hammer strike at the forge.'**
  String get materialFossilDesc;

  /// No description provided for @saveBrokenTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your save'**
  String get saveBrokenTitle;

  /// No description provided for @saveBrokenUpdate.
  ///
  /// In en, this message translates to:
  /// **'This account’s save is newer than the app.\nUpdate to the latest version to continue where you left off.'**
  String get saveBrokenUpdate;

  /// No description provided for @saveBrokenCorrupt.
  ///
  /// In en, this message translates to:
  /// **'Your save couldn\'t be read.\nThe original is kept safely on this device and was not overwritten.'**
  String get saveBrokenCorrupt;

  /// No description provided for @saveBrokenKeep.
  ///
  /// In en, this message translates to:
  /// **'The game is paused to protect your progress. Continuing could erase your save.'**
  String get saveBrokenKeep;

  /// No description provided for @saveBrokenSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get saveBrokenSupport;

  /// No description provided for @eventRewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Bug King Trials results are in'**
  String get eventRewardTitle;

  /// No description provided for @eventRewardRank.
  ///
  /// In en, this message translates to:
  /// **'Round {round} — rank {rank}'**
  String eventRewardRank(String round, int rank);

  /// No description provided for @eventRewardNone.
  ///
  /// In en, this message translates to:
  /// **'You didn\'t place this round. Here\'s your entry reward!'**
  String get eventRewardNone;

  /// No description provided for @eventRewardPhysical.
  ///
  /// In en, this message translates to:
  /// **'You placed for a real prize! Fill in the form below. Physical prizes ship to Korean addresses only — outside Korea you receive the in-game rewards.'**
  String get eventRewardPhysical;

  /// No description provided for @eventRewardApply.
  ///
  /// In en, this message translates to:
  /// **'Claim prize'**
  String get eventRewardApply;

  /// No description provided for @eventRewardClaim.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get eventRewardClaim;

  /// No description provided for @badgeChampion.
  ///
  /// In en, this message translates to:
  /// **'R{round} Champion'**
  String badgeChampion(int round);

  /// No description provided for @badgeSilver.
  ///
  /// In en, this message translates to:
  /// **'R{round} 2nd'**
  String badgeSilver(int round);

  /// No description provided for @badgeBronze.
  ///
  /// In en, this message translates to:
  /// **'R{round} 3rd'**
  String badgeBronze(int round);

  /// No description provided for @badgeFinalist.
  ///
  /// In en, this message translates to:
  /// **'R{round} Finalist'**
  String badgeFinalist(int round);

  /// No description provided for @nicknameBadChars.
  ///
  /// In en, this message translates to:
  /// **'Letters and numbers only (no emoji or stray marks)'**
  String get nicknameBadChars;

  /// No description provided for @nicknameSameName.
  ///
  /// In en, this message translates to:
  /// **'Please pick a name different from your current one.'**
  String get nicknameSameName;

  /// No description provided for @eventRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rank rewards'**
  String get eventRewardsTitle;

  /// No description provided for @eventRankOne.
  ///
  /// In en, this message translates to:
  /// **'1st'**
  String get eventRankOne;

  /// No description provided for @eventRankRange.
  ///
  /// In en, this message translates to:
  /// **'{a}–{b}'**
  String eventRankRange(int a, int b);

  /// No description provided for @eventRewardRealBug.
  ///
  /// In en, this message translates to:
  /// **'Real beetle (ships in Korea)'**
  String get eventRewardRealBug;

  /// No description provided for @eventRewardJelly.
  ///
  /// In en, this message translates to:
  /// **'Jelly ×{n}'**
  String eventRewardJelly(int n);

  /// No description provided for @eventRewardParticipationRow.
  ///
  /// In en, this message translates to:
  /// **'Entry (1+ runs)'**
  String get eventRewardParticipationRow;

  /// No description provided for @buffCooldownAsk.
  ///
  /// In en, this message translates to:
  /// **'Next free activation in {t}.\nActivate now for {n} jelly?'**
  String buffCooldownAsk(String t, int n);

  /// No description provided for @buffBtnFreeLeft.
  ///
  /// In en, this message translates to:
  /// **'Free in {t}'**
  String buffBtnFreeLeft(String t);

  /// No description provided for @buffBtnJelly.
  ///
  /// In en, this message translates to:
  /// **'Use {n}'**
  String buffBtnJelly(int n);

  /// No description provided for @buffBtnPassLeft.
  ///
  /// In en, this message translates to:
  /// **'Pass: {n}d left'**
  String buffBtnPassLeft(int n);

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @eventRewardTitleAward.
  ///
  /// In en, this message translates to:
  /// **'Title “{name}”'**
  String eventRewardTitleAward(String name);

  /// No description provided for @stanceCycle.
  ///
  /// In en, this message translates to:
  /// **'ATK › HEAL › DEF › ATK'**
  String get stanceCycle;

  /// No description provided for @tierClearTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} difficulty cleared!'**
  String tierClearTitle(String name);

  /// No description provided for @tierNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Entering {name} difficulty'**
  String tierNextTitle(String name);

  /// No description provided for @tierNextBody.
  ///
  /// In en, this message translates to:
  /// **'Zone, level, upgrades, gold and materials reset to the beginning.\n\nBugs, gear, the dex, jelly and skills all stay with you.\n\nRankings sort by difficulty first - moving up puts you above lower tiers even at a low level.\n\nMonsters get much stronger.'**
  String get tierNextBody;

  /// No description provided for @tierNextGo.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get tierNextGo;

  /// No description provided for @tierStayHere.
  ///
  /// In en, this message translates to:
  /// **'Stay a while'**
  String get tierStayHere;

  /// No description provided for @tierAllClear.
  ///
  /// In en, this message translates to:
  /// **'You conquered every difficulty. A true entomologist!'**
  String get tierAllClear;

  /// No description provided for @tierEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get tierEasy;

  /// No description provided for @tierNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get tierNormal;

  /// No description provided for @tierHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get tierHard;

  /// No description provided for @tierExtreme.
  ///
  /// In en, this message translates to:
  /// **'Extreme'**
  String get tierExtreme;

  /// No description provided for @netLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get netLostTitle;

  /// No description provided for @netLostBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection.\nProgress is only saved while connected.'**
  String get netLostBody;

  /// No description provided for @netRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get netRetry;

  /// No description provided for @sessionTakenTitle.
  ///
  /// In en, this message translates to:
  /// **'Playing on another device'**
  String get sessionTakenTitle;

  /// No description provided for @sessionTakenBody.
  ///
  /// In en, this message translates to:
  /// **'This account was opened on another device.\n\nContinue here to load the progress from that device.'**
  String get sessionTakenBody;

  /// No description provided for @sessionTakenContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue on this device'**
  String get sessionTakenContinue;

  /// No description provided for @sessionTakenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load. Please try again in a moment.'**
  String get sessionTakenFailed;

  /// No description provided for @netToTitle.
  ///
  /// In en, this message translates to:
  /// **'Back to title'**
  String get netToTitle;

  /// No description provided for @netStillDown.
  ///
  /// In en, this message translates to:
  /// **'Still not connected'**
  String get netStillDown;

  /// No description provided for @materialsHint.
  ///
  /// In en, this message translates to:
  /// **'Materials — used for upgrades, training, breakthroughs & crafting (tap for details)'**
  String get materialsHint;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hello!'**
  String get chatEmpty;

  /// No description provided for @chatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Chat isn\'t available right now'**
  String get chatUnavailable;

  /// No description provided for @chatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your message'**
  String get chatSendFailed;

  /// No description provided for @chatTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message is too long (max {max})'**
  String chatTooLong(int max);

  /// No description provided for @chatBlockedWord.
  ///
  /// In en, this message translates to:
  /// **'That message contains blocked words'**
  String get chatBlockedWord;

  /// No description provided for @chatTooFast.
  ///
  /// In en, this message translates to:
  /// **'Please slow down a little'**
  String get chatTooFast;

  /// No description provided for @chatMuted.
  ///
  /// In en, this message translates to:
  /// **'You\'re muted in chat · {time} left'**
  String chatMuted(String time);

  /// No description provided for @chatSpamWarning.
  ///
  /// In en, this message translates to:
  /// **'This looks like spam. Keep going and you\'ll be muted for a while'**
  String get chatSpamWarning;

  /// No description provided for @chatBlockedList.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get chatBlockedList;

  /// No description provided for @chatBlockedListEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone'**
  String get chatBlockedListEmpty;

  /// No description provided for @chatUnblockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}?'**
  String chatUnblockTitle(String name);

  /// No description provided for @chatUnblockBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see their messages again.'**
  String get chatUnblockBody;

  /// No description provided for @chatReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get chatReport;

  /// No description provided for @chatBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get chatBlock;

  /// No description provided for @chatUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get chatUnblock;

  /// No description provided for @chatDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatDelete;

  /// No description provided for @chatDeleted.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get chatDeleted;

  /// No description provided for @chatDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this message?'**
  String get chatDeleteTitle;

  /// No description provided for @chatDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your message for everyone. It can\'t be undone.'**
  String get chatDeleteBody;

  /// No description provided for @chatReported.
  ///
  /// In en, this message translates to:
  /// **'Reported. We\'ll review it'**
  String get chatReported;

  /// No description provided for @chatBlockedUser.
  ///
  /// In en, this message translates to:
  /// **'Blocked {name}'**
  String chatBlockedUser(String name);

  /// No description provided for @chatUnblockedUser.
  ///
  /// In en, this message translates to:
  /// **'Unblocked {name}'**
  String chatUnblockedUser(String name);

  /// No description provided for @chatBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Message from a blocked user'**
  String get chatBlockedMessage;

  /// No description provided for @chatReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this message?'**
  String get chatReportTitle;

  /// No description provided for @chatReportBody.
  ///
  /// In en, this message translates to:
  /// **'Report abuse, spam or scams. Repeatedly reported users get restricted.'**
  String get chatReportBody;

  /// No description provided for @chatBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String chatBlockTitle(String name);

  /// No description provided for @chatBlockBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see their messages anymore. You can undo this in settings.'**
  String get chatBlockBody;

  /// No description provided for @chatTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get chatTranslate;

  /// No description provided for @chatTranslated.
  ///
  /// In en, this message translates to:
  /// **'Translated'**
  String get chatTranslated;

  /// No description provided for @chatShowOriginal.
  ///
  /// In en, this message translates to:
  /// **'See original'**
  String get chatShowOriginal;

  /// No description provided for @chatShowTranslated.
  ///
  /// In en, this message translates to:
  /// **'See translation'**
  String get chatShowTranslated;

  /// No description provided for @chatRules.
  ///
  /// In en, this message translates to:
  /// **'Please be respectful. Abuse, ads and sharing personal info are not allowed.'**
  String get chatRules;

  /// No description provided for @nicknameBlockedWord.
  ///
  /// In en, this message translates to:
  /// **'That nickname contains blocked words'**
  String get nicknameBlockedWord;

  /// No description provided for @nicknameTaken.
  ///
  /// In en, this message translates to:
  /// **'That nickname is already in use'**
  String get nicknameTaken;

  /// No description provided for @rankPopupTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress Ranking'**
  String get rankPopupTitle;

  /// No description provided for @rankSuffix.
  ///
  /// In en, this message translates to:
  /// **'th'**
  String get rankSuffix;

  /// No description provided for @rankFirstCheck.
  ///
  /// In en, this message translates to:
  /// **'First ranking check — good luck!'**
  String get rankFirstCheck;

  /// No description provided for @rankUnchanged.
  ///
  /// In en, this message translates to:
  /// **'No change since last time'**
  String get rankUnchanged;

  /// No description provided for @rankChangedFromTo.
  ///
  /// In en, this message translates to:
  /// **'#{from} → #{to}'**
  String rankChangedFromTo(int from, int to);

  /// No description provided for @rankTopStreak.
  ///
  /// In en, this message translates to:
  /// **'Day {days} at #1 👑'**
  String rankTopStreak(int days);

  /// No description provided for @nicknameRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a nickname'**
  String get nicknameRequiredTitle;

  /// No description provided for @nicknameRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This is the name other collectors will see. You only set it once.'**
  String get nicknameRequiredBody;

  /// No description provided for @nicknameSuggestPrefix.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get nicknameSuggestPrefix;

  /// No description provided for @nicknameSuggestedNote.
  ///
  /// In en, this message translates to:
  /// **'We picked a name for you. Keep it or type your own.'**
  String get nicknameSuggestedNote;

  /// No description provided for @bugDetailMore.
  ///
  /// In en, this message translates to:
  /// **'Growth & stats details'**
  String get bugDetailMore;

  /// No description provided for @bugDetailLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get bugDetailLess;

  /// No description provided for @storeFirstBonus.
  ///
  /// In en, this message translates to:
  /// **'First purchase 2x! +{n} bonus jelly'**
  String storeFirstBonus(int n);

  /// No description provided for @jellyShortHave.
  ///
  /// In en, this message translates to:
  /// **'You have {n} jelly'**
  String jellyShortHave(int n);

  /// No description provided for @jellyShortFirstBonus.
  ///
  /// In en, this message translates to:
  /// **'Jelly packs are 2x on your first purchase!'**
  String get jellyShortFirstBonus;

  /// No description provided for @discoveryNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New bug discovered!'**
  String get discoveryNewTitle;

  /// No description provided for @discoveryVariantTitle.
  ///
  /// In en, this message translates to:
  /// **'Rare color found!'**
  String get discoveryVariantTitle;

  /// No description provided for @discoveryVariantNote.
  ///
  /// In en, this message translates to:
  /// **'A very rare, differently colored bug!'**
  String get discoveryVariantNote;

  /// No description provided for @discoveryDexProgress.
  ///
  /// In en, this message translates to:
  /// **'Bugdex {n} / {total}'**
  String discoveryDexProgress(int n, int total);

  /// No description provided for @discoveryOk.
  ///
  /// In en, this message translates to:
  /// **'Nice!'**
  String get discoveryOk;

  /// No description provided for @trialDuelHint.
  ///
  /// In en, this message translates to:
  /// **'This is how a fully grown bug fights — want to try a round?'**
  String get trialDuelHint;

  /// No description provided for @trialDuelButton.
  ///
  /// In en, this message translates to:
  /// **'Try a duel'**
  String get trialDuelButton;

  /// No description provided for @trialDuelAfter.
  ///
  /// In en, this message translates to:
  /// **'That was a trial with a fully grown bug. Raise the bugs you catch to adults and you can battle other players in the Battle tab below.'**
  String get trialDuelAfter;

  /// No description provided for @rarityAutoFeedBody.
  ///
  /// In en, this message translates to:
  /// **'Feeds bugs of the same species to raise rarity (lower-rarity bugs fill less).\nRarity ups: {ups} · bugs used as material: {fodder}'**
  String rarityAutoFeedBody(String ups, String fodder);

  /// No description provided for @guideRarityFeed.
  ///
  /// In en, this message translates to:
  /// **'Rarity up: feeding bugs of the same species fills nutrients. Lower-rarity bugs fill a little (Common {common}), higher-rarity bugs fill a lot (Epic {epic}), and Legendary needs {legend}. Bugs rarer than this one, and protected or invested bugs, are never fed. Trained stats stay.'**
  String guideRarityFeed(String common, String epic, String legend);

  /// No description provided for @rarityWorthBtn.
  ///
  /// In en, this message translates to:
  /// **'Nutrients {cur} / {next}'**
  String rarityWorthBtn(int cur, int next);

  /// No description provided for @rarityFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Feed bugs'**
  String get rarityFeedTitle;

  /// No description provided for @rarityFeedBody.
  ///
  /// In en, this message translates to:
  /// **'Feeding bugs of the same species fills nutrients. Lower-rarity bugs fill a little, higher-rarity bugs fill a lot. When nutrients are full, the rarity goes up. Essence for grade-ups builds up at the same time.'**
  String get rarityFeedBody;

  /// No description provided for @rarityFeedGauge.
  ///
  /// In en, this message translates to:
  /// **'Nutrients {cur} / {next} → {name}'**
  String rarityFeedGauge(int cur, int next, String name);

  /// No description provided for @rarityFeedToNext.
  ///
  /// In en, this message translates to:
  /// **'To next: {n} → {to}'**
  String rarityFeedToNext(int n, String to);

  /// No description provided for @rarityFeedAll.
  ///
  /// In en, this message translates to:
  /// **'Feed all: {n} → {to}'**
  String rarityFeedAll(int n, String to);

  /// No description provided for @rarityFeedNone.
  ///
  /// In en, this message translates to:
  /// **'No same-species bugs to feed'**
  String get rarityFeedNone;

  /// No description provided for @rarityNeedOnline.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to raise rarity'**
  String get rarityNeedOnline;

  /// No description provided for @guideFairyFeed.
  ///
  /// In en, this message translates to:
  /// **'Feeding fairies of the same kind fills nutrients; when full, the grade goes up. Lower-grade fairies fill a little (Common {common}), higher-grade ones fill a lot (Epic {epic}), and Mythic needs {mythic}. Quality carries over when the grade rises. Busy (companion, helper, errand), bonded, leveled-up and higher-grade fairies are never used as material. +{perLevel} stats per level · max level by grade {caps}.'**
  String guideFairyFeed(
    String common,
    String epic,
    String mythic,
    String perLevel,
    String caps,
  );

  /// No description provided for @fairyFeedBtn.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get fairyFeedBtn;

  /// No description provided for @fairyFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Feed fairies'**
  String get fairyFeedTitle;

  /// No description provided for @fairyFeedBody.
  ///
  /// In en, this message translates to:
  /// **'Feeding fairies of the same kind fills nutrients. Lower-grade fairies fill a little, higher-grade ones fill a lot. When nutrients are full the grade goes up, and quality carries over.'**
  String get fairyFeedBody;

  /// No description provided for @fairyFeedNone.
  ///
  /// In en, this message translates to:
  /// **'No fairies of the same kind to feed'**
  String get fairyFeedNone;

  /// No description provided for @fairyFeedNote.
  ///
  /// In en, this message translates to:
  /// **'Fairies that are busy (companion, helper, errand), bonded, leveled-up or of a higher grade than this one are never fed.'**
  String get fairyFeedNote;

  /// No description provided for @fairyFeedUp.
  ///
  /// In en, this message translates to:
  /// **'Raised to {grade}!'**
  String fairyFeedUp(String grade);

  /// No description provided for @fairyFeedStored.
  ///
  /// In en, this message translates to:
  /// **'Nutrients stored'**
  String get fairyFeedStored;

  /// No description provided for @fairyFeedHubHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a fairy and use [Feed] to feed fairies of the same kind. Auto feed feeds the most valued fairy of each kind.'**
  String get fairyFeedHubHint;

  /// No description provided for @fairyAutoFeed.
  ///
  /// In en, this message translates to:
  /// **'Auto feed'**
  String get fairyAutoFeed;

  /// No description provided for @fairyAutoFeedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Grade ups: {ups} · fairies used as material: {used}'**
  String fairyAutoFeedConfirm(String ups, String used);

  /// No description provided for @fairyAutoFeedDone.
  ///
  /// In en, this message translates to:
  /// **'Grade up ×{ups}'**
  String fairyAutoFeedDone(String ups);

  /// No description provided for @guideStorageFeed.
  ///
  /// In en, this message translates to:
  /// **'Disassemble unwanted bugs for materials, or extract them (buttons at the bottom of bug details). Extracting adds both nutrients and essence to that species\' bag: nutrients raise rarity, essence pays for grade-ups and passive rerolls. Locked bugs are never used as material. Equipped, hatching and training bugs are not used either.'**
  String get guideStorageFeed;

  /// No description provided for @guidePassiveRerollFeed.
  ///
  /// In en, this message translates to:
  /// **'Reroll: spend {essence} species essence or {jelly} jelly to reroll the size, then keep the new or current value. The type never changes.'**
  String guidePassiveRerollFeed(String essence, String jelly);

  /// No description provided for @rarityFeedGrade.
  ///
  /// In en, this message translates to:
  /// **'Essence +{n}'**
  String rarityFeedGrade(int n);

  /// No description provided for @igGradeUpFunds.
  ///
  /// In en, this message translates to:
  /// **'Essence {have} / {need}'**
  String igGradeUpFunds(String have, String need);

  /// No description provided for @igNeedMoreFunds.
  ///
  /// In en, this message translates to:
  /// **'Need {n} more essence — extract bugs of the same species'**
  String igNeedMoreFunds(String n);

  /// No description provided for @igLegacyEssenceFirst.
  ///
  /// In en, this message translates to:
  /// **'Your {n} leftover essence is used first'**
  String igLegacyEssenceFirst(String n);

  /// No description provided for @passiveRerollFundsHave.
  ///
  /// In en, this message translates to:
  /// **'Essence: {have}'**
  String passiveRerollFundsHave(String have);

  /// No description provided for @rarityFeedNote.
  ///
  /// In en, this message translates to:
  /// **'Protected or invested bugs, and bugs rarer than this one, are never fed.'**
  String get rarityFeedNote;

  /// No description provided for @rarityFeedStored.
  ///
  /// In en, this message translates to:
  /// **'Nutrients stored ({cur} / {next})'**
  String rarityFeedStored(int cur, int next);

  /// No description provided for @renameForcedTitle.
  ///
  /// In en, this message translates to:
  /// **'Please change your nickname'**
  String get renameForcedTitle;

  /// No description provided for @renameForcedBody.
  ///
  /// In en, this message translates to:
  /// **'An operator asked you to change your nickname.\nIt is shown to other players, so it must follow the rules.\nThis change is free.'**
  String get renameForcedBody;

  /// No description provided for @nicknameChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change nickname'**
  String get nicknameChangeTitle;

  /// No description provided for @nicknameChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Changing your nickname costs insect jelly. Proceed?'**
  String get nicknameChangeBody;

  /// No description provided for @nicknameChangeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get nicknameChangeConfirm;

  /// No description provided for @nicknameFallback.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get nicknameFallback;

  /// No description provided for @battleServerFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm the battle result. Check your connection'**
  String get battleServerFailed;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Please update to the latest version to keep playing.'**
  String get updateRequiredBody;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'An improved version is ready. Update now?'**
  String get updateAvailableBody;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Under maintenance'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'The server is under maintenance. Please try again in a moment.'**
  String get maintenanceBody;

  /// No description provided for @connectionRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection required'**
  String get connectionRequiredTitle;

  /// No description provided for @connectionRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'An internet connection is required to play. Check your network and try again.'**
  String get connectionRequiredBody;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @accountSignInApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get accountSignInApple;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsOfUse;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @titleStartGuest.
  ///
  /// In en, this message translates to:
  /// **'Play as guest'**
  String get titleStartGuest;

  /// No description provided for @titleOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get titleOr;

  /// No description provided for @titleLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get titleLoading;

  /// No description provided for @guestNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in before you start?'**
  String get guestNudgeTitle;

  /// No description provided for @guestNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Without signing in, your progress and rank can\'t be restored if you change devices or delete the app. Sign in to keep the bugs and the rank you earn.'**
  String get guestNudgeBody;

  /// No description provided for @guestNudgeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get guestNudgeSignIn;

  /// No description provided for @guestNudgeContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get guestNudgeContinue;

  /// No description provided for @guestWarnTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re playing as a guest'**
  String get guestWarnTitle;

  /// No description provided for @guestWarnBody.
  ///
  /// In en, this message translates to:
  /// **'This is a temporary device account. If you delete the app or switch devices, your bugs and rank are gone. Sign in to keep them safe.'**
  String get guestWarnBody;

  /// No description provided for @guestWarnPurchaseBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your purchase! You\'re playing as a guest, so deleting the app or switching devices will lose your purchases and progress. Link a Google (or Apple) account to keep them safe.'**
  String get guestWarnPurchaseBody;

  /// No description provided for @titleStoreName.
  ///
  /// In en, this message translates to:
  /// **'Bug Champ'**
  String get titleStoreName;

  /// No description provided for @titleStoreTagline.
  ///
  /// In en, this message translates to:
  /// **'Idle Collect & Battle'**
  String get titleStoreTagline;

  /// No description provided for @nicknameChangeCostHint.
  ///
  /// In en, this message translates to:
  /// **'Costs {cost} jelly to change'**
  String nicknameChangeCostHint(int cost);

  /// No description provided for @incubatorAdSkip.
  ///
  /// In en, this message translates to:
  /// **'⏩ Free {pct}% skip'**
  String incubatorAdSkip(int pct);

  /// No description provided for @incubatorAdSkipDone.
  ///
  /// In en, this message translates to:
  /// **'Hatching time reduced!'**
  String get incubatorAdSkipDone;

  /// No description provided for @nicknameEditAction.
  ///
  /// In en, this message translates to:
  /// **'Change nickname'**
  String get nicknameEditAction;

  /// No description provided for @nicknameEditActionCost.
  ///
  /// In en, this message translates to:
  /// **'Change for {cost} jelly'**
  String nicknameEditActionCost(int cost);

  /// No description provided for @notifHatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Hatched!'**
  String get notifHatchTitle;

  /// No description provided for @notifHatchBody.
  ///
  /// In en, this message translates to:
  /// **'An egg has hatched. Check your storage.'**
  String get notifHatchBody;

  /// No description provided for @settingsNotify.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotify;

  /// No description provided for @notifyOfflineFull.
  ///
  /// In en, this message translates to:
  /// **'Offline rewards full'**
  String get notifyOfflineFull;

  /// No description provided for @notifyHatchDone.
  ///
  /// In en, this message translates to:
  /// **'Hatching complete'**
  String get notifyHatchDone;

  /// No description provided for @notifyDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily reward time'**
  String get notifyDaily;

  /// No description provided for @incubatorInstant.
  ///
  /// In en, this message translates to:
  /// **'Hatch now'**
  String get incubatorInstant;

  /// No description provided for @incubatorAdSkipBtn.
  ///
  /// In en, this message translates to:
  /// **'Skip for free'**
  String get incubatorAdSkipBtn;

  /// No description provided for @notifyAll.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notifyAll;

  /// No description provided for @notEnoughMaterials.
  ///
  /// In en, this message translates to:
  /// **'Not enough materials'**
  String get notEnoughMaterials;

  /// No description provided for @notifGiftTitle.
  ///
  /// In en, this message translates to:
  /// **'A gift arrived!'**
  String get notifGiftTitle;

  /// No description provided for @notifGiftBody.
  ///
  /// In en, this message translates to:
  /// **'Gifts are waiting. Claim them before they expire.'**
  String get notifGiftBody;

  /// No description provided for @notifyGift.
  ///
  /// In en, this message translates to:
  /// **'Surprise gifts'**
  String get notifyGift;

  /// No description provided for @notifyQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours (10 PM - 8 AM)'**
  String get notifyQuietHours;

  /// No description provided for @pvpTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Duel tickets'**
  String get pvpTicketTitle;

  /// No description provided for @pvpTicketCount.
  ///
  /// In en, this message translates to:
  /// **'{tickets}/{max}'**
  String pvpTicketCount(int tickets, int max);

  /// No description provided for @pvpTicketNextIn.
  ///
  /// In en, this message translates to:
  /// **'Next in {time}'**
  String pvpTicketNextIn(String time);

  /// No description provided for @pvpTicketSettling.
  ///
  /// In en, this message translates to:
  /// **'Settling\nNew season Mon 09:00 KST'**
  String get pvpTicketSettling;

  /// No description provided for @pvpTicketFullLabel.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get pvpTicketFullLabel;

  /// No description provided for @pvpTicketNone.
  ///
  /// In en, this message translates to:
  /// **'You need a duel ticket to fight. Charge one below.'**
  String get pvpTicketNone;

  /// No description provided for @pvpTicketAdBtn.
  ///
  /// In en, this message translates to:
  /// **'Free refill +{amount}'**
  String pvpTicketAdBtn(int amount);

  /// No description provided for @pvpTicketAdLeft.
  ///
  /// In en, this message translates to:
  /// **'{used}/{limit} today'**
  String pvpTicketAdLeft(int used, int limit);

  /// No description provided for @pvpTicketJellyBtn.
  ///
  /// In en, this message translates to:
  /// **'Refill for {cost} jelly'**
  String pvpTicketJellyBtn(int cost);

  /// No description provided for @pvpTicketCharged.
  ///
  /// In en, this message translates to:
  /// **'Tickets +{amount}'**
  String pvpTicketCharged(int amount);

  /// No description provided for @pvpTicketFilled.
  ///
  /// In en, this message translates to:
  /// **'Tickets filled up'**
  String get pvpTicketFilled;

  /// No description provided for @pvpTicketAlreadyFull.
  ///
  /// In en, this message translates to:
  /// **'Tickets are full — no free refill was used'**
  String get pvpTicketAlreadyFull;

  /// No description provided for @pvpTicketChargeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not charge tickets. Try again in a moment.'**
  String get pvpTicketChargeFailed;

  /// No description provided for @pvpTicketWhy.
  ///
  /// In en, this message translates to:
  /// **'Tickets keep the duel ranking about strength, not how many matches you grind.'**
  String get pvpTicketWhy;

  /// No description provided for @adDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s free rewards are used up ({limit}/day)'**
  String adDailyLimit(int limit);

  /// No description provided for @noticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get noticeTitle;

  /// No description provided for @noticeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notices right now.'**
  String get noticeEmpty;

  /// No description provided for @noticeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notices. Check your connection.'**
  String get noticeFailed;

  /// No description provided for @mailNoticeSection.
  ///
  /// In en, this message translates to:
  /// **'From the team'**
  String get mailNoticeSection;

  /// No description provided for @mailClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get mailClaim;

  /// No description provided for @mailClaimAll.
  ///
  /// In en, this message translates to:
  /// **'Claim all'**
  String get mailClaimAll;

  /// No description provided for @mailReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get mailReadMore;

  /// No description provided for @mailConfirm.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get mailConfirm;

  /// No description provided for @gachaTitle.
  ///
  /// In en, this message translates to:
  /// **'Egg Draw'**
  String get gachaTitle;

  /// No description provided for @gachaDesc.
  ///
  /// In en, this message translates to:
  /// **'Potential 3★+ guaranteed (wild never gives 5★) · 10x variant odds'**
  String get gachaDesc;

  /// No description provided for @gachaPityLeft.
  ///
  /// In en, this message translates to:
  /// **'Legendary guaranteed within {n} draws'**
  String gachaPityLeft(int n);

  /// No description provided for @gachaDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw for {n} jelly'**
  String gachaDraw(int n);

  /// No description provided for @gachaResultTitle.
  ///
  /// In en, this message translates to:
  /// **'From the egg...'**
  String get gachaResultTitle;

  /// No description provided for @gachaPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a card'**
  String get gachaPickTitle;

  /// No description provided for @gachaPickHint.
  ///
  /// In en, this message translates to:
  /// **'One of three. You only find out by opening it'**
  String get gachaPickHint;

  /// No description provided for @gachaResultHint.
  ///
  /// In en, this message translates to:
  /// **'Put the egg in an incubator to raise it'**
  String get gachaResultHint;

  /// No description provided for @gachaStorageFull.
  ///
  /// In en, this message translates to:
  /// **'Storage is full'**
  String get gachaStorageFull;

  /// No description provided for @gachaOff.
  ///
  /// In en, this message translates to:
  /// **'Not available right now'**
  String get gachaOff;

  /// No description provided for @giftCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Gift code'**
  String get giftCodeTitle;

  /// No description provided for @giftCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a code from an event or announcement.'**
  String get giftCodeHint;

  /// No description provided for @giftCodeField.
  ///
  /// In en, this message translates to:
  /// **'CODE'**
  String get giftCodeField;

  /// No description provided for @giftCodeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get giftCodeSubmit;

  /// No description provided for @giftCodeChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get giftCodeChecking;

  /// No description provided for @giftCodeOk.
  ///
  /// In en, this message translates to:
  /// **'Rewards claimed!'**
  String get giftCodeOk;

  /// No description provided for @giftCodeBad.
  ///
  /// In en, this message translates to:
  /// **'That code doesn\'t exist'**
  String get giftCodeBad;

  /// No description provided for @giftCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'That code has expired'**
  String get giftCodeExpired;

  /// No description provided for @giftCodeExhausted.
  ///
  /// In en, this message translates to:
  /// **'That code has run out'**
  String get giftCodeExhausted;

  /// No description provided for @giftCodeUsed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already used this'**
  String get giftCodeUsed;

  /// No description provided for @giftCodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Try again in a moment.'**
  String get giftCodeFailed;

  /// No description provided for @reviewAction.
  ///
  /// In en, this message translates to:
  /// **'Rate the game'**
  String get reviewAction;

  /// No description provided for @chatAdminBadge.
  ///
  /// In en, this message translates to:
  /// **'STAFF'**
  String get chatAdminBadge;

  /// No description provided for @autoEquip.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get autoEquip;

  /// No description provided for @autoEquipDone.
  ///
  /// In en, this message translates to:
  /// **'Equipped your strongest bugs'**
  String get autoEquipDone;

  /// No description provided for @autoEquipAlready.
  ///
  /// In en, this message translates to:
  /// **'Already the best line-up'**
  String get autoEquipAlready;

  /// No description provided for @autoTeam.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get autoTeam;

  /// No description provided for @autoTeamDone.
  ///
  /// In en, this message translates to:
  /// **'Picked your strongest team'**
  String get autoTeamDone;

  /// No description provided for @autoTeamAlready.
  ///
  /// In en, this message translates to:
  /// **'Already the best team'**
  String get autoTeamAlready;

  /// No description provided for @teamPowerAura.
  ///
  /// In en, this message translates to:
  /// **'(aura +{power})'**
  String teamPowerAura(String power);

  /// No description provided for @teamPower.
  ///
  /// In en, this message translates to:
  /// **'Team power {power}'**
  String teamPower(String power);

  /// No description provided for @slotTool.
  ///
  /// In en, this message translates to:
  /// **'Tool'**
  String get slotTool;

  /// No description provided for @slotHat.
  ///
  /// In en, this message translates to:
  /// **'Hat'**
  String get slotHat;

  /// No description provided for @slotTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get slotTop;

  /// No description provided for @slotBottom.
  ///
  /// In en, this message translates to:
  /// **'Legwear'**
  String get slotBottom;

  /// No description provided for @slotShoes.
  ///
  /// In en, this message translates to:
  /// **'Boots'**
  String get slotShoes;

  /// No description provided for @slotNecklace.
  ///
  /// In en, this message translates to:
  /// **'Necklace'**
  String get slotNecklace;

  /// No description provided for @slotRing.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get slotRing;

  /// No description provided for @slotBox.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get slotBox;

  /// No description provided for @optAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get optAttack;

  /// No description provided for @optAttackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Attack Speed'**
  String get optAttackSpeed;

  /// No description provided for @optCritChance.
  ///
  /// In en, this message translates to:
  /// **'Crit Chance'**
  String get optCritChance;

  /// No description provided for @optCritDamage.
  ///
  /// In en, this message translates to:
  /// **'Crit Damage'**
  String get optCritDamage;

  /// No description provided for @optMaxHp.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get optMaxHp;

  /// No description provided for @optDefense.
  ///
  /// In en, this message translates to:
  /// **'Defense'**
  String get optDefense;

  /// No description provided for @optEvade.
  ///
  /// In en, this message translates to:
  /// **'Evasion'**
  String get optEvade;

  /// No description provided for @optGold.
  ///
  /// In en, this message translates to:
  /// **'Gold Gain'**
  String get optGold;

  /// No description provided for @optMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material Gain'**
  String get optMaterial;

  /// No description provided for @optBugFind.
  ///
  /// In en, this message translates to:
  /// **'Bug Find'**
  String get optBugFind;

  /// No description provided for @optBossDamage.
  ///
  /// In en, this message translates to:
  /// **'Boss Damage'**
  String get optBossDamage;

  /// No description provided for @optSkillDamage.
  ///
  /// In en, this message translates to:
  /// **'Skill Damage'**
  String get optSkillDamage;

  /// No description provided for @optSkillCooldown.
  ///
  /// In en, this message translates to:
  /// **'Skill Cooldown'**
  String get optSkillCooldown;

  /// No description provided for @optBoost.
  ///
  /// In en, this message translates to:
  /// **'Tap Boost'**
  String get optBoost;

  /// No description provided for @optOffline.
  ///
  /// In en, this message translates to:
  /// **'Idle Efficiency'**
  String get optOffline;

  /// No description provided for @optPet.
  ///
  /// In en, this message translates to:
  /// **'Pet Power'**
  String get optPet;

  /// No description provided for @charEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get charEquipment;

  /// No description provided for @charPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get charPets;

  /// No description provided for @charSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get charSkills;

  /// No description provided for @charPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get charPower;

  /// No description provided for @charEmptySlot.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get charEmptySlot;

  /// No description provided for @forgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Forge'**
  String get forgeTitle;

  /// No description provided for @forgeHammer.
  ///
  /// In en, this message translates to:
  /// **'Smelt'**
  String get forgeHammer;

  /// No description provided for @forgeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto forge'**
  String get forgeAuto;

  /// No description provided for @forgeResultKeep.
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get forgeResultKeep;

  /// No description provided for @forgeResultDrop.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get forgeResultDrop;

  /// No description provided for @forgeResultSell.
  ///
  /// In en, this message translates to:
  /// **'Sell for {n}'**
  String forgeResultSell(String n);

  /// No description provided for @forgeCurrent.
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get forgeCurrent;

  /// No description provided for @forgeNoFossil.
  ///
  /// In en, this message translates to:
  /// **'No fossil shards'**
  String get forgeNoFossil;

  /// No description provided for @forgeLevel.
  ///
  /// In en, this message translates to:
  /// **'Forge Lv.{lv}'**
  String forgeLevel(int lv);

  /// No description provided for @forgeStep.
  ///
  /// In en, this message translates to:
  /// **'Forge upgrade {cur}/{max}'**
  String forgeStep(int cur, int max);

  /// No description provided for @forgeUpgrading.
  ///
  /// In en, this message translates to:
  /// **'Upgrading'**
  String get forgeUpgrading;

  /// No description provided for @forgeReady.
  ///
  /// In en, this message translates to:
  /// **'Done!'**
  String get forgeReady;

  /// No description provided for @forgeRush.
  ///
  /// In en, this message translates to:
  /// **'Rush'**
  String get forgeRush;

  /// No description provided for @forgeClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get forgeClaim;

  /// No description provided for @forgeNext.
  ///
  /// In en, this message translates to:
  /// **'Next level odds'**
  String get forgeNext;

  /// No description provided for @forgeMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'Max level'**
  String get forgeMaxLevel;

  /// No description provided for @forgeAutoTarget.
  ///
  /// In en, this message translates to:
  /// **'Wanted options'**
  String get forgeAutoTarget;

  /// No description provided for @forgeStopOnHit.
  ///
  /// In en, this message translates to:
  /// **'Stop when a match appears'**
  String get forgeStopOnHit;

  /// No description provided for @skillLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get skillLearn;

  /// No description provided for @skillLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Lv.{lv} → {next}'**
  String skillLevelUp(int lv, int next);

  /// No description provided for @skillEquipped.
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get skillEquipped;

  /// No description provided for @skillSlotsFull.
  ///
  /// In en, this message translates to:
  /// **'Skill slots are full'**
  String get skillSlotsFull;

  /// No description provided for @skillAuto.
  ///
  /// In en, this message translates to:
  /// **'AUTO'**
  String get skillAuto;

  /// No description provided for @skillTimingBonus.
  ///
  /// In en, this message translates to:
  /// **'Perfect timing!'**
  String get skillTimingBonus;

  /// No description provided for @skillReflect.
  ///
  /// In en, this message translates to:
  /// **'Reflect {n}'**
  String skillReflect(String n);

  /// No description provided for @skillBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get skillBlocked;

  /// No description provided for @evadePop.
  ///
  /// In en, this message translates to:
  /// **'Dodge!'**
  String get evadePop;

  /// No description provided for @skillGacha.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get skillGacha;

  /// No description provided for @skillGachaTitle.
  ///
  /// In en, this message translates to:
  /// **'Skill Draw'**
  String get skillGachaTitle;

  /// No description provided for @skillGachaFreeLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} free today'**
  String skillGachaFreeLeft(String n);

  /// No description provided for @skillGachaPityLeft.
  ///
  /// In en, this message translates to:
  /// **'{grade} guaranteed within {n}'**
  String skillGachaPityLeft(String grade, String n);

  /// No description provided for @skillGachaFree.
  ///
  /// In en, this message translates to:
  /// **'Free draw'**
  String get skillGachaFree;

  /// No description provided for @skillGachaOne.
  ///
  /// In en, this message translates to:
  /// **'1× · {n} jelly'**
  String skillGachaOne(String n);

  /// No description provided for @skillGachaTen.
  ///
  /// In en, this message translates to:
  /// **'10× · {n} jelly'**
  String skillGachaTen(String n);

  /// No description provided for @skillTimes.
  ///
  /// In en, this message translates to:
  /// **'×{n}'**
  String skillTimes(String n);

  /// No description provided for @skillGachaOdds.
  ///
  /// In en, this message translates to:
  /// **'View odds'**
  String get skillGachaOdds;

  /// No description provided for @skillGachaOddsTitle.
  ///
  /// In en, this message translates to:
  /// **'Skill draw odds'**
  String get skillGachaOddsTitle;

  /// No description provided for @skillGachaOddsGrade.
  ///
  /// In en, this message translates to:
  /// **'{grade} {p}% · {each}% per skill'**
  String skillGachaOddsGrade(String grade, String p, String each);

  /// No description provided for @skillGachaOddsNote.
  ///
  /// In en, this message translates to:
  /// **'Each draw gives {n} shards of one skill. Draw #{pity} is guaranteed {grade} or better; the count restarts when {grade} appears.'**
  String skillGachaOddsNote(String n, String pity, String grade);

  /// No description provided for @skillGachaResult.
  ///
  /// In en, this message translates to:
  /// **'{name} shards +{n}'**
  String skillGachaResult(String name, String n);

  /// No description provided for @skillSweep.
  ///
  /// In en, this message translates to:
  /// **'Sweep'**
  String get skillSweep;

  /// No description provided for @skillSweepTitle.
  ///
  /// In en, this message translates to:
  /// **'Boss Sweep'**
  String get skillSweepTitle;

  /// No description provided for @skillSweepDesc.
  ///
  /// In en, this message translates to:
  /// **'Counts as defeating a boss again at your highest cleared difficulty ({tier}) and gives {n} skill shards (amount guaranteed; which skill is random).'**
  String skillSweepDesc(String tier, String n);

  /// No description provided for @skillSweepToday.
  ///
  /// In en, this message translates to:
  /// **'Used {used}/{max} today'**
  String skillSweepToday(String used, String max);

  /// No description provided for @skillSweepFree.
  ///
  /// In en, this message translates to:
  /// **'Free sweep · {n} left'**
  String skillSweepFree(String n);

  /// No description provided for @skillSweepPaid.
  ///
  /// In en, this message translates to:
  /// **'Sweep · {n} jelly'**
  String skillSweepPaid(String n);

  /// No description provided for @skillSweepNoBoss.
  ///
  /// In en, this message translates to:
  /// **'Defeat at least one\nhunting ground boss to sweep'**
  String get skillSweepNoBoss;

  /// Sweep button - short locked label
  ///
  /// In en, this message translates to:
  /// **'Beat a boss'**
  String get skillSweepLocked;

  /// Grade-up dialog title, kept short
  ///
  /// In en, this message translates to:
  /// **'Shard upgrade'**
  String get skillGradeUpShort;

  /// Skill screen - shards by grade row title
  ///
  /// In en, this message translates to:
  /// **'My shards'**
  String get skillShardsTitle;

  /// Short word before the wild shard count
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get skillWildShort;

  /// No description provided for @skillSweepLimit.
  ///
  /// In en, this message translates to:
  /// **'No sweeps left today'**
  String get skillSweepLimit;

  /// No description provided for @skillSweepOddsTitle.
  ///
  /// In en, this message translates to:
  /// **'Boss sweep odds'**
  String get skillSweepOddsTitle;

  /// No description provided for @skillSweepOddsNote.
  ///
  /// In en, this message translates to:
  /// **'Each sweep gives {n} shards of one skill (amount guaranteed). The grade is drawn first, then every skill in that grade is equally likely. Based on your highest cleared difficulty ({tier}).'**
  String skillSweepOddsNote(String n, String tier);

  /// No description provided for @skillShardPop.
  ///
  /// In en, this message translates to:
  /// **'Shard +{n}'**
  String skillShardPop(String n);

  /// No description provided for @skillMaterials.
  ///
  /// In en, this message translates to:
  /// **'Skill materials'**
  String get skillMaterials;

  /// No description provided for @skillGradeWild.
  ///
  /// In en, this message translates to:
  /// **'{grade} wild'**
  String skillGradeWild(String grade);

  /// No description provided for @skillGradeUp.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get skillGradeUp;

  /// No description provided for @skillGradeUpTitle.
  ///
  /// In en, this message translates to:
  /// **'{from} shards → {to} wild shard'**
  String skillGradeUpTitle(String from, String to);

  /// No description provided for @skillGradeUpDesc.
  ///
  /// In en, this message translates to:
  /// **'Turn {ratio} {from} shards into 1 {to} wild shard, usable on any {to} skill. Pick the shards to use.'**
  String skillGradeUpDesc(String ratio, String from, String to);

  /// No description provided for @skillGradeUpMake.
  ///
  /// In en, this message translates to:
  /// **'Make {n}'**
  String skillGradeUpMake(String n);

  /// No description provided for @skillGradeUpDone.
  ///
  /// In en, this message translates to:
  /// **'Made {n} {grade} wild shards'**
  String skillGradeUpDone(String n, String grade);

  /// No description provided for @skillGradeUpPick.
  ///
  /// In en, this message translates to:
  /// **'Pick shards to use'**
  String get skillGradeUpPick;

  /// No description provided for @skillGradeUpHint.
  ///
  /// In en, this message translates to:
  /// **'Unused shards → {grade} wild ×{n}!'**
  String skillGradeUpHint(String grade, String n);

  /// No description provided for @skillGradeUpHintGo.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get skillGradeUpHintGo;

  /// No description provided for @skillEquip.
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get skillEquip;

  /// No description provided for @skillUnequip.
  ///
  /// In en, this message translates to:
  /// **'Unequip'**
  String get skillUnequip;

  /// No description provided for @skillSlotsInfo.
  ///
  /// In en, this message translates to:
  /// **'Equipped {n}/{max}'**
  String skillSlotsInfo(String n, String max);

  /// No description provided for @skillNextSlotHint.
  ///
  /// In en, this message translates to:
  /// **'More slots open at new difficulties'**
  String get skillNextSlotHint;

  /// No description provided for @skillShardProgressWild.
  ///
  /// In en, this message translates to:
  /// **'Shards {have}+{wild} wild/{need}'**
  String skillShardProgressWild(String have, String wild, String need);

  /// No description provided for @skillUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get skillUnlock;

  /// No description provided for @skillUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock {name}'**
  String skillUnlockTitle(String name);

  /// No description provided for @skillUnlockCostWithAny.
  ///
  /// In en, this message translates to:
  /// **'{n} shards + {any} wild'**
  String skillUnlockCostWithAny(String n, String any);

  /// No description provided for @skillUnlocked.
  ///
  /// In en, this message translates to:
  /// **'{name} unlocked!'**
  String skillUnlocked(String name);

  /// No description provided for @skillShardProgress.
  ///
  /// In en, this message translates to:
  /// **'Shards {have}/{need}'**
  String skillShardProgress(String have, String need);

  /// No description provided for @skillLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get skillLocked;

  /// No description provided for @skillMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get skillMaxLevel;

  /// No description provided for @skillTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get skillTrain;

  /// No description provided for @skillTrainingNow.
  ///
  /// In en, this message translates to:
  /// **'Training {name} Lv.{lv} · {left}'**
  String skillTrainingNow(String name, String lv, String left);

  /// No description provided for @skillTrainClaim.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get skillTrainClaim;

  /// No description provided for @skillTrainInstant.
  ///
  /// In en, this message translates to:
  /// **'Finish now · {n} jelly'**
  String skillTrainInstant(String n);

  /// No description provided for @actionInstant.
  ///
  /// In en, this message translates to:
  /// **'Finish now'**
  String get actionInstant;

  /// No description provided for @skillTrainConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish training now'**
  String get skillTrainConfirmTitle;

  /// No description provided for @skillTrainConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {n} jelly to finish now?'**
  String skillTrainConfirm(String n);

  /// No description provided for @skillTrainCostShards.
  ///
  /// In en, this message translates to:
  /// **'{n} shards · {time}'**
  String skillTrainCostShards(String n, String time);

  /// No description provided for @skillTrainCostWithAny.
  ///
  /// In en, this message translates to:
  /// **'{n} shards + {any} wild · {time}'**
  String skillTrainCostWithAny(String n, String any, String time);

  /// No description provided for @skillTrainTitle.
  ///
  /// In en, this message translates to:
  /// **'Train {name}'**
  String skillTrainTitle(String name);

  /// No description provided for @skillLevelUpDone.
  ///
  /// In en, this message translates to:
  /// **'{name} reached Lv.{lv}!'**
  String skillLevelUpDone(String name, String lv);

  /// No description provided for @skillErrNotEnoughShards.
  ///
  /// In en, this message translates to:
  /// **'Not enough shards'**
  String get skillErrNotEnoughShards;

  /// No description provided for @skillErrTrainingBusy.
  ///
  /// In en, this message translates to:
  /// **'Another skill is already training'**
  String get skillErrTrainingBusy;

  /// No description provided for @skillActiveSoon.
  ///
  /// In en, this message translates to:
  /// **'Active skills are coming soon'**
  String get skillActiveSoon;

  /// No description provided for @skillHowToGet.
  ///
  /// In en, this message translates to:
  /// **'Skill shards drop from hunting ground bosses (guaranteed on first kill) and elite monsters'**
  String get skillHowToGet;

  /// No description provided for @skillCooldown.
  ///
  /// In en, this message translates to:
  /// **'Cooldown {s}s'**
  String skillCooldown(String s);

  /// No description provided for @skillKindActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get skillKindActive;

  /// No description provided for @skillKindPassive.
  ///
  /// In en, this message translates to:
  /// **'Passive'**
  String get skillKindPassive;

  /// No description provided for @skillShardsGot.
  ///
  /// In en, this message translates to:
  /// **'Skill shards · {list}'**
  String skillShardsGot(String list);

  /// No description provided for @skillReviveToast.
  ///
  /// In en, this message translates to:
  /// **'Molting! You got back up'**
  String get skillReviveToast;

  /// No description provided for @skillFxMaterialFind.
  ///
  /// In en, this message translates to:
  /// **'Material gain +{v}%'**
  String skillFxMaterialFind(String v);

  /// No description provided for @skillFxBugFind.
  ///
  /// In en, this message translates to:
  /// **'Bug find +{v}%'**
  String skillFxBugFind(String v);

  /// No description provided for @skillFxBossDamage.
  ///
  /// In en, this message translates to:
  /// **'Boss damage +{v}%'**
  String skillFxBossDamage(String v);

  /// No description provided for @skillFxPerPetAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack +{v}% per equipped bug'**
  String skillFxPerPetAttack(String v);

  /// No description provided for @skillFxKillHeal.
  ///
  /// In en, this message translates to:
  /// **'Heal on kill +{v}%'**
  String skillFxKillHeal(String v);

  /// No description provided for @skillFxRevive.
  ///
  /// In en, this message translates to:
  /// **'Revive at {v}% HP when defeated'**
  String skillFxRevive(String v);

  /// No description provided for @skillFxMaterialBurst.
  ///
  /// In en, this message translates to:
  /// **'Materials ×{v} for {d}s'**
  String skillFxMaterialBurst(String v, String d);

  /// No description provided for @skillFxAttackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Attack speed ×{v} for {d}s'**
  String skillFxAttackSpeed(String v, String d);

  /// No description provided for @skillFxAreaDamage.
  ///
  /// In en, this message translates to:
  /// **'Hit everything for {v}s of damage'**
  String skillFxAreaDamage(String v);

  /// No description provided for @skillFxPetPower.
  ///
  /// In en, this message translates to:
  /// **'Bug power ×{v} for {d}s'**
  String skillFxPetPower(String v, String d);

  /// No description provided for @skillFxBurstDamage.
  ///
  /// In en, this message translates to:
  /// **'A strike worth {v}s of damage'**
  String skillFxBurstDamage(String v);

  /// No description provided for @skillFxInvulnerable.
  ///
  /// In en, this message translates to:
  /// **'Immune to damage for {d}s'**
  String skillFxInvulnerable(String d);

  /// No description provided for @charTabStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get charTabStats;

  /// No description provided for @charTabPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get charTabPets;

  /// No description provided for @charTabSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get charTabSkills;

  /// No description provided for @forgeGradeButton.
  ///
  /// In en, this message translates to:
  /// **'Forge grade'**
  String get forgeGradeButton;

  /// No description provided for @statHp.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get statHp;

  /// No description provided for @statLevelBonus.
  ///
  /// In en, this message translates to:
  /// **'Level bonus (ATK·HP)'**
  String get statLevelBonus;

  /// No description provided for @statGoldGain.
  ///
  /// In en, this message translates to:
  /// **'Gold Gain'**
  String get statGoldGain;

  /// No description provided for @statMaterialGain.
  ///
  /// In en, this message translates to:
  /// **'Material Gain'**
  String get statMaterialGain;

  /// No description provided for @statBugFind.
  ///
  /// In en, this message translates to:
  /// **'Bug Find'**
  String get statBugFind;

  /// No description provided for @statEvade.
  ///
  /// In en, this message translates to:
  /// **'Evasion'**
  String get statEvade;

  /// No description provided for @charNoPet.
  ///
  /// In en, this message translates to:
  /// **'No pet'**
  String get charNoPet;

  /// No description provided for @charPetHint.
  ///
  /// In en, this message translates to:
  /// **'Manage pets in Storage'**
  String get charPetHint;

  /// No description provided for @forgeAutoShort.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get forgeAutoShort;

  /// No description provided for @forgeStackFull.
  ///
  /// In en, this message translates to:
  /// **'The anvil is full'**
  String get forgeStackFull;

  /// No description provided for @forgeStackHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to open'**
  String get forgeStackHint;

  /// No description provided for @sceneCatchTap.
  ///
  /// In en, this message translates to:
  /// **'Tap now!'**
  String get sceneCatchTap;

  /// No description provided for @forgeResultNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get forgeResultNew;

  /// No description provided for @forgeFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get forgeFilter;

  /// No description provided for @forgeFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Only results with at least one checked stat are kept.'**
  String get forgeFilterHint;

  /// No description provided for @forgeFilterGrade.
  ///
  /// In en, this message translates to:
  /// **'Min grade'**
  String get forgeFilterGrade;

  /// No description provided for @forgeFilterGradeHint.
  ///
  /// In en, this message translates to:
  /// **'Anything below this grade becomes star material or is sold.'**
  String get forgeFilterGradeHint;

  /// No description provided for @forgeFilterRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Ranges show the max for {tier} grade'**
  String forgeFilterRangeHint(String tier);

  /// No description provided for @optPerfect.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get optPerfect;

  /// No description provided for @forgeFilterGradeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get forgeFilterGradeAll;

  /// No description provided for @forgeFilterOption.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get forgeFilterOption;

  /// No description provided for @forgeStrikes.
  ///
  /// In en, this message translates to:
  /// **'x{n}'**
  String forgeStrikes(int n);

  /// No description provided for @forgeStrikePick.
  ///
  /// In en, this message translates to:
  /// **'Strikes per hammer'**
  String get forgeStrikePick;

  /// No description provided for @forgeStrikePickHint.
  ///
  /// In en, this message translates to:
  /// **'How many to forge per hammer blow. Applies to manual taps too.'**
  String get forgeStrikePickHint;

  /// No description provided for @forgeStrikeLocked.
  ///
  /// In en, this message translates to:
  /// **'Needs zone {n}'**
  String forgeStrikeLocked(int n);

  /// No description provided for @forgeStrikeAuto.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get forgeStrikeAuto;

  /// No description provided for @forgeReroll.
  ///
  /// In en, this message translates to:
  /// **'Reroll'**
  String get forgeReroll;

  /// No description provided for @forgeExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get forgeExpand;

  /// No description provided for @forgeExpandMax.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get forgeExpandMax;

  /// No description provided for @forgeRushTitle.
  ///
  /// In en, this message translates to:
  /// **'Hammer rush'**
  String get forgeRushTitle;

  /// No description provided for @forgeRushBody.
  ///
  /// In en, this message translates to:
  /// **'Spend {cost} jelly to hammer twice as fast for {sec}s.\nUsing it again adds to the remaining time.'**
  String forgeRushBody(int cost, int sec);

  /// No description provided for @forgeRushLeft.
  ///
  /// In en, this message translates to:
  /// **'{sec}s left'**
  String forgeRushLeft(int sec);

  /// No description provided for @polishKindHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a type for ×{mult} cost'**
  String polishKindHint(String mult);

  /// No description provided for @polishTitle.
  ///
  /// In en, this message translates to:
  /// **'Refine Option'**
  String get polishTitle;

  /// No description provided for @polishNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get polishNow;

  /// No description provided for @polishOld.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get polishOld;

  /// No description provided for @polishNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get polishNew;

  /// No description provided for @polishStacks.
  ///
  /// In en, this message translates to:
  /// **'Refined {n}× (cost stops rising at {max}) · now {floor}% of max · the next value is always higher'**
  String polishStacks(String n, String max, String floor);

  /// No description provided for @polishRandomKind.
  ///
  /// In en, this message translates to:
  /// **'Random type'**
  String get polishRandomKind;

  /// No description provided for @polishHint.
  ///
  /// In en, this message translates to:
  /// **'Each polish costs more · {have} fossils'**
  String polishHint(String have);

  /// No description provided for @polishChooseHint.
  ///
  /// In en, this message translates to:
  /// **'The new value is higher — keep the old one if you prefer its type'**
  String get polishChooseHint;

  /// No description provided for @polishKeepOld.
  ///
  /// In en, this message translates to:
  /// **'Keep old'**
  String get polishKeepOld;

  /// No description provided for @polishTakeNew.
  ///
  /// In en, this message translates to:
  /// **'Take new'**
  String get polishTakeNew;

  /// No description provided for @polishNoFossil.
  ///
  /// In en, this message translates to:
  /// **'Not enough fossils'**
  String get polishNoFossil;

  /// No description provided for @polishBadKind.
  ///
  /// In en, this message translates to:
  /// **'That type is already on the other line'**
  String get polishBadKind;

  /// No description provided for @polishFailed.
  ///
  /// In en, this message translates to:
  /// **'Can\'t refine right now'**
  String get polishFailed;

  /// No description provided for @starMaxed.
  ///
  /// In en, this message translates to:
  /// **'Stars are maxed'**
  String get starMaxed;

  /// No description provided for @starFeedHint.
  ///
  /// In en, this message translates to:
  /// **'Star material {have}/{need} — feed same-slot gear from the anvil (filtered auto-forge gear counts too)'**
  String starFeedHint(String have, String need);

  /// No description provided for @starUpStart.
  ///
  /// In en, this message translates to:
  /// **'Start ★{n} · {time}'**
  String starUpStart(String n, String time);

  /// No description provided for @starUpLeft.
  ///
  /// In en, this message translates to:
  /// **'★{n} in progress · {left} left'**
  String starUpLeft(String n, String left);

  /// No description provided for @starUpFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish ★{n}'**
  String starUpFinish(String n);

  /// No description provided for @starUpInstantTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish star upgrade now'**
  String get starUpInstantTitle;

  /// No description provided for @starUpInstantBody.
  ///
  /// In en, this message translates to:
  /// **'Spend jelly to finish ★{n} now?'**
  String starUpInstantBody(String n);

  /// No description provided for @starReady.
  ///
  /// In en, this message translates to:
  /// **'Star materials ready — start the star upgrade from gear details'**
  String get starReady;

  /// No description provided for @forgeTranscendTitle.
  ///
  /// In en, this message translates to:
  /// **'Forge Transcend {n} (max {max})'**
  String forgeTranscendTitle(String n, String max);

  /// No description provided for @forgeTranscendBody.
  ///
  /// In en, this message translates to:
  /// **'Transcending restarts the forge from Grass, but every grade’s option max rises by +{pct}% (+{total}% total after this step).'**
  String forgeTranscendBody(String pct, String total);

  /// No description provided for @forgeTranscendWarn.
  ///
  /// In en, this message translates to:
  /// **'⚠️ All equipped and anvil gear disappears (including stars and refined options).'**
  String get forgeTranscendWarn;

  /// No description provided for @forgeTranscendAction.
  ///
  /// In en, this message translates to:
  /// **'Transcend'**
  String get forgeTranscendAction;

  /// No description provided for @forgeTranscendConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Really transcend?'**
  String get forgeTranscendConfirmTitle;

  /// No description provided for @forgeTranscendConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'All equipped and anvil gear will disappear,\nand the forge restarts from Grass.\n\nThis cannot be undone.'**
  String get forgeTranscendConfirmBody;

  /// No description provided for @forgeTranscendDone.
  ///
  /// In en, this message translates to:
  /// **'Forge transcended! Option max increased'**
  String get forgeTranscendDone;

  /// No description provided for @forgeTranscendFailed.
  ///
  /// In en, this message translates to:
  /// **'Can’t transcend right now'**
  String get forgeTranscendFailed;

  /// No description provided for @forgeTranscendTimeNote.
  ///
  /// In en, this message translates to:
  /// **'Transcending takes {hours}h (Jelly can finish it now). Each transcend raises forge upgrade gold ×{gold} · time ×{time}, and even low grades cost at least {floorGold} gold · {floorHours}h.'**
  String forgeTranscendTimeNote(
    String hours,
    String gold,
    String time,
    String floorGold,
    String floorHours,
  );

  /// No description provided for @forgeTranscendStarted.
  ///
  /// In en, this message translates to:
  /// **'Transcend started! Claim it in {hours}h to raise option max'**
  String forgeTranscendStarted(String hours);

  /// No description provided for @forgeTranscendInProgress.
  ///
  /// In en, this message translates to:
  /// **'Forge Transcend {n} in progress'**
  String forgeTranscendInProgress(String n);

  /// No description provided for @forgeTranscendInProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Claim it when done to raise option max to +{total}% total. You can keep forging and upgrading meanwhile.'**
  String forgeTranscendInProgressBody(String total);

  /// No description provided for @forgeTranscendClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim transcend'**
  String get forgeTranscendClaim;

  /// No description provided for @forgeTranscendRushTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish transcend now'**
  String get forgeTranscendRushTitle;

  /// No description provided for @forgeTranscendRushConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to finish the transcend now?'**
  String forgeTranscendRushConfirm(int jelly);

  /// No description provided for @forgeTranscendMaxed.
  ///
  /// In en, this message translates to:
  /// **'Forge fully transcended — option max +{pct}%'**
  String forgeTranscendMaxed(String pct);

  /// No description provided for @forgeStarLoseTitle.
  ///
  /// In en, this message translates to:
  /// **'Stars will be lost'**
  String get forgeStarLoseTitle;

  /// No description provided for @forgeStarLoseBody.
  ///
  /// In en, this message translates to:
  /// **'The {stars} stars and {exp} star materials on your current gear (and any upgrade in progress) will be lost. New gear starts at 0 stars.\n\nSwap anyway?'**
  String forgeStarLoseBody(String stars, String exp);

  /// No description provided for @forgeStarCarryTitle.
  ///
  /// In en, this message translates to:
  /// **'Stars carry over'**
  String get forgeStarCarryTitle;

  /// No description provided for @forgeStarCarryBody.
  ///
  /// In en, this message translates to:
  /// **'Same grade, so the new gear keeps your current gear\'s ★{stars} stars and {exp} star materials (and any upgrade in progress). Refine counts (cost steps) belong to the options, so the new gear keeps its own.\n\nSwap?'**
  String forgeStarCarryBody(String stars, String exp);

  /// No description provided for @starBonus.
  ///
  /// In en, this message translates to:
  /// **'Effect +{p}%'**
  String starBonus(String p);

  /// No description provided for @starCarry.
  ///
  /// In en, this message translates to:
  /// **'+{n} carried to next star'**
  String starCarry(String n);

  /// No description provided for @starProgress.
  ///
  /// In en, this message translates to:
  /// **'Next star {have}/{need}'**
  String starProgress(String have, String need);

  /// No description provided for @forgeResultFeed.
  ///
  /// In en, this message translates to:
  /// **'Star material'**
  String get forgeResultFeed;

  /// No description provided for @forgeFeedHint.
  ///
  /// In en, this message translates to:
  /// **'Can feed your equipped {slot} as star material ({have}/{need})'**
  String forgeFeedHint(String slot, String have, String need);

  /// No description provided for @forgeStarUp.
  ///
  /// In en, this message translates to:
  /// **'{n} stars! Option effect +{p}%'**
  String forgeStarUp(String n, String p);

  /// No description provided for @forgeRerollHint.
  ///
  /// In en, this message translates to:
  /// **'Grade and slot stay · use Refine to improve an option'**
  String get forgeRerollHint;

  /// No description provided for @forgeRushOn.
  ///
  /// In en, this message translates to:
  /// **'Rush {s}s'**
  String forgeRushOn(int s);

  /// No description provided for @forgeStackCount.
  ///
  /// In en, this message translates to:
  /// **'Anvil {n}/{max}'**
  String forgeStackCount(int n, int max);

  /// No description provided for @forgeNoJelly.
  ///
  /// In en, this message translates to:
  /// **'Not enough jelly'**
  String get forgeNoJelly;

  /// No description provided for @upgradeMaxed.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get upgradeMaxed;

  /// No description provided for @eliteLabel.
  ///
  /// In en, this message translates to:
  /// **'ELITE'**
  String get eliteLabel;

  /// No description provided for @gateGearHint.
  ///
  /// In en, this message translates to:
  /// **'Gear ×{cur} · suggested ×{need}'**
  String gateGearHint(String cur, String need);

  /// No description provided for @gateGearWeak.
  ///
  /// In en, this message translates to:
  /// **'Gear is weak — forge attack options'**
  String get gateGearWeak;

  /// No description provided for @regionElementTitle.
  ///
  /// In en, this message translates to:
  /// **'Region element'**
  String get regionElementTitle;

  /// No description provided for @regionElementHint.
  ///
  /// In en, this message translates to:
  /// **'Equip bugs whose element overcomes it and their hits get stronger. Bugs attack on their own timing, separately from you.'**
  String get regionElementHint;

  /// No description provided for @forgeStrikeStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get forgeStrikeStart;

  /// No description provided for @forgeStopOnHitHint.
  ///
  /// In en, this message translates to:
  /// **'Stops the auto-forge as soon as one passes your filter, saving the rest of your fossils.'**
  String get forgeStopOnHitHint;

  /// No description provided for @forgeStopOnHitNoFilter.
  ///
  /// In en, this message translates to:
  /// **'Set a filter first so there is something to stop on'**
  String get forgeStopOnHitNoFilter;

  /// No description provided for @forgeStoppedOnHit.
  ///
  /// In en, this message translates to:
  /// **'Found what you were after'**
  String get forgeStoppedOnHit;

  /// No description provided for @forgeStrikeAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Grows automatically as you clear zones'**
  String get forgeStrikeAutoHint;

  /// No description provided for @forgeFiltered.
  ///
  /// In en, this message translates to:
  /// **'No match — used as star material or sold'**
  String get forgeFiltered;

  /// No description provided for @elementWheelTitle.
  ///
  /// In en, this message translates to:
  /// **'Elemental Chart'**
  String get elementWheelTitle;

  /// No description provided for @elementWheelRestrain.
  ///
  /// In en, this message translates to:
  /// **'Restrain: hitting the foe a red arrow points to deals {mult}x damage'**
  String elementWheelRestrain(String mult);

  /// No description provided for @traitNoneBadge.
  ///
  /// In en, this message translates to:
  /// **'No trait'**
  String get traitNoneBadge;

  /// No description provided for @elementWheelHint.
  ///
  /// In en, this message translates to:
  /// **'Example: Water → Fire. A Water bug deals more damage to a Fire bug in duels.'**
  String get elementWheelHint;

  /// No description provided for @leagueRewardListTitle.
  ///
  /// In en, this message translates to:
  /// **'First-time reward (once per rank)'**
  String get leagueRewardListTitle;

  /// No description provided for @sideMine.
  ///
  /// In en, this message translates to:
  /// **'YOU'**
  String get sideMine;

  /// No description provided for @sideFoe.
  ///
  /// In en, this message translates to:
  /// **'FOE'**
  String get sideFoe;

  /// No description provided for @battleStarting.
  ///
  /// In en, this message translates to:
  /// **'Battle start!'**
  String get battleStarting;

  /// No description provided for @sideMineTeam.
  ///
  /// In en, this message translates to:
  /// **'My team'**
  String get sideMineTeam;

  /// No description provided for @sideFoeTeam.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get sideFoeTeam;

  /// No description provided for @leagueNeedTrophy.
  ///
  /// In en, this message translates to:
  /// **'{n} stars'**
  String leagueNeedTrophy(int n);

  /// No description provided for @seasonRewardNow.
  ///
  /// In en, this message translates to:
  /// **'Season reward · now {league}'**
  String seasonRewardNow(String league);

  /// No description provided for @seasonRewardHint.
  ///
  /// In en, this message translates to:
  /// **'Closes every Sunday 09:00 (KST) and pays by your league at that moment. Climb before it closes.'**
  String get seasonRewardHint;

  /// No description provided for @eventOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Opens on {m}/{d}'**
  String eventOpensOn(String m, String d);

  /// No description provided for @eventOpensInDays.
  ///
  /// In en, this message translates to:
  /// **'D-{n}'**
  String eventOpensInDays(int n);

  /// No description provided for @eventOpensInHours.
  ///
  /// In en, this message translates to:
  /// **'Starts in {n}h'**
  String eventOpensInHours(int n);

  /// No description provided for @eventOpensInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Starts in {n}m'**
  String eventOpensInMinutes(int n);

  /// No description provided for @eventSeeFlyer.
  ///
  /// In en, this message translates to:
  /// **'See the flyer'**
  String get eventSeeFlyer;

  /// No description provided for @eventSoonBanner.
  ///
  /// In en, this message translates to:
  /// **'Bug King Trials · opens {when}'**
  String eventSoonBanner(String when);

  /// No description provided for @eventFlyerPrizeTag.
  ///
  /// In en, this message translates to:
  /// **'1st place prize'**
  String get eventFlyerPrizeTag;

  /// No description provided for @adCooldown.
  ///
  /// In en, this message translates to:
  /// **'Next ad available in {n}s'**
  String adCooldown(int n);

  /// No description provided for @jellyContinueTitle.
  ///
  /// In en, this message translates to:
  /// **'Spend jelly'**
  String get jellyContinueTitle;

  /// No description provided for @jellyContinueAsk.
  ///
  /// In en, this message translates to:
  /// **'Today\'s free uses are gone. Continue for {n} jelly?'**
  String jellyContinueAsk(int n);

  /// No description provided for @jellyContinueYes.
  ///
  /// In en, this message translates to:
  /// **'Use jelly'**
  String get jellyContinueYes;

  /// No description provided for @giftDoubleCapTitle.
  ///
  /// In en, this message translates to:
  /// **'Free double already used today'**
  String get giftDoubleCapTitle;

  /// No description provided for @giftDoubleCapBody.
  ///
  /// In en, this message translates to:
  /// **'With a Pass, every gift stays doubled\nand gets claimed automatically.'**
  String get giftDoubleCapBody;

  /// No description provided for @exchangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get exchangeTitle;

  /// No description provided for @exchangeHint.
  ///
  /// In en, this message translates to:
  /// **'Trade jelly for {hours} hours of hunting at your current power'**
  String exchangeHint(String hours);

  /// No description provided for @exchangeToGold.
  ///
  /// In en, this message translates to:
  /// **'To gold'**
  String get exchangeToGold;

  /// No description provided for @exchangeToMaterial.
  ///
  /// In en, this message translates to:
  /// **'To materials'**
  String get exchangeToMaterial;

  /// No description provided for @exchangeCost.
  ///
  /// In en, this message translates to:
  /// **'{n} jelly'**
  String exchangeCost(int n);

  /// No description provided for @exchangeGetGold.
  ///
  /// In en, this message translates to:
  /// **'Get {amount} gold'**
  String exchangeGetGold(String amount);

  /// No description provided for @exchangeGetMaterial.
  ///
  /// In en, this message translates to:
  /// **'Get {amount} of each material'**
  String exchangeGetMaterial(String amount);

  /// No description provided for @exchangeDone.
  ///
  /// In en, this message translates to:
  /// **'Exchanged!'**
  String get exchangeDone;

  /// No description provided for @curJelly.
  ///
  /// In en, this message translates to:
  /// **'Jelly'**
  String get curJelly;

  /// No description provided for @exchangeHoldings.
  ///
  /// In en, this message translates to:
  /// **'Your holdings'**
  String get exchangeHoldings;

  /// No description provided for @elementGuideBtn.
  ///
  /// In en, this message translates to:
  /// **'Element chart'**
  String get elementGuideBtn;

  /// No description provided for @giftAdMoreFreeLine.
  ///
  /// In en, this message translates to:
  /// **'Free double: once a day!'**
  String get giftAdMoreFreeLine;

  /// No description provided for @giftAdMorePassLine.
  ///
  /// In en, this message translates to:
  /// **'With a Pass, every gift is doubled'**
  String get giftAdMorePassLine;

  /// No description provided for @giftDoubleJellyLine.
  ///
  /// In en, this message translates to:
  /// **'Today\'s first double bonus: {min}–{max} Bug Jelly!'**
  String giftDoubleJellyLine(int min, int max);

  /// No description provided for @giftGoPassBtn.
  ///
  /// In en, this message translates to:
  /// **'See the Pass'**
  String get giftGoPassBtn;

  /// No description provided for @eventLegalTitle.
  ///
  /// In en, this message translates to:
  /// **'Contest terms'**
  String get eventLegalTitle;

  /// No description provided for @eventLegalHost.
  ///
  /// In en, this message translates to:
  /// **'This contest is hosted and run by the Bug Champ team (the developer), who is solely responsible for providing and shipping the prize.'**
  String get eventLegalHost;

  /// No description provided for @eventLegalStores.
  ///
  /// In en, this message translates to:
  /// **'Apple and Google are not sponsors of this contest and are not involved in any way.'**
  String get eventLegalStores;

  /// No description provided for @eventLegalPrize.
  ///
  /// In en, this message translates to:
  /// **'Rankings are finalized at the end of the contest. The winner will be contacted in-app about prize delivery (a shipping address may be requested). No purchase is necessary to participate or win.'**
  String get eventLegalPrize;

  /// No description provided for @eventLegalFair.
  ///
  /// In en, this message translates to:
  /// **'Entries involving cheating (tampered data or abnormal access) may be excluded from rankings and prizes.'**
  String get eventLegalFair;

  /// No description provided for @giftBuyPassBtn.
  ///
  /// In en, this message translates to:
  /// **'Buy the Pass'**
  String get giftBuyPassBtn;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get supportTitle;

  /// No description provided for @supportHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us about a bug or anything inconvenient. Your nickname and progress are sent along automatically.'**
  String get supportHint;

  /// No description provided for @supportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get supportSend;

  /// No description provided for @supportSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. We will look into it!'**
  String get supportSent;

  /// No description provided for @supportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Please try again shortly.'**
  String get supportFailed;

  /// No description provided for @supportTooFast.
  ///
  /// In en, this message translates to:
  /// **'You can send another one in a moment.'**
  String get supportTooFast;

  /// No description provided for @zoneConquered.
  ///
  /// In en, this message translates to:
  /// **'Conquered'**
  String get zoneConquered;

  /// No description provided for @zoneHere.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get zoneHere;

  /// No description provided for @zoneLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get zoneLocked;

  /// No description provided for @badgeParticipant.
  ///
  /// In en, this message translates to:
  /// **'R{round} Entrant'**
  String badgeParticipant(int round);

  /// No description provided for @eventWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the next contest'**
  String get eventWaitingTitle;

  /// No description provided for @eventNextRound.
  ///
  /// In en, this message translates to:
  /// **'Round {no} opens {date}'**
  String eventNextRound(int no, String date);

  /// 대회 대기 화면 — 회차가 끝났고 다음 회차 일정이 아직 없을 때
  ///
  /// In en, this message translates to:
  /// **'Round {no} schedule will be announced soon'**
  String eventNextTbd(int no);

  /// 홈 대회 배너 — 다음 회차 일정 미정
  ///
  /// In en, this message translates to:
  /// **'Round {no} · TBA'**
  String eventBannerTbd(int no);

  /// No description provided for @eventDateMd.
  ///
  /// In en, this message translates to:
  /// **'{m}/{d}'**
  String eventDateMd(int m, int d);

  /// No description provided for @eventHallTitle.
  ///
  /// In en, this message translates to:
  /// **'Hall of Fame'**
  String get eventHallTitle;

  /// No description provided for @eventHallRound.
  ///
  /// In en, this message translates to:
  /// **'Round {no} · {n} entrants'**
  String eventHallRound(int no, String n);

  /// No description provided for @eventHallEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one is in the Hall of Fame yet'**
  String get eventHallEmpty;

  /// No description provided for @eventHallTop10.
  ///
  /// In en, this message translates to:
  /// **'4th–10th'**
  String get eventHallTop10;

  /// No description provided for @eventHallEntrants.
  ///
  /// In en, this message translates to:
  /// **'Everyone who took part'**
  String get eventHallEntrants;

  /// No description provided for @eventHallMore.
  ///
  /// In en, this message translates to:
  /// **'and more'**
  String get eventHallMore;

  /// No description provided for @eventRewardBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Badge earned'**
  String get eventRewardBadgeLabel;

  /// No description provided for @tierMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to {name}'**
  String tierMoveTitle(String name);

  /// No description provided for @tierMoveBody.
  ///
  /// In en, this message translates to:
  /// **'Upgrades, currency and gear stay as they are.\nZone clear rewards are only given on your highest difficulty.'**
  String get tierMoveBody;

  /// No description provided for @tierMoveGo.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get tierMoveGo;

  /// No description provided for @tierMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved to {name}'**
  String tierMoved(String name);

  /// No description provided for @pvpRankRewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Duel Season Rank Reward'**
  String get pvpRankRewardTitle;

  /// No description provided for @pvpRankRewardBody.
  ///
  /// In en, this message translates to:
  /// **'You finished #{rank} in last season\'s duels!'**
  String pvpRankRewardBody(int rank);

  /// No description provided for @pvpRankN.
  ///
  /// In en, this message translates to:
  /// **'#{n}'**
  String pvpRankN(int n);

  /// No description provided for @pvpRankRewardHint.
  ///
  /// In en, this message translates to:
  /// **'Rank rewards (Jelly) {list}'**
  String pvpRankRewardHint(String list);

  /// No description provided for @duelThrowButton.
  ///
  /// In en, this message translates to:
  /// **'Throw!'**
  String get duelThrowButton;

  /// No description provided for @duelGaugeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to stop · the closer to green, the stronger your attack this bout (up to +{pct}%)'**
  String duelGaugeHint(int pct);

  /// No description provided for @duelBout.
  ///
  /// In en, this message translates to:
  /// **'Bout {n}'**
  String duelBout(int n);

  /// No description provided for @duelFinishRingOut.
  ///
  /// In en, this message translates to:
  /// **'Ring out!'**
  String get duelFinishRingOut;

  /// No description provided for @duelFinishFlip.
  ///
  /// In en, this message translates to:
  /// **'Flipped!'**
  String get duelFinishFlip;

  /// No description provided for @duelFinishKnockout.
  ///
  /// In en, this message translates to:
  /// **'Knockout!'**
  String get duelFinishKnockout;

  /// No description provided for @duelFinishTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Decision!'**
  String get duelFinishTimeUp;

  /// No description provided for @duelBoutWin.
  ///
  /// In en, this message translates to:
  /// **'Bout won!'**
  String get duelBoutWin;

  /// No description provided for @duelBoutLose.
  ///
  /// In en, this message translates to:
  /// **'Bout lost…'**
  String get duelBoutLose;

  /// No description provided for @duelSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get duelSkip;

  /// No description provided for @duelTrophy.
  ///
  /// In en, this message translates to:
  /// **'Stars {delta}'**
  String duelTrophy(String delta);

  /// No description provided for @duelResultOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get duelResultOk;

  /// No description provided for @duelNeedThree.
  ///
  /// In en, this message translates to:
  /// **'You need 3 bugs for a duel'**
  String get duelNeedThree;

  /// No description provided for @duelOrderHint.
  ///
  /// In en, this message translates to:
  /// **'#1, #2, #3 each fight one bout · this order is also your defense order'**
  String get duelOrderHint;

  /// No description provided for @abyssName.
  ///
  /// In en, this message translates to:
  /// **'Abyss'**
  String get abyssName;

  /// No description provided for @abyssFloorLabel.
  ///
  /// In en, this message translates to:
  /// **'Abyss F{n}'**
  String abyssFloorLabel(int n);

  /// No description provided for @abyssUnlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'The Abyss is open!'**
  String get abyssUnlockedTitle;

  /// No description provided for @abyssUnlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Endless floors beyond Extreme. Your upgrades, gear and bugs come with you.\nEvery Monday 09:00 (KST) you start again from F1, and the deepest floor at the Sunday 09:00 close earns ranking Jelly.'**
  String get abyssUnlockedBody;

  /// No description provided for @abyssEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter the Abyss'**
  String get abyssEnter;

  /// No description provided for @abyssLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get abyssLater;

  /// No description provided for @abyssLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave the Abyss'**
  String get abyssLeave;

  /// No description provided for @abyssFloorClear.
  ///
  /// In en, this message translates to:
  /// **'F{n} cleared!'**
  String abyssFloorClear(int n);

  /// No description provided for @abyssMilestone.
  ///
  /// In en, this message translates to:
  /// **'First time reaching F{n}! Fossils +{fossil}'**
  String abyssMilestone(int n, int fossil);

  /// No description provided for @abyssBest.
  ///
  /// In en, this message translates to:
  /// **'Best F{n}'**
  String abyssBest(int n);

  /// No description provided for @abyssWeekReset.
  ///
  /// In en, this message translates to:
  /// **'A new week — Abyss starts at F{n}!'**
  String abyssWeekReset(int n);

  /// No description provided for @abyssRankRewardTitle.
  ///
  /// In en, this message translates to:
  /// **'Abyss Weekly Rank Reward'**
  String get abyssRankRewardTitle;

  /// No description provided for @abyssRankRewardBody.
  ///
  /// In en, this message translates to:
  /// **'Last week you reached Abyss F{floor} and placed #{rank}!'**
  String abyssRankRewardBody(int floor, int rank);

  /// No description provided for @boardTitle.
  ///
  /// In en, this message translates to:
  /// **'Rankings'**
  String get boardTitle;

  /// No description provided for @boardTabDuel.
  ///
  /// In en, this message translates to:
  /// **'Duel League'**
  String get boardTabDuel;

  /// No description provided for @boardTabAbyss.
  ///
  /// In en, this message translates to:
  /// **'Abyss'**
  String get boardTabAbyss;

  /// No description provided for @boardLeagueTitle.
  ///
  /// In en, this message translates to:
  /// **'{league} League'**
  String boardLeagueTitle(String league);

  /// No description provided for @boardAbyssTitle.
  ///
  /// In en, this message translates to:
  /// **'Abyss Weekly Ranking'**
  String get boardAbyssTitle;

  /// No description provided for @boardSeasonEndsIn.
  ///
  /// In en, this message translates to:
  /// **'New season in: {time}'**
  String boardSeasonEndsIn(String time);

  /// No description provided for @boardTimeLeftDays.
  ///
  /// In en, this message translates to:
  /// **'{d}d {h}h {m}m'**
  String boardTimeLeftDays(int d, int h, int m);

  /// No description provided for @boardTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String boardTimeLeft(int h, int m);

  /// No description provided for @boardZonesHint.
  ///
  /// In en, this message translates to:
  /// **'Top {promote} promote · bottom {demote} demote'**
  String boardZonesHint(int promote, int demote);

  /// No description provided for @boardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records this week yet'**
  String get boardEmpty;

  /// No description provided for @boardMeNone.
  ///
  /// In en, this message translates to:
  /// **'Duel this week to appear in the ranking'**
  String get boardMeNone;

  /// No description provided for @boardAbyssMeNone.
  ///
  /// In en, this message translates to:
  /// **'Clear Abyss F1 this week to appear in the ranking'**
  String get boardAbyssMeNone;

  /// No description provided for @boardFloorShort.
  ///
  /// In en, this message translates to:
  /// **'F{n}'**
  String boardFloorShort(int n);

  /// No description provided for @boardRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'{league} League Rank Rewards'**
  String boardRewardsTitle(String league);

  /// No description provided for @boardAbyssRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Abyss Weekly Rank Rewards'**
  String get boardAbyssRewardsTitle;

  /// No description provided for @boardOpen.
  ///
  /// In en, this message translates to:
  /// **'Rankings'**
  String get boardOpen;

  /// No description provided for @leagueResultTitle.
  ///
  /// In en, this message translates to:
  /// **'League Results'**
  String get leagueResultTitle;

  /// No description provided for @leagueResultUp.
  ///
  /// In en, this message translates to:
  /// **'Promoted to {league} League!'**
  String leagueResultUp(String league);

  /// No description provided for @leagueResultDown.
  ///
  /// In en, this message translates to:
  /// **'Moved down to {league} League'**
  String leagueResultDown(String league);

  /// No description provided for @leagueResultStay.
  ///
  /// In en, this message translates to:
  /// **'Staying in {league} League'**
  String leagueResultStay(String league);

  /// No description provided for @leagueResultRank.
  ///
  /// In en, this message translates to:
  /// **'Last week: #{rank} of {total}'**
  String leagueResultRank(int rank, int total);

  /// No description provided for @leagueResultInactive.
  ///
  /// In en, this message translates to:
  /// **'You skipped duels last week, so you moved down one league'**
  String get leagueResultInactive;

  /// No description provided for @leagueZoneHint.
  ///
  /// In en, this message translates to:
  /// **'Closes every Sunday 09:00 KST · in leagues of {min}+ players, top {up}% promote · bottom {down}% demote'**
  String leagueZoneHint(int min, int up, int down);

  /// No description provided for @duelSquadTitle.
  ///
  /// In en, this message translates to:
  /// **'Squad'**
  String get duelSquadTitle;

  /// No description provided for @recoveryRoom.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get recoveryRoom;

  /// No description provided for @trainingCenter.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get trainingCenter;

  /// No description provided for @trainingSoon.
  ///
  /// In en, this message translates to:
  /// **'Training opens soon'**
  String get trainingSoon;

  /// No description provided for @leagueClaimPromo.
  ///
  /// In en, this message translates to:
  /// **'Claim promotion reward'**
  String get leagueClaimPromo;

  /// No description provided for @battleSeasonClosed.
  ///
  /// In en, this message translates to:
  /// **'The season has ended!'**
  String get battleSeasonClosed;

  /// No description provided for @recoveryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bugs are recovering'**
  String get recoveryEmpty;

  /// No description provided for @opponentPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an opponent'**
  String get opponentPickTitle;

  /// No description provided for @opponentPickHint.
  ///
  /// In en, this message translates to:
  /// **'Your team power {power} · Win to earn stars, lose nothing'**
  String opponentPickHint(String power);

  /// No description provided for @opponentWinOnly.
  ///
  /// In en, this message translates to:
  /// **'on win'**
  String get opponentWinOnly;

  /// No description provided for @boardSeasonClosesIn.
  ///
  /// In en, this message translates to:
  /// **'Season closes: {time}'**
  String boardSeasonClosesIn(String time);

  /// No description provided for @boardMyRankNow.
  ///
  /// In en, this message translates to:
  /// **'Now #{rank} — your reward'**
  String boardMyRankNow(int rank);

  /// No description provided for @profileCombatPower.
  ///
  /// In en, this message translates to:
  /// **'Power {power}'**
  String profileCombatPower(String power);

  /// No description provided for @profileNoTeam.
  ///
  /// In en, this message translates to:
  /// **'No defense team yet'**
  String get profileNoTeam;

  /// No description provided for @duelAutoThrowIn.
  ///
  /// In en, this message translates to:
  /// **'Auto-throw in {n}s'**
  String duelAutoThrowIn(int n);

  /// No description provided for @duelRestrainHit.
  ///
  /// In en, this message translates to:
  /// **'Counter!'**
  String get duelRestrainHit;

  /// No description provided for @duelCritHit.
  ///
  /// In en, this message translates to:
  /// **'Critical!'**
  String get duelCritHit;

  /// No description provided for @duelWeakHit.
  ///
  /// In en, this message translates to:
  /// **'Weak spot!'**
  String get duelWeakHit;

  /// No description provided for @pvpTicketJellyGive.
  ///
  /// In en, this message translates to:
  /// **'Refill +{amount}'**
  String pvpTicketJellyGive(int amount);

  /// No description provided for @bugInfoAtk.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get bugInfoAtk;

  /// No description provided for @bugInfoDef.
  ///
  /// In en, this message translates to:
  /// **'Defense'**
  String get bugInfoDef;

  /// No description provided for @bugInfoSpd.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get bugInfoSpd;

  /// No description provided for @bugInfoSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get bugInfoSpecialty;

  /// No description provided for @bugInfoTemperament.
  ///
  /// In en, this message translates to:
  /// **'Temperament'**
  String get bugInfoTemperament;

  /// No description provided for @bugInfoSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get bugInfoSize;

  /// No description provided for @bugInfoPotential.
  ///
  /// In en, this message translates to:
  /// **'Potential'**
  String get bugInfoPotential;

  /// No description provided for @squadDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Squad'**
  String get squadDetailTitle;

  /// No description provided for @squadDeploy.
  ///
  /// In en, this message translates to:
  /// **'Deploy'**
  String get squadDeploy;

  /// No description provided for @squadInjured.
  ///
  /// In en, this message translates to:
  /// **'A bug is recovering — heal it in Recovery or swap it out'**
  String get squadInjured;

  /// No description provided for @squadOrder.
  ///
  /// In en, this message translates to:
  /// **'Fighter {n}'**
  String squadOrder(int n);

  /// No description provided for @duelAttackBtn.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get duelAttackBtn;

  /// No description provided for @squadRelease.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get squadRelease;

  /// No description provided for @squadSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get squadSwap;

  /// No description provided for @trainAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get trainAttack;

  /// No description provided for @trainDefense.
  ///
  /// In en, this message translates to:
  /// **'Defense'**
  String get trainDefense;

  /// No description provided for @trainEvade.
  ///
  /// In en, this message translates to:
  /// **'Evade'**
  String get trainEvade;

  /// No description provided for @trainCrit.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get trainCrit;

  /// No description provided for @trainRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get trainRecovery;

  /// No description provided for @trainingNone.
  ///
  /// In en, this message translates to:
  /// **'No bug is training right now'**
  String get trainingNone;

  /// No description provided for @trainingNow.
  ///
  /// In en, this message translates to:
  /// **'Training {stat} Lv{level}'**
  String trainingNow(String stat, int level);

  /// No description provided for @trainingDone.
  ///
  /// In en, this message translates to:
  /// **'Training complete!'**
  String get trainingDone;

  /// No description provided for @trainingPickBug.
  ///
  /// In en, this message translates to:
  /// **'Bug to train'**
  String get trainingPickBug;

  /// No description provided for @trainingCapHint.
  ///
  /// In en, this message translates to:
  /// **'Max levels differ by potential, temperament, specialty and bloodline trait'**
  String get trainingCapHint;

  /// No description provided for @trainingLevel.
  ///
  /// In en, this message translates to:
  /// **'{lv} / {cap}'**
  String trainingLevel(int lv, int cap);

  /// No description provided for @trainingStart.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get trainingStart;

  /// No description provided for @trainingMaxed.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get trainingMaxed;

  /// No description provided for @trainingBusy.
  ///
  /// In en, this message translates to:
  /// **'One bug at a time — wait for the current training'**
  String get trainingBusy;

  /// No description provided for @trainingNoMaterials.
  ///
  /// In en, this message translates to:
  /// **'Not enough materials'**
  String get trainingNoMaterials;

  /// No description provided for @trainingReset.
  ///
  /// In en, this message translates to:
  /// **'Reset training'**
  String get trainingReset;

  /// No description provided for @trainingResetAsk.
  ///
  /// In en, this message translates to:
  /// **'Reset all levels to 0 and get back half the materials ({n} of each)'**
  String trainingResetAsk(String n);

  /// No description provided for @trainingResetDone.
  ///
  /// In en, this message translates to:
  /// **'Training reset'**
  String get trainingResetDone;

  /// No description provided for @squadTraining.
  ///
  /// In en, this message translates to:
  /// **'A training bug cannot be deployed'**
  String get squadTraining;

  /// No description provided for @duelMiss.
  ///
  /// In en, this message translates to:
  /// **'Miss!'**
  String get duelMiss;

  /// No description provided for @breedingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mate'**
  String get breedingConfirm;

  /// No description provided for @breedingTimeInfo.
  ///
  /// In en, this message translates to:
  /// **'Egg in {t}'**
  String breedingTimeInfo(String t);

  /// No description provided for @incubatorStartConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start hatching'**
  String get incubatorStartConfirm;

  /// No description provided for @incubatorTimeInfo.
  ///
  /// In en, this message translates to:
  /// **'Hatches in {t}'**
  String incubatorTimeInfo(String t);

  /// No description provided for @bugInfoSex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get bugInfoSex;

  /// No description provided for @bugInfoElement.
  ///
  /// In en, this message translates to:
  /// **'Element'**
  String get bugInfoElement;

  /// No description provided for @leagueInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'{league} League'**
  String leagueInfoTitle(String league);

  /// No description provided for @leagueInfoRank.
  ///
  /// In en, this message translates to:
  /// **'Weekly rank rewards (closes Sun 09:00 KST)'**
  String get leagueInfoRank;

  /// No description provided for @leagueInfoSeason.
  ///
  /// In en, this message translates to:
  /// **'Season-end reward'**
  String get leagueInfoSeason;

  /// No description provided for @leagueInfoAll.
  ///
  /// In en, this message translates to:
  /// **'Rewards by league'**
  String get leagueInfoAll;

  /// No description provided for @leagueInfoCurrent.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get leagueInfoCurrent;

  /// No description provided for @leagueInfoAllHint.
  ///
  /// In en, this message translates to:
  /// **'Jelly = 1st place in that league (with {full}+ players) · Gold = season-end reward'**
  String leagueInfoAllHint(int full);

  /// No description provided for @boardPromoteLine.
  ///
  /// In en, this message translates to:
  /// **'▲ Promotion zone above'**
  String get boardPromoteLine;

  /// No description provided for @boardDemoteLine.
  ///
  /// In en, this message translates to:
  /// **'▼ Demotion zone below'**
  String get boardDemoteLine;

  /// No description provided for @squadAutoFilled.
  ///
  /// In en, this message translates to:
  /// **'Squad filled automatically. Check it and tap Start again'**
  String get squadAutoFilled;

  /// No description provided for @battleSeasonClosedShort.
  ///
  /// In en, this message translates to:
  /// **'Season over'**
  String get battleSeasonClosedShort;

  /// No description provided for @leagueMyNow.
  ///
  /// In en, this message translates to:
  /// **'Now #{rank} of {total}'**
  String leagueMyNow(int rank, int total);

  /// No description provided for @leagueMyPromote.
  ///
  /// In en, this message translates to:
  /// **'▲ Promotion zone — {league} League next week'**
  String leagueMyPromote(String league);

  /// No description provided for @leagueMyStay.
  ///
  /// In en, this message translates to:
  /// **'Safe — same league next week'**
  String get leagueMyStay;

  /// No description provided for @leagueMyDemote.
  ///
  /// In en, this message translates to:
  /// **'▼ Demotion zone — {league} League next week'**
  String leagueMyDemote(String league);

  /// No description provided for @leagueMyIfEnds.
  ///
  /// In en, this message translates to:
  /// **'Reward if the season ended now'**
  String get leagueMyIfEnds;

  /// No description provided for @boardBossPct.
  ///
  /// In en, this message translates to:
  /// **'Boss {n}%'**
  String boardBossPct(int n);

  /// No description provided for @boardAbyssHint.
  ///
  /// In en, this message translates to:
  /// **'Same floor? Higher max damage on the next floor boss (Boss %) ranks higher'**
  String get boardAbyssHint;

  /// No description provided for @rankProgressAbyss.
  ///
  /// In en, this message translates to:
  /// **'{tier} · Abyss F{floor}'**
  String rankProgressAbyss(String tier, int floor);

  /// No description provided for @duelLaunchBonus.
  ///
  /// In en, this message translates to:
  /// **'Great throw! Attack +{pct}% this bout'**
  String duelLaunchBonus(int pct);

  /// No description provided for @eventWaveHeader.
  ///
  /// In en, this message translates to:
  /// **'Wave {n}'**
  String eventWaveHeader(int n);

  /// No description provided for @eventStopHp.
  ///
  /// In en, this message translates to:
  /// **'Out of HP — the run ends here.'**
  String get eventStopHp;

  /// No description provided for @eventDevPreview.
  ///
  /// In en, this message translates to:
  /// **'Developer preview — no server record, rewards, tickets or injuries'**
  String get eventDevPreview;

  /// No description provided for @eventDevTry.
  ///
  /// In en, this message translates to:
  /// **'Try the contest (dev)'**
  String get eventDevTry;

  /// No description provided for @eventEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Your entry'**
  String get eventEntryLabel;

  /// No description provided for @eventEntryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick your best-raised bug below to put it on stage'**
  String get eventEntryEmpty;

  /// No description provided for @eventBuffNow.
  ///
  /// In en, this message translates to:
  /// **'Active boosts'**
  String get eventBuffNow;

  /// No description provided for @eventCardMaxed.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get eventCardMaxed;

  /// No description provided for @eventBuffNone.
  ///
  /// In en, this message translates to:
  /// **'No boosts yet'**
  String get eventBuffNone;

  /// No description provided for @eventBuffRevive.
  ///
  /// In en, this message translates to:
  /// **'Revive {n}'**
  String eventBuffRevive(int n);

  /// No description provided for @eventFallRetry.
  ///
  /// In en, this message translates to:
  /// **'HP -{pct}% · retry the same wave'**
  String eventFallRetry(int pct);

  /// No description provided for @eventReviveRetry.
  ///
  /// In en, this message translates to:
  /// **'Revived! Retry the same wave'**
  String get eventReviveRetry;

  /// No description provided for @cardAgile.
  ///
  /// In en, this message translates to:
  /// **'Nimble'**
  String get cardAgile;

  /// No description provided for @cardAgileDesc.
  ///
  /// In en, this message translates to:
  /// **'Evade +8%p — chance to dodge a clash entirely'**
  String get cardAgileDesc;

  /// No description provided for @cardVital.
  ///
  /// In en, this message translates to:
  /// **'Vital Strike'**
  String get cardVital;

  /// No description provided for @cardVitalDesc.
  ///
  /// In en, this message translates to:
  /// **'Critical chance +10%p'**
  String get cardVitalDesc;

  /// No description provided for @cardBreath.
  ///
  /// In en, this message translates to:
  /// **'Catch Breath'**
  String get cardBreath;

  /// No description provided for @cardBreathDesc.
  ///
  /// In en, this message translates to:
  /// **'Heal 10% more HP after each wave'**
  String get cardBreathDesc;

  /// No description provided for @cardHeft.
  ///
  /// In en, this message translates to:
  /// **'Heavyweight'**
  String get cardHeft;

  /// No description provided for @cardHeftDesc.
  ///
  /// In en, this message translates to:
  /// **'Body +40% — heavier, harder to push out'**
  String get cardHeftDesc;

  /// No description provided for @cardBerserk.
  ///
  /// In en, this message translates to:
  /// **'Berserk'**
  String get cardBerserk;

  /// No description provided for @cardBerserkDesc.
  ///
  /// In en, this message translates to:
  /// **'Attack +35% · but Defense -21%'**
  String get cardBerserkDesc;

  /// No description provided for @cardIronhide.
  ///
  /// In en, this message translates to:
  /// **'Ironhide'**
  String get cardIronhide;

  /// No description provided for @cardIronhideDesc.
  ///
  /// In en, this message translates to:
  /// **'Defense +40% · but Speed -16%'**
  String get cardIronhideDesc;

  /// No description provided for @cardLastStand.
  ///
  /// In en, this message translates to:
  /// **'Last Stand'**
  String get cardLastStand;

  /// No description provided for @cardLastStandDesc.
  ///
  /// In en, this message translates to:
  /// **'Attack +40% in waves you enter below 50% HP'**
  String get cardLastStandDesc;

  /// No description provided for @eventBuffEvade.
  ///
  /// In en, this message translates to:
  /// **'Evade'**
  String get eventBuffEvade;

  /// No description provided for @eventBuffCrit.
  ///
  /// In en, this message translates to:
  /// **'Crit'**
  String get eventBuffCrit;

  /// No description provided for @eventBuffRecover.
  ///
  /// In en, this message translates to:
  /// **'Heal'**
  String get eventBuffRecover;

  /// No description provided for @eventBuffSize.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get eventBuffSize;

  /// No description provided for @eventBuffSpd.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get eventBuffSpd;

  /// No description provided for @eventBuffLastStand.
  ///
  /// In en, this message translates to:
  /// **'Last Stand'**
  String get eventBuffLastStand;

  /// No description provided for @eventQuit.
  ///
  /// In en, this message translates to:
  /// **'Retreat'**
  String get eventQuit;

  /// No description provided for @eventQuitTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop here?'**
  String get eventQuitTitle;

  /// No description provided for @eventQuitBody.
  ///
  /// In en, this message translates to:
  /// **'Your record is locked in at {n} waves cleared.\nHP now {hp}% — injury lasts only {injury}% of the maximum.\n(The more HP left, the shorter the rest)'**
  String eventQuitBody(int n, int hp, int injury);

  /// No description provided for @charTabFairy.
  ///
  /// In en, this message translates to:
  /// **'Fairies'**
  String get charTabFairy;

  /// No description provided for @fairyCompanion.
  ///
  /// In en, this message translates to:
  /// **'Companion'**
  String get fairyCompanion;

  /// No description provided for @fairyNoCompanion.
  ///
  /// In en, this message translates to:
  /// **'No companion yet — pick one below'**
  String get fairyNoCompanion;

  /// No description provided for @fairyBoxTitle.
  ///
  /// In en, this message translates to:
  /// **'Fairies {n}/{max}'**
  String fairyBoxTitle(String n, String max);

  /// No description provided for @fairyEggCount.
  ///
  /// In en, this message translates to:
  /// **'{n} eggs'**
  String fairyEggCount(String n);

  /// No description provided for @fairyEmptyBox.
  ///
  /// In en, this message translates to:
  /// **'No fairies yet. First boss kills and elites drop fairy eggs — they hatch in the nest!'**
  String get fairyEmptyBox;

  /// No description provided for @fairyNest.
  ///
  /// In en, this message translates to:
  /// **'Fairy Nest'**
  String get fairyNest;

  /// No description provided for @fairyNestEmpty.
  ///
  /// In en, this message translates to:
  /// **'The nest is empty — place an egg'**
  String get fairyNestEmpty;

  /// No description provided for @fairyNestNoEgg.
  ///
  /// In en, this message translates to:
  /// **'No eggs to place'**
  String get fairyNestNoEgg;

  /// No description provided for @fairyNestPut.
  ///
  /// In en, this message translates to:
  /// **'Place in nest'**
  String get fairyNestPut;

  /// No description provided for @fairyNestCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get fairyNestCollect;

  /// No description provided for @fairyNestReady.
  ///
  /// In en, this message translates to:
  /// **'Hatched!'**
  String get fairyNestReady;

  /// No description provided for @fairyNestLeft.
  ///
  /// In en, this message translates to:
  /// **'{t} left'**
  String fairyNestLeft(String t);

  /// No description provided for @fairyNestKindHint.
  ///
  /// In en, this message translates to:
  /// **'The kind is random among {n}'**
  String fairyNestKindHint(String n);

  /// No description provided for @fairyStone.
  ///
  /// In en, this message translates to:
  /// **'Attribute Stone'**
  String get fairyStone;

  /// No description provided for @fairyStoneNone.
  ///
  /// In en, this message translates to:
  /// **'No stone'**
  String get fairyStoneNone;

  /// No description provided for @fairyStoneHint.
  ///
  /// In en, this message translates to:
  /// **'With a stone, that bonus stat appears {p}% of the time'**
  String fairyStoneHint(String p);

  /// No description provided for @fairyAccel.
  ///
  /// In en, this message translates to:
  /// **'Accelerator'**
  String get fairyAccel;

  /// No description provided for @fairyAccelMinutes.
  ///
  /// In en, this message translates to:
  /// **'-{t}'**
  String fairyAccelMinutes(String t);

  /// No description provided for @fairyUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get fairyUse;

  /// No description provided for @fairyBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get fairyBuy;

  /// No description provided for @fairyOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned {n}'**
  String fairyOwned(String n);

  /// No description provided for @fairyDex.
  ///
  /// In en, this message translates to:
  /// **'Fairy Codex'**
  String get fairyDex;

  /// No description provided for @fairyDexGrades.
  ///
  /// In en, this message translates to:
  /// **'Grades {n}/{max}'**
  String fairyDexGrades(String n, String max);

  /// No description provided for @fairyDexSubs.
  ///
  /// In en, this message translates to:
  /// **'Bonus stats {n}/{max}'**
  String fairyDexSubs(String n, String max);

  /// No description provided for @fairyGacha.
  ///
  /// In en, this message translates to:
  /// **'Fairy Egg Draw'**
  String get fairyGacha;

  /// No description provided for @fairyGachaOne.
  ///
  /// In en, this message translates to:
  /// **'x1'**
  String get fairyGachaOne;

  /// No description provided for @fairyGachaTen.
  ///
  /// In en, this message translates to:
  /// **'x10'**
  String get fairyGachaTen;

  /// No description provided for @fairyGachaPity.
  ///
  /// In en, this message translates to:
  /// **'Legendary guaranteed within {n}'**
  String fairyGachaPity(String n);

  /// No description provided for @fairyGachaOdds.
  ///
  /// In en, this message translates to:
  /// **'Odds'**
  String get fairyGachaOdds;

  /// No description provided for @fairyGachaOddsNote.
  ///
  /// In en, this message translates to:
  /// **'The draw sets only the egg grade. Type, bonus stat and quality are set when the egg goes into the nest. Mythic comes only from feeding.'**
  String get fairyGachaOddsNote;

  /// No description provided for @fairyGachaGot.
  ///
  /// In en, this message translates to:
  /// **'Got {n} eggs'**
  String fairyGachaGot(String n);

  /// No description provided for @fairyDust.
  ///
  /// In en, this message translates to:
  /// **'Fairy Dust'**
  String get fairyDust;

  /// No description provided for @fairyLevel.
  ///
  /// In en, this message translates to:
  /// **'Lv.{n}'**
  String fairyLevel(String n);

  /// No description provided for @fairyLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get fairyLevelUp;

  /// No description provided for @fairyMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'Max level'**
  String get fairyMaxLevel;

  /// No description provided for @fairyQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality {p}%'**
  String fairyQuality(String p);

  /// No description provided for @fairyStatMain.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get fairyStatMain;

  /// No description provided for @fairyStatSub.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get fairyStatSub;

  /// No description provided for @fairySkill.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get fairySkill;

  /// No description provided for @fairyCooldown.
  ///
  /// In en, this message translates to:
  /// **'{s}s cooldown'**
  String fairyCooldown(String s);

  /// No description provided for @fairyGoCompanion.
  ///
  /// In en, this message translates to:
  /// **'Make companion'**
  String get fairyGoCompanion;

  /// No description provided for @fairyIsCompanion.
  ///
  /// In en, this message translates to:
  /// **'Companion'**
  String get fairyIsCompanion;

  /// No description provided for @fairyMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get fairyMerge;

  /// No description provided for @fairyMergeEpicNote.
  ///
  /// In en, this message translates to:
  /// **'Epic → Legendary merges need {n} fairies.'**
  String fairyMergeEpicNote(String n);

  /// No description provided for @fairyReroll.
  ///
  /// In en, this message translates to:
  /// **'Reroll ({left} left)'**
  String fairyReroll(String left);

  /// No description provided for @fairyRerollTitle.
  ///
  /// In en, this message translates to:
  /// **'Fairy reroll'**
  String get fairyRerollTitle;

  /// No description provided for @fairyRerollStoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Add attribute stone'**
  String get fairyRerollStoneTitle;

  /// No description provided for @fairyRerollStoneHint.
  ///
  /// In en, this message translates to:
  /// **'Raises the chance of that bonus stat (uses 1 stone).'**
  String get fairyRerollStoneHint;

  /// No description provided for @fairyRerollConfirm.
  ///
  /// In en, this message translates to:
  /// **'Rerolls the base and bonus values. The bonus stat itself may change too. Values never go below the current ones, and you can keep the current result if you prefer.\n\nUses per day are limited.'**
  String get fairyRerollConfirm;

  /// No description provided for @fairyRerollPick.
  ///
  /// In en, this message translates to:
  /// **'Which one do you want?'**
  String get fairyRerollPick;

  /// No description provided for @fairyRerollNow.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get fairyRerollNow;

  /// No description provided for @fairyRerollNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get fairyRerollNew;

  /// No description provided for @fairyRerollKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep current'**
  String get fairyRerollKeep;

  /// No description provided for @fairyRerollTake.
  ///
  /// In en, this message translates to:
  /// **'Use new'**
  String get fairyRerollTake;

  /// No description provided for @fairyRerollCap.
  ///
  /// In en, this message translates to:
  /// **'No rerolls left today. Try again tomorrow.'**
  String get fairyRerollCap;

  /// No description provided for @fairyRerollNetwork.
  ///
  /// In en, this message translates to:
  /// **'Needs a server connection. Please try again shortly.'**
  String get fairyRerollNetwork;

  /// No description provided for @fairyMergeHint.
  ///
  /// In en, this message translates to:
  /// **'{n} of the same type & grade → 1 of the next grade. Base and bonus stats are rolled fresh for the new grade. If all materials share the same bonus stat, it carries over.'**
  String fairyMergeHint(String n);

  /// No description provided for @fairyMergePick.
  ///
  /// In en, this message translates to:
  /// **'Materials {n}/{max}'**
  String fairyMergePick(String n, String max);

  /// No description provided for @fairyMergeNoMat.
  ///
  /// In en, this message translates to:
  /// **'Not enough fairies of the same type & grade'**
  String get fairyMergeNoMat;

  /// No description provided for @fairyAutoMerge.
  ///
  /// In en, this message translates to:
  /// **'Auto merge'**
  String get fairyAutoMerge;

  /// No description provided for @fairyAutoMergeConfirm.
  ///
  /// In en, this message translates to:
  /// **'{used} fairies become {made}. Companion and leveled fairies are skipped; lowest quality goes first. Results are rolled fresh.'**
  String fairyAutoMergeConfirm(String used, String made);

  /// No description provided for @fairyAutoMergeNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to auto merge'**
  String get fairyAutoMergeNone;

  /// No description provided for @fairyRelease.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get fairyRelease;

  /// No description provided for @fairyNestBtn.
  ///
  /// In en, this message translates to:
  /// **'Nest'**
  String get fairyNestBtn;

  /// No description provided for @fairyGachaBtn.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get fairyGachaBtn;

  /// No description provided for @fairyDexBtn.
  ///
  /// In en, this message translates to:
  /// **'Codex'**
  String get fairyDexBtn;

  /// No description provided for @fairyMergeBtn.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get fairyMergeBtn;

  /// No description provided for @fairyReleaseBtn.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get fairyReleaseBtn;

  /// No description provided for @fairyReleaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Releasing gives {n} fairy dust.\nThis cannot be undone.'**
  String fairyReleaseConfirm(String n);

  /// No description provided for @fairyNew.
  ///
  /// In en, this message translates to:
  /// **'New fairy!'**
  String get fairyNew;

  /// No description provided for @fairyErrJelly.
  ///
  /// In en, this message translates to:
  /// **'Not enough jelly'**
  String get fairyErrJelly;

  /// No description provided for @fairyErrDust.
  ///
  /// In en, this message translates to:
  /// **'Not enough fairy dust'**
  String get fairyErrDust;

  /// No description provided for @fairyErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Can\'t do that right now'**
  String get fairyErrGeneric;

  /// No description provided for @fairyGradeCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get fairyGradeCommon;

  /// No description provided for @fairyGradeRare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get fairyGradeRare;

  /// No description provided for @fairyGradeEpic.
  ///
  /// In en, this message translates to:
  /// **'Epic'**
  String get fairyGradeEpic;

  /// No description provided for @fairyGradeLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get fairyGradeLegendary;

  /// No description provided for @fairyGradeMythic.
  ///
  /// In en, this message translates to:
  /// **'Mythic'**
  String get fairyGradeMythic;

  /// No description provided for @fairyStatAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get fairyStatAttack;

  /// No description provided for @fairyStatHp.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get fairyStatHp;

  /// No description provided for @fairyStatDefense.
  ///
  /// In en, this message translates to:
  /// **'Damage taken'**
  String get fairyStatDefense;

  /// No description provided for @fairyStatAttackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Attack speed'**
  String get fairyStatAttackSpeed;

  /// No description provided for @fairyStatCritDamage.
  ///
  /// In en, this message translates to:
  /// **'Crit damage'**
  String get fairyStatCritDamage;

  /// No description provided for @fairyStatBossDamage.
  ///
  /// In en, this message translates to:
  /// **'Boss damage'**
  String get fairyStatBossDamage;

  /// No description provided for @fairyStatPetShare.
  ///
  /// In en, this message translates to:
  /// **'Bug damage'**
  String get fairyStatPetShare;

  /// No description provided for @fairySkillBurst.
  ///
  /// In en, this message translates to:
  /// **'Deals {s}s worth of damage at once'**
  String fairySkillBurst(String s);

  /// No description provided for @fairySkillHeal.
  ///
  /// In en, this message translates to:
  /// **'Heals {p}% max HP when below 60%'**
  String fairySkillHeal(String p);

  /// No description provided for @fairySkillGuard.
  ///
  /// In en, this message translates to:
  /// **'For {d}s, -{p}% damage taken'**
  String fairySkillGuard(String d, String p);

  /// No description provided for @fairySkillHaste.
  ///
  /// In en, this message translates to:
  /// **'For {d}s, +{p}% attack speed'**
  String fairySkillHaste(String d, String p);

  /// No description provided for @fairySkillCrits.
  ///
  /// In en, this message translates to:
  /// **'All hits are critical for {s}s'**
  String fairySkillCrits(String s);

  /// No description provided for @fairySkillBossBurst.
  ///
  /// In en, this message translates to:
  /// **'Deals {s}s worth of damage to bosses'**
  String fairySkillBossBurst(String s);

  /// No description provided for @fairySkillPet.
  ///
  /// In en, this message translates to:
  /// **'For {d}s, +{p}% bug damage'**
  String fairySkillPet(String d, String p);

  /// No description provided for @fairySkillStand.
  ///
  /// In en, this message translates to:
  /// **'Once, survive a fatal hit with {p}% HP'**
  String fairySkillStand(String p);

  /// No description provided for @fairyEggPop.
  ///
  /// In en, this message translates to:
  /// **'Fairy egg · {grade}'**
  String fairyEggPop(String grade);

  /// No description provided for @guildTitle.
  ///
  /// In en, this message translates to:
  /// **'Guild'**
  String get guildTitle;

  /// No description provided for @guildIntro.
  ///
  /// In en, this message translates to:
  /// **'Join a guild to take on missions and the guild boss together — plus check-ins, the guild shop and guild buffs.'**
  String get guildIntro;

  /// No description provided for @guildUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load guild info. Please try again in a moment.'**
  String get guildUnavailable;

  /// No description provided for @guildRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get guildRetry;

  /// No description provided for @guildSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search guild name'**
  String get guildSearchHint;

  /// No description provided for @guildEmptyList.
  ///
  /// In en, this message translates to:
  /// **'No guilds found. Why not create one?'**
  String get guildEmptyList;

  /// No description provided for @guildCreate.
  ///
  /// In en, this message translates to:
  /// **'Create guild'**
  String get guildCreate;

  /// No description provided for @guildNameHint.
  ///
  /// In en, this message translates to:
  /// **'Guild name ({min}–{max} chars)'**
  String guildNameHint(int min, int max);

  /// No description provided for @guildJoinModeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open — anyone can join instantly'**
  String get guildJoinModeOpen;

  /// No description provided for @guildJoinModeApproval.
  ///
  /// In en, this message translates to:
  /// **'Approval — leaders review requests'**
  String get guildJoinModeApproval;

  /// No description provided for @guildJoinModeOpenShort.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get guildJoinModeOpenShort;

  /// No description provided for @guildJoinModeApprovalShort.
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get guildJoinModeApprovalShort;

  /// No description provided for @guildJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get guildJoin;

  /// No description provided for @guildRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get guildRequest;

  /// No description provided for @guildCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get guildCancelRequest;

  /// No description provided for @guildFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get guildFull;

  /// No description provided for @guildMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{n}/{max} members'**
  String guildMembersCount(int n, int max);

  /// No description provided for @guildAvgPower.
  ///
  /// In en, this message translates to:
  /// **'Avg. power {v}'**
  String guildAvgPower(String v);

  /// No description provided for @guildCooldown.
  ///
  /// In en, this message translates to:
  /// **'You can join another guild in {time}'**
  String guildCooldown(String time);

  /// No description provided for @guildTabMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get guildTabMembers;

  /// No description provided for @guildTabChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get guildTabChat;

  /// No description provided for @guildTabRequests.
  ///
  /// In en, this message translates to:
  /// **'Req. {n}'**
  String guildTabRequests(int n);

  /// No description provided for @guildRoleLeader.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get guildRoleLeader;

  /// No description provided for @guildRoleDeputy.
  ///
  /// In en, this message translates to:
  /// **'Deputy'**
  String get guildRoleDeputy;

  /// No description provided for @guildRoleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get guildRoleMember;

  /// No description provided for @guildLastSeenNow.
  ///
  /// In en, this message translates to:
  /// **'Online recently'**
  String get guildLastSeenNow;

  /// No description provided for @guildLastSeenHours.
  ///
  /// In en, this message translates to:
  /// **'{n}h ago'**
  String guildLastSeenHours(int n);

  /// No description provided for @guildLastSeenDays.
  ///
  /// In en, this message translates to:
  /// **'{n}d ago'**
  String guildLastSeenDays(int n);

  /// No description provided for @guildNoticeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No guild introduction yet'**
  String get guildNoticeEmpty;

  /// No description provided for @guildNoticeHint.
  ///
  /// In en, this message translates to:
  /// **'Introduce your guild'**
  String get guildNoticeHint;

  /// No description provided for @guildEditNotice.
  ///
  /// In en, this message translates to:
  /// **'Edit introduction'**
  String get guildEditNotice;

  /// No description provided for @guildChangeJoinMode.
  ///
  /// In en, this message translates to:
  /// **'Join mode'**
  String get guildChangeJoinMode;

  /// No description provided for @guildSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get guildSave;

  /// No description provided for @guildLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave guild'**
  String get guildLeave;

  /// No description provided for @guildLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'After leaving, you can\'t join another guild for {hours} hours. Leave?'**
  String guildLeaveConfirm(int hours);

  /// No description provided for @guildLeaveLastConfirm.
  ///
  /// In en, this message translates to:
  /// **'You\'re the last member — the guild will be disbanded. Leave?'**
  String get guildLeaveLastConfirm;

  /// No description provided for @guildLeaderLeaveNote.
  ///
  /// In en, this message translates to:
  /// **'Leadership passes to a deputy (or the top contributor).'**
  String get guildLeaderLeaveNote;

  /// No description provided for @guildKick.
  ///
  /// In en, this message translates to:
  /// **'Remove from guild'**
  String get guildKick;

  /// No description provided for @guildKickConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the guild?'**
  String guildKickConfirm(String name);

  /// No description provided for @guildMakeDeputy.
  ///
  /// In en, this message translates to:
  /// **'Make deputy'**
  String get guildMakeDeputy;

  /// No description provided for @guildRemoveDeputy.
  ///
  /// In en, this message translates to:
  /// **'Remove deputy'**
  String get guildRemoveDeputy;

  /// No description provided for @guildTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer leadership'**
  String get guildTransfer;

  /// No description provided for @guildTransferConfirm.
  ///
  /// In en, this message translates to:
  /// **'Make {name} the guild leader?'**
  String guildTransferConfirm(String name);

  /// No description provided for @guildAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get guildAccept;

  /// No description provided for @guildReject.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get guildReject;

  /// No description provided for @guildNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No join requests'**
  String get guildNoRequests;

  /// No description provided for @guildCreated.
  ///
  /// In en, this message translates to:
  /// **'Guild created!'**
  String get guildCreated;

  /// No description provided for @guildJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined the guild!'**
  String get guildJoined;

  /// No description provided for @guildRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Join request sent'**
  String get guildRequestSent;

  /// No description provided for @guildChatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No guild messages yet. Say hello!'**
  String get guildChatEmpty;

  /// No description provided for @guildErrNameTaken.
  ///
  /// In en, this message translates to:
  /// **'That name is already taken'**
  String get guildErrNameTaken;

  /// No description provided for @guildErrNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'That name can\'t be used (check length, characters and words)'**
  String get guildErrNameInvalid;

  /// No description provided for @guildErrCooldown.
  ///
  /// In en, this message translates to:
  /// **'You can\'t join another guild yet'**
  String get guildErrCooldown;

  /// No description provided for @guildErrFull.
  ///
  /// In en, this message translates to:
  /// **'This guild is full'**
  String get guildErrFull;

  /// No description provided for @guildErrTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many pending requests — cancel one first'**
  String get guildErrTooManyRequests;

  /// No description provided for @guildErrRequestsFull.
  ///
  /// In en, this message translates to:
  /// **'This guild has too many requests. Try again later'**
  String get guildErrRequestsFull;

  /// No description provided for @guildErrDeputyFull.
  ///
  /// In en, this message translates to:
  /// **'No more deputy slots'**
  String get guildErrDeputyFull;

  /// No description provided for @guildErrNoticeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That introduction can\'t be used'**
  String get guildErrNoticeInvalid;

  /// No description provided for @guildErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again'**
  String get guildErrGeneric;

  /// No description provided for @guildCreateWithCost.
  ///
  /// In en, this message translates to:
  /// **'Create guild · {cost} jelly'**
  String guildCreateWithCost(int cost);

  /// No description provided for @guildCreateNeedJelly.
  ///
  /// In en, this message translates to:
  /// **'You need {cost} jelly to create a guild'**
  String guildCreateNeedJelly(int cost);

  /// No description provided for @guildErrJelly.
  ///
  /// In en, this message translates to:
  /// **'Not enough jelly'**
  String get guildErrJelly;

  /// No description provided for @guildTabMissions.
  ///
  /// In en, this message translates to:
  /// **'Missions'**
  String get guildTabMissions;

  /// No description provided for @guildMissionForest.
  ///
  /// In en, this message translates to:
  /// **'Forest survey'**
  String get guildMissionForest;

  /// No description provided for @guildMissionCave.
  ///
  /// In en, this message translates to:
  /// **'Cave expedition'**
  String get guildMissionCave;

  /// No description provided for @guildMissionSwamp.
  ///
  /// In en, this message translates to:
  /// **'Swamp search'**
  String get guildMissionSwamp;

  /// No description provided for @guildMissionRuins.
  ///
  /// In en, this message translates to:
  /// **'Ruins dig'**
  String get guildMissionRuins;

  /// No description provided for @guildMissionCanyon.
  ///
  /// In en, this message translates to:
  /// **'Canyon patrol'**
  String get guildMissionCanyon;

  /// No description provided for @guildMissionMeadow.
  ///
  /// In en, this message translates to:
  /// **'Meadow gathering'**
  String get guildMissionMeadow;

  /// No description provided for @guildMissionErrNoStarts.
  ///
  /// In en, this message translates to:
  /// **'No missions left today'**
  String get guildMissionErrNoStarts;

  /// No description provided for @guildMissionErrRunning.
  ///
  /// In en, this message translates to:
  /// **'You already have a mission in progress'**
  String get guildMissionErrRunning;

  /// No description provided for @guildMissionErrClosed.
  ///
  /// In en, this message translates to:
  /// **'That mission has already ended'**
  String get guildMissionErrClosed;

  /// No description provided for @guildMissionErrHelped.
  ///
  /// In en, this message translates to:
  /// **'You already helped this mission'**
  String get guildMissionErrHelped;

  /// No description provided for @guildMissionErrHelpersFull.
  ///
  /// In en, this message translates to:
  /// **'This mission already has enough helpers'**
  String get guildMissionErrHelpersFull;

  /// No description provided for @guildMissionErrOwn.
  ///
  /// In en, this message translates to:
  /// **'You can\'t help your own mission'**
  String get guildMissionErrOwn;

  /// No description provided for @guildMissionErrNothing.
  ///
  /// In en, this message translates to:
  /// **'No rewards to claim'**
  String get guildMissionErrNothing;

  /// No description provided for @guildMissionHelped.
  ///
  /// In en, this message translates to:
  /// **'Helped! Your power was added'**
  String get guildMissionHelped;

  /// No description provided for @guildMissionSoloHint.
  ///
  /// In en, this message translates to:
  /// **'You can clear this one alone — it succeeds instantly.'**
  String get guildMissionSoloHint;

  /// No description provided for @guildMissionClaimTitle.
  ///
  /// In en, this message translates to:
  /// **'Mission rewards'**
  String get guildMissionClaimTitle;

  /// No description provided for @guildMissionCoins.
  ///
  /// In en, this message translates to:
  /// **'Guild coins +{n}'**
  String guildMissionCoins(int n);

  /// No description provided for @guildMissionEgg.
  ///
  /// In en, this message translates to:
  /// **'Fairy egg ×{n}!'**
  String guildMissionEgg(int n);

  /// No description provided for @guildMissionStartsLeft.
  ///
  /// In en, this message translates to:
  /// **'Missions {n}/{max}'**
  String guildMissionStartsLeft(int n, int max);

  /// No description provided for @guildMissionHelpLeft.
  ///
  /// In en, this message translates to:
  /// **'Help rewards {n}/{max}'**
  String guildMissionHelpLeft(int n, int max);

  /// No description provided for @guildMissionReset.
  ///
  /// In en, this message translates to:
  /// **'resets in {time}'**
  String guildMissionReset(String time);

  /// No description provided for @guildMissionClaimable.
  ///
  /// In en, this message translates to:
  /// **'{n} mission rewards ready'**
  String guildMissionClaimable(int n);

  /// No description provided for @guildMissionClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get guildMissionClaim;

  /// No description provided for @guildMissionActive.
  ///
  /// In en, this message translates to:
  /// **'Help requests'**
  String get guildMissionActive;

  /// No description provided for @guildMissionNoActive.
  ///
  /// In en, this message translates to:
  /// **'No missions in progress right now'**
  String get guildMissionNoActive;

  /// No description provided for @guildMissionBoard.
  ///
  /// In en, this message translates to:
  /// **'Today\'s board'**
  String get guildMissionBoard;

  /// No description provided for @guildMissionRecent.
  ///
  /// In en, this message translates to:
  /// **'Today\'s results'**
  String get guildMissionRecent;

  /// No description provided for @guildMissionMine.
  ///
  /// In en, this message translates to:
  /// **'My mission'**
  String get guildMissionMine;

  /// No description provided for @guildMissionOwner.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s mission'**
  String guildMissionOwner(String name);

  /// No description provided for @guildMissionHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get guildMissionHelp;

  /// No description provided for @guildMissionHelpedTag.
  ///
  /// In en, this message translates to:
  /// **'Helped'**
  String get guildMissionHelpedTag;

  /// No description provided for @guildMissionPowers.
  ///
  /// In en, this message translates to:
  /// **'My power {mine} / needs {need}'**
  String guildMissionPowers(String mine, String need);

  /// No description provided for @guildMissionShort.
  ///
  /// In en, this message translates to:
  /// **'{left} power short — ask guildmates for help'**
  String guildMissionShort(String left);

  /// No description provided for @guildMissionEnough.
  ///
  /// In en, this message translates to:
  /// **'You can clear this one alone'**
  String get guildMissionEnough;

  /// No description provided for @guildMissionHelpHint.
  ///
  /// In en, this message translates to:
  /// **'You\'re {left} power short. For {min} min, up to {max} guildmates can help. It ends right away once {max} have joined; otherwise the result comes when time runs out.'**
  String guildMissionHelpHint(String left, int min, int max);

  /// No description provided for @guildMissionProgress.
  ///
  /// In en, this message translates to:
  /// **'{total} / {need} · {n}/{max} helping'**
  String guildMissionProgress(String total, String need, int n, int max);

  /// No description provided for @guildMissionAskHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask for help and start'**
  String get guildMissionAskHelp;

  /// No description provided for @guildGiveRank.
  ///
  /// In en, this message translates to:
  /// **'Give a rank'**
  String get guildGiveRank;

  /// No description provided for @guildGiveRankHint.
  ///
  /// In en, this message translates to:
  /// **'Shown only when higher than the rank earned by contribution.'**
  String get guildGiveRankHint;

  /// No description provided for @guildGiveRankNone.
  ///
  /// In en, this message translates to:
  /// **'No given rank (contribution only)'**
  String get guildGiveRankNone;

  /// No description provided for @guildGiveRankDone.
  ///
  /// In en, this message translates to:
  /// **'{name} is now {rank}'**
  String guildGiveRankDone(String name, String rank);

  /// No description provided for @guildGiveRankCleared.
  ///
  /// In en, this message translates to:
  /// **'Removed the rank given to {name}'**
  String guildGiveRankCleared(String name);

  /// No description provided for @guildPermRanks.
  ///
  /// In en, this message translates to:
  /// **'Give member ranks'**
  String get guildPermRanks;

  /// No description provided for @guildHelpChip.
  ///
  /// In en, this message translates to:
  /// **'Guild help: {n}'**
  String guildHelpChip(int n);

  /// No description provided for @guildHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Guild help requests'**
  String get guildHelpTitle;

  /// No description provided for @guildHelpEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests to help right now'**
  String get guildHelpEmpty;

  /// No description provided for @guildHelpEnough.
  ///
  /// In en, this message translates to:
  /// **'Your help fills the power needed'**
  String get guildHelpEnough;

  /// No description provided for @guildHelpReady.
  ///
  /// In en, this message translates to:
  /// **'Enough power — ends when {max} have joined or time runs out'**
  String guildHelpReady(int max);

  /// No description provided for @guildHelpShort.
  ///
  /// In en, this message translates to:
  /// **'{left} short — lend a hand'**
  String guildHelpShort(String left);

  /// No description provided for @guildMissionErrSlotDone.
  ///
  /// In en, this message translates to:
  /// **'You already did this one today — each mission can be done once a day'**
  String get guildMissionErrSlotDone;

  /// No description provided for @guildMissionSlotDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get guildMissionSlotDone;

  /// No description provided for @guildMissionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get guildMissionStart;

  /// No description provided for @guildMissionSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get guildMissionSuccess;

  /// No description provided for @guildMissionPartial.
  ///
  /// In en, this message translates to:
  /// **'{p}%'**
  String guildMissionPartial(int p);

  /// No description provided for @guildMissionChatMine.
  ///
  /// In en, this message translates to:
  /// **'You asked your guild for help'**
  String get guildMissionChatMine;

  /// No description provided for @guildMissionChatAsk.
  ///
  /// In en, this message translates to:
  /// **'{name} needs help with a mission!'**
  String guildMissionChatAsk(String name);

  /// No description provided for @guildLevel.
  ///
  /// In en, this message translates to:
  /// **'Lv {n}'**
  String guildLevel(int n);

  /// No description provided for @guildCoins.
  ///
  /// In en, this message translates to:
  /// **'{n} guild coins'**
  String guildCoins(int n);

  /// No description provided for @guildDonate.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get guildDonate;

  /// No description provided for @guildDonateDoneShort.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get guildDonateDoneShort;

  /// No description provided for @guildDonateOk.
  ///
  /// In en, this message translates to:
  /// **'Checked in! Guild coins and guild EXP added'**
  String get guildDonateOk;

  /// No description provided for @guildDonateDone.
  ///
  /// In en, this message translates to:
  /// **'Already checked in today'**
  String get guildDonateDone;

  /// No description provided for @guildSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get guildSkills;

  /// No description provided for @guildShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get guildShop;

  /// No description provided for @guildSkillAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get guildSkillAttack;

  /// No description provided for @guildSkillHp.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get guildSkillHp;

  /// No description provided for @guildSkillGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get guildSkillGold;

  /// No description provided for @guildSkillMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material find'**
  String get guildSkillMaterial;

  /// No description provided for @guildSkillXp.
  ///
  /// In en, this message translates to:
  /// **'EXP'**
  String get guildSkillXp;

  /// No description provided for @guildSkillMission.
  ///
  /// In en, this message translates to:
  /// **'Mission rewards'**
  String get guildSkillMission;

  /// No description provided for @guildSkillHeader.
  ///
  /// In en, this message translates to:
  /// **'Skill points left: {n}'**
  String guildSkillHeader(int n);

  /// No description provided for @guildSkillNote.
  ///
  /// In en, this message translates to:
  /// **'Buffs apply to every guildmate while hunting (offline gold too). They don\'t apply to duels or contests. Leaving the guild removes them. Guild level +1 = 1 point.'**
  String get guildSkillNote;

  /// No description provided for @guildSkillValue.
  ///
  /// In en, this message translates to:
  /// **'+{now}% (max +{max}%)'**
  String guildSkillValue(String now, String max);

  /// No description provided for @guildSkillNoPoints.
  ///
  /// In en, this message translates to:
  /// **'No skill points left'**
  String get guildSkillNoPoints;

  /// No description provided for @guildSkillMax.
  ///
  /// In en, this message translates to:
  /// **'Already maxed'**
  String get guildSkillMax;

  /// No description provided for @guildSkillForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the leader can do this'**
  String get guildSkillForbidden;

  /// No description provided for @guildSkillReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get guildSkillReset;

  /// No description provided for @guildSkillResetBody.
  ///
  /// In en, this message translates to:
  /// **'Reset all guild skills and refund every point?'**
  String get guildSkillResetBody;

  /// No description provided for @guildShopNote.
  ///
  /// In en, this message translates to:
  /// **'Earn coins from missions, helping, check-ins, the guild boss and gifts.'**
  String get guildShopNote;

  /// No description provided for @guildShopMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials ({h}h of hunting)'**
  String guildShopMaterials(String h);

  /// No description provided for @guildShopFossil.
  ///
  /// In en, this message translates to:
  /// **'Fossil ×{n}'**
  String guildShopFossil(int n);

  /// No description provided for @guildShopFairyDust.
  ///
  /// In en, this message translates to:
  /// **'Fairy dust ×{n}'**
  String guildShopFairyDust(int n);

  /// No description provided for @guildShopFairyEgg.
  ///
  /// In en, this message translates to:
  /// **'Fairy egg ×{n}'**
  String guildShopFairyEgg(int n);

  /// No description provided for @guildShopSkillShard.
  ///
  /// In en, this message translates to:
  /// **'{grade} wild shard ×{n}'**
  String guildShopSkillShard(String grade, int n);

  /// No description provided for @guildShopLimitDay.
  ///
  /// In en, this message translates to:
  /// **'Today {n}/{max}'**
  String guildShopLimitDay(int n, int max);

  /// No description provided for @guildShopLimitWeek.
  ///
  /// In en, this message translates to:
  /// **'This week {n}/{max}'**
  String guildShopLimitWeek(int n, int max);

  /// No description provided for @guildShopBought.
  ///
  /// In en, this message translates to:
  /// **'Bought: {item}'**
  String guildShopBought(String item);

  /// No description provided for @guildShopSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Purchase limit reached'**
  String get guildShopSoldOut;

  /// No description provided for @guildShopSoldOutShort.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get guildShopSoldOutShort;

  /// No description provided for @guildShopNoCoins.
  ///
  /// In en, this message translates to:
  /// **'Not enough guild coins'**
  String get guildShopNoCoins;

  /// No description provided for @guildTabBoss.
  ///
  /// In en, this message translates to:
  /// **'Boss'**
  String get guildTabBoss;

  /// No description provided for @guildBossTitle.
  ///
  /// In en, this message translates to:
  /// **'Guild boss · Stage {n}'**
  String guildBossTitle(int n);

  /// No description provided for @guildBossAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack ({n} left today)'**
  String guildBossAttack(int n);

  /// No description provided for @guildBossNote.
  ///
  /// In en, this message translates to:
  /// **'Damage comes from your duel defense team (fairies, skills and gear don\'t count). HP is shared by the whole guild and carries over all week.'**
  String get guildBossNote;

  /// No description provided for @guildBossNoTeam.
  ///
  /// In en, this message translates to:
  /// **'You need 3 adult bugs to attack the boss.'**
  String get guildBossNoTeam;

  /// No description provided for @guildBossNoAttacks.
  ///
  /// In en, this message translates to:
  /// **'No attacks left today'**
  String get guildBossNoAttacks;

  /// No description provided for @guildBossHit.
  ///
  /// In en, this message translates to:
  /// **'{d} damage'**
  String guildBossHit(String d);

  /// No description provided for @guildBossKilled.
  ///
  /// In en, this message translates to:
  /// **'Boss defeated! Next stage'**
  String get guildBossKilled;

  /// No description provided for @guildBossMine.
  ///
  /// In en, this message translates to:
  /// **'My damage this week: {d}'**
  String guildBossMine(String d);

  /// No description provided for @guildBossRank.
  ///
  /// In en, this message translates to:
  /// **'Guild rank this week: #{n}'**
  String guildBossRank(int n);

  /// No description provided for @guildBossRankNone.
  ///
  /// In en, this message translates to:
  /// **'Not ranked yet — attack to enter the ranking'**
  String get guildBossRankNone;

  /// No description provided for @guildBossTopRow.
  ///
  /// In en, this message translates to:
  /// **'Stage {s} · {p}%'**
  String guildBossTopRow(int s, int p);

  /// No description provided for @guildBossLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week #{rank} — {jelly} jelly'**
  String guildBossLastWeek(int rank, int jelly);

  /// No description provided for @guildBossClaimed.
  ///
  /// In en, this message translates to:
  /// **'Received {n} jelly!'**
  String guildBossClaimed(int n);

  /// No description provided for @guildTabWar.
  ///
  /// In en, this message translates to:
  /// **'War'**
  String get guildTabWar;

  /// No description provided for @guildWarBreed.
  ///
  /// In en, this message translates to:
  /// **'Breeding'**
  String get guildWarBreed;

  /// No description provided for @guildWarForge.
  ///
  /// In en, this message translates to:
  /// **'Forging'**
  String get guildWarForge;

  /// No description provided for @guildWarHunt.
  ///
  /// In en, this message translates to:
  /// **'Hunting'**
  String get guildWarHunt;

  /// No description provided for @guildWarDuel.
  ///
  /// In en, this message translates to:
  /// **'Duels'**
  String get guildWarDuel;

  /// No description provided for @guildWarTrain.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get guildWarTrain;

  /// No description provided for @guildWarBoss.
  ///
  /// In en, this message translates to:
  /// **'Guild boss'**
  String get guildWarBoss;

  /// No description provided for @guildWarClash.
  ///
  /// In en, this message translates to:
  /// **'Power clash'**
  String get guildWarClash;

  /// No description provided for @guildWarBreedHint.
  ///
  /// In en, this message translates to:
  /// **'Finish breeding, hatch eggs and synthesize. Longer tasks score more, and rushing with jelly counts the same.'**
  String get guildWarBreedHint;

  /// No description provided for @guildWarForgeHint.
  ///
  /// In en, this message translates to:
  /// **'Forge gear ({n} Grass items = 1 point). Higher grades score a little more. Saved-up fossils pay off.'**
  String guildWarForgeHint(int n);

  /// No description provided for @guildWarHuntHint.
  ///
  /// In en, this message translates to:
  /// **'Defeat elites and zone bosses.'**
  String get guildWarHuntHint;

  /// No description provided for @guildWarDuelHint.
  ///
  /// In en, this message translates to:
  /// **'Win duels. Practice duels don\'t count.'**
  String get guildWarDuelHint;

  /// No description provided for @guildWarDayLeft.
  ///
  /// In en, this message translates to:
  /// **'today\'s scoring ends in {time}'**
  String guildWarDayLeft(String time);

  /// No description provided for @guildWarMissionToo.
  ///
  /// In en, this message translates to:
  /// **'Guild missions score every day too: success {win}, help {help}'**
  String guildWarMissionToo(int win, int help);

  /// No description provided for @guildPermWar.
  ///
  /// In en, this message translates to:
  /// **'Tactic cards, lineup, today\'s plan'**
  String get guildPermWar;

  /// No description provided for @guildWarTrainHint.
  ///
  /// In en, this message translates to:
  /// **'Spend training points, finish skill training and break through. Longer tasks score more, and rushing with jelly counts the same.'**
  String get guildWarTrainHint;

  /// No description provided for @guildWarBossHint.
  ///
  /// In en, this message translates to:
  /// **'Attack the guild boss.'**
  String get guildWarBossHint;

  /// No description provided for @guildWarClashHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do today! Duel defense teams from both guilds fight 1:1 automatically. Results come in when you open this tab.'**
  String get guildWarClashHint;

  /// No description provided for @guildWarTier.
  ///
  /// In en, this message translates to:
  /// **'{tier} tier · {gr} GR'**
  String guildWarTier(String tier, int gr);

  /// No description provided for @guildWarClosed.
  ///
  /// In en, this message translates to:
  /// **'Guild wars aren\'t open yet.'**
  String get guildWarClosed;

  /// No description provided for @guildWarOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Guild wars start the week of {date}.'**
  String guildWarOpensOn(String date);

  /// No description provided for @guildWarNeedMembers.
  ///
  /// In en, this message translates to:
  /// **'A guild needs at least {n} members to enter this week\'s war.'**
  String guildWarNeedMembers(int n);

  /// No description provided for @guildWarVs.
  ///
  /// In en, this message translates to:
  /// **'vs {name}'**
  String guildWarVs(String name);

  /// No description provided for @guildWarDayOf.
  ///
  /// In en, this message translates to:
  /// **'Day {d} · {theme}'**
  String guildWarDayOf(int d, String theme);

  /// No description provided for @guildWarVsWild.
  ///
  /// In en, this message translates to:
  /// **'vs {name} · Wild Guild'**
  String guildWarVsWild(String name);

  /// No description provided for @guildWarWildBug.
  ///
  /// In en, this message translates to:
  /// **'Wild {bug}'**
  String guildWarWildBug(String bug);

  /// No description provided for @guildWarCoins.
  ///
  /// In en, this message translates to:
  /// **'{n} coins'**
  String guildWarCoins(int n);

  /// No description provided for @guildWarMembersToday.
  ///
  /// In en, this message translates to:
  /// **'{n} joined today · guild score +{pct}% (+10% each, up to +100%)'**
  String guildWarMembersToday(int n, int pct);

  /// No description provided for @guildWarNeedDays.
  ///
  /// In en, this message translates to:
  /// **'Score on at least {need} of the 6 days to earn the reward. So far: {n} (if you joined after this week started, rewards begin next week)'**
  String guildWarNeedDays(int need, int n);

  /// No description provided for @guildWarCards.
  ///
  /// In en, this message translates to:
  /// **'Tactic cards'**
  String get guildWarCards;

  /// No description provided for @guildWarCardFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get guildWarCardFocus;

  /// No description provided for @guildWarCardDisrupt.
  ///
  /// In en, this message translates to:
  /// **'Disrupt'**
  String get guildWarCardDisrupt;

  /// No description provided for @guildWarCardStakes.
  ///
  /// In en, this message translates to:
  /// **'High Stakes'**
  String get guildWarCardStakes;

  /// No description provided for @guildWarCardFocusDesc.
  ///
  /// In en, this message translates to:
  /// **'Your guild scores {pct}% more that day.'**
  String guildWarCardFocusDesc(int pct);

  /// No description provided for @guildWarCardDisruptDesc.
  ///
  /// In en, this message translates to:
  /// **'Cancels the card the other guild played that day. If they played none, nothing happens.'**
  String get guildWarCardDisruptDesc;

  /// No description provided for @guildWarCardStakesDesc.
  ///
  /// In en, this message translates to:
  /// **'That day is worth {n} more war points, and whichever guild wins the day takes them.'**
  String guildWarCardStakesDesc(int n);

  /// No description provided for @guildWarCardRule.
  ///
  /// In en, this message translates to:
  /// **'The leader or a deputy picks one of days 2–6 before that day starts. One card per day, each kind once a week. The other guild sees it when the day starts.'**
  String get guildWarCardRule;

  /// No description provided for @guildWarCardOn.
  ///
  /// In en, this message translates to:
  /// **'Day {d}'**
  String guildWarCardOn(int d);

  /// No description provided for @guildWarCardFree.
  ///
  /// In en, this message translates to:
  /// **'Not played yet'**
  String get guildWarCardFree;

  /// No description provided for @guildWarCardReplaces.
  ///
  /// In en, this message translates to:
  /// **'Removes {card}'**
  String guildWarCardReplaces(String card);

  /// No description provided for @guildWarCardClear.
  ///
  /// In en, this message translates to:
  /// **'Take this card back'**
  String get guildWarCardClear;

  /// No description provided for @guildWarPlanSaved.
  ///
  /// In en, this message translates to:
  /// **'Plan saved'**
  String get guildWarPlanSaved;

  /// No description provided for @guildWarPlanLate.
  ///
  /// In en, this message translates to:
  /// **'Days that already started can\'t be changed'**
  String get guildWarPlanLate;

  /// No description provided for @guildWarLineup.
  ///
  /// In en, this message translates to:
  /// **'Day 7 lineup'**
  String get guildWarLineup;

  /// No description provided for @guildWarLineupHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder. Members with the same number fight 1:1, and you see the other guild\'s order only in the results. Members who joined after this week started don\'t fight.'**
  String get guildWarLineupHint;

  /// No description provided for @guildWarLineupReset.
  ///
  /// In en, this message translates to:
  /// **'By power'**
  String get guildWarLineupReset;

  /// No description provided for @guildWarDayPoints.
  ///
  /// In en, this message translates to:
  /// **'{n} war pts'**
  String guildWarDayPoints(int n);

  /// No description provided for @guildWarNote.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get guildWarNote;

  /// No description provided for @guildWarNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Tell your guild what to do today. The other guild can\'t see this.'**
  String get guildWarNoteHint;

  /// No description provided for @guildWarNoteWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get guildWarNoteWrite;

  /// No description provided for @guildWarNoteEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get guildWarNoteEdit;

  /// No description provided for @guildWarNoteDay.
  ///
  /// In en, this message translates to:
  /// **'Written on day {d}'**
  String guildWarNoteDay(int d);

  /// No description provided for @guildWarMyToday.
  ///
  /// In en, this message translates to:
  /// **'My points today {n}'**
  String guildWarMyToday(int n);

  /// No description provided for @guildWarWin.
  ///
  /// In en, this message translates to:
  /// **'Victory'**
  String get guildWarWin;

  /// No description provided for @guildWarLose.
  ///
  /// In en, this message translates to:
  /// **'Defeat'**
  String get guildWarLose;

  /// No description provided for @guildWarDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get guildWarDraw;

  /// No description provided for @guildWarPoints.
  ///
  /// In en, this message translates to:
  /// **'War points {a} : {b}'**
  String guildWarPoints(int a, int b);

  /// No description provided for @guildWarClashResult.
  ///
  /// In en, this message translates to:
  /// **'Day 7 duels {a} : {b}'**
  String guildWarClashResult(int a, int b);

  /// No description provided for @guildWarReward.
  ///
  /// In en, this message translates to:
  /// **'{result} reward — {items}'**
  String guildWarReward(String result, String items);

  /// No description provided for @guildWarClaimed.
  ///
  /// In en, this message translates to:
  /// **'Received {items}!'**
  String guildWarClaimed(String items);

  /// No description provided for @duelPickDeployed.
  ///
  /// In en, this message translates to:
  /// **'In slot {n}'**
  String duelPickDeployed(int n);

  /// No description provided for @fairyDexHelp.
  ///
  /// In en, this message translates to:
  /// **'The Fairy Codex records every fairy you have ever obtained. Each of the 8 fairies has two rows to fill:\n• Grade dots — a dot lights up the first time you get that fairy at that grade.\n• Attribute stones — a stone lights up the first time you get that fairy with that bonus stat.\nA fairy is recorded when it hatches from an egg in the nest or when feeding raises its grade, and records stay even if you release the fairy. Fill cells to earn rewards below (fairy dust, accelerators, fossils). It does not give stats.'**
  String get fairyDexHelp;

  /// No description provided for @fairyDexLegendGrades.
  ///
  /// In en, this message translates to:
  /// **'Grade dots (lit = obtained at that grade)'**
  String get fairyDexLegendGrades;

  /// No description provided for @fairyDexLegendSubs.
  ///
  /// In en, this message translates to:
  /// **'Attribute stones (bright = obtained with that bonus stat)'**
  String get fairyDexLegendSubs;

  /// No description provided for @fairyDexRewards.
  ///
  /// In en, this message translates to:
  /// **'Codex rewards · {n}/{max} collected'**
  String fairyDexRewards(int n, int max);

  /// No description provided for @fairyDexClaimed.
  ///
  /// In en, this message translates to:
  /// **'Codex reward received!'**
  String get fairyDexClaimed;

  /// No description provided for @fairyNestPickEgg.
  ///
  /// In en, this message translates to:
  /// **'Pick an egg to place first'**
  String get fairyNestPickEgg;

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'Guidebook'**
  String get guideTitle;

  /// No description provided for @guideIntro.
  ///
  /// In en, this message translates to:
  /// **'Every bug is different even within a species. Tap a topic to see what each term means.'**
  String get guideIntro;

  /// No description provided for @guideElementTitle.
  ///
  /// In en, this message translates to:
  /// **'Elements (Wood·Fire·Earth·Metal·Water)'**
  String get guideElementTitle;

  /// No description provided for @guideElementBody.
  ///
  /// In en, this message translates to:
  /// **'Each bug has one element. In duels, when a bug clashes with an element it restrains, it deals {mult}x damage. The red arrows show who beats whom. Arenas have an element too: bugs matching it gain HP/ATK/DEF and bugs the arena beats lose some (duels: changes every bout; contest: every wave).'**
  String guideElementBody(String mult);

  /// No description provided for @guideElementLine.
  ///
  /// In en, this message translates to:
  /// **'{a} beats {b}'**
  String guideElementLine(String a, String b);

  /// No description provided for @guideSpecialtyTitle.
  ///
  /// In en, this message translates to:
  /// **'Specialty (fighting style)'**
  String get guideSpecialtyTitle;

  /// No description provided for @guideSpecialtyBody.
  ///
  /// In en, this message translates to:
  /// **'Each species has a specialty that decides how it fights in duels.'**
  String get guideSpecialtyBody;

  /// No description provided for @guideSpecialtyStrike.
  ///
  /// In en, this message translates to:
  /// **'Charges in to ram and flip the opponent.'**
  String get guideSpecialtyStrike;

  /// No description provided for @guideSpecialtyGrip.
  ///
  /// In en, this message translates to:
  /// **'Bites and holds on, pushing the opponent out.'**
  String get guideSpecialtyGrip;

  /// No description provided for @guideSpecialtyToss.
  ///
  /// In en, this message translates to:
  /// **'Lifts the opponent and throws it.'**
  String get guideSpecialtyToss;

  /// No description provided for @guideTemperamentTitle.
  ///
  /// In en, this message translates to:
  /// **'Temperament (fighting tendency)'**
  String get guideTemperamentTitle;

  /// No description provided for @guideTemperamentBody.
  ///
  /// In en, this message translates to:
  /// **'Temperament decides how a bug moves in duels and which training slots it can put more points into (slot caps).'**
  String get guideTemperamentBody;

  /// No description provided for @guideTempAggressive.
  ///
  /// In en, this message translates to:
  /// **'Charges often — an attacker.'**
  String get guideTempAggressive;

  /// No description provided for @guideTempCautious.
  ///
  /// In en, this message translates to:
  /// **'Avoids the edge and sidesteps charges.'**
  String get guideTempCautious;

  /// No description provided for @guideTempCunning.
  ///
  /// In en, this message translates to:
  /// **'Circles to the side to hit weak spots.'**
  String get guideTempCunning;

  /// No description provided for @guideTempSteadfast.
  ///
  /// In en, this message translates to:
  /// **'Hard to push — a tank.'**
  String get guideTempSteadfast;

  /// No description provided for @guideTempFickle.
  ///
  /// In en, this message translates to:
  /// **'Mixes all styles.'**
  String get guideTempFickle;

  /// No description provided for @guideTrainCapMods.
  ///
  /// In en, this message translates to:
  /// **'Training slot caps: {mods}'**
  String guideTrainCapMods(String mods);

  /// No description provided for @guideSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Size (weight)'**
  String get guideSizeTitle;

  /// No description provided for @guideSizeBody.
  ///
  /// In en, this message translates to:
  /// **'Size is rolled within the species\' range. Bigger bugs give pet stats ×{min}~×{max}, and in duels they are heavier — harder to push and less likely to fall out of the ring (duel stats don\'t depend on size).'**
  String guideSizeBody(String min, String max);

  /// No description provided for @guidePotentialTitle.
  ///
  /// In en, this message translates to:
  /// **'Potential (1–5 stars)'**
  String get guidePotentialTitle;

  /// No description provided for @guidePotentialBody.
  ///
  /// In en, this message translates to:
  /// **'More stars mean more training points ({perStar} per star). Merge {fodder} bugs of the same species to gain a star.'**
  String guidePotentialBody(int perStar, int fodder);

  /// No description provided for @guideTraitTitle.
  ///
  /// In en, this message translates to:
  /// **'Bloodline traits (breeding only)'**
  String get guideTraitTitle;

  /// No description provided for @guideTraitBody.
  ///
  /// In en, this message translates to:
  /// **'Only bugs born from breeding can have a trait — wild bugs never do. Traits work both as a pet and in duels.'**
  String get guideTraitBody;

  /// No description provided for @guideTraitEffect.
  ///
  /// In en, this message translates to:
  /// **'Attack +{atk} · HP +{hp}'**
  String guideTraitEffect(String atk, String hp);

  /// No description provided for @guideBreedTitle.
  ///
  /// In en, this message translates to:
  /// **'Breeding & inheritance'**
  String get guideBreedTitle;

  /// No description provided for @guideBreedBody.
  ///
  /// In en, this message translates to:
  /// **'Pair a male and female adult of the same species to get an egg. The child inherits the parents\' element ({el}) and temperament ({tm}) with high chance, and a parent\'s trait ({tr}). If both parents share the same element, temperament or trait, the child is guaranteed to get it — so you can build your own line.'**
  String guideBreedBody(String el, String tm, String tr);

  /// No description provided for @guideVariantTitle.
  ///
  /// In en, this message translates to:
  /// **'Variant bugs'**
  String get guideVariantTitle;

  /// No description provided for @guideVariantBody.
  ///
  /// In en, this message translates to:
  /// **'Very rarely a bug with different colors (rainbow / albino) appears. Chance: wild {wild} · breeding {breed} · variant parent {parent} · egg draw {gacha}. As a pet its stats are +{pet}, in duels +{duel}.'**
  String guideVariantBody(
    String wild,
    String breed,
    String parent,
    String gacha,
    String pet,
    String duel,
  );

  /// No description provided for @guideLifeTitle.
  ///
  /// In en, this message translates to:
  /// **'Life stages'**
  String get guideLifeTitle;

  /// No description provided for @guideLifeBody.
  ///
  /// In en, this message translates to:
  /// **'Egg → Larva → Pupa → Adult. Eggs go into the incubator automatically and hatch into larvae. Larvae grow into adults over time. Only adults can be trained, bred and sent to duels. Mantises, grasshoppers and the giant water bug have no pupa — they grow by molting (Egg → Nymph → Molting → Adult).'**
  String get guideLifeBody;

  /// No description provided for @guideDuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Duels'**
  String get guideDuelTitle;

  /// No description provided for @guideDuelBody.
  ///
  /// In en, this message translates to:
  /// **'A bout is a {sec}-second 1:1 physical fight in a round arena. Win by ring-out, flipping, or knockout; when time runs out, remaining HP % decides. A match is 3 bugs, winner stays on. Hitting the side or back deals ×{weak} damage, and critical hits and evasion also apply.'**
  String guideDuelBody(int sec, String weak);

  /// No description provided for @guideTrainTitle.
  ///
  /// In en, this message translates to:
  /// **'Training ground'**
  String get guideTrainTitle;

  /// No description provided for @guideTrainBody.
  ///
  /// In en, this message translates to:
  /// **'Every bug earns training points — {perStar} per potential star · 1 every {levels} train levels · {bt} per breakthrough tier. Spend them on the slots below. Each slot has a cap, and the caps add up to far more than your points, so you can\'t fill everything — what you pick is your strategy. Slot caps differ by temperament, specialty and bloodline trait.'**
  String guideTrainBody(String perStar, String levels, String bt);

  /// No description provided for @bugInfoSizeDetail.
  ///
  /// In en, this message translates to:
  /// **'{mm}mm (range {min}–{max}) · stats ×{mult}'**
  String bugInfoSizeDetail(String mm, String min, String max, String mult);

  /// No description provided for @eventHudShort.
  ///
  /// In en, this message translates to:
  /// **'King\nTrials'**
  String get eventHudShort;

  /// No description provided for @fairyStoneName.
  ///
  /// In en, this message translates to:
  /// **'{stat} stone'**
  String fairyStoneName(String stat);

  /// No description provided for @fairyStoneEffect.
  ///
  /// In en, this message translates to:
  /// **'The hatched fairy\'s bonus stat becomes {stat} with {p}% chance'**
  String fairyStoneEffect(String stat, String p);

  /// No description provided for @fairyRerollStoneEffect.
  ///
  /// In en, this message translates to:
  /// **'The rerolled bonus stat becomes {stat} with {p}% chance'**
  String fairyRerollStoneEffect(String stat, String p);

  /// No description provided for @fairyStoneBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy attribute stone'**
  String get fairyStoneBuyTitle;

  /// No description provided for @fairyStoneBuyAction.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get fairyStoneBuyAction;

  /// No description provided for @fairyEquippedTag.
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get fairyEquippedTag;

  /// No description provided for @fairyMergeEquipped.
  ///
  /// In en, this message translates to:
  /// **'Your companion fairy can\'t be merged'**
  String get fairyMergeEquipped;

  /// No description provided for @fairyAutoMergeDone.
  ///
  /// In en, this message translates to:
  /// **'Merge results'**
  String get fairyAutoMergeDone;

  /// No description provided for @exchangeToDust.
  ///
  /// In en, this message translates to:
  /// **'Fairy dust'**
  String get exchangeToDust;

  /// No description provided for @exchangeHintDust.
  ///
  /// In en, this message translates to:
  /// **'Trade jelly for fairy dust (1 jelly = 1 dust)'**
  String get exchangeHintDust;

  /// No description provided for @exchangeGetDust.
  ///
  /// In en, this message translates to:
  /// **'Get {amount} fairy dust'**
  String exchangeGetDust(String amount);

  /// No description provided for @fairyStatRange.
  ///
  /// In en, this message translates to:
  /// **'({grade} range {lo}~{hi})'**
  String fairyStatRange(String grade, String lo, String hi);

  /// No description provided for @fairyStopCompanion.
  ///
  /// In en, this message translates to:
  /// **'Stop companion'**
  String get fairyStopCompanion;

  /// No description provided for @fairyHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get fairyHelpTitle;

  /// No description provided for @fairyHelpGradeHead.
  ///
  /// In en, this message translates to:
  /// **'Base stat range by grade (Lv.1)'**
  String get fairyHelpGradeHead;

  /// No description provided for @fairyHelpGradeLine.
  ///
  /// In en, this message translates to:
  /// **'{grade}: {lo} ~ {hi} · max Lv.{max}'**
  String fairyHelpGradeLine(String grade, String lo, String hi, String max);

  /// No description provided for @fairyHelpLevel.
  ///
  /// In en, this message translates to:
  /// **'Each level adds +{p} of the value (Lv.1 basis).'**
  String fairyHelpLevel(String p);

  /// No description provided for @fairyHelpSubHead.
  ///
  /// In en, this message translates to:
  /// **'Bonus stat (one per fairy)'**
  String get fairyHelpSubHead;

  /// No description provided for @fairyHelpSub.
  ///
  /// In en, this message translates to:
  /// **'Rolled at hatching from the list below — {p} of the base range × the stat\'s weight. An attribute stone raises the chance of the one you want.'**
  String fairyHelpSub(String p);

  /// No description provided for @fairyHelpSubLine.
  ///
  /// In en, this message translates to:
  /// **'{stat}: {grade} {lo} ~ {hi}'**
  String fairyHelpSubLine(String stat, String grade, String lo, String hi);

  /// No description provided for @fairyHelpMergeHead.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get fairyHelpMergeHead;

  /// No description provided for @fairyHelpMerge.
  ///
  /// In en, this message translates to:
  /// **'{n} fairies of the same kind and grade → 1 of the next grade. Base and bonus stats are rolled again, so you can aim for a better one.'**
  String fairyHelpMerge(String n);

  /// No description provided for @fairyGachaOverflowWarn.
  ///
  /// In en, this message translates to:
  /// **'Your fairy box has {free} free slots — {lost} eggs will turn into fairy dust.'**
  String fairyGachaOverflowWarn(String free, String lost);

  /// No description provided for @fairyOverflowToast.
  ///
  /// In en, this message translates to:
  /// **'Box full — {n} eggs became {dust} fairy dust'**
  String fairyOverflowToast(String n, String dust);

  /// No description provided for @fairyOverflowPop.
  ///
  /// In en, this message translates to:
  /// **'Box full · Fairy dust +{dust}'**
  String fairyOverflowPop(String dust);

  /// No description provided for @fairyMergeInvestedConfirm.
  ///
  /// In en, this message translates to:
  /// **'{n} leveled-up fairies will be used. You get back {dust} fairy dust (part of what you spent). Merge?'**
  String fairyMergeInvestedConfirm(String n, String dust);

  /// No description provided for @fairyMergeRefund.
  ///
  /// In en, this message translates to:
  /// **'{dust} fairy dust returned'**
  String fairyMergeRefund(String dust);

  /// No description provided for @fairyReleaseHint.
  ///
  /// In en, this message translates to:
  /// **'Pick fairies and eggs to release. They turn into fairy dust.\n(Cannot be undone)'**
  String get fairyReleaseHint;

  /// No description provided for @fairyReleasePicked.
  ///
  /// In en, this message translates to:
  /// **'{n} picked'**
  String fairyReleasePicked(String n);

  /// No description provided for @fairyReleaseAllOf.
  ///
  /// In en, this message translates to:
  /// **'All {grade} ({n})'**
  String fairyReleaseAllOf(String grade, String n);

  /// No description provided for @fairyReleaseEquipped.
  ///
  /// In en, this message translates to:
  /// **'Companion, helper and errand fairies can\'t be released'**
  String get fairyReleaseEquipped;

  /// No description provided for @fairyReleaseBulkConfirm.
  ///
  /// In en, this message translates to:
  /// **'Release {n} for {dust} fairy dust?\nThis cannot be undone.'**
  String fairyReleaseBulkConfirm(String n, String dust);

  /// No description provided for @fairyReleaseValuableNote.
  ///
  /// In en, this message translates to:
  /// **'Includes {n} leveled or Legendary+ fairies.'**
  String fairyReleaseValuableNote(String n);

  /// No description provided for @fairyReleaseDone.
  ///
  /// In en, this message translates to:
  /// **'Fairy dust +{dust}'**
  String fairyReleaseDone(String dust);

  /// No description provided for @fairyAutoReleaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-release eggs'**
  String get fairyAutoReleaseTitle;

  /// No description provided for @fairyAutoReleaseOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get fairyAutoReleaseOff;

  /// No description provided for @fairyAutoReleaseUpTo.
  ///
  /// In en, this message translates to:
  /// **'{grade} & below'**
  String fairyAutoReleaseUpTo(String grade);

  /// No description provided for @fairyAutoReleaseHelp.
  ///
  /// In en, this message translates to:
  /// **'New eggs at or below this grade turn into fairy dust instead of entering the box. Eggs bought in the guild shop are kept.'**
  String get fairyAutoReleaseHelp;

  /// No description provided for @fairyAutoReleasePop.
  ///
  /// In en, this message translates to:
  /// **'Egg auto-released · Fairy dust +{dust}'**
  String fairyAutoReleasePop(String dust);

  /// No description provided for @fairyAutoReleaseToast.
  ///
  /// In en, this message translates to:
  /// **'Auto-released {n} eggs for {dust} fairy dust'**
  String fairyAutoReleaseToast(String n, String dust);

  /// No description provided for @exchangeDustLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} left today'**
  String exchangeDustLeft(String n);

  /// No description provided for @exchangeDustCapReached.
  ///
  /// In en, this message translates to:
  /// **'Today\'s limit reached'**
  String get exchangeDustCapReached;

  /// No description provided for @bugLock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get bugLock;

  /// No description provided for @bugLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get bugLocked;

  /// No description provided for @bugUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get bugUnlock;

  /// No description provided for @bugLockedToast.
  ///
  /// In en, this message translates to:
  /// **'Locked — it won\'t be used for merging or disassembly'**
  String get bugLockedToast;

  /// No description provided for @bugUnlockedToast.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get bugUnlockedToast;

  /// No description provided for @disassembleLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked bugs can\'t be disassembled. Unlock it first.'**
  String get disassembleLocked;

  /// No description provided for @trainingSumShort.
  ///
  /// In en, this message translates to:
  /// **'Train Lv.{n}'**
  String trainingSumShort(int n);

  /// No description provided for @reviewAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Bug Champ?'**
  String get reviewAskTitle;

  /// No description provided for @reviewAskBody.
  ///
  /// In en, this message translates to:
  /// **'If you have a moment, a store review would really help a solo developer.\nThank you for playing!'**
  String get reviewAskBody;

  /// No description provided for @reviewAskLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get reviewAskLater;

  /// No description provided for @trainingNoneShort.
  ///
  /// In en, this message translates to:
  /// **'Untrained'**
  String get trainingNoneShort;

  /// No description provided for @guildComingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get guildComingSoonTitle;

  /// No description provided for @guildComingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'We are working on guild missions, a guild boss, a shop and weekly guild wars.'**
  String get guildComingSoonBody;

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Reward alerts'**
  String get notifChannelName;

  /// No description provided for @notifChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Lunch/dinner rewards and full offline-reward alerts'**
  String get notifChannelDesc;

  /// No description provided for @eggOddsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bug egg draw odds'**
  String get eggOddsTitle;

  /// No description provided for @eggOddsGradeHead.
  ///
  /// In en, this message translates to:
  /// **'Grade (each species in the grade is equally likely)'**
  String get eggOddsGradeHead;

  /// No description provided for @eggOddsPotentialHead.
  ///
  /// In en, this message translates to:
  /// **'Potential'**
  String get eggOddsPotentialHead;

  /// No description provided for @eggOddsVariant.
  ///
  /// In en, this message translates to:
  /// **'Variant (rainbow/albino): {p}%'**
  String eggOddsVariant(String p);

  /// No description provided for @eggOddsPity.
  ///
  /// In en, this message translates to:
  /// **'Within {n} draws: grade {grade} or higher guaranteed'**
  String eggOddsPity(String n, String grade);

  /// No description provided for @eggOddsNote.
  ///
  /// In en, this message translates to:
  /// **'Odds are per draw. The pity counter resets only when its grade appears.'**
  String get eggOddsNote;

  /// No description provided for @eggOddsGradeLine.
  ///
  /// In en, this message translates to:
  /// **'{grade} {p}% · each species {each}%'**
  String eggOddsGradeLine(String grade, String p, String each);

  /// No description provided for @variantRainbow.
  ///
  /// In en, this message translates to:
  /// **'Rainbow'**
  String get variantRainbow;

  /// No description provided for @variantAlbino.
  ///
  /// In en, this message translates to:
  /// **'Albino'**
  String get variantAlbino;

  /// No description provided for @jellyShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough jelly'**
  String get jellyShortTitle;

  /// No description provided for @jellyShortBody.
  ///
  /// In en, this message translates to:
  /// **'Get jelly in the shop and continue right away.'**
  String get jellyShortBody;

  /// No description provided for @jellyShortGoShop.
  ///
  /// In en, this message translates to:
  /// **'Go to shop'**
  String get jellyShortGoShop;

  /// No description provided for @pvpRefillLimit.
  ///
  /// In en, this message translates to:
  /// **'You can refill with jelly up to {n} times a day'**
  String pvpRefillLimit(int n);

  /// No description provided for @pvpTicketRefillTitle.
  ///
  /// In en, this message translates to:
  /// **'Refill tickets'**
  String get pvpTicketRefillTitle;

  /// No description provided for @pvpTicketRefillBody.
  ///
  /// In en, this message translates to:
  /// **'Get {n} tickets with jelly. ({left} left today)'**
  String pvpTicketRefillBody(int n, int left);

  /// No description provided for @starterOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Starter package'**
  String get starterOfferTitle;

  /// No description provided for @starterOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Only once per account — the best value in the shop!'**
  String get starterOfferBody;

  /// No description provided for @starterOfferGo.
  ///
  /// In en, this message translates to:
  /// **'See it'**
  String get starterOfferGo;

  /// No description provided for @mailGrantTitle.
  ///
  /// In en, this message translates to:
  /// **'[From the team] {name}'**
  String mailGrantTitle(String name);

  /// No description provided for @mailGrantBody.
  ///
  /// In en, this message translates to:
  /// **'A reward from the team. Tap Claim to receive it.'**
  String get mailGrantBody;

  /// No description provided for @mailReplyTitle.
  ///
  /// In en, this message translates to:
  /// **'[Reply from the team]'**
  String get mailReplyTitle;

  /// No description provided for @jellyActExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get jellyActExpand;

  /// No description provided for @jellyActCharge.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get jellyActCharge;

  /// No description provided for @jellyActExchange.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get jellyActExchange;

  /// No description provided for @jellyActReroll.
  ///
  /// In en, this message translates to:
  /// **'Reroll'**
  String get jellyActReroll;

  /// No description provided for @eventJellyTicketConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly for +{n} entry tickets?\n(Used today: {used}/{max})'**
  String eventJellyTicketConfirm(int jelly, int n, int used, int max);

  /// No description provided for @storageExpandTitle.
  ///
  /// In en, this message translates to:
  /// **'Expand storage'**
  String get storageExpandTitle;

  /// No description provided for @storageExpandConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to add {n} storage slots?'**
  String storageExpandConfirm(int jelly, int n);

  /// No description provided for @fairyBoxExpandTitle.
  ///
  /// In en, this message translates to:
  /// **'Expand fairy box'**
  String get fairyBoxExpandTitle;

  /// No description provided for @fairyBoxExpandConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to add {n} fairy box slots?'**
  String fairyBoxExpandConfirm(int jelly, int n);

  /// No description provided for @fairyBoxExpanded.
  ///
  /// In en, this message translates to:
  /// **'Fairy box expanded!'**
  String get fairyBoxExpanded;

  /// No description provided for @fairyBoxExpandSlots.
  ///
  /// In en, this message translates to:
  /// **'+{n} slots'**
  String fairyBoxExpandSlots(int n);

  /// No description provided for @breedingExpandTitle.
  ///
  /// In en, this message translates to:
  /// **'Expand breeding slots'**
  String get breedingExpandTitle;

  /// No description provided for @incubatorExpandTitle.
  ///
  /// In en, this message translates to:
  /// **'Expand incubator'**
  String get incubatorExpandTitle;

  /// No description provided for @slotExpandConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to add 1 slot?'**
  String slotExpandConfirm(int jelly);

  /// No description provided for @breedingInstantTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish breeding now'**
  String get breedingInstantTitle;

  /// No description provided for @breedingInstantConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to get the egg right now?'**
  String breedingInstantConfirm(int jelly);

  /// No description provided for @incubatorInstantConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to hatch it right now?'**
  String incubatorInstantConfirm(int jelly);

  /// No description provided for @breakthroughInstantTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish breakthrough now'**
  String get breakthroughInstantTitle;

  /// No description provided for @breakthroughInstantConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to finish the breakthrough now?'**
  String breakthroughInstantConfirm(int jelly);

  /// No description provided for @evolveAccelTitle.
  ///
  /// In en, this message translates to:
  /// **'Speed up evolution'**
  String get evolveAccelTitle;

  /// No description provided for @evolveAccelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to evolve to the next stage ({next}) now?'**
  String evolveAccelConfirm(int jelly, String next);

  /// No description provided for @forgeExpandTitle.
  ///
  /// In en, this message translates to:
  /// **'Expand anvil'**
  String get forgeExpandTitle;

  /// No description provided for @forgeExpandConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to add {n} anvil slots?'**
  String forgeExpandConfirm(int jelly, int n);

  /// No description provided for @forgeRerollConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to reroll \'{option}\'?\nGrade and slot stay the same.'**
  String forgeRerollConfirm(int jelly, String option);

  /// No description provided for @forgeUpRushTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish forge upgrade now'**
  String get forgeUpRushTitle;

  /// No description provided for @forgeUpRushConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to finish the {grade} upgrade now?'**
  String forgeUpRushConfirm(int jelly, String grade);

  /// No description provided for @exchangeConfirmGold.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to get {amount} gold?'**
  String exchangeConfirmGold(int jelly, String amount);

  /// No description provided for @exchangeConfirmMaterial.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to get {amount} of each of the 3 materials?'**
  String exchangeConfirmMaterial(int jelly, String amount);

  /// No description provided for @exchangeConfirmDust.
  ///
  /// In en, this message translates to:
  /// **'Spend {jelly} Jelly to get {amount} fairy dust?'**
  String exchangeConfirmDust(int jelly, String amount);

  /// No description provided for @zoneFellBack.
  ///
  /// In en, this message translates to:
  /// **'You fell back to {tier} · {zone}. Defeat the boss again to climb back'**
  String zoneFellBack(String tier, String zone);

  /// No description provided for @abyssFellBack.
  ///
  /// In en, this message translates to:
  /// **'You fell back to Abyss F{floor}. Defeat the floor boss to climb back'**
  String abyssFellBack(int floor);

  /// No description provided for @abyssFellOut.
  ///
  /// In en, this message translates to:
  /// **'You were pushed out of the Abyss. Defeat the Extreme final boss again to re-enter'**
  String get abyssFellOut;

  /// No description provided for @zoneReclaim.
  ///
  /// In en, this message translates to:
  /// **'Reclaim it'**
  String get zoneReclaim;

  /// No description provided for @guildNameFallback.
  ///
  /// In en, this message translates to:
  /// **'Guild'**
  String get guildNameFallback;

  /// No description provided for @guildErrAlreadyInGuild.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in a guild'**
  String get guildErrAlreadyInGuild;

  /// No description provided for @guildErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find that guild. It may have been disbanded'**
  String get guildErrNotFound;

  /// No description provided for @guildErrNotInGuild.
  ///
  /// In en, this message translates to:
  /// **'You\'re not in a guild'**
  String get guildErrNotInGuild;

  /// No description provided for @guildErrRequestNotFound.
  ///
  /// In en, this message translates to:
  /// **'That request has already been handled'**
  String get guildErrRequestNotFound;

  /// No description provided for @guildErrForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that'**
  String get guildErrForbidden;

  /// No description provided for @guildErrStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Guild features are temporarily unavailable. Please try again shortly'**
  String get guildErrStoreUnavailable;

  /// No description provided for @guildEmblemPick.
  ///
  /// In en, this message translates to:
  /// **'Guild emblem'**
  String get guildEmblemPick;

  /// No description provided for @guildEmblemChange.
  ///
  /// In en, this message translates to:
  /// **'Change emblem'**
  String get guildEmblemChange;

  /// No description provided for @guildEmblemChanged.
  ///
  /// In en, this message translates to:
  /// **'Guild emblem changed'**
  String get guildEmblemChanged;

  /// No description provided for @guildErrEmblemInvalid.
  ///
  /// In en, this message translates to:
  /// **'That emblem can\'t be chosen'**
  String get guildErrEmblemInvalid;

  /// No description provided for @guildLeaveCoinsNote.
  ///
  /// In en, this message translates to:
  /// **'Your guild coins are kept and returned when you join another guild. Contribution and the attendance card start over.'**
  String get guildLeaveCoinsNote;

  /// No description provided for @guildKickCoinsNote.
  ///
  /// In en, this message translates to:
  /// **'The member\'s contribution will be lost for good. They keep their guild coins.'**
  String get guildKickCoinsNote;

  /// No description provided for @guildReport.
  ///
  /// In en, this message translates to:
  /// **'Report guild'**
  String get guildReport;

  /// No description provided for @guildReportBody.
  ///
  /// In en, this message translates to:
  /// **'If this guild\'s name or description is inappropriate, let our team know. We\'ll review it and take action.'**
  String get guildReportBody;

  /// No description provided for @guildReported.
  ///
  /// In en, this message translates to:
  /// **'Reported. Our team will take a look'**
  String get guildReported;

  /// No description provided for @guildDeputyCanAccept.
  ///
  /// In en, this message translates to:
  /// **'Deputies can accept requests'**
  String get guildDeputyCanAccept;

  /// No description provided for @guildSwitchOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get guildSwitchOn;

  /// No description provided for @guildSwitchOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get guildSwitchOff;

  /// No description provided for @guildRankRookie.
  ///
  /// In en, this message translates to:
  /// **'Rookie'**
  String get guildRankRookie;

  /// No description provided for @guildRankWorker.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get guildRankWorker;

  /// No description provided for @guildRankElite.
  ///
  /// In en, this message translates to:
  /// **'Elite'**
  String get guildRankElite;

  /// No description provided for @guildRankElder.
  ///
  /// In en, this message translates to:
  /// **'Elder'**
  String get guildRankElder;

  /// No description provided for @guildMyRank.
  ///
  /// In en, this message translates to:
  /// **'My rank {rank} · Contribution {points}'**
  String guildMyRank(String rank, String points);

  /// No description provided for @guildRankNext.
  ///
  /// In en, this message translates to:
  /// **'To {rank}: {left} left'**
  String guildRankNext(String rank, String left);

  /// No description provided for @guildRankMax.
  ///
  /// In en, this message translates to:
  /// **'Top rank reached'**
  String get guildRankMax;

  /// No description provided for @guildPermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Role permissions'**
  String get guildPermsTitle;

  /// No description provided for @guildPermAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept/decline requests'**
  String get guildPermAccept;

  /// No description provided for @guildPermKick.
  ///
  /// In en, this message translates to:
  /// **'Kick'**
  String get guildPermKick;

  /// No description provided for @guildPermSettings.
  ///
  /// In en, this message translates to:
  /// **'Intro · join mode'**
  String get guildPermSettings;

  /// No description provided for @guildPermSkills.
  ///
  /// In en, this message translates to:
  /// **'Assign/reset guild skills'**
  String get guildPermSkills;

  /// No description provided for @guildPermRoles.
  ///
  /// In en, this message translates to:
  /// **'Appoint/transfer roles'**
  String get guildPermRoles;

  /// No description provided for @guildPermDeputyNote.
  ///
  /// In en, this message translates to:
  /// **'Deputies can accept requests only if the leader allows it (now: {state}).'**
  String guildPermDeputyNote(String state);

  /// No description provided for @guildPermRanksNote.
  ///
  /// In en, this message translates to:
  /// **'Member ranks rise automatically with the coins you earn in this guild (contribution), and the leader or a deputy can give a higher one. They are for display only, with no perks or permissions. Leaving the guild resets your contribution.'**
  String get guildPermRanksNote;

  /// No description provided for @guildRecruitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Recruiting guilds'**
  String get guildRecruitingTitle;

  /// No description provided for @guildSearchResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Search results'**
  String get guildSearchResultTitle;

  /// No description provided for @guildRecruitingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No guilds are recruiting right now — why not create your own?'**
  String get guildRecruitingEmpty;

  /// No description provided for @guildAttendTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance card'**
  String get guildAttendTitle;

  /// No description provided for @guildAttendNote.
  ///
  /// In en, this message translates to:
  /// **'Each day you check in fills one box (missed days don\'t reset it). After all {cycle} boxes it starts over from Day 1. Changing guilds starts a new card.'**
  String guildAttendNote(int cycle);

  /// No description provided for @guildAttendDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String guildAttendDay(int day);

  /// No description provided for @guildAttendProgress.
  ///
  /// In en, this message translates to:
  /// **'{n} / {cycle}'**
  String guildAttendProgress(int n, int cycle);

  /// No description provided for @guildAttendDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day: {coins} coins · {exp} guild EXP'**
  String guildAttendDaily(int coins, int exp);

  /// No description provided for @guildAttendBigNote.
  ///
  /// In en, this message translates to:
  /// **'Big reward every 7th day (coins · fossils · fairy dust)'**
  String get guildAttendBigNote;

  /// No description provided for @guildAttendButton.
  ///
  /// In en, this message translates to:
  /// **'Check in today'**
  String get guildAttendButton;

  /// No description provided for @guildAttendDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Checked in today — see you tomorrow'**
  String get guildAttendDoneToday;

  /// No description provided for @guildAttendGot.
  ///
  /// In en, this message translates to:
  /// **'Day {day} checked in!'**
  String guildAttendGot(int day);

  /// No description provided for @guildMemberContribution.
  ///
  /// In en, this message translates to:
  /// **'Contribution {n}'**
  String guildMemberContribution(String n);

  /// No description provided for @guildMemberLevel.
  ///
  /// In en, this message translates to:
  /// **'Character Lv {lv}'**
  String guildMemberLevel(int lv);

  /// No description provided for @guildMemberPets.
  ///
  /// In en, this message translates to:
  /// **'Equipped bugs'**
  String get guildMemberPets;

  /// No description provided for @guildMemberTeam.
  ///
  /// In en, this message translates to:
  /// **'Duel defense team'**
  String get guildMemberTeam;

  /// No description provided for @guildMemberEquip.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get guildMemberEquip;

  /// No description provided for @guildMemberFairy.
  ///
  /// In en, this message translates to:
  /// **'Companion fairy'**
  String get guildMemberFairy;

  /// No description provided for @guildMemberSkills.
  ///
  /// In en, this message translates to:
  /// **'Equipped skills'**
  String get guildMemberSkills;

  /// No description provided for @guildMemberNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get guildMemberNone;

  /// No description provided for @guildMemberNoSave.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this member\'s details'**
  String get guildMemberNoSave;

  /// No description provided for @guildMemberFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load member info'**
  String get guildMemberFailed;

  /// No description provided for @guildMissionOwnerTag.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get guildMissionOwnerTag;

  /// No description provided for @guildMissionTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Members on this mission'**
  String get guildMissionTeamTitle;

  /// No description provided for @guildMissionRewardSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success reward'**
  String get guildMissionRewardSuccess;

  /// No description provided for @guildMissionExpShort.
  ///
  /// In en, this message translates to:
  /// **'Guild EXP {n}'**
  String guildMissionExpShort(int n);

  /// No description provided for @guildMissionEggChance.
  ///
  /// In en, this message translates to:
  /// **'Fairy egg {pct}%'**
  String guildMissionEggChance(String pct);

  /// No description provided for @guildMissionFailRule.
  ///
  /// In en, this message translates to:
  /// **'If it fails: reward × progress × {pct}%'**
  String guildMissionFailRule(int pct);

  /// No description provided for @guildMissionHelperRule.
  ///
  /// In en, this message translates to:
  /// **'Helpers: {pct}% of materials/fossils (by their own zone) + {coins} coins'**
  String guildMissionHelperRule(int pct, int coins);

  /// No description provided for @chatTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chatTabAll;

  /// No description provided for @chatTabGuild.
  ///
  /// In en, this message translates to:
  /// **'Guild'**
  String get chatTabGuild;

  /// No description provided for @trainSlotHp.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get trainSlotHp;

  /// No description provided for @trainSlotPush.
  ///
  /// In en, this message translates to:
  /// **'Push power'**
  String get trainSlotPush;

  /// No description provided for @trainSlotMass.
  ///
  /// In en, this message translates to:
  /// **'Weight class'**
  String get trainSlotMass;

  /// No description provided for @trainSlotTech.
  ///
  /// In en, this message translates to:
  /// **'Specialty skill'**
  String get trainSlotTech;

  /// No description provided for @trainSlotGrit.
  ///
  /// In en, this message translates to:
  /// **'Grit'**
  String get trainSlotGrit;

  /// No description provided for @trainSlotCommand.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get trainSlotCommand;

  /// No description provided for @trainCommandEffect.
  ///
  /// In en, this message translates to:
  /// **'Whole team {stat} {per} per point · this bug\'s aura {total}'**
  String trainCommandEffect(String stat, String per, String total);

  /// No description provided for @trainCommandNoRole.
  ///
  /// In en, this message translates to:
  /// **'This species has no team role — no aura'**
  String get trainCommandNoRole;

  /// No description provided for @duelRoleAttack.
  ///
  /// In en, this message translates to:
  /// **'Attacker'**
  String get duelRoleAttack;

  /// No description provided for @duelRoleDefense.
  ///
  /// In en, this message translates to:
  /// **'Defender'**
  String get duelRoleDefense;

  /// No description provided for @duelRoleHp.
  ///
  /// In en, this message translates to:
  /// **'Vitality'**
  String get duelRoleHp;

  /// No description provided for @duelRoleChip.
  ///
  /// In en, this message translates to:
  /// **'{role} {pct}'**
  String duelRoleChip(String role, String pct);

  /// No description provided for @duelTeamAura.
  ///
  /// In en, this message translates to:
  /// **'Team aura: {list}'**
  String duelTeamAura(String list);

  /// No description provided for @duelCommanderBadge.
  ///
  /// In en, this message translates to:
  /// **'Commander'**
  String get duelCommanderBadge;

  /// No description provided for @duelTeamAuraHelpCommander.
  ///
  /// In en, this message translates to:
  /// **'Each bug\'s Command grows the aura of its own role (all three count). The flag marks the bug with the most Command.'**
  String get duelTeamAuraHelpCommander;

  /// No description provided for @duelTeamAuraTitle.
  ///
  /// In en, this message translates to:
  /// **'Team aura'**
  String get duelTeamAuraTitle;

  /// No description provided for @duelTeamAuraNone.
  ///
  /// In en, this message translates to:
  /// **'Team aura: none'**
  String get duelTeamAuraNone;

  /// No description provided for @duelTeamAuraHelp.
  ///
  /// In en, this message translates to:
  /// **'Each bug you field boosts the whole team.'**
  String get duelTeamAuraHelp;

  /// No description provided for @duelTeamAuraHelpCap.
  ///
  /// In en, this message translates to:
  /// **'Up to +{cap} per stat\nThe Command slot in Training makes it bigger.'**
  String duelTeamAuraHelpCap(String cap);

  /// No description provided for @duelTeamAuraHelpRole.
  ///
  /// In en, this message translates to:
  /// **'Team {stat} ↑'**
  String duelTeamAuraHelpRole(String stat);

  /// No description provided for @trainWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get trainWeight;

  /// No description provided for @trainPtShort.
  ///
  /// In en, this message translates to:
  /// **'Trained {n}'**
  String trainPtShort(String n);

  /// No description provided for @trainPtUsed.
  ///
  /// In en, this message translates to:
  /// **'Points {used} / {budget}'**
  String trainPtUsed(String used, String budget);

  /// No description provided for @trainPtBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus +{n}'**
  String trainPtBonus(String n);

  /// No description provided for @trainPtLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} points left'**
  String trainPtLeft(String n);

  /// No description provided for @trainPtFree.
  ///
  /// In en, this message translates to:
  /// **'{n} paid points unspent — they apply instantly for free'**
  String trainPtFree(String n);

  /// No description provided for @trainPtNext.
  ///
  /// In en, this message translates to:
  /// **'Next point'**
  String get trainPtNext;

  /// No description provided for @trainPtHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How to earn more points'**
  String get trainPtHowTitle;

  /// No description provided for @trainPtHowLevel.
  ///
  /// In en, this message translates to:
  /// **'Reach Lv.{lv} → +1 (every {k} levels)'**
  String trainPtHowLevel(String lv, String k);

  /// No description provided for @trainPtHowLevelCap.
  ///
  /// In en, this message translates to:
  /// **'Reach Lv.{lv} → +1 (level cap — breakthrough first)'**
  String trainPtHowLevelCap(String lv);

  /// No description provided for @trainPtHowBreak.
  ///
  /// In en, this message translates to:
  /// **'Breakthrough {n} → +{pts}'**
  String trainPtHowBreak(String n, String pts);

  /// No description provided for @trainPtHowPotential.
  ///
  /// In en, this message translates to:
  /// **'Potential +1★ → +{pts} (synthesis · breeding)'**
  String trainPtHowPotential(String pts);

  /// No description provided for @igTrainPtHowGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade up one step → +{pts} (grade up)'**
  String igTrainPtHowGrade(String pts);

  /// No description provided for @trainPtNoPoints.
  ///
  /// In en, this message translates to:
  /// **'No points left — raise level, breakthrough or potential'**
  String get trainPtNoPoints;

  /// No description provided for @trainPtMaxed.
  ///
  /// In en, this message translates to:
  /// **'This slot is maxed'**
  String get trainPtMaxed;

  /// No description provided for @trainPtRespecBusy.
  ///
  /// In en, this message translates to:
  /// **'Can\'t add points while a respec is pending'**
  String get trainPtRespecBusy;

  /// No description provided for @trainPtJobNow.
  ///
  /// In en, this message translates to:
  /// **'Training {slot} +{n}'**
  String trainPtJobNow(String slot, String n);

  /// No description provided for @trainPtEffect.
  ///
  /// In en, this message translates to:
  /// **'{per} per point · now {now}'**
  String trainPtEffect(String per, String now);

  /// No description provided for @trainPtPer.
  ///
  /// In en, this message translates to:
  /// **'{per}/pt'**
  String trainPtPer(String per);

  /// No description provided for @trainMassPer.
  ///
  /// In en, this message translates to:
  /// **'weight {w} · speed {s}'**
  String trainMassPer(String w, String s);

  /// No description provided for @trainPushPer.
  ///
  /// In en, this message translates to:
  /// **'push force {p}'**
  String trainPushPer(String p);

  /// No description provided for @trainPresetTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested builds'**
  String get trainPresetTitle;

  /// No description provided for @trainPresetBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get trainPresetBalanced;

  /// No description provided for @trainPresetTank.
  ///
  /// In en, this message translates to:
  /// **'Tank'**
  String get trainPresetTank;

  /// No description provided for @trainPresetHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavyweight'**
  String get trainPresetHeavy;

  /// No description provided for @trainPresetHint.
  ///
  /// In en, this message translates to:
  /// **'Builds that tested strong · ★ suggested for this specialty'**
  String get trainPresetHint;

  /// No description provided for @trainPresetNext.
  ///
  /// In en, this message translates to:
  /// **'Next suggested slot: {slot}'**
  String trainPresetNext(String slot);

  /// No description provided for @trainPresetFill.
  ///
  /// In en, this message translates to:
  /// **'Fill {n} spare points as suggested'**
  String trainPresetFill(String n);

  /// No description provided for @trainPresetRespec.
  ///
  /// In en, this message translates to:
  /// **'Respec to this build'**
  String get trainPresetRespec;

  /// No description provided for @trainPresetFilled.
  ///
  /// In en, this message translates to:
  /// **'Filled with the suggested build'**
  String get trainPresetFilled;

  /// No description provided for @trainPresetApplied.
  ///
  /// In en, this message translates to:
  /// **'Suggested build loaded — tap Apply to confirm'**
  String get trainPresetApplied;

  /// No description provided for @trainPresetNoRoom.
  ///
  /// In en, this message translates to:
  /// **'All suggested slots are full'**
  String get trainPresetNoRoom;

  /// No description provided for @guideTrainPushNote.
  ///
  /// In en, this message translates to:
  /// **'Push power — how hard your bug shoves on contact. It strengthens Strike flips and shoves, Grip bite-and-push, and Toss throws. Unlike Weight class it does not add weight (staying power). Points in the old Speed slot became Push power as-is.'**
  String get guideTrainPushNote;

  /// No description provided for @guideTrainPresetBody.
  ///
  /// In en, this message translates to:
  /// **'The Training Center\'s suggested builds are allocations that tested strong (Balanced · Tank · Heavyweight, ★ = suggested for that bug\'s specialty). Load one at once when respeccing; when adding new points it shows the next suggested slot.'**
  String get guideTrainPresetBody;

  /// No description provided for @trainTechFlip.
  ///
  /// In en, this message translates to:
  /// **'Strike: flip chance {v}'**
  String trainTechFlip(String v);

  /// No description provided for @trainTechBite.
  ///
  /// In en, this message translates to:
  /// **'Grip: bite force {v}'**
  String trainTechBite(String v);

  /// No description provided for @trainTechCooldown.
  ///
  /// In en, this message translates to:
  /// **'Toss: cooldown {v}'**
  String trainTechCooldown(String v);

  /// No description provided for @trainGritDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap counter — mash in a crisis to hold on. Threshold {th} (lower is easier) · {uses}× per bout · wake HP {hp}'**
  String trainGritDesc(String th, String uses, String hp);

  /// No description provided for @trainGritBonusUse.
  ///
  /// In en, this message translates to:
  /// **'+1 use per bout from {n} points'**
  String trainGritBonusUse(String n);

  /// No description provided for @trainBusyNote.
  ///
  /// In en, this message translates to:
  /// **'Bugs training or waiting on a respec can\'t enter duels or the contest'**
  String get trainBusyNote;

  /// No description provided for @trainRespec.
  ///
  /// In en, this message translates to:
  /// **'Respec'**
  String get trainRespec;

  /// No description provided for @trainRespecHint.
  ///
  /// In en, this message translates to:
  /// **'Redistribute your {n} paid points — no materials needed'**
  String trainRespecHint(String n);

  /// No description provided for @trainRespecEditTitle.
  ///
  /// In en, this message translates to:
  /// **'New build — {n} points left'**
  String trainRespecEditTitle(String n);

  /// No description provided for @trainRespecApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get trainRespecApply;

  /// No description provided for @trainRespecAskWait.
  ///
  /// In en, this message translates to:
  /// **'Switch to the new build. It takes {time}, and this bug can\'t battle meanwhile. No materials needed.'**
  String trainRespecAskWait(String time);

  /// No description provided for @trainRespecAskFree.
  ///
  /// In en, this message translates to:
  /// **'Switch to the new build. Your first respec is free with no wait.'**
  String get trainRespecAskFree;

  /// No description provided for @trainRespecFreeBadge.
  ///
  /// In en, this message translates to:
  /// **'First one free · no wait'**
  String get trainRespecFreeBadge;

  /// No description provided for @trainRespecWaitInfo.
  ///
  /// In en, this message translates to:
  /// **'Wait {time}'**
  String trainRespecWaitInfo(String time);

  /// No description provided for @trainRespecWaiting.
  ///
  /// In en, this message translates to:
  /// **'Respec pending · {time}'**
  String trainRespecWaiting(String time);

  /// No description provided for @trainRespecCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel wait'**
  String get trainRespecCancel;

  /// No description provided for @trainRespecCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancelling keeps your current build'**
  String get trainRespecCancelAsk;

  /// No description provided for @trainRespecSame.
  ///
  /// In en, this message translates to:
  /// **'Nothing changed'**
  String get trainRespecSame;

  /// No description provided for @trainRespecDone.
  ///
  /// In en, this message translates to:
  /// **'Build changed'**
  String get trainRespecDone;

  /// No description provided for @trainRespecStarted.
  ///
  /// In en, this message translates to:
  /// **'Respec started'**
  String get trainRespecStarted;

  /// No description provided for @trainRespecInstantTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish respec now'**
  String get trainRespecInstantTitle;

  /// No description provided for @trainRespecPending.
  ///
  /// In en, this message translates to:
  /// **'New build (applies when the wait ends)'**
  String get trainRespecPending;

  /// No description provided for @trainDuelSummary.
  ///
  /// In en, this message translates to:
  /// **'Duel stats (training · level)'**
  String get trainDuelSummary;

  /// No description provided for @trainEditPreview.
  ///
  /// In en, this message translates to:
  /// **'Editing — this is what you\'ll get'**
  String get trainEditPreview;

  /// No description provided for @duelStoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Duel stones'**
  String get duelStoneTitle;

  /// No description provided for @duelStoneElement.
  ///
  /// In en, this message translates to:
  /// **'Element stone'**
  String get duelStoneElement;

  /// No description provided for @duelStoneTemperament.
  ///
  /// In en, this message translates to:
  /// **'Temperament stone'**
  String get duelStoneTemperament;

  /// No description provided for @duelStoneOwned.
  ///
  /// In en, this message translates to:
  /// **'×{n}'**
  String duelStoneOwned(String n);

  /// No description provided for @duelStoneChangeElement.
  ///
  /// In en, this message translates to:
  /// **'Change element'**
  String get duelStoneChangeElement;

  /// No description provided for @duelStoneChangeTemperament.
  ///
  /// In en, this message translates to:
  /// **'Change temperament'**
  String get duelStoneChangeTemperament;

  /// No description provided for @duelStoneWhere.
  ///
  /// In en, this message translates to:
  /// **'Found from: elites (element {elite}%, while idle only with Gatherer\'s Touch on) · repeat boss kills (element {bossEl}% · temperament {bossTm}%) · first clear of every {every} abyss floors (element {abEl} · temperament {abTm}) · Gatherer\'s Touch doubles the chance · or jelly {jEl}/{jTm}'**
  String duelStoneWhere(
    String elite,
    String bossEl,
    String bossTm,
    String every,
    String abEl,
    String abTm,
    String jEl,
    String jTm,
  );

  /// No description provided for @duelStoneElemInfo.
  ///
  /// In en, this message translates to:
  /// **'Strong vs {win}, weak vs {lose} (damage ×{mult})'**
  String duelStoneElemInfo(String win, String lose, String mult);

  /// No description provided for @duelStoneTempCaps.
  ///
  /// In en, this message translates to:
  /// **'Training slot caps {caps}'**
  String duelStoneTempCaps(String caps);

  /// No description provided for @duelStoneCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get duelStoneCurrent;

  /// No description provided for @duelStoneHint.
  ///
  /// In en, this message translates to:
  /// **'Set element or temperament to any value (bloodline trait stays). Changes are inherited by offspring.'**
  String get duelStoneHint;

  /// No description provided for @duelStonePickElement.
  ///
  /// In en, this message translates to:
  /// **'Pick a new element'**
  String get duelStonePickElement;

  /// No description provided for @duelStonePickTemperament.
  ///
  /// In en, this message translates to:
  /// **'Pick a new temperament'**
  String get duelStonePickTemperament;

  /// No description provided for @duelStoneAsk.
  ///
  /// In en, this message translates to:
  /// **'Change {from} → {to}? Uses 1 {stone}.'**
  String duelStoneAsk(String from, String to, String stone);

  /// No description provided for @duelStoneBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy {stone}'**
  String duelStoneBuyTitle(String stone);

  /// No description provided for @duelStoneBuyBody.
  ///
  /// In en, this message translates to:
  /// **'You have no {stone}. Buy one for {n} jelly?'**
  String duelStoneBuyBody(String stone, String n);

  /// No description provided for @duelStoneBuyAction.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get duelStoneBuyAction;

  /// No description provided for @duelStoneDone.
  ///
  /// In en, this message translates to:
  /// **'Changed!'**
  String get duelStoneDone;

  /// No description provided for @duelStonePop.
  ///
  /// In en, this message translates to:
  /// **'{stone} +{n}'**
  String duelStonePop(String stone, String n);

  /// No description provided for @trainPtSummaryLine.
  ///
  /// In en, this message translates to:
  /// **'Training points {used} / {budget}'**
  String trainPtSummaryLine(String used, String budget);

  /// No description provided for @trainGoCenter.
  ///
  /// In en, this message translates to:
  /// **'Train at the center'**
  String get trainGoCenter;

  /// No description provided for @duelClutchHold.
  ///
  /// In en, this message translates to:
  /// **'Hold on!'**
  String get duelClutchHold;

  /// No description provided for @duelClutchWake.
  ///
  /// In en, this message translates to:
  /// **'Get up!'**
  String get duelClutchWake;

  /// No description provided for @duelClutchTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the screen like crazy!'**
  String get duelClutchTapHint;

  /// No description provided for @duelClutchCrisis.
  ///
  /// In en, this message translates to:
  /// **'Crisis!'**
  String get duelClutchCrisis;

  /// No description provided for @duelClutchTutorial.
  ///
  /// In en, this message translates to:
  /// **'Tap rapidly to pass the white line'**
  String get duelClutchTutorial;

  /// No description provided for @duelClutchTapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap to start!'**
  String get duelClutchTapToStart;

  /// No description provided for @duelClutchSuccessMark.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get duelClutchSuccessMark;

  /// No description provided for @duelClutchChance.
  ///
  /// In en, this message translates to:
  /// **'Chance {k}/{n}'**
  String duelClutchChance(int k, int n);

  /// No description provided for @duelClutchSaved.
  ///
  /// In en, this message translates to:
  /// **'Held on!'**
  String get duelClutchSaved;

  /// No description provided for @duelClutchWoke.
  ///
  /// In en, this message translates to:
  /// **'Back up!'**
  String get duelClutchWoke;

  /// No description provided for @duelClutchFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed…'**
  String get duelClutchFailed;

  /// No description provided for @duelClutchLeft.
  ///
  /// In en, this message translates to:
  /// **'Clutch {n}'**
  String duelClutchLeft(int n);

  /// No description provided for @duelClutchPower.
  ///
  /// In en, this message translates to:
  /// **'Tap power ×{p}'**
  String duelClutchPower(String p);

  /// No description provided for @trainGritPower.
  ///
  /// In en, this message translates to:
  /// **'tap power ×{p}'**
  String trainGritPower(String p);

  /// No description provided for @guideTrainGritPower.
  ///
  /// In en, this message translates to:
  /// **'tap power +{p}'**
  String guideTrainGritPower(String p);

  /// No description provided for @guideTrainSlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Slots (per point · base cap)'**
  String get guideTrainSlotsTitle;

  /// No description provided for @guideTrainSlotLine.
  ///
  /// In en, this message translates to:
  /// **'{slot} — {effect} · cap {cap}'**
  String guideTrainSlotLine(String slot, String effect, String cap);

  /// No description provided for @guideTrainGritEffect.
  ///
  /// In en, this message translates to:
  /// **'tap counter threshold −{th} · wake HP +{hp}'**
  String guideTrainGritEffect(String th, String hp);

  /// No description provided for @guideTrainCostBody.
  ///
  /// In en, this message translates to:
  /// **'Materials (chitin, mineral, sap) and training time are paid only the first time you spend a point, rising a little each time. Jelly can skip the wait; a bug in training can\'t enter duels or the contest.'**
  String get guideTrainCostBody;

  /// No description provided for @guideTrainRespecBody.
  ///
  /// In en, this message translates to:
  /// **'Respec — redistribute your paid points. No materials are needed, but you wait {base} min + {per} min per point (up to {max} h) and the bug can\'t fight meanwhile. Jelly can skip the wait.'**
  String guideTrainRespecBody(String base, String per, String max);

  /// No description provided for @guideTrainStoneBody.
  ///
  /// In en, this message translates to:
  /// **'Duel stones — an Element stone sets a bug\'s element and a Temperament stone its temperament to the value you choose (bloodline trait stays; the new value is inherited by offspring). Get them from elites, bosses and the Abyss, or buy with jelly (Element {el} · Temper {tm}).'**
  String guideTrainStoneBody(String el, String tm);

  /// No description provided for @guideDuelPower.
  ///
  /// In en, this message translates to:
  /// **'Combat power reflects real win chances — not just attack, HP and defense but also evasion, crit, recovery, push, weight, technique and grit. Twice the power wins about 67% of the time.'**
  String get guideDuelPower;

  /// No description provided for @guideGearTitle.
  ///
  /// In en, this message translates to:
  /// **'Gear — refining & stars'**
  String get guideGearTitle;

  /// No description provided for @guideGearPolishBody.
  ///
  /// In en, this message translates to:
  /// **'Refining: reroll one option line. The new value is always higher (if the type changes you may keep the old one). Costs {fossil} fossils per grade step or {jelly} jelly; picking a type costs ×{mult}. Each refine on the same line costs ×{floor} more (stops rising at the {floorMax}th). Lines already at max can\'t be refined.'**
  String guideGearPolishBody(
    String fossil,
    String jelly,
    String mult,
    String floor,
    String floorMax,
  );

  /// No description provided for @guideGearStarBody.
  ///
  /// In en, this message translates to:
  /// **'Stars: feed same-slot gear as star material (the anvil button; filtered auto-forge gear counts too). After {need} materials, an upgrade timer ({hours} hours at Amber, shorter for lower grades) raises the star (jelly can skip it). Each star adds +{per} to option effects (except evasion), up to {max}. Swapping to gear of the same grade keeps the stars and saved materials; a different grade starts from zero.'**
  String guideGearStarBody(String need, String hours, String per, String max);

  /// No description provided for @guideGearTranscendBody.
  ///
  /// In en, this message translates to:
  /// **'Forge Transcend: at forge grade {level} (max), transcending removes all equipped and anvil gear and restarts the forge from Grass, but every grade’s option max rises by +{pct} per step (up to {max} steps). Transcending takes time (Jelly finishes it now) and the bonus applies when you claim it. Each transcend makes forge upgrades cost more gold and time. Crit chance ({crit}), evasion ({evade}) and skill cooldown reduction ({cd}) have a combined cap across all gear that does not rise — you just need fewer pieces to reach it.'**
  String guideGearTranscendBody(
    String level,
    String pct,
    String max,
    String crit,
    String evade,
    String cd,
  );

  /// No description provided for @guideHuntTitle.
  ///
  /// In en, this message translates to:
  /// **'Hunting & missions'**
  String get guideHuntTitle;

  /// No description provided for @guideHuntDefenseBody.
  ///
  /// In en, this message translates to:
  /// **'Monster attacks are fixed per zone. Raising Vitality (HP), Toughness (defense) and Recovery directly cuts the damage you take, and the stronger you get in a zone the less it hurts. Stuck on a boss? Upgrade more in that zone and try again.'**
  String get guideHuntDefenseBody;

  /// No description provided for @guideMissionRewardBody.
  ///
  /// In en, this message translates to:
  /// **'Mission rewards equal {minutes} minutes of hunting in your current zone (gold or chitin), so they fit any difficulty. Forge-mission jelly is given up to {times} times a day; after that the mission moves on without jelly.'**
  String guideMissionRewardBody(String minutes, String times);

  /// No description provided for @guideMissionSwapBody.
  ///
  /// In en, this message translates to:
  /// **'If a mission is too hard, tap it to swap to the next one for {jelly} jelly (upgrade missions are free to swap once you have reached Extreme or have few upgrades left).'**
  String guideMissionSwapBody(String jelly);

  /// No description provided for @guideTrainLegacyNote.
  ///
  /// In en, this message translates to:
  /// **'Old part upgrades and training were converted into training points. Every bug now earns points by the same rules (potential, level, breakthrough); bugs above that were adjusted and got one free reset.'**
  String get guideTrainLegacyNote;

  /// No description provided for @guideClutchTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap counter (grit)'**
  String get guideClutchTitle;

  /// No description provided for @guideClutchBody.
  ///
  /// In en, this message translates to:
  /// **'When your bug is about to lose (pushed out of the ring · flipped · HP hits 0), the bout pauses and a gauge appears. Mash the screen for {sec}s — if your score reaches the threshold {th}, you survive: holding on costs {cost} of max HP and pulls you back inside, waking up gets you back on your feet with {hp} HP. {uses}× per bout (+1 from {bonus} Grit). More points in Grit make each tap stronger, lower the threshold and raise wake HP. Opponent bugs counter automatically.'**
  String guideClutchBody(
    String sec,
    String th,
    String cost,
    String hp,
    String uses,
    String bonus,
  );

  /// No description provided for @upgradeBuyMax.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get upgradeBuyMax;

  /// No description provided for @skillGachaConfirm.
  ///
  /// In en, this message translates to:
  /// **'Skill draw ×{times} — this spends {jelly} jelly.'**
  String skillGachaConfirm(String times, String jelly);

  /// No description provided for @skillSweepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Today\'s free sweeps are used up. Sweep for {jelly} jelly?'**
  String skillSweepConfirm(String jelly);

  /// No description provided for @bugGradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get bugGradeLabel;

  /// No description provided for @bugRarityLabel.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get bugRarityLabel;

  /// No description provided for @bugGradeHelp.
  ///
  /// In en, this message translates to:
  /// **'This bug\'s own grade (Common to Legendary). Raise it with essence of the same species. Higher grades mean stronger duel stats and pet bonuses.'**
  String get bugGradeHelp;

  /// No description provided for @bugRarityHelp.
  ///
  /// In en, this message translates to:
  /// **'How rare this bug is. It is rolled for each bug, so the same species can be anything from Common to Legendary. Rarer bugs take longer to hatch and pair, but give stronger pet effects, bigger passives, better duel stats and more nutrients and essence when extracted.\n\nRarity is shown as a gem (◆) color and bug grade as a name tag — same names, different things.'**
  String get bugRarityHelp;

  /// No description provided for @igSpeciesRarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity {grade}'**
  String igSpeciesRarity(String grade);

  /// No description provided for @eggPickRarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get eggPickRarity;

  /// No description provided for @igGradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get igGradeLabel;

  /// No description provided for @igDexMaxGrade.
  ///
  /// In en, this message translates to:
  /// **'Best grade'**
  String get igDexMaxGrade;

  /// No description provided for @igQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Stat quality'**
  String get igQualityTitle;

  /// No description provided for @igQualityAvg.
  ///
  /// In en, this message translates to:
  /// **'Avg {pct}%'**
  String igQualityAvg(String pct);

  /// No description provided for @igQualityHint.
  ///
  /// In en, this message translates to:
  /// **'Set from the egg · each grade-up rerolls every stat and keeps the better value'**
  String get igQualityHint;

  /// No description provided for @igStatHp.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get igStatHp;

  /// No description provided for @igStatAtk.
  ///
  /// In en, this message translates to:
  /// **'ATK'**
  String get igStatAtk;

  /// No description provided for @igStatDef.
  ///
  /// In en, this message translates to:
  /// **'DEF'**
  String get igStatDef;

  /// No description provided for @igStatSpd.
  ///
  /// In en, this message translates to:
  /// **'SPD'**
  String get igStatSpd;

  /// No description provided for @igStatSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get igStatSize;

  /// No description provided for @igStatCrit.
  ///
  /// In en, this message translates to:
  /// **'Crit'**
  String get igStatCrit;

  /// No description provided for @igStatEvade.
  ///
  /// In en, this message translates to:
  /// **'Evade'**
  String get igStatEvade;

  /// No description provided for @igStatRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get igStatRecovery;

  /// No description provided for @igStatPush.
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get igStatPush;

  /// No description provided for @igToEssence.
  ///
  /// In en, this message translates to:
  /// **'Turn into essence'**
  String get igToEssence;

  /// No description provided for @igToEssenceEgg.
  ///
  /// In en, this message translates to:
  /// **'Hatch the egg first to turn it into essence'**
  String get igToEssenceEgg;

  /// No description provided for @igToEssencePinned.
  ///
  /// In en, this message translates to:
  /// **'Equipped, hatching, training or locked bugs can\'t be converted'**
  String get igToEssencePinned;

  /// No description provided for @igToEssenceConfirm.
  ///
  /// In en, this message translates to:
  /// **'You get {n} {name} essence. This bug will be gone.'**
  String igToEssenceConfirm(String n, String name);

  /// No description provided for @igToEssencePotionWarn.
  ///
  /// In en, this message translates to:
  /// **'Stats raised with potions will be lost'**
  String get igToEssencePotionWarn;

  /// No description provided for @igEssenceGot.
  ///
  /// In en, this message translates to:
  /// **'{name} essence +{n}'**
  String igEssenceGot(String name, String n);

  /// No description provided for @igGradeUp.
  ///
  /// In en, this message translates to:
  /// **'Grade up'**
  String get igGradeUp;

  /// No description provided for @igGradeUpDesc.
  ///
  /// In en, this message translates to:
  /// **'{name} essence {have} / {need}'**
  String igGradeUpDesc(String name, String have, String need);

  /// No description provided for @igGradeUpMax.
  ///
  /// In en, this message translates to:
  /// **'Already at the top grade'**
  String get igGradeUpMax;

  /// No description provided for @igGradeUpEgg.
  ///
  /// In en, this message translates to:
  /// **'Hatch the egg first to grade it up'**
  String get igGradeUpEgg;

  /// No description provided for @igPotionUse.
  ///
  /// In en, this message translates to:
  /// **'Growth potions {n} (own {have})'**
  String igPotionUse(String n, String have);

  /// No description provided for @igPotionHint.
  ///
  /// In en, this message translates to:
  /// **'Each potion adds +{step} to every stat after the grade up (up to 100). Potion gains stay all the way to Legendary.'**
  String igPotionHint(String step);

  /// No description provided for @igGradeUpDone.
  ///
  /// In en, this message translates to:
  /// **'Now {grade}!'**
  String igGradeUpDone(String grade);

  /// No description provided for @igGradeUpImproved.
  ///
  /// In en, this message translates to:
  /// **'{n} stats improved'**
  String igGradeUpImproved(String n);

  /// No description provided for @igNoEssence.
  ///
  /// In en, this message translates to:
  /// **'Not enough essence'**
  String get igNoEssence;

  /// No description provided for @igGradeFailed.
  ///
  /// In en, this message translates to:
  /// **'Can\'t do that right now — please try again shortly'**
  String get igGradeFailed;

  /// No description provided for @igVaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrient & essence bags'**
  String get igVaultTitle;

  /// No description provided for @igVaultButton.
  ///
  /// In en, this message translates to:
  /// **'Essence'**
  String get igVaultButton;

  /// No description provided for @igVaultEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty for now. Extract bugs to collect nutrients and essence here.'**
  String get igVaultEmpty;

  /// No description provided for @igVaultHint.
  ///
  /// In en, this message translates to:
  /// **'Nutrients raise rarity, essence raises grade (same species only)'**
  String get igVaultHint;

  /// No description provided for @igPotionOwned.
  ///
  /// In en, this message translates to:
  /// **'Growth potions: {n}'**
  String igPotionOwned(String n);

  /// No description provided for @igBulkEssence.
  ///
  /// In en, this message translates to:
  /// **'To essence'**
  String get igBulkEssence;

  /// No description provided for @igBulkDone.
  ///
  /// In en, this message translates to:
  /// **'Turned {n} bugs into essence'**
  String igBulkDone(String n);

  /// No description provided for @igBulkSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped {eggs} eggs · {pinned} protected'**
  String igBulkSkipped(String eggs, String pinned);

  /// No description provided for @igBulkNone.
  ///
  /// In en, this message translates to:
  /// **'No bugs to convert'**
  String get igBulkNone;

  /// No description provided for @igPotionShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Growth potion'**
  String get igPotionShopTitle;

  /// No description provided for @igPotionBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy {n}'**
  String igPotionBuy(String n);

  /// No description provided for @igPotionBuyConfirm.
  ///
  /// In en, this message translates to:
  /// **'{n} growth potions — this spends {jelly} jelly.'**
  String igPotionBuyConfirm(String n, String jelly);

  /// No description provided for @igPotionBought.
  ///
  /// In en, this message translates to:
  /// **'Growth potion +{n}'**
  String igPotionBought(String n);

  /// No description provided for @igPotionDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s purchase limit reached — buy again tomorrow'**
  String get igPotionDailyLimit;

  /// No description provided for @gachaPityLeftGrade.
  ///
  /// In en, this message translates to:
  /// **'Within {n} draws: grade {grade} or better guaranteed'**
  String gachaPityLeftGrade(int n, String grade);

  /// No description provided for @gachaDescGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade {grade} or better guaranteed · Uncommon+ rarity · 10× variant chance'**
  String gachaDescGrade(String grade);

  /// No description provided for @eggOddsIndividualHead.
  ///
  /// In en, this message translates to:
  /// **'Individual grade'**
  String get eggOddsIndividualHead;

  /// No description provided for @eggOddsSpeciesHead.
  ///
  /// In en, this message translates to:
  /// **'Rarity (every species is equally likely)'**
  String get eggOddsSpeciesHead;

  /// No description provided for @igFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose rarity to keep'**
  String get igFilterTitle;

  /// No description provided for @igFilterSnack.
  ///
  /// In en, this message translates to:
  /// **'Bugs below {grade} rarity are released for materials'**
  String igFilterSnack(String grade);

  /// No description provided for @igAutoFilterRarity.
  ///
  /// In en, this message translates to:
  /// **'Target rarity'**
  String get igAutoFilterRarity;

  /// No description provided for @igAutoFilterGrade.
  ///
  /// In en, this message translates to:
  /// **'Individual grade {grade} or lower'**
  String igAutoFilterGrade(String grade);

  /// No description provided for @igBulkConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn {n} bugs into essence. They will be gone.'**
  String igBulkConfirm(String n);

  /// No description provided for @igBulkConfirmTotal.
  ///
  /// In en, this message translates to:
  /// **'Essence gained: {n}'**
  String igBulkConfirmTotal(String n);

  /// No description provided for @igBulkPotionWarn.
  ///
  /// In en, this message translates to:
  /// **'Includes {n} potion-raised bugs — their raised stats will be lost'**
  String igBulkPotionWarn(String n);

  /// No description provided for @igBulkDoneGain.
  ///
  /// In en, this message translates to:
  /// **'Turned {n} bugs into essence · +{e} essence'**
  String igBulkDoneGain(String n, String e);

  /// No description provided for @igPotionShopDescBase.
  ///
  /// In en, this message translates to:
  /// **'Add them when grading up: +3 to every stat per potion.'**
  String get igPotionShopDescBase;

  /// No description provided for @igPotionLeftToday.
  ///
  /// In en, this message translates to:
  /// **'{n} more available today'**
  String igPotionLeftToday(String n);

  /// No description provided for @boardFewPartial.
  ///
  /// In en, this message translates to:
  /// **'This league has {n} players this week — at {full}, promotion and full rewards open'**
  String boardFewPartial(int n, int full);

  /// No description provided for @boardFewNoReward.
  ///
  /// In en, this message translates to:
  /// **'This league has {n} players this week — with fewer than {min}, there are no rank rewards'**
  String boardFewNoReward(int n, int min);

  /// No description provided for @boardFewMerge.
  ///
  /// In en, this message translates to:
  /// **'This league has {n} players this week — with fewer than {min}, there are no rank rewards and it merges into the league below at settlement'**
  String boardFewMerge(int n, int min);

  /// No description provided for @leagueRewardsNone.
  ///
  /// In en, this message translates to:
  /// **'No rank rewards are available with the current number of players'**
  String get leagueRewardsNone;

  /// No description provided for @leagueMyMerge.
  ///
  /// In en, this message translates to:
  /// **'▼ Too few players — merging into {league} League at settlement'**
  String leagueMyMerge(String league);

  /// No description provided for @guideDuelLeague.
  ///
  /// In en, this message translates to:
  /// **'Each week you compete with your own league for stars (earned by winning, never lost). If {min}+ players battled that week, the top {up}% promote and the bottom {down}% demote; with fewer than {min}, nobody promotes. Rank jelly starts at {reward}+ players and goes to the top half of players, reduced in proportion until there are {full}. Leagues with fewer than {reward} players merge into the league below at settlement, and skipping a week drops you one league.'**
  String guideDuelLeague(int min, int up, int down, int reward, int full);

  /// No description provided for @igEssenceWarnTitle.
  ///
  /// In en, this message translates to:
  /// **'This bug is precious — converting loses:'**
  String get igEssenceWarnTitle;

  /// No description provided for @igEssenceWarnVariant.
  ///
  /// In en, this message translates to:
  /// **'Variant colors (very rare)'**
  String get igEssenceWarnVariant;

  /// No description provided for @igEssenceWarnLevel.
  ///
  /// In en, this message translates to:
  /// **'Training Lv{level}'**
  String igEssenceWarnLevel(String level);

  /// No description provided for @igEssenceWarnBreak.
  ///
  /// In en, this message translates to:
  /// **'Breakthrough tier {tier}'**
  String igEssenceWarnBreak(String tier);

  /// No description provided for @igEssenceWarnEnhance.
  ///
  /// In en, this message translates to:
  /// **'Part upgrades'**
  String get igEssenceWarnEnhance;

  /// No description provided for @igEssenceVariantAgain.
  ///
  /// In en, this message translates to:
  /// **'Really convert the variant {name} into essence?\nVariants can\'t be recovered.'**
  String igEssenceVariantAgain(String name);

  /// No description provided for @igNeedMoreEssence.
  ///
  /// In en, this message translates to:
  /// **'{n} more essence needed'**
  String igNeedMoreEssence(String n);

  /// No description provided for @igRarityBadge.
  ///
  /// In en, this message translates to:
  /// **'Rarity {grade}'**
  String igRarityBadge(String grade);

  /// No description provided for @disassembleEssenceHint.
  ///
  /// In en, this message translates to:
  /// **'Convert to {name} essence instead (×{n}) — used to raise the grade of the same species.'**
  String disassembleEssenceHint(String name, String n);

  /// No description provided for @forgeTranscendNotRunning.
  ///
  /// In en, this message translates to:
  /// **'No transcendence in progress — already claimed'**
  String get forgeTranscendNotRunning;

  /// No description provided for @forgeTranscendNotReady.
  ///
  /// In en, this message translates to:
  /// **'Transcendence isn\'t finished yet'**
  String get forgeTranscendNotReady;

  /// No description provided for @guidePotentialTitleGrade.
  ///
  /// In en, this message translates to:
  /// **'Individual grade (Common–Legendary)'**
  String get guidePotentialTitleGrade;

  /// No description provided for @guidePotentialBodyGrade.
  ///
  /// In en, this message translates to:
  /// **'Higher grades mean better stats and more training points ({perGrade} per grade). Extract bugs of the same species for essence, then use Raise grade to climb one step at a time. Each raise rerolls stat quality and keeps the better value.'**
  String guidePotentialBodyGrade(int perGrade);

  /// No description provided for @guideTrainBodyGrade.
  ///
  /// In en, this message translates to:
  /// **'Every bug earns training points — {perGrade} per individual grade · 1 every {levels} train levels · {bt} per breakthrough tier. Spend them on the slots below. Each slot has a cap, and the caps add up to far more than your points, so you can\'t fill everything — what you pick is your strategy. Slot caps differ by temperament, specialty and bloodline trait.'**
  String guideTrainBodyGrade(String perGrade, String levels, String bt);

  /// No description provided for @guideTrainLegacyNoteGrade.
  ///
  /// In en, this message translates to:
  /// **'Old part upgrades and training were converted into training points. Every bug now earns points by the same rules (grade, level, breakthrough); bugs above that were adjusted and got one free reset.'**
  String get guideTrainLegacyNoteGrade;

  /// No description provided for @eventFlyerRule1Grade.
  ///
  /// In en, this message translates to:
  /// **'Your bug fights **as raised** — grade, stat quality, train levels, breakthroughs and training points all count (same stats as Duels)'**
  String get eventFlyerRule1Grade;

  /// No description provided for @eventNormalizeBodyGrade.
  ///
  /// In en, this message translates to:
  /// **'Fights with the same stats as Duels — grade, stat quality, train levels, breakthroughs, training points and traits all count. Losing by ring-out or flip costs {pct}% HP and you retry the same wave. When HP runs out, the run ends.'**
  String eventNormalizeBodyGrade(int pct);

  /// No description provided for @bugLockedToastGrade.
  ///
  /// In en, this message translates to:
  /// **'Locked — it won\'t be used for feeding, extracting or dismantling'**
  String get bugLockedToastGrade;

  /// No description provided for @trainPtNoPointsGrade.
  ///
  /// In en, this message translates to:
  /// **'No points left — raise level, breakthrough or grade'**
  String get trainPtNoPointsGrade;

  /// No description provided for @guildWarBreedHintGrade.
  ///
  /// In en, this message translates to:
  /// **'Finish breeding, hatch eggs and raise grades. Longer tasks score more, and rushing with jelly counts the same.'**
  String get guildWarBreedHintGrade;

  /// No description provided for @whatsNew20Grade.
  ///
  /// In en, this message translates to:
  /// **'Every bug now has a grade (Common–Legendary). Turn same-species bugs into essence to grade up'**
  String get whatsNew20Grade;

  /// No description provided for @whatsNew20Potion.
  ///
  /// In en, this message translates to:
  /// **'Growth potions: add them when grading up for +3 to every stat each'**
  String get whatsNew20Potion;

  /// No description provided for @whatsNew20Pet.
  ///
  /// In en, this message translates to:
  /// **'Pet bonuses now follow the bug\'s grade — low-grade pets got weaker. Grade them up with essence to recover'**
  String get whatsNew20Pet;

  /// No description provided for @whatsNew20Gacha.
  ///
  /// In en, this message translates to:
  /// **'Egg draw: Epic+ within 10, Legendary within 50'**
  String get whatsNew20Gacha;

  /// No description provided for @whatsNew20Transcend.
  ///
  /// In en, this message translates to:
  /// **'Forge Transcend now takes time (finish with jelly), and forge grade-ups cost more after each step'**
  String get whatsNew20Transcend;

  /// No description provided for @whatsNew20StarCarry.
  ///
  /// In en, this message translates to:
  /// **'Swapping to gear of the same grade keeps its stars'**
  String get whatsNew20StarCarry;

  /// No description provided for @whatsNew20Power.
  ///
  /// In en, this message translates to:
  /// **'See each bug\'s duel power in the collection'**
  String get whatsNew20Power;

  /// No description provided for @whatsNew20League.
  ///
  /// In en, this message translates to:
  /// **'League board shows this week\'s rewards and promotion zones for the number of players'**
  String get whatsNew20League;

  /// No description provided for @whatsNew20Nymph.
  ///
  /// In en, this message translates to:
  /// **'Mantises, grasshoppers and giant water bugs grow as nymphs and molt — no pupa'**
  String get whatsNew20Nymph;

  /// No description provided for @hiddenStatValue.
  ///
  /// In en, this message translates to:
  /// **'??'**
  String get hiddenStatValue;

  /// No description provided for @eggStatsHidden.
  ///
  /// In en, this message translates to:
  /// **'Revealed when it hatches'**
  String get eggStatsHidden;

  /// No description provided for @eggSizeHidden.
  ///
  /// In en, this message translates to:
  /// **'??mm (range {min}–{max})'**
  String eggSizeHidden(String min, String max);

  /// No description provided for @eggToIncubator.
  ///
  /// In en, this message translates to:
  /// **'Put in incubator · {time}'**
  String eggToIncubator(String time);

  /// No description provided for @eggIncubatorFullExpand.
  ///
  /// In en, this message translates to:
  /// **'Incubator full · +1 slot ({n} jelly)'**
  String eggIncubatorFullExpand(String n);

  /// No description provided for @eggIncubatorFullWait.
  ///
  /// In en, this message translates to:
  /// **'Incubator full · next egg done in {time}'**
  String eggIncubatorFullWait(String time);

  /// No description provided for @rarityFilterButton.
  ///
  /// In en, this message translates to:
  /// **'Rarity filter'**
  String get rarityFilterButton;

  /// No description provided for @rarityFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All bugs'**
  String get rarityFilterAll;

  /// No description provided for @rarityFilterAtLeast.
  ///
  /// In en, this message translates to:
  /// **'{grade}+ rarity'**
  String rarityFilterAtLeast(String grade);

  /// No description provided for @rarityFilterOnly.
  ///
  /// In en, this message translates to:
  /// **'{grade} bugs only'**
  String rarityFilterOnly(String grade);

  /// No description provided for @rarityFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Filters by each bug\'s rarity — not by its grade. Bugs you already own are not affected.'**
  String get rarityFilterHint;

  /// No description provided for @storageViewButton.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get storageViewButton;

  /// No description provided for @storageViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter storage view'**
  String get storageViewTitle;

  /// No description provided for @storageViewHint.
  ///
  /// In en, this message translates to:
  /// **'Only changes what\'s shown — your bugs are untouched'**
  String get storageViewHint;

  /// No description provided for @storageViewAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get storageViewAll;

  /// No description provided for @storageViewStage.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get storageViewStage;

  /// No description provided for @storageViewStageEgg.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get storageViewStageEgg;

  /// No description provided for @storageViewStageAdult.
  ///
  /// In en, this message translates to:
  /// **'Adults'**
  String get storageViewStageAdult;

  /// No description provided for @storageViewStageOther.
  ///
  /// In en, this message translates to:
  /// **'Larvae & pupae'**
  String get storageViewStageOther;

  /// No description provided for @storageViewGrade.
  ///
  /// In en, this message translates to:
  /// **'Individual grade'**
  String get storageViewGrade;

  /// No description provided for @storageViewGradeAtLeast.
  ///
  /// In en, this message translates to:
  /// **'{grade}+'**
  String storageViewGradeAtLeast(String grade);

  /// No description provided for @storageViewSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get storageViewSpecies;

  /// No description provided for @storageViewReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get storageViewReset;

  /// No description provided for @storageViewCount.
  ///
  /// In en, this message translates to:
  /// **'{shown}/{total} bugs'**
  String storageViewCount(String shown, String total);

  /// No description provided for @storageViewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bugs match.\nTry changing the view filter.'**
  String get storageViewEmpty;

  /// No description provided for @passiveCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Pet passive'**
  String get passiveCardTitle;

  /// No description provided for @passiveCardHint.
  ///
  /// In en, this message translates to:
  /// **'Grows with this bug\'s grade and rarity.'**
  String get passiveCardHint;

  /// No description provided for @passiveNone.
  ///
  /// In en, this message translates to:
  /// **'No passive'**
  String get passiveNone;

  /// No description provided for @passiveReroll.
  ///
  /// In en, this message translates to:
  /// **'Reroll passive'**
  String get passiveReroll;

  /// No description provided for @passiveRerollDesc.
  ///
  /// In en, this message translates to:
  /// **'Rerolls the passive stat value. Which stat it boosts stays the same.\nThe cost is used whether you keep the new value or not.'**
  String get passiveRerollDesc;

  /// No description provided for @passiveRerollCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current: {value}'**
  String passiveRerollCurrent(String value);

  /// No description provided for @passiveRerollEssence.
  ///
  /// In en, this message translates to:
  /// **'Essence {n}'**
  String passiveRerollEssence(String n);

  /// No description provided for @passiveRerollEssenceHave.
  ///
  /// In en, this message translates to:
  /// **'{name} essence owned: {have}'**
  String passiveRerollEssenceHave(String name, String have);

  /// No description provided for @passiveRerollJellyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reroll the passive stat value with jelly?\nThe jelly is used even if you keep the current value.'**
  String get passiveRerollJellyConfirm;

  /// No description provided for @passiveRerollJellyAction.
  ///
  /// In en, this message translates to:
  /// **'Reroll'**
  String get passiveRerollJellyAction;

  /// No description provided for @passiveRerollPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a value'**
  String get passiveRerollPickTitle;

  /// No description provided for @passiveRerollNow.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get passiveRerollNow;

  /// No description provided for @passiveRerollNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get passiveRerollNew;

  /// No description provided for @passiveRerollTakeNew.
  ///
  /// In en, this message translates to:
  /// **'Take new'**
  String get passiveRerollTakeNew;

  /// No description provided for @passiveRerollKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep current'**
  String get passiveRerollKeep;

  /// No description provided for @passiveRerollPaid.
  ///
  /// In en, this message translates to:
  /// **'The cost has already been used.'**
  String get passiveRerollPaid;

  /// No description provided for @passiveRerollNoEssence.
  ///
  /// In en, this message translates to:
  /// **'Not enough essence'**
  String get passiveRerollNoEssence;

  /// No description provided for @passiveRerollEgg.
  ///
  /// In en, this message translates to:
  /// **'Hatch it first to reroll'**
  String get passiveRerollEgg;

  /// No description provided for @dexPassiveV2.
  ///
  /// In en, this message translates to:
  /// **'Pet passives differ per bug (they grow with the bug\'s grade and rarity)'**
  String get dexPassiveV2;

  /// No description provided for @dexPassiveLegacy.
  ///
  /// In en, this message translates to:
  /// **'Bugs from before the update: {kind}'**
  String dexPassiveLegacy(String kind);

  /// No description provided for @storageViewPassive.
  ///
  /// In en, this message translates to:
  /// **'Passive type'**
  String get storageViewPassive;

  /// No description provided for @storageViewRole.
  ///
  /// In en, this message translates to:
  /// **'Duel role'**
  String get storageViewRole;

  /// No description provided for @duelTeamAuraMaxed.
  ///
  /// In en, this message translates to:
  /// **' (max)'**
  String get duelTeamAuraMaxed;

  /// No description provided for @igGradeUpPassive.
  ///
  /// In en, this message translates to:
  /// **'Pet passive {kind} {from} → {to}'**
  String igGradeUpPassive(String kind, String from, String to);

  /// No description provided for @guidePassiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Pet passive'**
  String get guidePassiveTitle;

  /// No description provided for @guidePassiveBody.
  ///
  /// In en, this message translates to:
  /// **'Only bugs equipped as pets raise one hunting stat (the same type from several pets adds up). The type differs per bug.\nSize = individual grade ({grade}) × rarity ({rarity}) × innate strength ({roll}–100%). It grows as you grade up; the exact value shows after hatching.'**
  String guidePassiveBody(String grade, String rarity, String roll);

  /// No description provided for @guidePassiveReroll.
  ///
  /// In en, this message translates to:
  /// **'Reroll: spend {essence} essence of that species or {jelly} jelly to reroll the size, then keep the new or current value. The type never changes.'**
  String guidePassiveReroll(String essence, String jelly);

  /// No description provided for @guideAuraTitle.
  ///
  /// In en, this message translates to:
  /// **'Team roles & Command'**
  String get guideAuraTitle;

  /// No description provided for @guideAuraBody.
  ///
  /// In en, this message translates to:
  /// **'Each species has a duel role (Attacker, Defender, Vitality). Every bug in a 3-bug duel boosts its role stat for the whole team (not in contests).'**
  String get guideAuraBody;

  /// No description provided for @guideAuraSize.
  ///
  /// In en, this message translates to:
  /// **'Per bug = grade base {base} + {perPoint} per point in the \'Command\' training slot. The team total caps at {cap} per stat — stacking one role hits the cap, so mix roles.'**
  String guideAuraSize(String base, String perPoint, String cap);

  /// No description provided for @whatsNew21Grade.
  ///
  /// In en, this message translates to:
  /// **'Wild and bred eggs are all Common now. Grade them up with essence (cost lowered to 4/4/5/6)'**
  String get whatsNew21Grade;

  /// No description provided for @whatsNew21Passive.
  ///
  /// In en, this message translates to:
  /// **'Pet passives now grow with grade and rarity — most older bugs dropped, so each gets 5 free rerolls'**
  String get whatsNew21Passive;

  /// No description provided for @whatsNew21Egg.
  ///
  /// In en, this message translates to:
  /// **'Eggs can\'t be pets (equipped eggs were swapped for other bugs) · egg stats are revealed on hatching'**
  String get whatsNew21Egg;

  /// No description provided for @whatsNew21Aura.
  ///
  /// In en, this message translates to:
  /// **'New duel team role auras and a \'Command\' training slot — every bug gets one free respec (no wait)'**
  String get whatsNew21Aura;

  /// No description provided for @whatsNew21Train.
  ///
  /// In en, this message translates to:
  /// **'Training level-up costs went up (more at higher levels)'**
  String get whatsNew21Train;

  /// No description provided for @whatsNew21Duel.
  ///
  /// In en, this message translates to:
  /// **'Strike specialty reworked and per-species duel scaling rebalanced'**
  String get whatsNew21Duel;

  /// No description provided for @whatsNew21Gear.
  ///
  /// In en, this message translates to:
  /// **'Gear \'Skill cooldown\' option · star materials carry over · attribute stones for fairy rerolls'**
  String get whatsNew21Gear;

  /// No description provided for @whatsNew21Buff.
  ///
  /// In en, this message translates to:
  /// **'Buffs now apply while the app is closed · Gatherer\'s Touch also doubles rare drops (attribute stones, duel stones, growth potions) · free activation takes 1 minute (instant with jelly or the Endless Buff Pass)'**
  String get whatsNew21Buff;

  /// No description provided for @whatsNew21Stats.
  ///
  /// In en, this message translates to:
  /// **'Gold, XP and crit damage bonuses now multiply instead of add, so they hit harder · gear and fairy crit damage now shows 1/10 the number (same or stronger effect) · home power now includes skills, fairies, dex, evasion and regen'**
  String get whatsNew21Stats;

  /// No description provided for @whatsNew21Badge.
  ///
  /// In en, this message translates to:
  /// **'Contest badges are now gold, silver, bronze, finalist and participant'**
  String get whatsNew21Badge;

  /// No description provided for @passiveRerollFree.
  ///
  /// In en, this message translates to:
  /// **'Free reroll ({n} left)'**
  String passiveRerollFree(String n);

  /// No description provided for @passiveRerollFreeHint.
  ///
  /// In en, this message translates to:
  /// **'Bugs from before 1.0.21 get {n} free passive-size rerolls.'**
  String passiveRerollFreeHint(String n);

  /// No description provided for @passiveRerollTitleBug.
  ///
  /// In en, this message translates to:
  /// **'{name} · Reroll passive'**
  String passiveRerollTitleBug(String name);

  /// No description provided for @eggUnequipAutoToast.
  ///
  /// In en, this message translates to:
  /// **'Eggs were removed from your pets and the slots were refilled'**
  String get eggUnequipAutoToast;

  /// No description provided for @respecGift1021Toast.
  ///
  /// In en, this message translates to:
  /// **'1.0.21 gift — every bug gets one free respec (no wait)'**
  String get respecGift1021Toast;

  /// No description provided for @dexBestRarity.
  ///
  /// In en, this message translates to:
  /// **'Best rarity'**
  String get dexBestRarity;

  /// No description provided for @rarityUpBtn.
  ///
  /// In en, this message translates to:
  /// **'Raise rarity {have}/{need}'**
  String rarityUpBtn(int have, int need);

  /// No description provided for @rarityUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Raise rarity'**
  String get rarityUpTitle;

  /// No description provided for @rarityUpConfirm.
  ///
  /// In en, this message translates to:
  /// **'Uses {n} bugs of the same species with {grade} rarity to raise this bug to {next} rarity.\nThe material bugs disappear (trained, graded-up, gacha, equipped and locked bugs are never used).'**
  String rarityUpConfirm(int n, String grade, String next);

  /// No description provided for @rarityUpNeed.
  ///
  /// In en, this message translates to:
  /// **'Needs {need} bugs of the same species with {grade} rarity (you have {have} · trained, graded-up, gacha, equipped and locked bugs don\'t count)'**
  String rarityUpNeed(int need, String grade, int have);

  /// No description provided for @rarityUpDone.
  ///
  /// In en, this message translates to:
  /// **'Rarity raised to {grade}!'**
  String rarityUpDone(String grade);

  /// No description provided for @rarityUpMax.
  ///
  /// In en, this message translates to:
  /// **'Already the highest rarity'**
  String get rarityUpMax;

  /// No description provided for @rarityUpGo.
  ///
  /// In en, this message translates to:
  /// **'Raise'**
  String get rarityUpGo;

  /// No description provided for @arenaName.
  ///
  /// In en, this message translates to:
  /// **'{arena} arena'**
  String arenaName(String arena);

  /// No description provided for @arenaBugUp.
  ///
  /// In en, this message translates to:
  /// **'{el} bugs +{pct}%'**
  String arenaBugUp(String el, String pct);

  /// No description provided for @arenaBugDown.
  ///
  /// In en, this message translates to:
  /// **'{el} bugs −{pct}%'**
  String arenaBugDown(String el, String pct);

  /// No description provided for @arenaStatsNote.
  ///
  /// In en, this message translates to:
  /// **'(HP/ATK/DEF)'**
  String get arenaStatsNote;

  /// No description provided for @arenaPerBoutHint.
  ///
  /// In en, this message translates to:
  /// **'First bout\'s arena — it changes every bout'**
  String get arenaPerBoutHint;

  /// No description provided for @igLegacyRoll.
  ///
  /// In en, this message translates to:
  /// **'Missed stat rolls'**
  String get igLegacyRoll;

  /// No description provided for @igLegacyRollDesc.
  ///
  /// In en, this message translates to:
  /// **'Rolls this bug missed because its grade rose under the old rules — {n} free rolls left (only better values stay)'**
  String igLegacyRollDesc(int n);

  /// No description provided for @igLegacyRollGo.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get igLegacyRollGo;

  /// No description provided for @polishMaxed.
  ///
  /// In en, this message translates to:
  /// **'This line is already at max'**
  String get polishMaxed;

  /// No description provided for @rarityUpFodderHead.
  ///
  /// In en, this message translates to:
  /// **'Material bugs'**
  String get rarityUpFodderHead;

  /// No description provided for @polishJellyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Refine this line for {jelly} jelly? The new value is always higher.'**
  String polishJellyConfirm(int jelly);

  /// No description provided for @polishApplied.
  ///
  /// In en, this message translates to:
  /// **'The option got better!'**
  String get polishApplied;

  /// No description provided for @polishChanged.
  ///
  /// In en, this message translates to:
  /// **'The gear changed meanwhile, so the new value wasn\'t applied (the cost was already paid)'**
  String get polishChanged;

  /// No description provided for @igNoPotion.
  ///
  /// In en, this message translates to:
  /// **'Not enough growth potions'**
  String get igNoPotion;

  /// No description provided for @igLegacyRollNone.
  ///
  /// In en, this message translates to:
  /// **'No free rolls left'**
  String get igLegacyRollNone;

  /// No description provided for @passiveRerollNoFree.
  ///
  /// In en, this message translates to:
  /// **'No free rerolls left'**
  String get passiveRerollNoFree;

  /// No description provided for @passiveRerollPending.
  ///
  /// In en, this message translates to:
  /// **'Pick the previous reroll result first'**
  String get passiveRerollPending;

  /// No description provided for @passiveRerollRange.
  ///
  /// In en, this message translates to:
  /// **'Same kind · size rerolls between {min} and {max}'**
  String passiveRerollRange(String min, String max);

  /// No description provided for @passiveRerollMaxNow.
  ///
  /// In en, this message translates to:
  /// **'Max at current grade & rarity: {max}'**
  String passiveRerollMaxNow(String max);

  /// No description provided for @igLegacyRollAllPotions.
  ///
  /// In en, this message translates to:
  /// **'\"Roll all {n}\" uses {total} potions in total'**
  String igLegacyRollAllPotions(int n, String total);

  /// No description provided for @duelOfferExpired.
  ///
  /// In en, this message translates to:
  /// **'The opponents changed — tap Start Battle again'**
  String get duelOfferExpired;

  /// No description provided for @duelTeamInvalid.
  ///
  /// In en, this message translates to:
  /// **'Pick your team again (adults only, 3 bugs)'**
  String get duelTeamInvalid;

  /// No description provided for @trainAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'Already finished'**
  String get trainAlreadyDone;

  /// No description provided for @trainMaxAction.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get trainMaxAction;

  /// No description provided for @trainMaxSnack.
  ///
  /// In en, this message translates to:
  /// **'Trained +{n} levels!'**
  String trainMaxSnack(int n);

  /// No description provided for @igLegacyRollAll.
  ///
  /// In en, this message translates to:
  /// **'All {n}'**
  String igLegacyRollAll(int n);

  /// No description provided for @breedingExpandedSnack.
  ///
  /// In en, this message translates to:
  /// **'Pairing slot added'**
  String get breedingExpandedSnack;

  /// No description provided for @maxShort.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get maxShort;

  /// No description provided for @whatsNew22Rarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity is now rolled per bug — the same species can be Common to Legendary. Your existing bugs got a new rarity and passive type too'**
  String get whatsNew22Rarity;

  /// No description provided for @whatsNew22RarityUp.
  ///
  /// In en, this message translates to:
  /// **'Raise rarity: use 3 bugs of the same species and rarity to raise one step. In storage the gem (◆) shows rarity, a green arrow means it can go up, and you can raise them all at once'**
  String get whatsNew22RarityUp;

  /// No description provided for @whatsNew22Arena.
  ///
  /// In en, this message translates to:
  /// **'Arenas now have an element — matching bugs +10%, bugs the arena beats −10% (duels: shown when picking an opponent; contest: changes every wave)'**
  String get whatsNew22Arena;

  /// No description provided for @whatsNew22LegacyRoll.
  ///
  /// In en, this message translates to:
  /// **'Bugs that were high grade before the update get their missed stat rolls for free (bug details → grade)'**
  String get whatsNew22LegacyRoll;

  /// No description provided for @whatsNew22Polish.
  ///
  /// In en, this message translates to:
  /// **'Gear refining now always gives a better value (the cost rises each time)'**
  String get whatsNew22Polish;

  /// No description provided for @whatsNew22Convenience.
  ///
  /// In en, this message translates to:
  /// **'Free ticket refills stop at full · hold ＋/－ when editing training · Max button for leveling · text overflow and messages fixed'**
  String get whatsNew22Convenience;

  /// No description provided for @whatsNew22Power.
  ///
  /// In en, this message translates to:
  /// **'Duel species multipliers were rebalanced evenly, so most power numbers go up (win odds math is unchanged)'**
  String get whatsNew22Power;

  /// No description provided for @igLegacyRollDone.
  ///
  /// In en, this message translates to:
  /// **'Stat quality improved'**
  String get igLegacyRollDone;

  /// No description provided for @igLegacyPotionHint.
  ///
  /// In en, this message translates to:
  /// **'Each potion adds +{n} to every stat after the roll (up to 100) — values never go down'**
  String igLegacyPotionHint(String n);

  /// No description provided for @fairyErrBoxMax.
  ///
  /// In en, this message translates to:
  /// **'The fairy box is already at its maximum size'**
  String get fairyErrBoxMax;

  /// No description provided for @fairyErrNestBusy.
  ///
  /// In en, this message translates to:
  /// **'There\'s already an egg in the nest'**
  String get fairyErrNestBusy;

  /// No description provided for @fairyErrNoEgg.
  ///
  /// In en, this message translates to:
  /// **'You have no fairy eggs'**
  String get fairyErrNoEgg;

  /// No description provided for @fairyErrNoStone.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have that attribute stone'**
  String get fairyErrNoStone;

  /// No description provided for @fairyErrNestEmpty.
  ///
  /// In en, this message translates to:
  /// **'The nest is empty'**
  String get fairyErrNestEmpty;

  /// No description provided for @fairyErrNotReady.
  ///
  /// In en, this message translates to:
  /// **'It hasn\'t hatched yet'**
  String get fairyErrNotReady;

  /// No description provided for @fairyErrAlreadyReady.
  ///
  /// In en, this message translates to:
  /// **'It has already hatched — tap Collect'**
  String get fairyErrAlreadyReady;

  /// No description provided for @fairyErrNoAccel.
  ///
  /// In en, this message translates to:
  /// **'You have no accelerators'**
  String get fairyErrNoAccel;

  /// No description provided for @fairyErrNoFairy.
  ///
  /// In en, this message translates to:
  /// **'Fairy not found — please reopen this screen'**
  String get fairyErrNoFairy;

  /// No description provided for @fairyErrCompanion.
  ///
  /// In en, this message translates to:
  /// **'Companion, helper and errand fairies can\'t be merged or released'**
  String get fairyErrCompanion;

  /// No description provided for @fairyErrMismatch.
  ///
  /// In en, this message translates to:
  /// **'Only fairies of the same kind and grade can be merged'**
  String get fairyErrMismatch;

  /// No description provided for @fairyErrMaxGrade.
  ///
  /// In en, this message translates to:
  /// **'Already at the highest grade'**
  String get fairyErrMaxGrade;

  /// No description provided for @fairyErrMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'Already at max level'**
  String get fairyErrMaxLevel;

  /// No description provided for @fairyErrRerollPending.
  ///
  /// In en, this message translates to:
  /// **'Pick the result of your last reroll first'**
  String get fairyErrRerollPending;

  /// No description provided for @skillErrAlreadyOwned.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already unlocked this skill'**
  String get skillErrAlreadyOwned;

  /// No description provided for @skillErrNotOwned.
  ///
  /// In en, this message translates to:
  /// **'Unlock this skill first'**
  String get skillErrNotOwned;

  /// No description provided for @skillErrMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'Already at max level'**
  String get skillErrMaxLevel;

  /// No description provided for @skillErrNotReady.
  ///
  /// In en, this message translates to:
  /// **'Training isn\'t finished yet'**
  String get skillErrNotReady;

  /// No description provided for @skillErrMaxGrade.
  ///
  /// In en, this message translates to:
  /// **'The highest grade can\'t go any higher'**
  String get skillErrMaxGrade;

  /// No description provided for @skillErrNoFree.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already used today\'s free draw'**
  String get skillErrNoFree;

  /// No description provided for @injuryHealNotInjured.
  ///
  /// In en, this message translates to:
  /// **'Already recovered'**
  String get injuryHealNotInjured;

  /// No description provided for @injuryHealNetwork.
  ///
  /// In en, this message translates to:
  /// **'Contest injuries can only be healed while connected to the server. Please try again shortly'**
  String get injuryHealNetwork;

  /// No description provided for @injuryHealAll.
  ///
  /// In en, this message translates to:
  /// **'Heal all · {n} jelly'**
  String injuryHealAll(Object n);

  /// No description provided for @injuryHealAllLabel.
  ///
  /// In en, this message translates to:
  /// **'Heal all'**
  String get injuryHealAllLabel;

  /// No description provided for @injuryHealAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Heal all {count} bugs now for {n} jelly?'**
  String injuryHealAllConfirm(Object count, Object n);

  /// No description provided for @injuryHealAllDone.
  ///
  /// In en, this message translates to:
  /// **'Healed {count} bugs'**
  String injuryHealAllDone(Object count);

  /// No description provided for @fairyLevelUpMax.
  ///
  /// In en, this message translates to:
  /// **'To Lv.{lv}'**
  String fairyLevelUpMax(Object lv);

  /// No description provided for @fairyLevelUpMaxDone.
  ///
  /// In en, this message translates to:
  /// **'Now Lv.{lv}'**
  String fairyLevelUpMaxDone(Object lv);

  /// No description provided for @gachaDrawMany.
  ///
  /// In en, this message translates to:
  /// **'Draw {count} · {n} jelly'**
  String gachaDrawMany(Object count, Object n);

  /// No description provided for @gachaDrawManyTitle.
  ///
  /// In en, this message translates to:
  /// **'Draw {count}'**
  String gachaDrawManyTitle(Object count);

  /// No description provided for @gachaDrawManyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend {n} jelly to draw {count} eggs at once?\nRates and pity are the same as drawing one at a time.'**
  String gachaDrawManyConfirm(String n, String count);

  /// No description provided for @gachaStorageNeed.
  ///
  /// In en, this message translates to:
  /// **'You need {count} free storage slots (you have {free})'**
  String gachaStorageNeed(Object count, Object free);

  /// No description provided for @rarityAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto rarity up'**
  String get rarityAutoTitle;

  /// No description provided for @rarityAutoBody.
  ///
  /// In en, this message translates to:
  /// **'Gathers bugs of the same species and rarity to raise rarity.\nRarity ups: {ups} · bugs used as material: {fodder}'**
  String rarityAutoBody(String ups, String fodder);

  /// No description provided for @rarityAutoSafe.
  ///
  /// In en, this message translates to:
  /// **'Trained, locked, equipped, graded-up and gacha bugs are never used as material. Your most valued bugs go up first.'**
  String get rarityAutoSafe;

  /// No description provided for @rarityAutoRun.
  ///
  /// In en, this message translates to:
  /// **'Raise now'**
  String get rarityAutoRun;

  /// No description provided for @rarityAutoShowList.
  ///
  /// In en, this message translates to:
  /// **'Show eligible bugs'**
  String get rarityAutoShowList;

  /// No description provided for @rarityAutoDone.
  ///
  /// In en, this message translates to:
  /// **'Rarity raised: {ups}'**
  String rarityAutoDone(Object ups);

  /// No description provided for @rarityAutoNone.
  ///
  /// In en, this message translates to:
  /// **'No bugs can have their rarity raised right now'**
  String get rarityAutoNone;

  /// No description provided for @storageViewRarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get storageViewRarity;

  /// No description provided for @storageViewRarityAtLeast.
  ///
  /// In en, this message translates to:
  /// **'◆{grade}+'**
  String storageViewRarityAtLeast(Object grade);

  /// No description provided for @storageViewRarityUp.
  ///
  /// In en, this message translates to:
  /// **'Rarity up ready'**
  String get storageViewRarityUp;

  /// No description provided for @incubatorAutoPlace.
  ///
  /// In en, this message translates to:
  /// **'Place best eggs ({n})'**
  String incubatorAutoPlace(Object n);

  /// No description provided for @incubatorAutoPlaced.
  ///
  /// In en, this message translates to:
  /// **'Eggs placed in the incubator: {n}'**
  String incubatorAutoPlaced(Object n);

  /// No description provided for @whatsNew22Convenience2.
  ///
  /// In en, this message translates to:
  /// **'Draw 10 eggs at once · Heal all in the recovery room · Place best eggs in the incubator · Level fairies up in one go · Hunting upgrade Grit renamed to Vitality'**
  String get whatsNew22Convenience2;

  /// No description provided for @guideRarityTitle.
  ///
  /// In en, this message translates to:
  /// **'Bug rarity (Common–Legendary)'**
  String get guideRarityTitle;

  /// No description provided for @guideRarityBody.
  ///
  /// In en, this message translates to:
  /// **'Rarity is set per bug, not per species — the same species can be anywhere from Common to Legendary. Rarity shows as the gem (◆) color; individual grade shows on the name tag.\nWild · breeding: {wild}\nEgg draw: {gacha}'**
  String guideRarityBody(String wild, String gacha);

  /// No description provided for @guideRarityEffect.
  ///
  /// In en, this message translates to:
  /// **'Higher rarity means a bigger hunting contribution as a pet ({hunt}) and higher HP/ATK/DEF in duels and contests (Legendary {duel}). As feeding material it also gives more essence, and it takes longer to hatch and breed.'**
  String guideRarityEffect(String hunt, String duel);

  /// No description provided for @guideRarityUp.
  ///
  /// In en, this message translates to:
  /// **'Rarity up: use {n} bugs of the same species and rarity as material to raise one step (up to Legendary). Trained stats stay. Equipped, hatching, training, locked, variant and invested bugs are never used as material.'**
  String guideRarityUp(String n);

  /// No description provided for @guidePotionCost.
  ///
  /// In en, this message translates to:
  /// **'Same-species essence needed to grade up: {costs} (from Common→Uncommon onward). Add up to {max} growth potions per grade up — each adds +{bonus} points to the new stat quality roll (max 100).'**
  String guidePotionCost(String costs, String max, String bonus);

  /// No description provided for @guidePotionCostFeed.
  ///
  /// In en, this message translates to:
  /// **'Species essence needed to grade up: {costs} (from Common→Uncommon onward). Add up to {max} growth potions per grade up — each adds +{bonus} points to the new stat quality roll (max 100).'**
  String guidePotionCostFeed(String costs, String max, String bonus);

  /// No description provided for @guidePotionGet.
  ///
  /// In en, this message translates to:
  /// **'Buy growth potions for {jelly} jelly each, up to {daily} a day. Free sources: elites ({elite}), first boss kill ({bossFirst}), boss rematches ({bossChance}), the first mission of the day, and every {every} Abyss floors ({abyss}). Random drops from elites and bosses stop at {cap} a day, and the chance is ×{mult} while Gatherer’s Touch is on.'**
  String guidePotionGet(
    String jelly,
    String daily,
    String elite,
    String bossFirst,
    String bossChance,
    String every,
    String abyss,
    String cap,
    String mult,
  );

  /// No description provided for @guideZoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Zones · bosses · difficulty · Abyss'**
  String get guideZoneTitle;

  /// No description provided for @guideZoneBody.
  ///
  /// In en, this message translates to:
  /// **'Each difficulty (Easy · Normal · Hard · Extreme) has {zones} zones plus a final boss. Defeat {kills} monsters in a zone to unlock the boss challenge; beat the boss to move on. Clearing a zone for the first time gives {mins} minutes worth of that zone’s gold.'**
  String guideZoneBody(String zones, String kills, String mins);

  /// No description provided for @guideZoneFall.
  ///
  /// In en, this message translates to:
  /// **'Failing a boss challenge empties that zone’s gauge. Falling to a normal monster in your highest reachable zone drops you one zone back (with the boss challenge open) — beat that boss again to climb back. In Zone 1 only the gauge empties.'**
  String get guideZoneFall;

  /// No description provided for @guideZoneTier.
  ///
  /// In en, this message translates to:
  /// **'Entering a difficulty for the first time restarts upgrades, level, gold and common materials (jelly, fossils, bugs, gear, skills and the Bug Dex stay). Difficulties you have reached can be revisited freely from the roadmap. While the app is closed, hunting rewards pile up for up to {hours} hours; gold you hunt with the app open gets +{bonus}.'**
  String guideZoneTier(String hours, String bonus);

  /// No description provided for @guideAbyssBody.
  ///
  /// In en, this message translates to:
  /// **'Abyss: endless floors that open after the Extreme final boss. Each floor makes monsters tougher and gold bigger. Reaching every {every}th floor for the first time gives {fossil} fossils, skill shards, duel stones and growth potions. It restarts from floor 1 every Monday 9 AM (KST), and top weekly ranks earn jelly (1st: {top}). With few climbers that week, rank jelly shrinks. Every 10 floors you also pick 1 of 3 Abyss Blessings that last for that week\'s Abyss only.'**
  String guideAbyssBody(String every, String fossil, String top);

  /// No description provided for @guideBuffTitle.
  ///
  /// In en, this message translates to:
  /// **'Buffs'**
  String get guideBuffTitle;

  /// No description provided for @guideBuffBody.
  ///
  /// In en, this message translates to:
  /// **'Each activation adds {dur} minutes, stacking up to {max} hours. Buffs keep working while the app is closed (idle rewards) until they expire.'**
  String guideBuffBody(String dur, String max);

  /// No description provided for @guideBuffFree.
  ///
  /// In en, this message translates to:
  /// **'Free activation: wait {wait} seconds. The same buff can be activated free again after {cd} hours, up to {daily} free activations a day in total. Otherwise activate instantly for {jelly} jelly.'**
  String guideBuffFree(String wait, String cd, String daily, String jelly);

  /// No description provided for @guideSkillTitle.
  ///
  /// In en, this message translates to:
  /// **'Character skills'**
  String get guideSkillTitle;

  /// No description provided for @guideSkillBody.
  ///
  /// In en, this message translates to:
  /// **'There are {n} skills (Common · Rare · Epic · Legendary); actives and passives share the same slots. You start with {first} slots and gain one each time you first reach a new difficulty, up to {max}. Skills cast automatically, and tapping them yourself can earn a timing bonus. Skills apply to hunting only — never to duels or contests.'**
  String guideSkillBody(String n, String first, String max);

  /// No description provided for @guideSkillGrow.
  ///
  /// In en, this message translates to:
  /// **'Unlock a skill with its shards ({unlock}), then train (level up) it with shards and time. Grade up turns {ratio} shards of one grade into 1 wild shard of the next grade; wild shards work for any skill of that grade.'**
  String guideSkillGrow(String unlock, String ratio);

  /// No description provided for @guideSkillGet.
  ///
  /// In en, this message translates to:
  /// **'Shards drop from first boss kills ({first} guaranteed), boss rematches ({repeat} chance) and elites ({elite} chance). Skill draws are free {freeDraw} time(s) a day, then {jelly} jelly for {shards} shards of one skill, with a Legendary guaranteed on the {pity}th draw. Boss sweeps give guaranteed shards based on the highest difficulty boss you have beaten — {freeSweep} free a day.'**
  String guideSkillGet(
    String first,
    String repeat,
    String elite,
    String freeDraw,
    String jelly,
    String shards,
    String pity,
    String freeSweep,
  );

  /// No description provided for @guideDexTitle.
  ///
  /// In en, this message translates to:
  /// **'Bug Dex'**
  String get guideDexTitle;

  /// No description provided for @guideDexBody.
  ///
  /// In en, this message translates to:
  /// **'Each species has three marks: Discovered (obtained once), Conquered (trained to level {lv}) and Variant (got a variant). Fill all three for Complete (👑). Records stay even after you dismantle or extract a bug.'**
  String guideDexBody(String lv);

  /// No description provided for @guideDexReward.
  ///
  /// In en, this message translates to:
  /// **'Filling the dex up to 20 species gives gold and fossils, plus jelly when all 20 are done. Each conquered species permanently adds ATK +{atk} and HP +{hp}, and each discovered species gold +{gold} (up to 20 species). Bosses count separately per difficulty: collecting them gives fossils, plus jelly for all {bosses}.'**
  String guideDexReward(String atk, String hp, String gold, String bosses);

  /// No description provided for @guideStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Managing storage'**
  String get guideStorageTitle;

  /// No description provided for @guideStorageBody.
  ///
  /// In en, this message translates to:
  /// **'Storage starts at {base} slots and expands by {step} with jelly, up to {max}. When it is full, new bugs cannot come in (gold and materials still do). Set a minimum rarity to receive, and lower-rarity bugs turn into materials instead.'**
  String guideStorageBody(String base, String step, String max);

  /// No description provided for @guideStorageEssence.
  ///
  /// In en, this message translates to:
  /// **'Disassemble unwanted bugs for materials, or turn them into essence (larva or older). Essence is used to grade up that species. Lock a bug you want to keep and it is never used for disassembly, essence or rarity up. Equipped, hatching and training bugs cannot be converted either.'**
  String get guideStorageEssence;

  /// No description provided for @guideFairyTitle.
  ///
  /// In en, this message translates to:
  /// **'Fairies'**
  String get guideFairyTitle;

  /// No description provided for @guideFairyBody.
  ///
  /// In en, this message translates to:
  /// **'Fairies are companions that help you hunt. Your companion fairy’s base and bonus stats plus its skill are added to hunting (it casts the skill on its own). Fairies help hunting only — never duels, contests or guild bosses.'**
  String get guideFairyBody;

  /// No description provided for @guideFairyEgg.
  ///
  /// In en, this message translates to:
  /// **'Hatch fairy eggs in the fairy nest (one slot) to get fairies. Hatching takes {hatch}, shortened with accelerators. Eggs are guaranteed from first boss kills and drop from elites at {elite}. Fairy egg draws ({gacha} jelly) guarantee a Legendary within {pity} draws. An egg’s grade is fixed from the start; its kind and bonus stat are set when it goes into the nest.'**
  String guideFairyEgg(String hatch, String elite, String gacha, String pity);

  /// No description provided for @guideFairyStone.
  ///
  /// In en, this message translates to:
  /// **'Put an attribute stone in with the egg and that bonus stat appears with {stone} chance. Fairies you own can be rerolled ({reroll} jelly, {cap} a day) for a new bonus stat and quality — quality never goes down, and you can keep the current result if you prefer.'**
  String guideFairyStone(String stone, String reroll, String cap);

  /// No description provided for @guideFairyMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge {merge} fairies of the same kind and grade into one fairy of the next grade (Epic → Legendary takes {mergeEpic}). If all materials share a bonus stat, it carries over. Level up with fairy dust (+{level} stats per level); each grade has its own max level ({maxLv}). Merging or releasing a leveled fairy refunds {refund} of the dust spent.'**
  String guideFairyMerge(
    String merge,
    String mergeEpic,
    String level,
    String maxLv,
    String refund,
  );

  /// No description provided for @guideFairyBox.
  ///
  /// In en, this message translates to:
  /// **'The fairy box holds {base} fairies and eggs combined, expandable by {step} with jelly up to {max}. When it is full, new eggs become fairy dust. Release unwanted fairies and eggs into dust, or turn on auto-release so new eggs at or below the chosen grade become dust right away. Filling the Fairy Codex ({dex} entries) rewards dust, accelerators and fossils.'**
  String guideFairyBox(String base, String step, String max, String dex);

  /// No description provided for @whatsNew23RedDot.
  ///
  /// In en, this message translates to:
  /// **'Red dots now point out what you would miss — free daily draws and sweeps, empty incubator and breeding slots, finished timers, rewards to claim and duel tickets'**
  String get whatsNew23RedDot;

  /// No description provided for @whatsNew23Guide.
  ///
  /// In en, this message translates to:
  /// **'The guide now explains rarity, growth potions, zones and the Abyss, buffs, skills, the Bug Dex, storage and fairies'**
  String get whatsNew23Guide;

  /// No description provided for @whatsNew23Mail.
  ///
  /// In en, this message translates to:
  /// **'You can now claim the lunch and dinner \"Claim again\" bonus later from the mailbox'**
  String get whatsNew23Mail;

  /// No description provided for @whatsNew23Fix.
  ///
  /// In en, this message translates to:
  /// **'Fixed some windows that could not be closed on iPhone (new close button). The Hall of Fame and next round notice stay visible after a contest ends'**
  String get whatsNew23Fix;

  /// No description provided for @whatsNew24Art.
  ///
  /// In en, this message translates to:
  /// **'Bug art redrawn to match the real insects — giant, flat and two-spotted stag beetles, lesser rhino beetle, relict and saw longhorns, jumping mantis, longheaded grasshopper, stag-horned chafer, species-specific grubs and pupae, and 4 skins'**
  String get whatsNew24Art;

  /// No description provided for @whatsNew24Polish.
  ///
  /// In en, this message translates to:
  /// **'Gear refining is much cheaper — fossil cost cut by 60% and the price rises less each time you refine the same line (flat from the 7th)'**
  String get whatsNew24Polish;

  /// No description provided for @whatsNew24Haptic.
  ///
  /// In en, this message translates to:
  /// **'Vibration can now be turned off in Settings'**
  String get whatsNew24Haptic;

  /// No description provided for @whatsNew25Polish.
  ///
  /// In en, this message translates to:
  /// **'Gear option values now show one decimal place, so a 0.1 gain from refining is visible right away (e.g. 68.3/69)'**
  String get whatsNew25Polish;

  /// No description provided for @whatsNew25Trait.
  ///
  /// In en, this message translates to:
  /// **'Bloodline traits (Sturdy, Fierce and more) are shown by name when picking bugs to breed'**
  String get whatsNew25Trait;

  /// No description provided for @whatsNew25Fix.
  ///
  /// In en, this message translates to:
  /// **'Fixed the contest banner stretching, the free ticket refill button size, and the red dot cut off on the Guide button in Settings'**
  String get whatsNew25Fix;

  /// No description provided for @whatsNew26Lab.
  ///
  /// In en, this message translates to:
  /// **'The Research Lab is here — 29 long-term researches paid with gold and materials boost hunting, nurturing and duels'**
  String get whatsNew26Lab;

  /// No description provided for @whatsNew26Tabs.
  ///
  /// In en, this message translates to:
  /// **'The bottom tabs now have two pages — tap the ⇄ button to switch between Gear, Skills, Fairies and the Lab'**
  String get whatsNew26Tabs;

  /// No description provided for @whatsNew26Pass.
  ///
  /// In en, this message translates to:
  /// **'New offers: the Research Pass (research samples keep coming while the app is closed, research time −15%) and the All-in-One Pass (bundles four passes) · The Entomologist Pass now doubles idle gold'**
  String get whatsNew26Pass;

  /// No description provided for @whatsNew26SexSize.
  ///
  /// In en, this message translates to:
  /// **'Female bugs now show female art and female sizes — duel strength is unchanged'**
  String get whatsNew26SexSize;

  /// No description provided for @whatsNew26Account.
  ///
  /// In en, this message translates to:
  /// **'Account: Google sign-in now works on iPhone too · Signing out starts this device fresh (your progress stays on your account and returns when you sign in again)'**
  String get whatsNew26Account;

  /// No description provided for @whatsNew27Arena.
  ///
  /// In en, this message translates to:
  /// **'The duel arena now changes every bout — the first bout uses the arena shown when you pick an opponent, and each later bout gets a different one'**
  String get whatsNew27Arena;

  /// No description provided for @whatsNew27Research.
  ///
  /// In en, this message translates to:
  /// **'When a research finishes, a \'Complete\' button appears in its slot — tap it to collect the level'**
  String get whatsNew27Research;

  /// No description provided for @researchSamples.
  ///
  /// In en, this message translates to:
  /// **'Research Samples'**
  String get researchSamples;

  /// No description provided for @researchSlotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get researchSlotEmpty;

  /// No description provided for @researchSlotOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens at {tier}'**
  String researchSlotOpensAt(String tier);

  /// No description provided for @researchSlotBuy.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get researchSlotBuy;

  /// No description provided for @researchSlotBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock research slot'**
  String get researchSlotBuyTitle;

  /// No description provided for @researchSlotBuyBody.
  ///
  /// In en, this message translates to:
  /// **'Permanently unlock one more research slot with jelly.'**
  String get researchSlotBuyBody;

  /// No description provided for @researchSlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Research slots {n}/{max}'**
  String researchSlotsTitle(String n, String max);

  /// No description provided for @researchSlotItem.
  ///
  /// In en, this message translates to:
  /// **'{name} Lv{lv}'**
  String researchSlotItem(String name, String lv);

  /// No description provided for @researchTimeCut.
  ///
  /// In en, this message translates to:
  /// **'Research time −{pct}%'**
  String researchTimeCut(String pct);

  /// No description provided for @researchLevel.
  ///
  /// In en, this message translates to:
  /// **'Lv {lv}/{max}'**
  String researchLevel(String lv, String max);

  /// No description provided for @researchMaxed.
  ///
  /// In en, this message translates to:
  /// **'Max level'**
  String get researchMaxed;

  /// No description provided for @researchStart.
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get researchStart;

  /// No description provided for @researchReady.
  ///
  /// In en, this message translates to:
  /// **'Done!'**
  String get researchReady;

  /// No description provided for @researchRunning.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get researchRunning;

  /// No description provided for @researchInstantTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish research now'**
  String get researchInstantTitle;

  /// No description provided for @researchInstantBody.
  ///
  /// In en, this message translates to:
  /// **'Finish {name} Lv{lv} now?'**
  String researchInstantBody(String name, String lv);

  /// No description provided for @researchLockedReq.
  ///
  /// In en, this message translates to:
  /// **'Requires {name} Lv{lv}'**
  String researchLockedReq(String name, String lv);

  /// No description provided for @researchCostMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials {n} each'**
  String researchCostMaterials(String n);

  /// No description provided for @researchHowToGet.
  ///
  /// In en, this message translates to:
  /// **'Research Samples drop from elites and bosses. Gold and material costs are based on the highest hunting zone you have reached.'**
  String get researchHowToGet;

  /// No description provided for @researchUnitPp.
  ///
  /// In en, this message translates to:
  /// **'pp'**
  String get researchUnitPp;

  /// No description provided for @researchErrMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'Already at max level'**
  String get researchErrMaxLevel;

  /// No description provided for @researchErrLocked.
  ///
  /// In en, this message translates to:
  /// **'Level up the previous research first'**
  String get researchErrLocked;

  /// No description provided for @researchErrSlotsFull.
  ///
  /// In en, this message translates to:
  /// **'All research slots are busy'**
  String get researchErrSlotsFull;

  /// No description provided for @researchErrRunning.
  ///
  /// In en, this message translates to:
  /// **'Already in progress'**
  String get researchErrRunning;

  /// No description provided for @researchErrNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough resources'**
  String get researchErrNotEnough;

  /// No description provided for @researchErrMaxSlots.
  ///
  /// In en, this message translates to:
  /// **'No more slots to unlock'**
  String get researchErrMaxSlots;

  /// No description provided for @researchErrStale.
  ///
  /// In en, this message translates to:
  /// **'The price changed. Please try again'**
  String get researchErrStale;

  /// No description provided for @researchErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Research is not available'**
  String get researchErrGeneric;

  /// No description provided for @notifResearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Research complete!'**
  String get notifResearchTitle;

  /// No description provided for @notifResearchBody.
  ///
  /// In en, this message translates to:
  /// **'Your research is done. Start the next one in the Lab.'**
  String get notifResearchBody;

  /// No description provided for @researchPassHint.
  ///
  /// In en, this message translates to:
  /// **'All-in-One Pass: samples while closed'**
  String get researchPassHint;

  /// No description provided for @researchPassHintGo.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get researchPassHintGo;

  /// No description provided for @passExpireTitle.
  ///
  /// In en, this message translates to:
  /// **'Your pass is ending soon'**
  String get passExpireTitle;

  /// No description provided for @passExpireBody.
  ///
  /// In en, this message translates to:
  /// **'{names} — {days} days left. You can extend it in the Shop'**
  String passExpireBody(String names, String days);

  /// No description provided for @passExpireToday.
  ///
  /// In en, this message translates to:
  /// **'{names} — ends today. You can extend it in the Shop'**
  String passExpireToday(String names);

  /// No description provided for @passExpireGo.
  ///
  /// In en, this message translates to:
  /// **'Go to Shop'**
  String get passExpireGo;

  /// No description provided for @notifPassTitle.
  ///
  /// In en, this message translates to:
  /// **'Your pass is ending soon'**
  String get notifPassTitle;

  /// No description provided for @notifPassBody.
  ///
  /// In en, this message translates to:
  /// **'Extend it in the Shop to keep your benefits'**
  String get notifPassBody;

  /// No description provided for @notifyResearchDone.
  ///
  /// In en, this message translates to:
  /// **'Research complete'**
  String get notifyResearchDone;

  /// No description provided for @researchBranchHunt.
  ///
  /// In en, this message translates to:
  /// **'Hunt'**
  String get researchBranchHunt;

  /// No description provided for @researchBranchNurture.
  ///
  /// In en, this message translates to:
  /// **'Nurture'**
  String get researchBranchNurture;

  /// No description provided for @researchBranchDuel.
  ///
  /// In en, this message translates to:
  /// **'Duel'**
  String get researchBranchDuel;

  /// No description provided for @researchBranchGear.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get researchBranchGear;

  /// No description provided for @researchBranchEconomy.
  ///
  /// In en, this message translates to:
  /// **'Economy'**
  String get researchBranchEconomy;

  /// No description provided for @researchFxHuntAtk.
  ///
  /// In en, this message translates to:
  /// **'Hunt ATK'**
  String get researchFxHuntAtk;

  /// No description provided for @researchFxHuntHpDef.
  ///
  /// In en, this message translates to:
  /// **'Hunt HP & DEF'**
  String get researchFxHuntHpDef;

  /// No description provided for @researchFxFind.
  ///
  /// In en, this message translates to:
  /// **'Bug & material find'**
  String get researchFxFind;

  /// No description provided for @researchFxGold.
  ///
  /// In en, this message translates to:
  /// **'Gold gain'**
  String get researchFxGold;

  /// No description provided for @researchFxBossDmg.
  ///
  /// In en, this message translates to:
  /// **'Boss damage'**
  String get researchFxBossDmg;

  /// No description provided for @researchFxOffline.
  ///
  /// In en, this message translates to:
  /// **'Idle rewards'**
  String get researchFxOffline;

  /// No description provided for @researchFxHatchTime.
  ///
  /// In en, this message translates to:
  /// **'Hatch time'**
  String get researchFxHatchTime;

  /// No description provided for @researchFxBreedTime.
  ///
  /// In en, this message translates to:
  /// **'Laying time'**
  String get researchFxBreedTime;

  /// No description provided for @researchFxTrainTime.
  ///
  /// In en, this message translates to:
  /// **'Breakthrough & training time'**
  String get researchFxTrainTime;

  /// No description provided for @researchFxResearchTime.
  ///
  /// In en, this message translates to:
  /// **'Research time'**
  String get researchFxResearchTime;

  /// No description provided for @researchFxDuelAtk.
  ///
  /// In en, this message translates to:
  /// **'Duel ATK'**
  String get researchFxDuelAtk;

  /// No description provided for @researchFxDuelDef.
  ///
  /// In en, this message translates to:
  /// **'Duel DEF'**
  String get researchFxDuelDef;

  /// No description provided for @researchFxDuelHp.
  ///
  /// In en, this message translates to:
  /// **'Duel HP'**
  String get researchFxDuelHp;

  /// No description provided for @researchFxInjuryTime.
  ///
  /// In en, this message translates to:
  /// **'Injury recovery time'**
  String get researchFxInjuryTime;

  /// No description provided for @researchFxHuntCritDmg.
  ///
  /// In en, this message translates to:
  /// **'Hunt crit damage'**
  String get researchFxHuntCritDmg;

  /// No description provided for @researchFxHuntRegen.
  ///
  /// In en, this message translates to:
  /// **'Hunt HP regen'**
  String get researchFxHuntRegen;

  /// No description provided for @researchFxHuntEvade.
  ///
  /// In en, this message translates to:
  /// **'Hunt evasion'**
  String get researchFxHuntEvade;

  /// No description provided for @researchFxHuntExp.
  ///
  /// In en, this message translates to:
  /// **'EXP gain (idle too)'**
  String get researchFxHuntExp;

  /// No description provided for @researchFxSkillCooldown.
  ///
  /// In en, this message translates to:
  /// **'Skill cooldown'**
  String get researchFxSkillCooldown;

  /// No description provided for @researchFxForgeTime.
  ///
  /// In en, this message translates to:
  /// **'Forge upgrade & transcend time'**
  String get researchFxForgeTime;

  /// No description provided for @researchFxStarTime.
  ///
  /// In en, this message translates to:
  /// **'Star upgrade time'**
  String get researchFxStarTime;

  /// No description provided for @researchFxPolishCost.
  ///
  /// In en, this message translates to:
  /// **'Refine cost'**
  String get researchFxPolishCost;

  /// No description provided for @researchFxTraitChance.
  ///
  /// In en, this message translates to:
  /// **'New bloodline trait chance'**
  String get researchFxTraitChance;

  /// No description provided for @researchFxPotionChance.
  ///
  /// In en, this message translates to:
  /// **'Growth potion drop rate · daily cap +1 per 10 levels'**
  String get researchFxPotionChance;

  /// No description provided for @researchFxSalvageMat.
  ///
  /// In en, this message translates to:
  /// **'Salvage & release materials'**
  String get researchFxSalvageMat;

  /// No description provided for @researchFxExchangeGain.
  ///
  /// In en, this message translates to:
  /// **'Exchange yield'**
  String get researchFxExchangeGain;

  /// No description provided for @researchFxGiftGold.
  ///
  /// In en, this message translates to:
  /// **'Gift & daily reward gold, materials'**
  String get researchFxGiftGold;

  /// No description provided for @researchFxDuelCrit.
  ///
  /// In en, this message translates to:
  /// **'Duel crit chance'**
  String get researchFxDuelCrit;

  /// No description provided for @researchFxDuelGrit.
  ///
  /// In en, this message translates to:
  /// **'Easier tap counter (threshold)'**
  String get researchFxDuelGrit;

  /// No description provided for @researchFxKillHeal.
  ///
  /// In en, this message translates to:
  /// **'Kill heal'**
  String get researchFxKillHeal;

  /// No description provided for @researchFxPetShare.
  ///
  /// In en, this message translates to:
  /// **'Equipped pet bonus (atk·HP)'**
  String get researchFxPetShare;

  /// No description provided for @abyssSporesGot.
  ///
  /// In en, this message translates to:
  /// **'Abyss spores +{n}'**
  String abyssSporesGot(String n);

  /// No description provided for @researchTabAbyss.
  ///
  /// In en, this message translates to:
  /// **'Abyss'**
  String get researchTabAbyss;

  /// No description provided for @abyssSpores.
  ///
  /// In en, this message translates to:
  /// **'Abyss spores'**
  String get abyssSpores;

  /// No description provided for @abyssLabInfo.
  ///
  /// In en, this message translates to:
  /// **'Abyss spores drop from floor bosses you clear for the first time each week, plus a bonus each time you first reach a 10th floor. Abyss research only works inside the Abyss.'**
  String get abyssLabInfo;

  /// No description provided for @abyssLabLocked.
  ///
  /// In en, this message translates to:
  /// **'Defeat the Extreme final boss to open the Abyss and research here.'**
  String get abyssLabLocked;

  /// No description provided for @abyssLabSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Abyss research slot'**
  String get abyssLabSlotTitle;

  /// No description provided for @abyssLabSlotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty — pick a research below'**
  String get abyssLabSlotEmpty;

  /// No description provided for @abyssLabNoSpores.
  ///
  /// In en, this message translates to:
  /// **'Not enough abyss spores'**
  String get abyssLabNoSpores;

  /// No description provided for @researchFxAbyssShortcut.
  ///
  /// In en, this message translates to:
  /// **'Weekly start floor (share of last week\'s best, in 10s)'**
  String get researchFxAbyssShortcut;

  /// No description provided for @researchFxAbyssFastFloor.
  ///
  /// In en, this message translates to:
  /// **'Kills needed for an Abyss boss'**
  String get researchFxAbyssFastFloor;

  /// No description provided for @researchFxMutationTame.
  ///
  /// In en, this message translates to:
  /// **'Weekly mutation drawbacks'**
  String get researchFxMutationTame;

  /// No description provided for @researchFxCrystalBonus.
  ///
  /// In en, this message translates to:
  /// **'Abyss crystal gain'**
  String get researchFxCrystalBonus;

  /// No description provided for @researchFxSporeBonus.
  ///
  /// In en, this message translates to:
  /// **'Abyss spore gain'**
  String get researchFxSporeBonus;

  /// No description provided for @researchFxAbyssIdleGold.
  ///
  /// In en, this message translates to:
  /// **'Abyss idle gold'**
  String get researchFxAbyssIdleGold;

  /// No description provided for @upgradeRecommend.
  ///
  /// In en, this message translates to:
  /// **'Top pick'**
  String get upgradeRecommend;

  /// No description provided for @upgradeFxHits.
  ///
  /// In en, this message translates to:
  /// **'Kill in {from} → {to} hits'**
  String upgradeFxHits(String from, String to);

  /// No description provided for @upgradeFxBoss.
  ///
  /// In en, this message translates to:
  /// **'Boss ~{from} → {to}'**
  String upgradeFxBoss(String from, String to);

  /// No description provided for @upgradeFxBite.
  ///
  /// In en, this message translates to:
  /// **'Hit taken {from}% → {to}% HP'**
  String upgradeFxBite(String from, String to);

  /// No description provided for @upgradeFxGold.
  ///
  /// In en, this message translates to:
  /// **'Gold income +{from}% → +{to}%'**
  String upgradeFxGold(String from, String to);

  /// No description provided for @upgradeFxXp.
  ///
  /// In en, this message translates to:
  /// **'XP +{from}% → +{to}%'**
  String upgradeFxXp(String from, String to);

  /// No description provided for @upgradeFxBugs.
  ///
  /// In en, this message translates to:
  /// **'Bug finds +{from}% → +{to}%'**
  String upgradeFxBugs(String from, String to);

  /// No description provided for @upgradeFxMats.
  ///
  /// In en, this message translates to:
  /// **'Materials +{from}% → +{to}%'**
  String upgradeFxMats(String from, String to);

  /// No description provided for @upgradeFxSec.
  ///
  /// In en, this message translates to:
  /// **'{n}s'**
  String upgradeFxSec(String n);

  /// No description provided for @upgradeFxMin.
  ///
  /// In en, this message translates to:
  /// **'{n}m'**
  String upgradeFxMin(String n);

  /// No description provided for @upgradeAwakenNext.
  ///
  /// In en, this message translates to:
  /// **'Awaken Lv.{level}'**
  String upgradeAwakenNext(String level);

  /// No description provided for @upgradeAwakenToast.
  ///
  /// In en, this message translates to:
  /// **'Awakened! {name} +{n} bonus levels'**
  String upgradeAwakenToast(String name, String n);

  /// No description provided for @upgradeLuckyToast.
  ///
  /// In en, this message translates to:
  /// **'Great success! +{n} bonus level'**
  String upgradeLuckyToast(String n);

  /// No description provided for @upgradeAwakenInfo.
  ///
  /// In en, this message translates to:
  /// **'Awaken: reaching Lv.{levels} grants bonus levels.'**
  String upgradeAwakenInfo(String levels);

  /// No description provided for @bossLostRecommend.
  ///
  /// In en, this message translates to:
  /// **'Try upgrading: {name}'**
  String bossLostRecommend(String name);

  /// No description provided for @upgradeCapBreak.
  ///
  /// In en, this message translates to:
  /// **'Break Limit'**
  String get upgradeCapBreak;

  /// No description provided for @upgradeCapNeed.
  ///
  /// In en, this message translates to:
  /// **'Not enough Abyss Crystals ({have}/{need}) — earned every 10 Abyss floors'**
  String upgradeCapNeed(String have, String need);

  /// No description provided for @upgradeCapOpened.
  ///
  /// In en, this message translates to:
  /// **'{name} cap +{n} levels!'**
  String upgradeCapOpened(String name, String n);

  /// No description provided for @abyssCrystalsGot.
  ///
  /// In en, this message translates to:
  /// **'Abyss Crystals +{n}'**
  String abyssCrystalsGot(String n);

  /// No description provided for @abyssMutationTitle.
  ///
  /// In en, this message translates to:
  /// **'This week in the Abyss: {name}'**
  String abyssMutationTitle(String name);

  /// No description provided for @abyssImprintTitle.
  ///
  /// In en, this message translates to:
  /// **'Abyss Imprint'**
  String get abyssImprintTitle;

  /// No description provided for @abyssImprintBody.
  ///
  /// In en, this message translates to:
  /// **'Spend crystals from every 10 Abyss floors on permanent stats. Maxed upgrades can also break their limit with crystals.'**
  String get abyssImprintBody;

  /// No description provided for @abyssCrystalsHave.
  ///
  /// In en, this message translates to:
  /// **'💠{n} owned'**
  String abyssCrystalsHave(String n);

  /// No description provided for @abyssImprintLevel.
  ///
  /// In en, this message translates to:
  /// **'Lv.{level} (+{pct}%)'**
  String abyssImprintLevel(String level, String pct);

  /// No description provided for @weekendEventBar.
  ///
  /// In en, this message translates to:
  /// **'🎉 {name} · {desc} · {left} left'**
  String weekendEventBar(String name, String desc, String left);

  /// No description provided for @weekendHours.
  ///
  /// In en, this message translates to:
  /// **'{n}h'**
  String weekendHours(String n);

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements · Titles'**
  String get achievementsTitle;

  /// No description provided for @achievementsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a completed achievement to wear its title. Others see it on your profile.'**
  String get achievementsBody;

  /// No description provided for @achievementsWearing.
  ///
  /// In en, this message translates to:
  /// **'Wearing'**
  String get achievementsWearing;

  /// No description provided for @sizeRankButton.
  ///
  /// In en, this message translates to:
  /// **'Size ranking'**
  String get sizeRankButton;

  /// No description provided for @sizeRankTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} size ranking'**
  String sizeRankTitle(String name);

  /// No description provided for @sizeRankEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet. Catch the biggest one and take first place!'**
  String get sizeRankEmpty;

  /// No description provided for @sizeRankOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not load the ranking. Check your connection.'**
  String get sizeRankOffline;

  /// No description provided for @sizeRankMine.
  ///
  /// In en, this message translates to:
  /// **'You: #{rank} · {size}mm'**
  String sizeRankMine(String rank, String size);

  /// No description provided for @practiceNoReward.
  ///
  /// In en, this message translates to:
  /// **'Practice — no stars, rewards or injuries'**
  String get practiceNoReward;

  /// No description provided for @practiceDuel.
  ///
  /// In en, this message translates to:
  /// **'Practice duel'**
  String get practiceDuel;

  /// No description provided for @practiceOffline.
  ///
  /// In en, this message translates to:
  /// **'Practice duels need a server connection.'**
  String get practiceOffline;

  /// No description provided for @practiceCooldown.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment before the next practice duel.'**
  String get practiceCooldown;

  /// No description provided for @practiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this player\'s defense team.'**
  String get practiceFailed;

  /// No description provided for @kotkTitle.
  ///
  /// In en, this message translates to:
  /// **'King of Kings'**
  String get kotkTitle;

  /// No description provided for @kotkRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Hard mode rules'**
  String get kotkRulesTitle;

  /// No description provided for @kotkEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'My entry'**
  String get kotkEntryTitle;

  /// No description provided for @leaderboardLoadFail.
  ///
  /// In en, this message translates to:
  /// **'Could not load the rankings. Please try again in a moment.'**
  String get leaderboardLoadFail;

  /// No description provided for @kotkMinNote.
  ///
  /// In en, this message translates to:
  /// **'Jelly, badge and crown are given only in weeks with {n}+ entrants (fewer: materials only).'**
  String kotkMinNote(String n);

  /// No description provided for @kotkPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Results are confirmed Monday 09:00 (KST) — specimens and rewards apply then.'**
  String get kotkPendingNote;

  /// No description provided for @kotkMinResult.
  ///
  /// In en, this message translates to:
  /// **'Fewer than {n} entered this week, so only materials were given.'**
  String kotkMinResult(String n);

  /// No description provided for @notifKotkTitle.
  ///
  /// In en, this message translates to:
  /// **'King of Kings closes soon'**
  String get notifKotkTitle;

  /// No description provided for @notifKotkBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t entered this week\'s King of Kings. Entries close tomorrow 09:00 (KST).'**
  String get notifKotkBody;

  /// No description provided for @weeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get weeklyTitle;

  /// No description provided for @weeklySubtitle.
  ///
  /// In en, this message translates to:
  /// **'A new week has begun!'**
  String get weeklySubtitle;

  /// No description provided for @weeklyLevels.
  ///
  /// In en, this message translates to:
  /// **'Upgraded {n} levels'**
  String weeklyLevels(String n);

  /// No description provided for @weeklyLucky.
  ///
  /// In en, this message translates to:
  /// **'{n} lucky upgrades'**
  String weeklyLucky(String n);

  /// No description provided for @weeklyAwaken.
  ///
  /// In en, this message translates to:
  /// **'{n} awakenings'**
  String weeklyAwaken(String n);

  /// No description provided for @weeklyAbyss.
  ///
  /// In en, this message translates to:
  /// **'Abyss best: floor {n}'**
  String weeklyAbyss(String n);

  /// No description provided for @kotkRewardNone.
  ///
  /// In en, this message translates to:
  /// **'No reward'**
  String get kotkRewardNone;

  /// No description provided for @kotkWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Entry withdrawn'**
  String get kotkWithdrawn;

  /// No description provided for @kotkSpecimenOpen.
  ///
  /// In en, this message translates to:
  /// **'Open specimen box'**
  String get kotkSpecimenOpen;

  /// No description provided for @kotkHallIn.
  ///
  /// In en, this message translates to:
  /// **'You made the Hall of Fame!'**
  String get kotkHallIn;

  /// No description provided for @kotkPetWarn.
  ///
  /// In en, this message translates to:
  /// **'This bug is equipped as a pet — if it loses, it is removed from your pets too.'**
  String get kotkPetWarn;

  /// No description provided for @beginnerHatchTag.
  ///
  /// In en, this message translates to:
  /// **'Newcomer bonus: {left} left · max {min} min'**
  String beginnerHatchTag(String left, String min);

  /// No description provided for @badgeKotk.
  ///
  /// In en, this message translates to:
  /// **'King of Kings R{round}'**
  String badgeKotk(String round);

  /// No description provided for @kotkRound.
  ///
  /// In en, this message translates to:
  /// **'Round {n}'**
  String kotkRound(String n);

  /// No description provided for @kotkPreparing.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get kotkPreparing;

  /// No description provided for @kotkPreparingBody.
  ///
  /// In en, this message translates to:
  /// **'The first King of Kings opens for entries on {m1}/{d1} (Mon) 09:00 (KST), and results come out on {m2}/{d2} (Sun) 09:00 (KST).'**
  String kotkPreparingBody(String m1, String d1, String m2, String d2);

  /// No description provided for @kotkRewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get kotkRewardsTitle;

  /// No description provided for @kotkRewardJelly.
  ///
  /// In en, this message translates to:
  /// **'Jelly {n}'**
  String kotkRewardJelly(String n);

  /// No description provided for @kotkRewardPotion.
  ///
  /// In en, this message translates to:
  /// **'Growth potion {n}'**
  String kotkRewardPotion(String n);

  /// No description provided for @kotkRewardFossil.
  ///
  /// In en, this message translates to:
  /// **'Fossil {n}'**
  String kotkRewardFossil(String n);

  /// No description provided for @kotkRewardElement.
  ///
  /// In en, this message translates to:
  /// **'Element stone {n}'**
  String kotkRewardElement(String n);

  /// No description provided for @kotkRewardTemper.
  ///
  /// In en, this message translates to:
  /// **'Temperament stone {n}'**
  String kotkRewardTemper(String n);

  /// No description provided for @kotkRewardChamp.
  ///
  /// In en, this message translates to:
  /// **'Golden crown on the winning bug · profile badge'**
  String get kotkRewardChamp;

  /// No description provided for @kotkResultTitle.
  ///
  /// In en, this message translates to:
  /// **'King of Kings result'**
  String get kotkResultTitle;

  /// No description provided for @kotkResultNone.
  ///
  /// In en, this message translates to:
  /// **'Your bug did not make the top-32 bracket. It is unchanged.'**
  String get kotkResultNone;

  /// No description provided for @kotkResultRetired.
  ///
  /// In en, this message translates to:
  /// **'The defeated bug became a specimen and went to the Specimen Case.'**
  String get kotkResultRetired;

  /// No description provided for @kotkResultChamp.
  ///
  /// In en, this message translates to:
  /// **'Your winning bug now wears a golden crown!'**
  String get kotkResultChamp;

  /// No description provided for @kotkPreparingErr.
  ///
  /// In en, this message translates to:
  /// **'Not open yet. You can enter from the first round.'**
  String get kotkPreparingErr;

  /// No description provided for @kotkChampMark.
  ///
  /// In en, this message translates to:
  /// **'King of Kings'**
  String get kotkChampMark;

  /// No description provided for @kotkRules.
  ///
  /// In en, this message translates to:
  /// **'Enter one bug per week. Entries close Sunday 09:00 (KST).\nThe top 32 by power fight a tournament. First to 2 wins moves on.\nEvery bug except the champion becomes a specimen (runner-up too). It can never duel, enter events, be a pet, breed or be fed again.\nBugs that miss the bracket are unchanged. Specimens take no storage slot.\nResults appear Sunday 09:00 (KST). Specimens and rewards are confirmed Monday 09:00.\nThe top 16 enter the Hall of Fame.\nEach specimen adds a little attack and HP while hunting.'**
  String get kotkRules;

  /// No description provided for @kotkOpen.
  ///
  /// In en, this message translates to:
  /// **'Entries open · close Sunday 09:00 (KST)'**
  String get kotkOpen;

  /// No description provided for @kotkClosedNow.
  ///
  /// In en, this message translates to:
  /// **'This week\'s entries are closed'**
  String get kotkClosedNow;

  /// No description provided for @kotkCount.
  ///
  /// In en, this message translates to:
  /// **'{n} entered · top {max} by power make the bracket'**
  String kotkCount(String n, String max);

  /// No description provided for @kotkMine.
  ///
  /// In en, this message translates to:
  /// **'Your entry: {name}'**
  String kotkMine(String name);

  /// No description provided for @kotkEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get kotkEnter;

  /// No description provided for @kotkChange.
  ///
  /// In en, this message translates to:
  /// **'Change bug'**
  String get kotkChange;

  /// No description provided for @kotkWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get kotkWithdraw;

  /// No description provided for @kotkPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your bug'**
  String get kotkPickTitle;

  /// No description provided for @kotkConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter for real?'**
  String get kotkConfirmTitle;

  /// No description provided for @kotkConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Entering with: {name}\nUnless it wins the whole tournament (runner-up included), it becomes a specimen and can never duel, enter events, be a pet, breed or be fed again. This cannot be undone.\nIf it does not make the top-32 bracket, nothing happens.'**
  String kotkConfirmBody(String name);

  /// No description provided for @kotkConfirmGo.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get kotkConfirmGo;

  /// No description provided for @kotkEntered.
  ///
  /// In en, this message translates to:
  /// **'Entered the King of Kings!'**
  String get kotkEntered;

  /// No description provided for @kotkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t enter. Please try again later.'**
  String get kotkFailed;

  /// No description provided for @kotkNoAdult.
  ///
  /// In en, this message translates to:
  /// **'You have no adult bug that can enter.'**
  String get kotkNoAdult;

  /// No description provided for @kotkRetiredBug.
  ///
  /// In en, this message translates to:
  /// **'Specimens can no longer be used.'**
  String get kotkRetiredBug;

  /// No description provided for @kotkThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week\'s results'**
  String get kotkThisWeek;

  /// No description provided for @kotkLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week\'s results'**
  String get kotkLastWeek;

  /// No description provided for @kotkBracket.
  ///
  /// In en, this message translates to:
  /// **'View bracket'**
  String get kotkBracket;

  /// No description provided for @kotkBye.
  ///
  /// In en, this message translates to:
  /// **'Bye'**
  String get kotkBye;

  /// No description provided for @kotkMyPlace.
  ///
  /// In en, this message translates to:
  /// **'Your result: {place}'**
  String kotkMyPlace(String place);

  /// No description provided for @kotkPlace1.
  ///
  /// In en, this message translates to:
  /// **'Champion'**
  String get kotkPlace1;

  /// No description provided for @kotkPlace2.
  ///
  /// In en, this message translates to:
  /// **'Runner-up'**
  String get kotkPlace2;

  /// No description provided for @kotkPlaceN.
  ///
  /// In en, this message translates to:
  /// **'Top {n}'**
  String kotkPlaceN(String n);

  /// No description provided for @kotkFinal.
  ///
  /// In en, this message translates to:
  /// **'Final'**
  String get kotkFinal;

  /// No description provided for @kotkHall.
  ///
  /// In en, this message translates to:
  /// **'Hall of Fame (top 16)'**
  String get kotkHall;

  /// No description provided for @kotkHallEmpty.
  ///
  /// In en, this message translates to:
  /// **'No specimens on display yet.'**
  String get kotkHallEmpty;

  /// No description provided for @kotkOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the King of Kings. Check your connection.'**
  String get kotkOffline;

  /// No description provided for @kotkResultToast.
  ///
  /// In en, this message translates to:
  /// **'King of Kings result: {place}'**
  String kotkResultToast(String place);

  /// No description provided for @specimenBoxTitle.
  ///
  /// In en, this message translates to:
  /// **'Specimen Case'**
  String get specimenBoxTitle;

  /// No description provided for @specimenBoxBody.
  ///
  /// In en, this message translates to:
  /// **'Bugs that fell in the King of Kings rest here as specimens. They take no storage and can\'t fight, but each one adds a little strength while hunting.'**
  String get specimenBoxBody;

  /// No description provided for @specimenBoxEmpty.
  ///
  /// In en, this message translates to:
  /// **'No specimens yet.'**
  String get specimenBoxEmpty;

  /// No description provided for @firstFreeInstant.
  ///
  /// In en, this message translates to:
  /// **'First one free'**
  String get firstFreeInstant;

  /// No description provided for @growHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How to get stronger'**
  String get growHowTitle;

  /// No description provided for @growHowBody.
  ///
  /// In en, this message translates to:
  /// **'This boss is hard to beat right now (about {time}). These help a lot:'**
  String growHowBody(String time);

  /// No description provided for @growHowBuff.
  ///
  /// In en, this message translates to:
  /// **'Turn on buffs — big gold & attack boost'**
  String get growHowBuff;

  /// No description provided for @growHowMail.
  ///
  /// In en, this message translates to:
  /// **'Mailbox — claim gifts & daily rewards'**
  String get growHowMail;

  /// No description provided for @growHowUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Recommended upgrade: {stat}'**
  String growHowUpgrade(String stat);

  /// No description provided for @growHowFight.
  ///
  /// In en, this message translates to:
  /// **'Fight anyway'**
  String get growHowFight;

  /// No description provided for @giftArrivedToast.
  ///
  /// In en, this message translates to:
  /// **'🎁 A surprise gift arrived! Claim it in the mailbox within 3 hours'**
  String get giftArrivedToast;

  /// No description provided for @giftExpiringToast.
  ///
  /// In en, this message translates to:
  /// **'🎁 Your surprise gift expires in {min} min — claim it in the mailbox'**
  String giftExpiringToast(int min);

  /// No description provided for @tourUpgrades.
  ///
  /// In en, this message translates to:
  /// **'Upgrade your stats with gold here. Buy the \"Top pick\" row first to grow fastest. Hold to buy repeatedly.'**
  String get tourUpgrades;

  /// No description provided for @tourStage.
  ///
  /// In en, this message translates to:
  /// **'Your current zone. Defeat 100 monsters to challenge the boss — beat it to open the next zone.'**
  String get tourStage;

  /// No description provided for @tourMission.
  ///
  /// In en, this message translates to:
  /// **'Missions. Tap to claim the reward when complete.'**
  String get tourMission;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourDone.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get tourDone;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @missionGuideHunt.
  ///
  /// In en, this message translates to:
  /// **'Your character hunts on its own. Tap the screen to hunt faster.'**
  String get missionGuideHunt;

  /// No description provided for @missionGuideUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Buy upgrades here to fill it. Start with the \"Recommended\" row.'**
  String get missionGuideUpgrade;

  /// No description provided for @missionGuideForge.
  ///
  /// In en, this message translates to:
  /// **'Tap the anvil to forge gear with 1 fossil. Each forge counts.'**
  String get missionGuideForge;

  /// No description provided for @missionGuideBoss.
  ///
  /// In en, this message translates to:
  /// **'Defeat 100 monsters to challenge the boss here.'**
  String get missionGuideBoss;

  /// 체력·맷집 강화 효과 — 일반 몬스터 한 대를 몇 번 맞아도 버티나(늘어나는 숫자로)
  ///
  /// In en, this message translates to:
  /// **'Survive {from} monster hits → {to}'**
  String upgradeFxSurvive(String from, String to);

  /// No description provided for @tabTourEquipScene.
  ///
  /// In en, this message translates to:
  /// **'A little catching game — your character chases wild bugs. Tap when the chance comes to catch one.'**
  String get tabTourEquipScene;

  /// No description provided for @tabTourEquipStats.
  ///
  /// In en, this message translates to:
  /// **'Your current stats including gear. They change right away when you swap gear.'**
  String get tabTourEquipStats;

  /// No description provided for @tabTourEquipGrid.
  ///
  /// In en, this message translates to:
  /// **'Gear slots. Tap a slot to see and swap the equipped item.'**
  String get tabTourEquipGrid;

  /// No description provided for @tabTourEquipAnvil.
  ///
  /// In en, this message translates to:
  /// **'Tap the anvil to forge an item with 1 fossil. New items stack above — tap to equip or sell.'**
  String get tabTourEquipAnvil;

  /// No description provided for @tabTourEquipGrade.
  ///
  /// In en, this message translates to:
  /// **'Raise the workshop grade to forge higher-grade gear. Costs gold and time.'**
  String get tabTourEquipGrade;

  /// No description provided for @tabTourEquipFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter — during auto forge, keep only the stats/grades you want and auto-sell the rest.'**
  String get tabTourEquipFilter;

  /// No description provided for @tabTourEquipRush.
  ///
  /// In en, this message translates to:
  /// **'Rush — spend jelly to forge faster for a while.'**
  String get tabTourEquipRush;

  /// No description provided for @tabTourEquipAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto — forges by itself while you have fossils.'**
  String get tabTourEquipAuto;

  /// No description provided for @tabTourStorageDex.
  ///
  /// In en, this message translates to:
  /// **'Collection — every bug type you have caught. Collect types for rewards.'**
  String get tabTourStorageDex;

  /// No description provided for @tabTourStorageMats.
  ///
  /// In en, this message translates to:
  /// **'Your materials — used for upgrades, training and breakthroughs.'**
  String get tabTourStorageMats;

  /// No description provided for @tabTourStorageCap.
  ///
  /// In en, this message translates to:
  /// **'Storage slots. When full, new bugs stop coming in — clean up or expand with jelly.'**
  String get tabTourStorageCap;

  /// No description provided for @tabTourStoragePets.
  ///
  /// In en, this message translates to:
  /// **'Equipped pets. Bugs equipped as pets hunt with you and raise attack and HP.'**
  String get tabTourStoragePets;

  /// No description provided for @tabTourStorageTools.
  ///
  /// In en, this message translates to:
  /// **'Cleanup tools — \"Rarity filter\" turns low bugs into materials on arrival, \"Auto dismantle\" cleans up at once.'**
  String get tabTourStorageTools;

  /// No description provided for @tabTourStorageGrid.
  ///
  /// In en, this message translates to:
  /// **'Your bugs. Tap one to equip it as a pet, feed it (raise rarity), extract it (nutrients and essence) or dismantle it.'**
  String get tabTourStorageGrid;

  /// No description provided for @tabTourStorageBreed.
  ///
  /// In en, this message translates to:
  /// **'Breeding — pair an adult male and female of the same species for an egg. It inherits traits.'**
  String get tabTourStorageBreed;

  /// No description provided for @tabTourStorageHatch.
  ///
  /// In en, this message translates to:
  /// **'Incubator — eggs go in and hatch automatically. See your new bugs here.'**
  String get tabTourStorageHatch;

  /// No description provided for @tabTourBattleTicket.
  ///
  /// In en, this message translates to:
  /// **'Duel tickets — 1 per match. They refill over time, with a few free refills a day.'**
  String get tabTourBattleTicket;

  /// No description provided for @tabTourBattleSquad.
  ///
  /// In en, this message translates to:
  /// **'Your 3-bug squad. Put adults here — they fight in order, matches 1·2·3.'**
  String get tabTourBattleSquad;

  /// No description provided for @tabTourBattleStart.
  ///
  /// In en, this message translates to:
  /// **'Start — pick an opponent in your league and duel. Wins give stars.'**
  String get tabTourBattleStart;

  /// No description provided for @tabTourBattleRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery room — injured bugs rest here (jelly heals instantly).'**
  String get tabTourBattleRecovery;

  /// No description provided for @tabTourBattleTraining.
  ///
  /// In en, this message translates to:
  /// **'Training — spend training points (earned as bugs grow) on attack, defense, HP and more.'**
  String get tabTourBattleTraining;

  /// No description provided for @tabTourBattleBoard.
  ///
  /// In en, this message translates to:
  /// **'League board — resets every Monday. Top 20% move up, bottom 20% move down.'**
  String get tabTourBattleBoard;

  /// No description provided for @tabTourShopTop.
  ///
  /// In en, this message translates to:
  /// **'Featured products. Your first purchase of each jelly pack gives double.'**
  String get tabTourShopTop;

  /// No description provided for @tabTourShopGacha.
  ///
  /// In en, this message translates to:
  /// **'Egg draw — spend jelly on bug eggs. Better grades than the wild, with a pity counter.'**
  String get tabTourShopGacha;

  /// No description provided for @tabTourShopExchange.
  ///
  /// In en, this message translates to:
  /// **'Exchange — trade jelly for gold or materials.'**
  String get tabTourShopExchange;

  /// No description provided for @tabTourSkillGacha.
  ///
  /// In en, this message translates to:
  /// **'Skill draw — get skill shards. One free draw a day.'**
  String get tabTourSkillGacha;

  /// No description provided for @tabTourSkillSweep.
  ///
  /// In en, this message translates to:
  /// **'Sweep — instantly get shards from bosses you have beaten. 3 free a day.'**
  String get tabTourSkillSweep;

  /// No description provided for @tabTourSkillGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade up — turn 10 spare shards into 1 wild shard of the next grade.'**
  String get tabTourSkillGrade;

  /// No description provided for @tabTourSkillShards.
  ///
  /// In en, this message translates to:
  /// **'Your skill shards — used to unlock and level skills.'**
  String get tabTourSkillShards;

  /// No description provided for @tabTourSkillSlots.
  ///
  /// In en, this message translates to:
  /// **'Equip slots — 2 at first, more as you reach new difficulties.'**
  String get tabTourSkillSlots;

  /// No description provided for @tabTourSkillList.
  ///
  /// In en, this message translates to:
  /// **'Skill list — tap to unlock, level up and equip. Equipped skills fire automatically while hunting.'**
  String get tabTourSkillList;

  /// No description provided for @tabTourFairyCompanion.
  ///
  /// In en, this message translates to:
  /// **'Your companion fairy. Its effect applies while hunting.'**
  String get tabTourFairyCompanion;

  /// No description provided for @tabTourFairyNest.
  ///
  /// In en, this message translates to:
  /// **'Nest — fairy eggs hatch here. When it\'s empty, the next egg goes in by itself.'**
  String get tabTourFairyNest;

  /// No description provided for @tabTourFairyGacha.
  ///
  /// In en, this message translates to:
  /// **'Fairy egg draw — spend jelly on fairy eggs.'**
  String get tabTourFairyGacha;

  /// No description provided for @tabTourFairyDex.
  ///
  /// In en, this message translates to:
  /// **'Fairy collection — types you have collected and rewards.'**
  String get tabTourFairyDex;

  /// No description provided for @tabTourFairyFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed — feed same-type fairies to raise the grade.'**
  String get tabTourFairyFeed;

  /// No description provided for @tabTourFairyRelease.
  ///
  /// In en, this message translates to:
  /// **'Dismantle — turn unneeded fairies into fairy dust, used to level fairies.'**
  String get tabTourFairyRelease;

  /// No description provided for @tabTourResearchCurrency.
  ///
  /// In en, this message translates to:
  /// **'Research costs. Research samples come from bosses and elites.'**
  String get tabTourResearchCurrency;

  /// No description provided for @tabTourResearchSlots.
  ///
  /// In en, this message translates to:
  /// **'Research slots. Tap an empty one to see a pick. Finished research applies right away and shows its result.'**
  String get tabTourResearchSlots;

  /// No description provided for @tabTourResearchTabs.
  ///
  /// In en, this message translates to:
  /// **'Research branches — hunting, growth, duel, gear, economy. Tap to switch.'**
  String get tabTourResearchTabs;

  /// No description provided for @tabTourResearchTree.
  ///
  /// In en, this message translates to:
  /// **'Research list — tap a card to start or level a research. Research is permanent.'**
  String get tabTourResearchTree;

  /// No description provided for @tabTourResearchAbyss.
  ///
  /// In en, this message translates to:
  /// **'Abyss — research that opens after clearing Extreme, paid with abyss spores.'**
  String get tabTourResearchAbyss;

  /// No description provided for @bugUpChip.
  ///
  /// In en, this message translates to:
  /// **'Raise'**
  String get bugUpChip;

  /// No description provided for @nutGradeNeed.
  ///
  /// In en, this message translates to:
  /// **'Essence needed {need} · You have {have}'**
  String nutGradeNeed(int need, int have);

  /// No description provided for @nutGradeShort.
  ///
  /// In en, this message translates to:
  /// **'Not enough essence. Extract bugs of the same species to get more.'**
  String get nutGradeShort;

  /// No description provided for @nutRarityNeed.
  ///
  /// In en, this message translates to:
  /// **'Nutrients to next rarity {need} · In the bag {have}'**
  String nutRarityNeed(int need, int have);

  /// No description provided for @nutRarityShort.
  ///
  /// In en, this message translates to:
  /// **'Not enough nutrients. Extract bugs of the same species to get more.'**
  String get nutRarityShort;

  /// No description provided for @nutPutToNext.
  ///
  /// In en, this message translates to:
  /// **'Add {n} nutrients → {name}'**
  String nutPutToNext(int n, String name);

  /// No description provided for @nutPutAll.
  ///
  /// In en, this message translates to:
  /// **'Add all {n} nutrients'**
  String nutPutAll(int n);

  /// No description provided for @nutExtractFill.
  ///
  /// In en, this message translates to:
  /// **'Extract {n} of the same species → {name}'**
  String nutExtractFill(int n, String name);

  /// No description provided for @nutExtractFillHead.
  ///
  /// In en, this message translates to:
  /// **'Bugs to extract'**
  String get nutExtractFillHead;

  /// No description provided for @nutPutDone.
  ///
  /// In en, this message translates to:
  /// **'Added {n} nutrients'**
  String nutPutDone(int n);

  /// No description provided for @extractAction.
  ///
  /// In en, this message translates to:
  /// **'Extract'**
  String get extractAction;

  /// No description provided for @extractTitle.
  ///
  /// In en, this message translates to:
  /// **'Extract'**
  String get extractTitle;

  /// No description provided for @extractBody.
  ///
  /// In en, this message translates to:
  /// **'This bug disappears and its value goes into the {name} bag. You can give it to another bug of the same species later.'**
  String extractBody(String name);

  /// No description provided for @extractGainNut.
  ///
  /// In en, this message translates to:
  /// **'Nutrients +{n} · for raising rarity'**
  String extractGainNut(int n);

  /// No description provided for @extractGainEss.
  ///
  /// In en, this message translates to:
  /// **'Essence +{n} · for raising grade'**
  String extractGainEss(int n);

  /// No description provided for @extractWarnHead.
  ///
  /// In en, this message translates to:
  /// **'You\'ve invested in this bug. Extracting it will lose:'**
  String get extractWarnHead;

  /// No description provided for @extractDone.
  ///
  /// In en, this message translates to:
  /// **'Extracted · Nutrients +{nut} · Essence +{ess}'**
  String extractDone(int nut, int ess);

  /// No description provided for @extractPinned.
  ///
  /// In en, this message translates to:
  /// **'Equipped, hatching, training or locked bugs can\'t be extracted'**
  String get extractPinned;

  /// No description provided for @extractEgg.
  ///
  /// In en, this message translates to:
  /// **'Eggs can be extracted after hatching'**
  String get extractEgg;

  /// No description provided for @disassembleBody.
  ///
  /// In en, this message translates to:
  /// **'Disassembling removes this bug and gives:'**
  String get disassembleBody;

  /// No description provided for @disassembleGainMat.
  ///
  /// In en, this message translates to:
  /// **'{n} materials (chitin, mineral or sap)'**
  String disassembleGainMat(int n);

  /// No description provided for @disassembleGainJelly.
  ///
  /// In en, this message translates to:
  /// **'Jelly +{n}'**
  String disassembleGainJelly(int n);

  /// No description provided for @disassembleNoEssence.
  ///
  /// In en, this message translates to:
  /// **'Disassembling gives no nutrients or essence. Extract instead to raise the same species.'**
  String get disassembleNoEssence;

  /// No description provided for @bagSummary.
  ///
  /// In en, this message translates to:
  /// **'Nutrients {nut} · Essence {ess}'**
  String bagSummary(int nut, int ess);

  /// No description provided for @extractVariantAgain.
  ///
  /// In en, this message translates to:
  /// **'Really extract the variant {name}?\nVariants can\'t be recovered.'**
  String extractVariantAgain(String name);

  /// No description provided for @researchBranchBonus.
  ///
  /// In en, this message translates to:
  /// **'Field bonus +{cur}% · All at Lv{next} → +{nextPct}% (lowest now Lv{low})'**
  String researchBranchBonus(String cur, int next, String nextPct, int low);

  /// No description provided for @researchBranchBonusMax.
  ///
  /// In en, this message translates to:
  /// **'Field bonus +{cur}% active · Field complete'**
  String researchBranchBonusMax(String cur);

  /// No description provided for @researchBranchBonusDuel.
  ///
  /// In en, this message translates to:
  /// **'Duel stats (attack, defense, HP, crit, grit) don\'t get the field bonus'**
  String get researchBranchBonusDuel;

  /// No description provided for @researchSheetBonus.
  ///
  /// In en, this message translates to:
  /// **'Includes field bonus +{pct}%'**
  String researchSheetBonus(String pct);

  /// No description provided for @researchFxTough.
  ///
  /// In en, this message translates to:
  /// **'Toughness +{n}%'**
  String researchFxTough(String n);

  /// No description provided for @researchFxNow.
  ///
  /// In en, this message translates to:
  /// **'In your current zone: {fx}'**
  String researchFxNow(String fx);

  /// No description provided for @researchDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Research complete!'**
  String get researchDoneTitle;

  /// No description provided for @researchDoneLevel.
  ///
  /// In en, this message translates to:
  /// **'{name} Lv{lv}'**
  String researchDoneLevel(String name, int lv);

  /// No description provided for @researchBranchStepUp.
  ///
  /// In en, this message translates to:
  /// **'Every {branch} research reached Lv{lv}! Field effects +{pct}%'**
  String researchBranchStepUp(String branch, int lv, String pct);

  /// No description provided for @researchThemeBar.
  ///
  /// In en, this message translates to:
  /// **'🔥 This week\'s theme: {branch} · research time −{pct}%'**
  String researchThemeBar(String branch, String pct);

  /// No description provided for @researchThemeLine.
  ///
  /// In en, this message translates to:
  /// **'Weekly theme ({branch}) — research time −{pct}%'**
  String researchThemeLine(String branch, String pct);

  /// No description provided for @researchInspiredLine.
  ///
  /// In en, this message translates to:
  /// **'✨ Inspiration — this level\'s time −{pct}%'**
  String researchInspiredLine(String pct);

  /// No description provided for @researchInspiredDone.
  ///
  /// In en, this message translates to:
  /// **'✨ Inspiration struck! Lv{lv} research time −{pct}%'**
  String researchInspiredDone(int lv, String pct);

  /// No description provided for @researchFxOnlineGold.
  ///
  /// In en, this message translates to:
  /// **'Active hunt gold'**
  String get researchFxOnlineGold;

  /// No description provided for @researchFxInheritChance.
  ///
  /// In en, this message translates to:
  /// **'Element & temper inherit'**
  String get researchFxInheritChance;

  /// No description provided for @researchFxFossilCost.
  ///
  /// In en, this message translates to:
  /// **'Fossil cost'**
  String get researchFxFossilCost;

  /// No description provided for @researchFxResearchCost.
  ///
  /// In en, this message translates to:
  /// **'Research gold/material cost'**
  String get researchFxResearchCost;

  /// No description provided for @researchFxDuelLeadAtk.
  ///
  /// In en, this message translates to:
  /// **'First fighter attack'**
  String get researchFxDuelLeadAtk;

  /// No description provided for @researchFxDuelAnchorHp.
  ///
  /// In en, this message translates to:
  /// **'Last fighter HP'**
  String get researchFxDuelAnchorHp;

  /// No description provided for @researchFxTraitDuelCrit.
  ///
  /// In en, this message translates to:
  /// **'Bloodline bug duel crit'**
  String get researchFxTraitDuelCrit;

  /// No description provided for @researchFxIdleMaterial.
  ///
  /// In en, this message translates to:
  /// **'Idle materials'**
  String get researchFxIdleMaterial;

  /// No description provided for @researchDoctrineTitle.
  ///
  /// In en, this message translates to:
  /// **'Crossroad Doctrines'**
  String get researchDoctrineTitle;

  /// No description provided for @researchDoctrineHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one per pair. Your first pick turns on right away; switching turns the current one off and the new one turns on after {hours} h.'**
  String researchDoctrineHint(String hours);

  /// No description provided for @researchDoctrineLocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at {name} Lv{level}'**
  String researchDoctrineLocked(String name, int level);

  /// No description provided for @researchDoctrineOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get researchDoctrineOn;

  /// No description provided for @researchDoctrineWaiting.
  ///
  /// In en, this message translates to:
  /// **'On in {time}'**
  String researchDoctrineWaiting(String time);

  /// No description provided for @researchDoctrinePick.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get researchDoctrinePick;

  /// No description provided for @researchDoctrineSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch doctrine'**
  String get researchDoctrineSwitchTitle;

  /// No description provided for @researchDoctrineSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'Switch to {name}? The current doctrine turns off now and {name} turns on in {hours} h. This pair has no effect meanwhile.'**
  String researchDoctrineSwitchBody(String name, String hours);

  /// No description provided for @researchDoctrineSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get researchDoctrineSwitch;

  /// No description provided for @researchDoctrineInstant.
  ///
  /// In en, this message translates to:
  /// **'Turn on now'**
  String get researchDoctrineInstant;

  /// No description provided for @researchDoctrineFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the doctrine. Check your connection and try again.'**
  String get researchDoctrineFailed;

  /// No description provided for @researchResonanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Resonance'**
  String get researchResonanceTitle;

  /// No description provided for @researchResonanceNeeds.
  ///
  /// In en, this message translates to:
  /// **'{a} · {b} both Lv{level}'**
  String researchResonanceNeeds(String a, String b, int level);

  /// No description provided for @researchKeystoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Keystone'**
  String get researchKeystoneTitle;

  /// No description provided for @researchKeystoneNeed.
  ///
  /// In en, this message translates to:
  /// **'Unlocks when every research in this field is Lv{level}+ (lowest now Lv{low})'**
  String researchKeystoneNeed(int level, int low);

  /// No description provided for @researchKeystoneOpen.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get researchKeystoneOpen;

  /// No description provided for @researchKeyAutoUpgradeDesc.
  ///
  /// In en, this message translates to:
  /// **'When on, buys the recommended upgrade whenever you have enough gold.'**
  String get researchKeyAutoUpgradeDesc;

  /// No description provided for @researchKeyBulkExtractDesc.
  ///
  /// In en, this message translates to:
  /// **'Extract every bug of the same species at once from the extract dialog (skips protected, invested, variant and higher-rarity bugs).'**
  String get researchKeyBulkExtractDesc;

  /// No description provided for @researchKeyDuelPresetsDesc.
  ///
  /// In en, this message translates to:
  /// **'Save up to 3 duel lineups and load them in one tap.'**
  String get researchKeyDuelPresetsDesc;

  /// No description provided for @researchKeyAutoStarDesc.
  ///
  /// In en, this message translates to:
  /// **'When on, starts star-ups automatically once materials are full and collects them when done.'**
  String get researchKeyAutoStarDesc;

  /// No description provided for @researchKeyAutoDailyDesc.
  ///
  /// In en, this message translates to:
  /// **'When on, collects the lunch and dinner rewards (including \'once more\'), the free skill draw and free boss sweeps as soon as they open (while the app is open).'**
  String get researchKeyAutoDailyDesc;

  /// No description provided for @researchKeystoneOnLabel.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get researchKeystoneOnLabel;

  /// No description provided for @duelPresetTitle.
  ///
  /// In en, this message translates to:
  /// **'Lineup presets'**
  String get duelPresetTitle;

  /// No description provided for @duelPresetHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to load · long-press to save the current lineup'**
  String get duelPresetHint;

  /// No description provided for @duelPresetSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to preset {n}'**
  String duelPresetSaved(int n);

  /// No description provided for @duelPresetLoaded.
  ///
  /// In en, this message translates to:
  /// **'Loaded preset {n}'**
  String duelPresetLoaded(int n);

  /// No description provided for @duelPresetEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty preset — long-press to save the current lineup'**
  String get duelPresetEmpty;

  /// No description provided for @extractAllSame.
  ///
  /// In en, this message translates to:
  /// **'All {n} of this species'**
  String extractAllSame(int n);

  /// No description provided for @extractAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Bulk extract'**
  String get extractAllTitle;

  /// No description provided for @extractAllBody.
  ///
  /// In en, this message translates to:
  /// **'Extract all {name} ({n}) at once? Protected, invested, variant and higher-rarity bugs are skipped.'**
  String extractAllBody(String name, int n);

  /// No description provided for @extractAllDone.
  ///
  /// In en, this message translates to:
  /// **'Extracted {n} bugs'**
  String extractAllDone(int n);

  /// No description provided for @researchFxSampleCost.
  ///
  /// In en, this message translates to:
  /// **'Research sample cost'**
  String get researchFxSampleCost;

  /// No description provided for @whatsNew29Extract.
  ///
  /// In en, this message translates to:
  /// **'Extract — extract bugs into that species\' nutrient and essence bags, then raise rarity or grade anytime with \'Raise\' on the bug\'s details'**
  String get whatsNew29Extract;

  /// No description provided for @whatsNew29Lab.
  ///
  /// In en, this message translates to:
  /// **'Lab — branch bonus when a whole branch is leveled evenly · a weekly research theme (−20% time) · occasional inspiration (−50% time)'**
  String get whatsNew29Lab;

  /// No description provided for @whatsNew29Doctrine.
  ///
  /// In en, this message translates to:
  /// **'Crossroad Doctrines — pick one side of 10 pairs (first pair of each field at research Lv5, the rest at Lv10) (switching takes 4 h) · two researches from different branches at Lv20 resonate'**
  String get whatsNew29Doctrine;

  /// No description provided for @whatsNew29Keystone.
  ///
  /// In en, this message translates to:
  /// **'Keystones — raise every research in a field to Lv15 for auto upgrade, bulk extract, lineup presets, auto star-up or auto daily freebies'**
  String get whatsNew29Keystone;

  /// No description provided for @whatsNew29Today.
  ///
  /// In en, this message translates to:
  /// **'Today\'s To-Do — the button under Missions collects lunch/dinner rewards, missions, the free skill draw and boss sweeps in one go'**
  String get whatsNew29Today;

  /// No description provided for @whatsNew29Abyss.
  ///
  /// In en, this message translates to:
  /// **'Abyss research — can now be finished instantly with jelly · higher levels take longer than before'**
  String get whatsNew29Abyss;

  /// No description provided for @bugUpChipMax.
  ///
  /// In en, this message translates to:
  /// **'MAX'**
  String get bugUpChipMax;

  /// No description provided for @rarityUpEgg.
  ///
  /// In en, this message translates to:
  /// **'Rarity can be raised after the egg hatches'**
  String get rarityUpEgg;

  /// No description provided for @researchDoctrinePickBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on {name}? If you switch to the other side later, it turns on after {hours} h.'**
  String researchDoctrinePickBody(String name, String hours);

  /// No description provided for @todayDailyTwice.
  ///
  /// In en, this message translates to:
  /// **'Includes the second claim'**
  String get todayDailyTwice;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'To-Do'**
  String get todayTitle;

  /// No description provided for @todaySub.
  ///
  /// In en, this message translates to:
  /// **'Everything you collect daily, in one place. Turn buffs on yourself.'**
  String get todaySub;

  /// No description provided for @todayOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens at {h}:00'**
  String todayOpensAt(String h);

  /// No description provided for @todayDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get todayDone;

  /// No description provided for @todayInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get todayInProgress;

  /// No description provided for @todaySkillDraw.
  ///
  /// In en, this message translates to:
  /// **'Free skill draw'**
  String get todaySkillDraw;

  /// No description provided for @todaySweep.
  ///
  /// In en, this message translates to:
  /// **'Free boss sweep'**
  String get todaySweep;

  /// No description provided for @todaySweepNoBoss.
  ///
  /// In en, this message translates to:
  /// **'Opens after you defeat a boss'**
  String get todaySweepNoBoss;

  /// No description provided for @todayBuffsOff.
  ///
  /// In en, this message translates to:
  /// **'{n} buffs off'**
  String todayBuffsOff(String n);

  /// No description provided for @todayBuffsGo.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get todayBuffsGo;

  /// No description provided for @todayClaimedTitle.
  ///
  /// In en, this message translates to:
  /// **'All collected!'**
  String get todayClaimedTitle;

  /// No description provided for @todayShards.
  ///
  /// In en, this message translates to:
  /// **'{n} skill shards'**
  String todayShards(String n);

  /// No description provided for @todayNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to collect right now'**
  String get todayNothing;

  /// No description provided for @todayAutoGot.
  ///
  /// In en, this message translates to:
  /// **'Auto-collected {n} daily freebies'**
  String todayAutoGot(String n);

  /// No description provided for @offlinePassMissed.
  ///
  /// In en, this message translates to:
  /// **'With the Entomologist Pass you\'d have earned +{gold} more gold · See pass'**
  String offlinePassMissed(String gold);

  /// No description provided for @shopFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s free gift'**
  String get shopFreeTitle;

  /// No description provided for @shopFreeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow'**
  String get shopFreeTomorrow;

  /// No description provided for @shopFreeGot.
  ///
  /// In en, this message translates to:
  /// **'Received: {what}'**
  String shopFreeGot(String what);

  /// No description provided for @firstGiftTitle.
  ///
  /// In en, this message translates to:
  /// **'First purchase gift'**
  String get firstGiftTitle;

  /// No description provided for @firstGiftBody.
  ///
  /// In en, this message translates to:
  /// **'Comes with your first purchase of any item: {what}'**
  String firstGiftBody(String what);

  /// No description provided for @firstGiftGot.
  ///
  /// In en, this message translates to:
  /// **'First purchase gift received: {what}'**
  String firstGiftGot(String what);

  /// No description provided for @tierBonusTitle.
  ///
  /// In en, this message translates to:
  /// **'New difficulty bonus! Jelly packs +{pct}%'**
  String tierBonusTitle(String pct);

  /// No description provided for @tierBonusLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String tierBonusLeft(String time);

  /// No description provided for @tierBonusLine.
  ///
  /// In en, this message translates to:
  /// **'New difficulty bonus! +{n} jelly'**
  String tierBonusLine(String n);

  /// No description provided for @todayShopGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get todayShopGo;

  /// No description provided for @tierBonusNote.
  ///
  /// In en, this message translates to:
  /// **'New difficulty bonus! For the next {hours} hours, jelly packs give {pct}% more jelly.'**
  String tierBonusNote(String hours, String pct);

  /// No description provided for @storeNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get storeNotYet;

  /// No description provided for @fundBuyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy now and get {n} jelly right away!'**
  String fundBuyNow(String n);

  /// No description provided for @fundNext.
  ///
  /// In en, this message translates to:
  /// **'{have} bosses collected · at {next}: {n} jelly'**
  String fundNext(String have, String next, String n);

  /// No description provided for @fundClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim {n} jelly'**
  String fundClaim(String n);

  /// No description provided for @fundClaimed.
  ///
  /// In en, this message translates to:
  /// **'Growth Fund: {n} jelly received!'**
  String fundClaimed(String n);

  /// No description provided for @fundAllDone.
  ///
  /// In en, this message translates to:
  /// **'All fund rewards claimed'**
  String get fundAllDone;

  /// No description provided for @piggyNow.
  ///
  /// In en, this message translates to:
  /// **'{n} / {cap} jelly saved — buy to collect it all'**
  String piggyNow(String n, String cap);

  /// No description provided for @piggyFull.
  ///
  /// In en, this message translates to:
  /// **'{n} jelly — full! Buy now so it can start filling again'**
  String piggyFull(String n);

  /// No description provided for @piggyLow.
  ///
  /// In en, this message translates to:
  /// **'{n} / {cap} jelly saved · buyable from {min}'**
  String piggyLow(String n, String cap, String min);

  /// No description provided for @seasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance · {day}/{max} check-ins'**
  String seasonTitle(String day, String max);

  /// No description provided for @seasonCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get seasonCheckIn;

  /// No description provided for @seasonChecked.
  ///
  /// In en, this message translates to:
  /// **'Check-in #{day} reward received!'**
  String seasonChecked(String day);

  /// No description provided for @seasonBacklog.
  ///
  /// In en, this message translates to:
  /// **'Buy the Attendance Pass now to instantly get pass rewards for your {days} check-ins this round (incl. {n} jelly)'**
  String seasonBacklog(String days, String n);

  /// No description provided for @seasonNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Available once attendance opens'**
  String get seasonNotOpen;

  /// No description provided for @jellyShortHaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Jelly you have'**
  String get jellyShortHaveLabel;

  /// No description provided for @attendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceTitle;

  /// No description provided for @attendanceProgress.
  ///
  /// In en, this message translates to:
  /// **'{day} / {max} check-ins'**
  String attendanceProgress(String day, String max);

  /// No description provided for @attendanceFreeCol.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get attendanceFreeCol;

  /// No description provided for @attendancePassCol.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get attendancePassCol;

  /// No description provided for @attendanceDay.
  ///
  /// In en, this message translates to:
  /// **'#{n}'**
  String attendanceDay(String n);

  /// No description provided for @attendanceCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get attendanceCheckIn;

  /// No description provided for @attendanceDone.
  ///
  /// In en, this message translates to:
  /// **'Checked in today'**
  String get attendanceDone;

  /// No description provided for @attendanceShopCan.
  ///
  /// In en, this message translates to:
  /// **'Check in today for your reward'**
  String get attendanceShopCan;

  /// No description provided for @attendanceShopDone.
  ///
  /// In en, this message translates to:
  /// **'Checked in today · see you tomorrow'**
  String get attendanceShopDone;

  /// No description provided for @fundDetail.
  ///
  /// In en, this message translates to:
  /// **'View reward table'**
  String get fundDetail;

  /// No description provided for @fundDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Growth Fund rewards'**
  String get fundDetailTitle;

  /// No description provided for @fundDetailNote.
  ///
  /// In en, this message translates to:
  /// **'{n} bosses collected so far. Each first-time zone boss kill adds one (counted per difficulty, {max} in all).'**
  String fundDetailNote(String n, String max);

  /// No description provided for @fundRowBoss.
  ///
  /// In en, this message translates to:
  /// **'{n} bosses'**
  String fundRowBoss(String n);

  /// No description provided for @fundGot.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get fundGot;

  /// No description provided for @fundReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get fundReady;

  /// No description provided for @fundInstant.
  ///
  /// In en, this message translates to:
  /// **'On purchase'**
  String get fundInstant;

  /// No description provided for @kotkBracketHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move, pinch to zoom'**
  String get kotkBracketHint;

  /// No description provided for @kotkBracketWhole.
  ///
  /// In en, this message translates to:
  /// **'Fit all'**
  String get kotkBracketWhole;

  /// No description provided for @kotkBracketZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get kotkBracketZoom;

  /// No description provided for @attendanceRoundNote.
  ///
  /// In en, this message translates to:
  /// **'Check in once a day · after {max} check-ins it starts over. There is no deadline, so missed days are fine. The Attendance Pass applies to the current round.'**
  String attendanceRoundNote(String max);

  /// No description provided for @todayClaimedOne.
  ///
  /// In en, this message translates to:
  /// **'Claimed!'**
  String get todayClaimedOne;

  /// No description provided for @attendanceRoundDone.
  ///
  /// In en, this message translates to:
  /// **'Round complete! Your next check-in starts a new round.'**
  String get attendanceRoundDone;

  /// No description provided for @attendanceNewRoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a new round?'**
  String get attendanceNewRoundTitle;

  /// No description provided for @attendanceNewRoundBody.
  ///
  /// In en, this message translates to:
  /// **'Once you start a new round, the Attendance Pass rewards from the last round (incl. {n} jelly) can no longer be claimed. Buy the Attendance Pass first if you want them.'**
  String attendanceNewRoundBody(String n);

  /// No description provided for @attendanceNewRoundGo.
  ///
  /// In en, this message translates to:
  /// **'Start new round'**
  String get attendanceNewRoundGo;

  /// No description provided for @attendancePassStrip.
  ///
  /// In en, this message translates to:
  /// **'Jelly + extras on every check-in · for one round ({max})'**
  String attendancePassStrip(String max);

  /// No description provided for @jellyShortBonus.
  ///
  /// In en, this message translates to:
  /// **'First buy +{n}'**
  String jellyShortBonus(String n);

  /// No description provided for @jellyShortTier.
  ///
  /// In en, this message translates to:
  /// **'Entry bonus +{n}'**
  String jellyShortTier(String n);

  /// No description provided for @whatsNew29Attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance — check in once a day for rewards · a round is 28 check-ins with no deadline, so missed days are fine'**
  String get whatsNew29Attendance;

  /// No description provided for @whatsNew29Shop.
  ///
  /// In en, this message translates to:
  /// **'Shop — today\'s free gift · first purchase gift · +30% jelly packs for 48 h after reaching a new difficulty · Growth Fund, Jelly Piggy Bank, Attendance Pass'**
  String get whatsNew29Shop;

  /// No description provided for @whatsNew29Polish.
  ///
  /// In en, this message translates to:
  /// **'Quality of life — buy jelly right from the Not enough jelly window · King of Kings bracket drawn as a tree · refreshed icons and window art'**
  String get whatsNew29Polish;

  /// No description provided for @shopSecToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s perks'**
  String get shopSecToday;

  /// No description provided for @shopSecPick.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get shopSecPick;

  /// No description provided for @shopSecSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend jelly'**
  String get shopSecSpend;

  /// No description provided for @shopSecJelly.
  ///
  /// In en, this message translates to:
  /// **'Jelly'**
  String get shopSecJelly;

  /// No description provided for @shopSecPass.
  ///
  /// In en, this message translates to:
  /// **'Passes'**
  String get shopSecPass;

  /// No description provided for @shopSecPack.
  ///
  /// In en, this message translates to:
  /// **'Packs'**
  String get shopSecPack;

  /// No description provided for @shopSecLook.
  ///
  /// In en, this message translates to:
  /// **'Looks'**
  String get shopSecLook;

  /// No description provided for @skillFreePickBanner.
  ///
  /// In en, this message translates to:
  /// **'First skill free! Pick any Common skill to unlock now'**
  String get skillFreePickBanner;

  /// No description provided for @skillFreePickGo.
  ///
  /// In en, this message translates to:
  /// **'Unlock free'**
  String get skillFreePickGo;

  /// No description provided for @skillFreePickTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock {name} for free'**
  String skillFreePickTitle(String name);

  /// No description provided for @skillFreePickBody.
  ///
  /// In en, this message translates to:
  /// **'Your first skill can be any Common skill, free. You can only pick once.'**
  String get skillFreePickBody;

  /// No description provided for @skillChainPop.
  ///
  /// In en, this message translates to:
  /// **'Combo!'**
  String get skillChainPop;

  /// No description provided for @skillChainFound.
  ///
  /// In en, this message translates to:
  /// **'New combo found! {a} → {b}'**
  String skillChainFound(String a, String b);

  /// No description provided for @skillGoalLeft.
  ///
  /// In en, this message translates to:
  /// **'Goal skill {name} · {n} more new boss(es)'**
  String skillGoalLeft(String name, String n);

  /// No description provided for @skillGoalReady.
  ///
  /// In en, this message translates to:
  /// **'Goal skill {name} · all shards collected'**
  String skillGoalReady(String name);

  /// No description provided for @skillGoalHintTab.
  ///
  /// In en, this message translates to:
  /// **'Tap a skill and set it as your goal: first boss kills will give its shards'**
  String get skillGoalHintTab;

  /// No description provided for @skillGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Set a goal skill in the Skills tab: first boss kills will give shards of that skill'**
  String get skillGoalHint;

  /// No description provided for @skillGoalSet.
  ///
  /// In en, this message translates to:
  /// **'Set as goal'**
  String get skillGoalSet;

  /// No description provided for @skillGoalClear.
  ///
  /// In en, this message translates to:
  /// **'Clear goal'**
  String get skillGoalClear;

  /// No description provided for @skillGoalBadge.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get skillGoalBadge;

  /// No description provided for @skillGoalSetDone.
  ///
  /// In en, this message translates to:
  /// **'First boss kills now give {name} shards'**
  String skillGoalSetDone(String name);

  /// No description provided for @skillErrGoalGrade.
  ///
  /// In en, this message translates to:
  /// **'You can pick this grade as a goal once you reach a higher difficulty'**
  String get skillErrGoalGrade;

  /// No description provided for @skillSetHunt.
  ///
  /// In en, this message translates to:
  /// **'Hunt set'**
  String get skillSetHunt;

  /// No description provided for @skillSetBoss.
  ///
  /// In en, this message translates to:
  /// **'Boss set'**
  String get skillSetBoss;

  /// No description provided for @skillSetBossSame.
  ///
  /// In en, this message translates to:
  /// **'Boss fights currently use your hunt set. Change anything here to create a separate boss set.'**
  String get skillSetBossSame;

  /// No description provided for @skillSetBossOwn.
  ///
  /// In en, this message translates to:
  /// **'Switches to this set when a boss fight starts'**
  String get skillSetBossOwn;

  /// No description provided for @skillSetReset.
  ///
  /// In en, this message translates to:
  /// **'Same as hunt'**
  String get skillSetReset;

  /// No description provided for @skillOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a slot to move it forward. Order creates combos.'**
  String get skillOrderHint;

  /// No description provided for @skillChainsButton.
  ///
  /// In en, this message translates to:
  /// **'Combos'**
  String get skillChainsButton;

  /// No description provided for @skillChainsTitle.
  ///
  /// In en, this message translates to:
  /// **'Skill combos'**
  String get skillChainsTitle;

  /// No description provided for @skillChainsBody.
  ///
  /// In en, this message translates to:
  /// **'After the skill in one slot is used, the skill in the next slot gets one stronger cast. Works with auto-cast too. Combos you trigger are recorded here.'**
  String get skillChainsBody;

  /// No description provided for @skillChainPower.
  ///
  /// In en, this message translates to:
  /// **'Power +{v}%'**
  String skillChainPower(String v);

  /// No description provided for @skillChainDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration +{v}%'**
  String skillChainDuration(String v);

  /// No description provided for @skillChainBlocked.
  ///
  /// In en, this message translates to:
  /// **'Power +{v}% per blocked hit (up to {n})'**
  String skillChainBlocked(String v, String n);

  /// No description provided for @skillChainMaterial.
  ///
  /// In en, this message translates to:
  /// **'Materials ×{v} from monsters finished by it'**
  String skillChainMaterial(String v);

  /// No description provided for @skillAbyssWeekly.
  ///
  /// In en, this message translates to:
  /// **'Boosted in the Abyss this week: {names} (×{x})'**
  String skillAbyssWeekly(String names, String x);

  /// No description provided for @skillForkPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a path'**
  String get skillForkPick;

  /// No description provided for @skillForkAt.
  ///
  /// In en, this message translates to:
  /// **'Lv.{lv} path'**
  String skillForkAt(String lv);

  /// No description provided for @skillForkLocked.
  ///
  /// In en, this message translates to:
  /// **'Opens at Lv.{lv}'**
  String skillForkLocked(String lv);

  /// No description provided for @skillForkWait.
  ///
  /// In en, this message translates to:
  /// **'Active in {time}'**
  String skillForkWait(String time);

  /// No description provided for @skillForkNote.
  ///
  /// In en, this message translates to:
  /// **'Your first pick is active right away. Changing it later is free but takes {h} hours.'**
  String skillForkNote(String h);

  /// No description provided for @skillForkConfirm.
  ///
  /// In en, this message translates to:
  /// **'Switch to {type}? This path has no effect for {h} hours.'**
  String skillForkConfirm(String type, String h);

  /// No description provided for @skillForkChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get skillForkChange;

  /// No description provided for @skillModPower.
  ///
  /// In en, this message translates to:
  /// **'Power +{v}%'**
  String skillModPower(String v);

  /// No description provided for @skillModBossPower.
  ///
  /// In en, this message translates to:
  /// **'Power +{v}% vs bosses'**
  String skillModBossPower(String v);

  /// No description provided for @skillModHuntPower.
  ///
  /// In en, this message translates to:
  /// **'Power +{v}% vs non-boss monsters'**
  String skillModHuntPower(String v);

  /// No description provided for @skillModLonger.
  ///
  /// In en, this message translates to:
  /// **'Duration +{v}%'**
  String skillModLonger(String v);

  /// No description provided for @skillModShorter.
  ///
  /// In en, this message translates to:
  /// **'Duration -{v}%'**
  String skillModShorter(String v);

  /// No description provided for @skillModCooldown.
  ///
  /// In en, this message translates to:
  /// **'Cooldown -{v}%'**
  String skillModCooldown(String v);

  /// No description provided for @skillModTiming.
  ///
  /// In en, this message translates to:
  /// **'Manual use only · timing bonus ×{v}'**
  String skillModTiming(String v);

  /// No description provided for @skillModReflect.
  ///
  /// In en, this message translates to:
  /// **'Reflected damage ×{v}'**
  String skillModReflect(String v);

  /// No description provided for @skillModRefund.
  ///
  /// In en, this message translates to:
  /// **'Cooldown refund ×{v}'**
  String skillModRefund(String v);

  /// No description provided for @skillModGuard.
  ///
  /// In en, this message translates to:
  /// **'Invulnerable for {v}s after reviving'**
  String skillModGuard(String v);

  /// No description provided for @skillModPets.
  ///
  /// In en, this message translates to:
  /// **'Always counts as {v} bugs'**
  String skillModPets(String v);

  /// No description provided for @skillModAutoReflect.
  ///
  /// In en, this message translates to:
  /// **'Reflects even on auto-cast'**
  String get skillModAutoReflect;

  /// No description provided for @skillTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Timing bonus (when you tap)'**
  String get skillTimeTitle;

  /// No description provided for @skillTimeBossHp.
  ///
  /// In en, this message translates to:
  /// **'Boss HP at {v}% or less'**
  String skillTimeBossHp(String v);

  /// No description provided for @skillTimeElite.
  ///
  /// In en, this message translates to:
  /// **'Against an elite monster'**
  String get skillTimeElite;

  /// No description provided for @skillTimeEliteHp.
  ///
  /// In en, this message translates to:
  /// **'Elite HP at {v}% or less'**
  String skillTimeEliteHp(String v);

  /// No description provided for @skillTimeFresh.
  ///
  /// In en, this message translates to:
  /// **'Within {v}s of a monster appearing'**
  String skillTimeFresh(String v);

  /// No description provided for @skillTimePets.
  ///
  /// In en, this message translates to:
  /// **'With all {v} bugs standing'**
  String skillTimePets(String v);

  /// No description provided for @skillTimeWindow.
  ///
  /// In en, this message translates to:
  /// **'Within {v}s before a bite'**
  String skillTimeWindow(String v);

  /// No description provided for @skillTimePower.
  ///
  /// In en, this message translates to:
  /// **'power ×{v}'**
  String skillTimePower(String v);

  /// No description provided for @skillTimeDuration.
  ///
  /// In en, this message translates to:
  /// **'duration ×{v}'**
  String skillTimeDuration(String v);

  /// No description provided for @skillTimeReflect.
  ///
  /// In en, this message translates to:
  /// **'reflects damage and cuts cooldown by {v}%'**
  String skillTimeReflect(String v);

  /// No description provided for @skillElementTitle.
  ///
  /// In en, this message translates to:
  /// **'Element bonus from your first bug'**
  String get skillElementTitle;

  /// No description provided for @skillElementNone.
  ///
  /// In en, this message translates to:
  /// **'Equip a bug to gain a bonus from its element'**
  String get skillElementNone;

  /// No description provided for @skillElementFire.
  ///
  /// In en, this message translates to:
  /// **'Burning damage for {s}s'**
  String skillElementFire(String s);

  /// No description provided for @skillElementWater.
  ///
  /// In en, this message translates to:
  /// **'Heals {v}% of max HP'**
  String skillElementWater(String v);

  /// No description provided for @skillElementWood.
  ///
  /// In en, this message translates to:
  /// **'Duration +{v}%'**
  String skillElementWood(String v);

  /// No description provided for @skillElementWoodBurst.
  ///
  /// In en, this message translates to:
  /// **'Power +{v}%'**
  String skillElementWoodBurst(String v);

  /// No description provided for @skillElementMetal.
  ///
  /// In en, this message translates to:
  /// **'For {s}s, damage dealt +{v}%'**
  String skillElementMetal(String s, String v);

  /// No description provided for @skillElementEarth.
  ///
  /// In en, this message translates to:
  /// **'For {s}s, damage taken -{v}%'**
  String skillElementEarth(String s, String v);

  /// No description provided for @skillTintTitle.
  ///
  /// In en, this message translates to:
  /// **'Effect color'**
  String get skillTintTitle;

  /// No description provided for @skillTintLocked.
  ///
  /// In en, this message translates to:
  /// **'At max level, spend spare shards to change its color'**
  String get skillTintLocked;

  /// No description provided for @skillTintNote.
  ///
  /// In en, this message translates to:
  /// **'{n} shards per color · looks only, no change in power'**
  String skillTintNote(String n);

  /// No description provided for @skillTintConfirm.
  ///
  /// In en, this message translates to:
  /// **'Get the {name} color for {n} shards?'**
  String skillTintConfirm(String name, String n);

  /// No description provided for @skillTintDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get skillTintDefault;

  /// No description provided for @skillDetailOpen.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get skillDetailOpen;

  /// No description provided for @guideSkillGoal.
  ///
  /// In en, this message translates to:
  /// **'Set a goal skill in its details and every shard from first boss kills goes to that skill. Reaching new difficulties lets you pick higher grades as goals.'**
  String get guideSkillGoal;

  /// No description provided for @guideSkillFork.
  ///
  /// In en, this message translates to:
  /// **'At Lv.5 and Lv.10 each skill offers a choice of two paths. Changing is free but takes {h} hours to activate.'**
  String guideSkillFork(String h);

  /// No description provided for @guideSkillChain.
  ///
  /// In en, this message translates to:
  /// **'Slot order matters: {n} hidden combos make the skill in the next slot stronger once after the one before it is used. Set up a separate boss set and it switches in automatically for boss fights.'**
  String guideSkillChain(String n);

  /// No description provided for @guideSkillTiming.
  ///
  /// In en, this message translates to:
  /// **'Tap a skill while its button shines for a timing bonus. Your first bug\'s element adds a small bonus to active skills, and two skills are boosted in the Abyss each week.'**
  String get guideSkillTiming;

  /// No description provided for @fairyHelper.
  ///
  /// In en, this message translates to:
  /// **'Helper fairy'**
  String get fairyHelper;

  /// No description provided for @fairyIsHelper.
  ///
  /// In en, this message translates to:
  /// **'Helper'**
  String get fairyIsHelper;

  /// No description provided for @fairyHelperHint.
  ///
  /// In en, this message translates to:
  /// **'Adds no stats, but casts its skill at {p}% power.'**
  String fairyHelperHint(String p);

  /// No description provided for @fairyHelperLocked.
  ///
  /// In en, this message translates to:
  /// **'Opens at {tier}'**
  String fairyHelperLocked(String tier);

  /// No description provided for @fairyHelperEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick a helper'**
  String get fairyHelperEmpty;

  /// No description provided for @fairyHelperSet.
  ///
  /// In en, this message translates to:
  /// **'Make helper'**
  String get fairyHelperSet;

  /// No description provided for @fairyHelperUnset.
  ///
  /// In en, this message translates to:
  /// **'Remove helper'**
  String get fairyHelperUnset;

  /// No description provided for @fairyErrand.
  ///
  /// In en, this message translates to:
  /// **'Errand'**
  String get fairyErrand;

  /// No description provided for @fairyErrandSend.
  ///
  /// In en, this message translates to:
  /// **'Send on an errand'**
  String get fairyErrandSend;

  /// No description provided for @fairyErrandGo.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get fairyErrandGo;

  /// No description provided for @fairyErrandHint.
  ///
  /// In en, this message translates to:
  /// **'Send {n} resting fairies and they return with gifts. They bring more when all of them are good at it.'**
  String fairyErrandHint(String n);

  /// No description provided for @fairyErrandBack.
  ///
  /// In en, this message translates to:
  /// **'They\'re back!'**
  String get fairyErrandBack;

  /// No description provided for @fairyErrandClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get fairyErrandClaim;

  /// No description provided for @fairyErrandGot.
  ///
  /// In en, this message translates to:
  /// **'Received · {items}'**
  String fairyErrandGot(String items);

  /// No description provided for @fairyErrandPick.
  ///
  /// In en, this message translates to:
  /// **'Fairies {n}/{max}'**
  String fairyErrandPick(String n, String max);

  /// No description provided for @fairyErrandAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto-pick'**
  String get fairyErrandAuto;

  /// No description provided for @fairyErrandGood.
  ///
  /// In en, this message translates to:
  /// **'Good at it'**
  String get fairyErrandGood;

  /// No description provided for @fairyErrandNeed.
  ///
  /// In en, this message translates to:
  /// **'Needs {n} resting fairies'**
  String fairyErrandNeed(String n);

  /// No description provided for @fairyErrandReward.
  ///
  /// In en, this message translates to:
  /// **'Reward · {items}'**
  String fairyErrandReward(String items);

  /// No description provided for @fairyErrandStone.
  ///
  /// In en, this message translates to:
  /// **'Random attribute stone ×{n}'**
  String fairyErrandStone(String n);

  /// No description provided for @fairyErrandAccel.
  ///
  /// In en, this message translates to:
  /// **'{t} accelerator ×{n}'**
  String fairyErrandAccel(String t, String n);

  /// No description provided for @fairyErrandDust.
  ///
  /// In en, this message translates to:
  /// **'Fairy dust ×{n}'**
  String fairyErrandDust(String n);

  /// No description provided for @fairyWish.
  ///
  /// In en, this message translates to:
  /// **'Wished fairy'**
  String get fairyWish;

  /// No description provided for @fairyWishNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get fairyWishNone;

  /// No description provided for @fairyWishHint.
  ///
  /// In en, this message translates to:
  /// **'From the next egg you place, the fairy you pick hatches {p}% of the time ({q}% without a pick). The others share the rest evenly.'**
  String fairyWishHint(String p, String q);

  /// No description provided for @fairyNextEgg.
  ///
  /// In en, this message translates to:
  /// **'Next egg'**
  String get fairyNextEgg;

  /// No description provided for @fairyNextAuto.
  ///
  /// In en, this message translates to:
  /// **'Fastest egg first'**
  String get fairyNextAuto;

  /// No description provided for @fairyNextOff.
  ///
  /// In en, this message translates to:
  /// **'Place by hand'**
  String get fairyNextOff;

  /// No description provided for @fairyNextNote.
  ///
  /// In en, this message translates to:
  /// **'Legendary eggs only go in by themselves if you reserve them.'**
  String get fairyNextNote;

  /// No description provided for @fairyNextClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get fairyNextClear;

  /// No description provided for @fairyNextPut.
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get fairyNextPut;

  /// No description provided for @fairyNestAuto.
  ///
  /// In en, this message translates to:
  /// **'Hatch the next egg automatically'**
  String get fairyNestAuto;

  /// No description provided for @fairyNewAuto.
  ///
  /// In en, this message translates to:
  /// **'Your first fairy joins you right away!'**
  String get fairyNewAuto;

  /// No description provided for @fairyNewNow.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get fairyNewNow;

  /// No description provided for @fairyBond.
  ///
  /// In en, this message translates to:
  /// **'Bond {n}/{max}'**
  String fairyBond(String n, String max);

  /// No description provided for @fairyBondNext.
  ///
  /// In en, this message translates to:
  /// **'{t} more hunting together to the next step'**
  String fairyBondNext(String t);

  /// No description provided for @fairyBondFull.
  ///
  /// In en, this message translates to:
  /// **'You are the best of friends'**
  String get fairyBondFull;

  /// No description provided for @fairyBondHint.
  ///
  /// In en, this message translates to:
  /// **'It gives no power. It opens new lines and gestures, and at the end you can name your fairy.'**
  String get fairyBondHint;

  /// No description provided for @fairyNameGive.
  ///
  /// In en, this message translates to:
  /// **'Give a name'**
  String get fairyNameGive;

  /// No description provided for @fairyNameHint.
  ///
  /// In en, this message translates to:
  /// **'Up to {n} letters · empty = original name'**
  String fairyNameHint(String n);

  /// No description provided for @fairyCastAuto.
  ///
  /// In en, this message translates to:
  /// **'Cast skills automatically'**
  String get fairyCastAuto;

  /// No description provided for @fairyCastAutoHint.
  ///
  /// In en, this message translates to:
  /// **'When off, tap the fairy while hunting to cast'**
  String get fairyCastAutoHint;

  /// No description provided for @fairyTapBonus.
  ///
  /// In en, this message translates to:
  /// **'Tap while hunting for ×{x} · {when}'**
  String fairyTapBonus(String x, String when);

  /// No description provided for @fairyWhenSelfHp.
  ///
  /// In en, this message translates to:
  /// **'Your HP at {v}% or less'**
  String fairyWhenSelfHp(String v);

  /// No description provided for @fairyWhenBig.
  ///
  /// In en, this message translates to:
  /// **'Against an elite or boss'**
  String get fairyWhenBig;

  /// No description provided for @fairyWhenBoost.
  ///
  /// In en, this message translates to:
  /// **'While tapping has you sped up'**
  String get fairyWhenBoost;

  /// No description provided for @fairyWhenPets.
  ///
  /// In en, this message translates to:
  /// **'With all your bugs standing'**
  String get fairyWhenPets;

  /// No description provided for @fairyErrLocked.
  ///
  /// In en, this message translates to:
  /// **'Not open yet'**
  String get fairyErrLocked;

  /// No description provided for @fairyErrErrand.
  ///
  /// In en, this message translates to:
  /// **'That fairy is on an errand — wait until it returns'**
  String get fairyErrErrand;

  /// No description provided for @fairyErrErrandBusy.
  ///
  /// In en, this message translates to:
  /// **'An errand is already under way'**
  String get fairyErrErrandBusy;

  /// No description provided for @fairyErrBadCount.
  ///
  /// In en, this message translates to:
  /// **'Pick the right number of fairies'**
  String get fairyErrBadCount;

  /// No description provided for @notifFairyNestTitle.
  ///
  /// In en, this message translates to:
  /// **'A fairy has hatched!'**
  String get notifFairyNestTitle;

  /// No description provided for @notifFairyNestBody.
  ///
  /// In en, this message translates to:
  /// **'A new fairy is waiting in the nest.'**
  String get notifFairyNestBody;

  /// No description provided for @notifFairyErrandTitle.
  ///
  /// In en, this message translates to:
  /// **'Your fairies are back!'**
  String get notifFairyErrandTitle;

  /// No description provided for @notifFairyErrandBody.
  ///
  /// In en, this message translates to:
  /// **'Come and collect what they brought.'**
  String get notifFairyErrandBody;

  /// No description provided for @guideFairyFun.
  ///
  /// In en, this message translates to:
  /// **'Tap your fairy while hunting to cast a ready skill; at the right moment it hits ×{x}. Hunting together builds a bond that opens new lines. Send {n} resting fairies on errands, and from {tier} a helper fairy casts its skill at {p}% power. Pick a wished fairy and it hatches {w}% of the time.'**
  String guideFairyFun(String x, String n, String tier, String p, String w);

  /// No description provided for @researchGoalName.
  ///
  /// In en, this message translates to:
  /// **'Goal · {name}'**
  String researchGoalName(String name);

  /// No description provided for @researchGoalNext.
  ///
  /// In en, this message translates to:
  /// **'{n} levels to go · next: {name}'**
  String researchGoalNext(String n, String name);

  /// No description provided for @researchGoalWait.
  ///
  /// In en, this message translates to:
  /// **'{n} levels to go · researching'**
  String researchGoalWait(String n);

  /// No description provided for @researchGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached! Tap to see it'**
  String get researchGoalReached;

  /// No description provided for @researchGoalSet.
  ///
  /// In en, this message translates to:
  /// **'Set as goal'**
  String get researchGoalSet;

  /// No description provided for @researchGoalClear.
  ///
  /// In en, this message translates to:
  /// **'Clear goal'**
  String get researchGoalClear;

  /// No description provided for @researchSlotPick.
  ///
  /// In en, this message translates to:
  /// **'See a pick'**
  String get researchSlotPick;

  /// No description provided for @researchShort.
  ///
  /// In en, this message translates to:
  /// **'Not enough: {list}'**
  String researchShort(String list);

  /// No description provided for @researchModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Research pace'**
  String get researchModeTitle;

  /// No description provided for @researchModeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get researchModeNormal;

  /// No description provided for @researchModeRush.
  ///
  /// In en, this message translates to:
  /// **'Rush'**
  String get researchModeRush;

  /// No description provided for @researchModeCareful.
  ///
  /// In en, this message translates to:
  /// **'Careful'**
  String get researchModeCareful;

  /// No description provided for @researchModeHint.
  ///
  /// In en, this message translates to:
  /// **'Time {t} · samples {s}'**
  String researchModeHint(String t, String s);

  /// No description provided for @researchNextLevel.
  ///
  /// In en, this message translates to:
  /// **'Start Lv{n}'**
  String researchNextLevel(String n);

  /// No description provided for @researchNextRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get researchNextRunning;

  /// No description provided for @researchDoctrineNew.
  ///
  /// In en, this message translates to:
  /// **'A new doctrine is ready — below the {branch} list'**
  String researchDoctrineNew(String branch);

  /// No description provided for @tabTourResearchExtras.
  ///
  /// In en, this message translates to:
  /// **'Growing a branch opens more below the list. Doctrines: pick one of two. Resonance: raise two researches together. Keystone: raise the whole branch.'**
  String get tabTourResearchExtras;

  /// No description provided for @guideResearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Research lab'**
  String get guideResearchTitle;

  /// No description provided for @guideResearchBody.
  ///
  /// In en, this message translates to:
  /// **'Research is permanent. There are five branches — hunting, growth, duel, gear and economy — paid with gold, materials, fossils, research samples and time. Finished research applies right away, and the lab shows you the results when you visit.'**
  String get guideResearchBody;

  /// No description provided for @guideResearchSamples.
  ///
  /// In en, this message translates to:
  /// **'Bosses and elites drop research samples. You start with one slot; Extreme and the Abyss each open one more (or buy one early with jelly).'**
  String get guideResearchSamples;

  /// No description provided for @guideResearchModes.
  ///
  /// In en, this message translates to:
  /// **'Choose a pace when you start. Rush: time {rt}, samples {rs}. Careful: time {ct}, samples {cs}.'**
  String guideResearchModes(String rt, String rs, String ct, String cs);

  /// No description provided for @guideResearchBonus.
  ///
  /// In en, this message translates to:
  /// **'Each week one branch is the theme and takes {theme} less time. Whenever every research in a branch reaches Lv{steps}, that branch gets stronger (duel stats excluded).'**
  String guideResearchBonus(String theme, String steps);

  /// No description provided for @guideResearchDoctrine.
  ///
  /// In en, this message translates to:
  /// **'A doctrine is a fork: only one of the two is active. The first in each branch opens at Lv{lv}. Switching is free but takes {hours} hours.'**
  String guideResearchDoctrine(String lv, String hours);

  /// No description provided for @guideResearchKeystone.
  ///
  /// In en, this message translates to:
  /// **'Resonance turns on by itself when two researches from different branches both reach Lv{r}. A keystone opens when every research in a branch reaches Lv{k} and adds a convenience such as auto-upgrade. Set a doctrine or keystone as your goal and the lab tells you what to research next.'**
  String guideResearchKeystone(String r, String k);

  /// No description provided for @gradeUpReady.
  ///
  /// In en, this message translates to:
  /// **'Grade ↑'**
  String get gradeUpReady;

  /// No description provided for @gradeUpPotionTip.
  ///
  /// In en, this message translates to:
  /// **'Add {n} potions'**
  String gradeUpPotionTip(String n);

  /// No description provided for @titleGotTitle.
  ///
  /// In en, this message translates to:
  /// **'New title earned!'**
  String get titleGotTitle;

  /// No description provided for @titleGotMore.
  ///
  /// In en, this message translates to:
  /// **'You also earned {n} more — see My profile → Achievements.'**
  String titleGotMore(String n);

  /// No description provided for @titleWear.
  ///
  /// In en, this message translates to:
  /// **'Wear it'**
  String get titleWear;

  /// No description provided for @titleNearest.
  ///
  /// In en, this message translates to:
  /// **'Almost there · {name} {n}/{goal}'**
  String titleNearest(String name, String n, String goal);

  /// No description provided for @wildWishNone.
  ///
  /// In en, this message translates to:
  /// **'Pick a wanted bug and it hatches from {pct} of wild eggs. Tap a bug to choose.'**
  String wildWishNone(String pct);

  /// No description provided for @wildWishOn.
  ///
  /// In en, this message translates to:
  /// **'Wanted · {name} ({pct} of wild eggs)'**
  String wildWishOn(String name, String pct);

  /// No description provided for @wildWishSet.
  ///
  /// In en, this message translates to:
  /// **'Set as wanted'**
  String get wildWishSet;

  /// No description provided for @wildWishClear.
  ///
  /// In en, this message translates to:
  /// **'Stop looking'**
  String get wildWishClear;

  /// No description provided for @wildWishLater.
  ///
  /// In en, this message translates to:
  /// **'Appears in the wild from Normal'**
  String get wildWishLater;

  /// No description provided for @breedOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'This week’s breeding order'**
  String get breedOrderTitle;

  /// No description provided for @breedOrderWant.
  ///
  /// In en, this message translates to:
  /// **'{element} · {temperament} {name}'**
  String breedOrderWant(String element, String temperament, String name);

  /// No description provided for @breedOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Breed one and raise it to an adult for the reward. You keep the bug. If both parents share an element or temper, so does the child.'**
  String get breedOrderHint;

  /// No description provided for @breedOrderClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get breedOrderClaim;

  /// No description provided for @breedOrderDone.
  ///
  /// In en, this message translates to:
  /// **'Done for this week! A new order arrives Monday 9:00 KST.'**
  String get breedOrderDone;

  /// No description provided for @breedOrderGot.
  ///
  /// In en, this message translates to:
  /// **'Order reward claimed!'**
  String get breedOrderGot;

  /// No description provided for @abyssBlessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Abyss Blessings'**
  String get abyssBlessingTitle;

  /// No description provided for @abyssBlessingBody.
  ///
  /// In en, this message translates to:
  /// **'Pick one card for every {n} floors cleared this week. Blessings work only in this week\'s Abyss and can\'t be changed.'**
  String abyssBlessingBody(int n);

  /// No description provided for @abyssBlessingFloor.
  ///
  /// In en, this message translates to:
  /// **'Floor {floor} blessing'**
  String abyssBlessingFloor(int floor);

  /// No description provided for @abyssBlessingPending.
  ///
  /// In en, this message translates to:
  /// **'{n} Abyss blessings to pick'**
  String abyssBlessingPending(int n);

  /// No description provided for @abyssBlessingOwned.
  ///
  /// In en, this message translates to:
  /// **'Blessings this week: {n}'**
  String abyssBlessingOwned(int n);

  /// No description provided for @specimenBoxBonus.
  ///
  /// In en, this message translates to:
  /// **'Specimen memory: hunting attack & HP +{now}% (max +{max}% · {cap} specimens)'**
  String specimenBoxBonus(String now, String max, int cap);

  /// No description provided for @boardFewAbyss.
  ///
  /// In en, this message translates to:
  /// **'{n} in the Abyss this week — full rank rewards at {full}'**
  String boardFewAbyss(int n, int full);

  /// No description provided for @boardFewAbyssNone.
  ///
  /// In en, this message translates to:
  /// **'{n} in the Abyss this week — no rank rewards below {min}'**
  String boardFewAbyssNone(int n, int min);

  /// No description provided for @practiceCounted.
  ///
  /// In en, this message translates to:
  /// **'Counted toward today\'s duels (no stars or injuries)'**
  String get practiceCounted;

  /// No description provided for @practiceCountsNow.
  ///
  /// In en, this message translates to:
  /// **'Practice duels count toward the duel chest and festival for now. Tap an opponent on the board.'**
  String get practiceCountsNow;

  /// No description provided for @battleNeedBugsHow.
  ///
  /// In en, this message translates to:
  /// **'Eggs hatch in the incubator and grow into adults that can duel'**
  String get battleNeedBugsHow;

  /// No description provided for @battleGoStorage.
  ///
  /// In en, this message translates to:
  /// **'See my bugs'**
  String get battleGoStorage;

  /// No description provided for @todayGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get todayGo;

  /// No description provided for @tierBonusOnlyUsed.
  ///
  /// In en, this message translates to:
  /// **'Applies to packs whose first-purchase double is used'**
  String get tierBonusOnlyUsed;

  /// No description provided for @gachaDrawFree.
  ///
  /// In en, this message translates to:
  /// **'Draw 1 · first one free'**
  String get gachaDrawFree;

  /// No description provided for @whatsNew31Guild.
  ///
  /// In en, this message translates to:
  /// **'Guilds are open — create or join one and grow together'**
  String get whatsNew31Guild;

  /// No description provided for @whatsNew31Mission.
  ///
  /// In en, this message translates to:
  /// **'Guild missions — up to 3 guildmates can help with the hard ones'**
  String get whatsNew31Mission;

  /// No description provided for @whatsNew31Boss.
  ///
  /// In en, this message translates to:
  /// **'Guild boss — take it down together and earn guild coins'**
  String get whatsNew31Boss;

  /// No description provided for @whatsNew31Shop.
  ///
  /// In en, this message translates to:
  /// **'Check-ins, guild shop, guild buffs and guild gifts make you a little stronger every day'**
  String get whatsNew31Shop;

  /// No description provided for @whatsNew31Chat.
  ///
  /// In en, this message translates to:
  /// **'Chat translation — messages in other languages appear in yours'**
  String get whatsNew31Chat;

  /// No description provided for @whatsNew33Incubator.
  ///
  /// In en, this message translates to:
  /// **'If your incubator is idle, it now tells you why and how to fix it'**
  String get whatsNew33Incubator;

  /// No description provided for @whatsNew33Tidy.
  ///
  /// In en, this message translates to:
  /// **'Tidy up now covers bugs you already had, freeing up storage'**
  String get whatsNew33Tidy;

  /// No description provided for @whatsNew33Chat.
  ///
  /// In en, this message translates to:
  /// **'Chat: you can unblock users, and spamming gets you muted for a while'**
  String get whatsNew33Chat;

  /// No description provided for @whatsNew32Abyss.
  ///
  /// In en, this message translates to:
  /// **'Many more materials in the Abyss — and the deeper you go, the more you get'**
  String get whatsNew32Abyss;

  /// No description provided for @whatsNew32Idle.
  ///
  /// In en, this message translates to:
  /// **'Materials gathered while you\'re away now grow with your hunting ground'**
  String get whatsNew32Idle;

  /// No description provided for @whatsNew32Mission.
  ///
  /// In en, this message translates to:
  /// **'Once you\'ve reached Extreme, you can swap upgrade missions for free'**
  String get whatsNew32Mission;

  /// No description provided for @whatsNew30Hatch.
  ///
  /// In en, this message translates to:
  /// **'Auto-hatch — eggs go in and hatch by themselves. Tidy up new bugs all at once'**
  String get whatsNew30Hatch;

  /// No description provided for @whatsNew30Bugs.
  ///
  /// In en, this message translates to:
  /// **'10 new species · bug of the week · collection set bonuses · bosses give an egg the first time'**
  String get whatsNew30Bugs;

  /// No description provided for @whatsNew30Boss.
  ///
  /// In en, this message translates to:
  /// **'World Boss — fight one giant boss together each week and share the chests'**
  String get whatsNew30Boss;

  /// No description provided for @whatsNew30Festival.
  ///
  /// In en, this message translates to:
  /// **'Collect acorns in the Forest Festival, and open a duel chest with 3 duels a day'**
  String get whatsNew30Festival;

  /// No description provided for @whatsNew30Skill.
  ///
  /// In en, this message translates to:
  /// **'Skills — target skill, timing bonuses, chains, branches and a boss set'**
  String get whatsNew30Skill;

  /// No description provided for @whatsNew30Fairy.
  ///
  /// In en, this message translates to:
  /// **'Fairies — errands, bonds, a helper, and tap-to-use skills'**
  String get whatsNew30Fairy;

  /// No description provided for @whatsNew30Growth.
  ///
  /// In en, this message translates to:
  /// **'Upgrade forks, Abyss blessings, research modes and goals · finished research applies by itself'**
  String get whatsNew30Growth;

  /// No description provided for @whatsNew30Change.
  ///
  /// In en, this message translates to:
  /// **'Changes — fewer eggs drop while hunting · gifts and daily rewards give less gold, but zones go faster · duel research is weaker and there are now 3 leagues'**
  String get whatsNew30Change;

  /// No description provided for @guildGift.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get guildGift;

  /// No description provided for @guildGiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Guild gift box'**
  String get guildGiftTitle;

  /// No description provided for @guildGiftNote.
  ///
  /// In en, this message translates to:
  /// **'When a guildmate makes a real-money purchase in the shop, everyone gets a box. Claim up to {max} a day, within {days} days.'**
  String guildGiftNote(int max, int days);

  /// No description provided for @guildGiftFrom.
  ///
  /// In en, this message translates to:
  /// **'Gift from {name}'**
  String guildGiftFrom(String name);

  /// No description provided for @guildGiftAnon.
  ///
  /// In en, this message translates to:
  /// **'Gift from a guildmate'**
  String get guildGiftAnon;

  /// No description provided for @guildGiftMine.
  ///
  /// In en, this message translates to:
  /// **'Gift from you'**
  String get guildGiftMine;

  /// No description provided for @guildGiftShowName.
  ///
  /// In en, this message translates to:
  /// **'Show my name'**
  String get guildGiftShowName;

  /// No description provided for @guildGiftHideName.
  ///
  /// In en, this message translates to:
  /// **'Hide my name'**
  String get guildGiftHideName;

  /// No description provided for @guildGiftEmpty.
  ///
  /// In en, this message translates to:
  /// **'No gifts yet'**
  String get guildGiftEmpty;

  /// No description provided for @guildGiftClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim all'**
  String get guildGiftClaim;

  /// No description provided for @guildGiftNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to claim right now'**
  String get guildGiftNothing;

  /// No description provided for @guildGiftLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve claimed today\'s limit'**
  String get guildGiftLimit;

  /// No description provided for @guildPassNow.
  ///
  /// In en, this message translates to:
  /// **'Active Guild Passes: {n}'**
  String guildPassNow(int n);

  /// No description provided for @guildPassReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to claim: {list}'**
  String guildPassReady(String list);

  /// No description provided for @guildPassLeft.
  ///
  /// In en, this message translates to:
  /// **'Your Guild Pass: {d}d left'**
  String guildPassLeft(int d);

  /// No description provided for @guildPassBuy.
  ///
  /// In en, this message translates to:
  /// **'Get Guild Pass {price}'**
  String guildPassBuy(String price);

  /// No description provided for @guildPassNeedGuild.
  ///
  /// In en, this message translates to:
  /// **'Join a guild first to buy this'**
  String get guildPassNeedGuild;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
