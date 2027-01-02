// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Bug Champ';

  @override
  String get navHome => 'Home';

  @override
  String get navCollect => 'Collect';

  @override
  String get navStorage => 'Storage';

  @override
  String get navStorageShort => 'Storage';

  @override
  String get navBattle => 'Battle';

  @override
  String get battleTitle => 'Bug Duel';

  @override
  String battleTrophies(int n) {
    return 'Stars $n';
  }

  @override
  String get battleMyTeam => 'My Team (3)';

  @override
  String get autoBattleRunning => 'Auto battle in progress';

  @override
  String get battleStart => 'Start Battle';

  @override
  String get battleNeedBugs => 'You need adult bugs to duel';

  @override
  String get battlePickTitle => 'Choose a bug (adult)';

  @override
  String get battleEmptySlot => 'Empty';

  @override
  String get battleWin => 'Victory!';

  @override
  String get battleLose => 'Defeat…';

  @override
  String get battleDraw => 'Draw';

  @override
  String get battleReward => 'Reward';

  @override
  String get battleVs => 'VS';

  @override
  String get battleRestrain => 'Super effective!';

  @override
  String get battleFoe => 'Opponent';

  @override
  String get battleLog => 'Battle log';

  @override
  String get battleAgain => 'Duel again';

  @override
  String get battleTeamEmpty => 'Add bugs to your team';

  @override
  String get battleSkip => 'Skip';

  @override
  String battleHpPct(String v) {
    return 'HP $v%';
  }

  @override
  String get battleAuto => 'Auto Battle';

  @override
  String get battleManual => 'Manual Battle';

  @override
  String get battleManualDesc => 'Mind games — pick every move';

  @override
  String get battleYourMove => 'Choose your move';

  @override
  String get battleEnergy => 'Energy';

  @override
  String get battleClashWin => 'You read them!';

  @override
  String get battleClashLose => 'Caught off guard';

  @override
  String get battleClashEven => 'Feeling it out';

  @override
  String get injuryTitle => 'Recovering';

  @override
  String get injuryDesc => 'Can\'t be fielded in a duel until healed';

  @override
  String injuryHealJelly(int n) {
    return 'Heal now for $n jelly';
  }

  @override
  String get notEnoughJelly => 'Not enough jelly';

  @override
  String get scoutBoard => 'Scout Board';

  @override
  String get scoutRefresh => 'Refresh';

  @override
  String get scoutRefreshFree => 'Refresh (free)';

  @override
  String scoutRefreshJelly(int n) {
    return 'Refresh ($n jelly)';
  }

  @override
  String get scoutRefreshDone => 'No refreshes left';

  @override
  String get scoutEasy => 'Weak';

  @override
  String get scoutEven => 'Even';

  @override
  String get scoutHard => 'Strong';

  @override
  String get leagueBronze => 'Bronze';

  @override
  String get leagueSilver => 'Silver';

  @override
  String get leagueGold => 'Gold';

  @override
  String get leaguePlatinum => 'Platinum';

  @override
  String get leagueDiamond => 'Diamond';

  @override
  String leagueToNext(int n, String name) {
    return '$n🏆 to $name';
  }

  @override
  String get leagueMaxRank => 'Top rank';

  @override
  String get leagueClaimReward => 'Claim promotion';

  @override
  String get leaguePromoTitle => 'Promotion Reward';

  @override
  String get seasonEndTitle => 'Season Over!';

  @override
  String seasonPeak(String name) {
    return 'Rank at close: $name';
  }

  @override
  String seasonTrophyReset(int from, int to) {
    return 'Stars $from → $to';
  }

  @override
  String seasonEndsIn(String time) {
    return 'Season $time left';
  }

  @override
  String get synergyLabel => 'Synergy';

  @override
  String get synergyHint =>
      'Place 2+ bugs · when a bug powers up the one behind it your team gets stronger (order matters)';

  @override
  String get teamReorderHint => 'Drag to reorder';

  @override
  String get leagueSeasonTitle => 'League · Season';

  @override
  String get modeManual => 'Throw';

  @override
  String get modeAuto => 'Quick';

  @override
  String get opponentWild => 'Wild';

  @override
  String get opponentPick => 'Pick Opponent';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountAnonymous => 'You\'re on a temporary device account';

  @override
  String accountSignedIn(String email) {
    return 'Signed in as $email';
  }

  @override
  String get accountSignIn => 'Sign in with Google';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteTitle => 'Delete your account?';

  @override
  String accountDeleteBody(String word) {
    return 'All bugs, currency, duel records and pairing records will be gone for good.\n\nType «$word» below to confirm.';
  }

  @override
  String get accountDeleteWord => 'DELETE';

  @override
  String get accountDeleteConfirm => 'Delete permanently';

  @override
  String get accountDeleteDone => 'Your account and data were deleted';

  @override
  String get accountDeleteFailed =>
      'Couldn\'t delete. Please try again shortly';

  @override
  String get accountDeleteOffline =>
      'Can\'t delete without an online connection';

  @override
  String get accountDeleteWarnPurchase =>
      'Purchases are not refunded and cannot be restored afterwards.';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignedOut => 'Signed out';

  @override
  String get accountSignOutTitle => 'Sign out?';

  @override
  String get accountSignOutBody =>
      'Your progress is saved to your account. After signing out this device starts fresh; sign in with the same account to get your progress back.';

  @override
  String get accountSignOutUploadFailed =>
      'Could not save to the server, so sign-out was cancelled. Please try again shortly';

  @override
  String get accountSignInFailed => 'Sign-in failed';

  @override
  String get accountWhy =>
      'Sign in to keep your progress when you change phones.';

  @override
  String get accountUnavailable => 'Sign-in isn\'t available in this build';

  @override
  String get accountAnonRisk =>
      'Without signing in, your progress can\'t be recovered if you switch devices or delete the app.';

  @override
  String get loginNudge => 'Guest · Log in';

  @override
  String get accountSyncTitle => 'Which progress do you want?';

  @override
  String get accountSyncBody =>
      'This account already has saved progress. Choose which one to keep.';

  @override
  String get accountKeepDevice => 'This device';

  @override
  String get accountUseCloud => 'Load saved';

  @override
  String get cloudTitle => 'Cloud Backup';

  @override
  String get cloudBackup => 'Back up';

  @override
  String get cloudRestore => 'Restore';

  @override
  String get cloudBackupDone => 'Backed up to the cloud';

  @override
  String get cloudRestoreDone => 'Restored from backup';

  @override
  String get cloudRestoreConfirm =>
      'This overwrites your current progress with the backup. It cannot be undone.';

  @override
  String get cloudFailed => 'Failed. Please try again in a moment';

  @override
  String get cloudNoBackup => 'No backup yet';

  @override
  String cloudLastBackup(String when) {
    return 'Last backup: $when';
  }

  @override
  String get cloudUnavailable => 'Backup unavailable — no online connection';

  @override
  String get cloudAnonWarning =>
      'You\'re on a temporary device account, so deleting the app also loses the backup. Sign in to keep your progress across devices.';

  @override
  String get tabCraft => 'Craft';

  @override
  String get tabStore => 'Shop';

  @override
  String get adNotReady =>
      'No ad is ready right now. Please try again in a moment';

  @override
  String get adDismissed => 'Watch the full ad to get the reward';

  @override
  String get adFailed => 'Couldn\'t load the ad';

  @override
  String get adLoading => 'Loading ad…';

  @override
  String get storeOwned => 'Owned';

  @override
  String get storeRestore => 'Restore purchases';

  @override
  String get storeRestoreDone => 'Purchases restored';

  @override
  String storeBought(String name) {
    return '$name purchased!';
  }

  @override
  String get storeFailed => 'Purchase failed';

  @override
  String get storeCanceled => 'Purchase canceled';

  @override
  String get storePending =>
      'Confirming your payment. It will be granted automatically. If it hasn\'t arrived in a few minutes, tap Restore purchases in the shop';

  @override
  String get storeUnavailable =>
      'In-app purchases aren\'t available on this device';

  @override
  String get storeNotRegistered => 'This item isn\'t on sale yet';

  @override
  String get storeDevMode =>
      'Dev mode — no real payment; items are granted immediately';

  @override
  String storePassLeft(int days) {
    return '$days days left';
  }

  @override
  String get storePurchased => 'Purchased';

  @override
  String get storeStorageFull =>
      'Your storage is full, so the bonus egg can\'t be added. Free up a slot before buying.';

  @override
  String get storeWeeklyDone => 'Done this week';

  @override
  String get storeWeeklyNext => 'Available again next Monday at 09:00 (KST)';

  @override
  String get biomeForest => 'Forest';

  @override
  String get biomeVolcano => 'Lava Cave';

  @override
  String get biomeBadlands => 'Badlands';

  @override
  String get biomeCity => 'Ruined City';

  @override
  String get biomeDeep => 'Deep Sea';

  @override
  String locationAffinity(String element) {
    return '$element bugs boosted';
  }

  @override
  String get breedingTitle => 'Breeding';

  @override
  String breedingSlotsLabel(int used, int cap) {
    return '$used/$cap';
  }

  @override
  String get breedingNew => 'New breeding';

  @override
  String get breedingPickMother => 'Pick mother (♀ adult)';

  @override
  String get breedingPickFather => 'Pick father (♂ · same species)';

  @override
  String get breedingNoFemales => 'No breedable ♀ adults';

  @override
  String get breedingNoMate => 'No same-species ♂ adult';

  @override
  String get breedingInProgress => 'Laying eggs';

  @override
  String breedCooldownLeft(Object time) {
    return 'Ready in $time';
  }

  @override
  String get breedingGotEgg => 'Got an egg! Raise it in the incubator';

  @override
  String get leaderboardLocalNote => 'Local ranking · online sync coming';

  @override
  String get leaderboardOnlineNote => 'Online ranking · live';

  @override
  String get backendOnline => 'Online';

  @override
  String get backendLocal => 'Local';

  @override
  String get backendServer => 'Server';

  @override
  String settingsBuildLabel(String label) {
    return 'Build $label';
  }

  @override
  String get rankKindTrophies => 'Stars';

  @override
  String get leaderboardUnranked => 'Unranked';

  @override
  String get rankKindLevel => 'Level';

  @override
  String get rankKindStage => 'Progress';

  @override
  String leaderboardMyRank(int n) {
    return 'My rank #$n';
  }

  @override
  String get stanceAttack => 'Attack';

  @override
  String get stanceDefend => 'Defend';

  @override
  String get stanceHeal => 'Heal';

  @override
  String get elementFire => 'Fire';

  @override
  String get elementWater => 'Water';

  @override
  String get elementWood => 'Wood';

  @override
  String get elementMetal => 'Metal';

  @override
  String get elementEarth => 'Earth';

  @override
  String get homeTitle => 'Traps';

  @override
  String get homeMaterialsTitle => 'Materials';

  @override
  String slotLabel(int index) {
    return 'Slot $index';
  }

  @override
  String get slotEmpty => 'Empty';

  @override
  String get slotInstallCta => 'Install a trap';

  @override
  String elapsedLabel(String duration) {
    return 'Elapsed $duration / max 8h';
  }

  @override
  String get collectButton => 'Claim';

  @override
  String collectResultSnack(int materialCount, int bugCount) {
    return 'Got $materialCount materials, $bugCount bugs!';
  }

  @override
  String get collectNothingSnack => 'Nothing to collect yet';

  @override
  String get homeYard => 'My Yard';

  @override
  String get collecting => 'Collecting';

  @override
  String get readyLabel => 'Ready';

  @override
  String get collectAll => 'Collect all';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String offlineBanner(int materialCount, int bugCount) {
    return 'Welcome back! $materialCount materials, $bugCount bugs waiting';
  }

  @override
  String chapterTitle(int n) {
    return 'Chapter $n';
  }

  @override
  String chapterRemaining(int count) {
    return '$count more bugs to the next chapter';
  }

  @override
  String get statusForaging => 'Foraging…';

  @override
  String get statusIdle => 'Install a trap to start foraging';

  @override
  String get navUpgrade => 'Upgrade';

  @override
  String get navShop => 'Shop';

  @override
  String get navEquip => 'Gear';

  @override
  String get navSkills => 'Skills';

  @override
  String get navFairy => 'Fairy';

  @override
  String get navResearch => 'Lab';

  @override
  String get navSwitch => 'More';

  @override
  String get upgradeTitle => 'Upgrades';

  @override
  String get retreat => 'Retreat!';

  @override
  String offlineReward(String gold, String xp) {
    return 'Welcome back! +$gold gold, +$xp XP';
  }

  @override
  String get offlineTitle => 'Welcome back!';

  @override
  String offlineBugsBlocked(int count) {
    return 'Your storage is full —\nnew eggs couldn\'t come in';
  }

  @override
  String get fairyRerollPending => 'Pick reroll result';

  @override
  String offlineBugs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bug eggs',
      one: '1 bug egg',
    );
    return '🥚 Collected $_temp0';
  }

  @override
  String offlineElapsed(String time) {
    return 'Idle rewards earned over $time';
  }

  @override
  String get offlineGoldLabel => 'Gold';

  @override
  String get offlineColNoBuffGot => 'Got without buffs';

  @override
  String get offlineColBuffWould => 'With buffs';

  @override
  String get offlineColNoBuffWould => 'Without buffs';

  @override
  String get offlineColBuffGot => 'Got with buffs';

  @override
  String offlineApprox(String value) {
    return '~$value';
  }

  @override
  String get offlineRowEggs => 'Bug eggs';

  @override
  String get offlineRowMaterials => 'Materials';

  @override
  String get offlineRowFairyStone => 'Attribute Stone';

  @override
  String get offlineRowDuelStone => 'Duel stone';

  @override
  String get offlineRowPotion => 'Growth potion';

  @override
  String buffWaitTitle(String name) {
    return 'Activating $name…';
  }

  @override
  String get buffWaitHint =>
      'Wait until the end to turn it on for free.\nClosing this or leaving the app cancels it.';

  @override
  String buffWaitJelly(int cost) {
    return 'Turn on now for $cost jelly';
  }

  @override
  String get offlineRareBuffOnly => 'Buff only';

  @override
  String offlineRareNote(int hours) {
    return 'Attribute stones, duel stones and growth potions drop while idle only with Gatherer\'s Touch on · a day = $hours idle hours';
  }

  @override
  String offlineRareDaily(String count) {
    return '~$count/day';
  }

  @override
  String get offlineXpLabel => 'XP';

  @override
  String offlineRareLine(String items) {
    return '✨ From elites: $items';
  }

  @override
  String offlineRareFairyStone(int count) {
    return 'Attribute Stone $count';
  }

  @override
  String offlineRareDuelStone(int count) {
    return 'Duel stone $count';
  }

  @override
  String offlineRarePotion(int count) {
    return 'Growth potion $count';
  }

  @override
  String get offlineBuffBonusTitle => 'Extra from your buffs';

  @override
  String get offlineBuffMissedTitle => 'With buffs on, you\'d have earned more';

  @override
  String get offlineBuffMissedButton => 'Turn on buffs';

  @override
  String offlineGainGold(String amount) {
    return 'Gold +$amount';
  }

  @override
  String offlineGainXp(String amount) {
    return 'XP +$amount';
  }

  @override
  String offlineGainMaterials(String count) {
    return 'Materials ~+$count';
  }

  @override
  String offlineGainBugs(int count) {
    return '~$count bugs';
  }

  @override
  String offlineGainBugsRare(int count, int rare) {
    return '~$count bugs (~$rare Rare+)';
  }

  @override
  String offlineGainFairyStones(int count) {
    return 'Attribute Stones ~+$count';
  }

  @override
  String offlineGainDuelStones(int count) {
    return 'Duel stones ~+$count';
  }

  @override
  String offlineGainPotions(int count) {
    return 'Growth potions ~+$count';
  }

  @override
  String durationHm(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String durationH(int h) {
    return '${h}h';
  }

  @override
  String durationM(int m) {
    return '${m}m';
  }

  @override
  String durationS(int s) {
    return '${s}s';
  }

  @override
  String get upAttack => 'Harvest Power';

  @override
  String get upAttackSpeed => 'Swift Hands';

  @override
  String get upCrit => 'Weak Point';

  @override
  String get upCritDamage => 'Heavy Blow';

  @override
  String get upBossDamage => 'Fighting Spirit';

  @override
  String get upMaxHp => 'Vitality';

  @override
  String get upDefense => 'Toughness';

  @override
  String get upRegen => 'Recovery';

  @override
  String get upReward => 'Merchant Skill';

  @override
  String get upXp => 'Foraging Lore';

  @override
  String get upBugFind => 'Bug Sense';

  @override
  String get upMaterialFind => 'Careful Harvest';

  @override
  String get upEvade => 'Evasion';

  @override
  String get upBoost => 'Focus';

  @override
  String get upBugBuff => 'Codex Mastery';

  @override
  String get statAttack => 'Attack';

  @override
  String get statAttackSpeed => 'Attack Speed';

  @override
  String get statReward => 'Gold Bonus';

  @override
  String get notEnoughGold => 'Not enough gold';

  @override
  String get curGold => 'Gold';

  @override
  String get rewardGained => 'Rewards';

  @override
  String get bossLabel => 'BOSS';

  @override
  String zoneLabel(int n) {
    return 'Hunting Ground $n';
  }

  @override
  String get zoneFinalLabel => 'Final Ground';

  @override
  String get bossChallenge => 'Boss Fight';

  @override
  String bossChallengeLocked(int n) {
    return '$n to boss';
  }

  @override
  String get bossChallengeFailed =>
      'The boss pushed you back. Grow stronger and try again';

  @override
  String bossAutoCountdown(int n) {
    return 'Auto in ${n}s';
  }

  @override
  String get bossIntroTitle => 'A boss appeared!';

  @override
  String get bossIntroBody =>
      'Defeat it to move on to the next hunting ground.';

  @override
  String get bossIntroAuto =>
      'Keep auto challenge on? When the gauge fills, the boss fight starts by itself after a moment. You can change this anytime in Settings.';

  @override
  String get bossIntroOk => 'Got it';

  @override
  String get settingsGameplay => 'Gameplay';

  @override
  String get settingsAutoBoss => 'Auto boss challenge';

  @override
  String get bossFlee => 'Flee';

  @override
  String get bossFleeTitle => 'Flee the boss?';

  @override
  String get bossFleeDesc =>
      'Your hunting ground gauge resets.\nSame as being defeated.';

  @override
  String get bossFled => 'Fled - gauge reset';

  @override
  String bossChallengeFailedHp(int pct) {
    return 'The boss pushed you back · Boss HP $pct% left';
  }

  @override
  String bossAutoPaused(int pct) {
    return 'The boss is still too strong — Boss HP $pct% left. Tap to challenge once you\'re stronger';
  }

  @override
  String get bossAutoPausedShort => 'Auto paused';

  @override
  String get bossIntroKeepOn => 'Keep on';

  @override
  String get bossIntroTurnOff => 'Turn off';

  @override
  String get whatsNewTitle => 'What\'s New';

  @override
  String whatsNewSubtitle(String version) {
    return 'Changes in v$version';
  }

  @override
  String get whatsNewOk => 'OK';

  @override
  String get whatsNewAvatar =>
      'Profile pictures — tap your portrait (top-left), then the picture on your card, and pick from 21 (shown in chat, rankings, duels, contests)';

  @override
  String get whatsNewDuelPower =>
      'Duel combat power now reflects every stat — real win chances';

  @override
  String get whatsNewPolish =>
      'Gear refining — pick the option type and keep the old or new value';

  @override
  String get whatsNewStar =>
      'Star upgrade — feed same-slot gear to add stars and boost options (up to 5)';

  @override
  String get whatsNewTranscend =>
      'Forge Transcend — at max forge grade, raise every option’s max';

  @override
  String get whatsNewHuntDefense =>
      'Hunting HP, defense and regen upgrades now clearly reduce damage (zone monsters changed)';

  @override
  String get whatsNewMissionSwap =>
      'Mission goals are capped · rewards = 10 min of hunting here · swap a mission for 5 jelly';

  @override
  String get whatsNewTrainEqual =>
      'Training points now follow the same rule for every bug (up to 102)';

  @override
  String get whatsNewSkillUnlock =>
      'Wild shards unlock skills · Pupa Guard lasts longer each level';

  @override
  String zoneKillsLabel(int n, int m) {
    return 'Kills $n/$m';
  }

  @override
  String get tapBoostHint => 'Tap to boost!';

  @override
  String levelBadge(int n) {
    return 'Lv $n';
  }

  @override
  String get collectTitle => 'Fields';

  @override
  String get collectPickTrap => 'Choose a trap';

  @override
  String get collectPickSlot => 'Choose a slot';

  @override
  String collectInstalledSnack(String trap, String field) {
    return 'Installed $trap at $field';
  }

  @override
  String get locked => 'Locked';

  @override
  String get install => 'Install';

  @override
  String get storageTitle => 'Storage';

  @override
  String get storageEmpty => 'No bugs yet.\nGather some from the fields!';

  @override
  String storageCount(int count) {
    return '$count bugs';
  }

  @override
  String storageCapacityCount(int used, int cap) {
    return '$used/$cap';
  }

  @override
  String storageCapacityLabel(int used, int cap) {
    return 'Storage $used / $cap slots';
  }

  @override
  String get storageFullBanner =>
      'Your storage is full\nNo new bugs will be added';

  @override
  String get storageFullSnack =>
      'Storage is full. Release a bug or expand your storage.';

  @override
  String storageExpand(int n, int jelly) {
    return '+$n slots · $jelly jelly';
  }

  @override
  String get dexTitle => 'Bug Dex';

  @override
  String get dexDiscovered => 'Found';

  @override
  String get dexConquered => 'Raised';

  @override
  String get dexVariant => 'Variant';

  @override
  String get dexComplete => 'This species is complete';

  @override
  String get dexCompleteShort => 'Complete';

  @override
  String get dexConqueredYes => 'Done';

  @override
  String get dexConqueredNo => 'Not yet';

  @override
  String dexConquerNeed(int need, int now) {
    return 'Needs Lv$need (now $now)';
  }

  @override
  String get dexMaxSize => 'Largest';

  @override
  String dexMaxSizeFemale(String mm) {
    return 'Female max ${mm}mm';
  }

  @override
  String get dexMaxPotential => 'Best potential';

  @override
  String get dexNotFound => 'You haven\'t met this bug yet. Go find one!';

  @override
  String dexClaim(Object n) {
    return 'Claim dex rewards ($n)';
  }

  @override
  String dexClaimedSnack(Object gold, Object jelly) {
    return 'Dex reward! $gold gold · $jelly jelly';
  }

  @override
  String get dexTabBugs => 'Bugs';

  @override
  String get dexTabBosses => 'Bosses';

  @override
  String get dexBosses => 'Bosses';

  @override
  String get dexBossNotFound =>
      'You haven\'t defeated this boss yet. Beat it in this difficulty\'s hunting ground to record it.';

  @override
  String get dexBossHint =>
      'Each difficulty counts separately. Beating one after moving down still counts.';

  @override
  String dexClaimedFossil(Object fossil) {
    return 'Plus $fossil fossils';
  }

  @override
  String dexBonusSummary(String atk, String hp, String gold) {
    return 'Dex bonus — ATK +$atk% · HP +$hp% · Gold +$gold%';
  }

  @override
  String get speciesPassiveTitle => 'Species ability';

  @override
  String get speciesPassiveHint =>
      'Applies while this bug is equipped as a pet. Equipping several bugs with the same passive type stacks it.';

  @override
  String get storageFilterLabel => 'Keep';

  @override
  String get storageFilterAll => 'All';

  @override
  String storageFilterSnack(Object grade) {
    return 'Below $grade is released automatically and turned into materials';
  }

  @override
  String get autoSynthTitle => 'Auto fuse';

  @override
  String autoSynthHint(Object n) {
    return 'Fuses automatically whenever $n of the same species pile up. Equipped and incubating bugs are never used.';
  }

  @override
  String get autoSynthNone => 'Nothing can be fused right now';

  @override
  String autoSynthPreview(Object count, Object used) {
    return '$count will be fused (uses $used)';
  }

  @override
  String autoSynthDone(Object count, Object used) {
    return 'Fused $count time(s) ($used used)';
  }

  @override
  String get autoSynthRun => 'Auto fuse';

  @override
  String get eventIntroTitle => 'What is the Bug King Trials?';

  @override
  String get eventIntroStart => 'Start';

  @override
  String get eventHelp => 'How it works';

  @override
  String eventCardTitle(Object n) {
    return 'Wave $n cleared!\nChoose one';
  }

  @override
  String get eventCardHint => 'The boost lasts for the rest of this run';

  @override
  String get cardHeal_s => 'First Aid';

  @override
  String get cardHeal_sDesc => 'Restore 30% HP';

  @override
  String get cardHeal_l => 'Full Recovery';

  @override
  String get cardHeal_lDesc => 'Restore 70% HP';

  @override
  String get cardAtk_s => 'Sharp Mandibles';

  @override
  String get cardAtk_sDesc => 'Attack +12%';

  @override
  String get cardAtk_l => 'Onslaught';

  @override
  String get cardAtk_lDesc => 'Attack +28%';

  @override
  String get cardDef_s => 'Hardened Shell';

  @override
  String get cardDef_sDesc => 'Defense +18%';

  @override
  String get cardHp_s => 'Sturdy Build';

  @override
  String get cardHp_sDesc => 'Max HP +15%';

  @override
  String get cardRevive => 'Dew of Life';

  @override
  String get cardReviveDesc =>
      'When HP runs out, get back up once at 50% HP and retry the same wave';

  @override
  String get cardSkip => 'Detour';

  @override
  String get cardSkipDesc => 'Skip the next wave without fighting';

  @override
  String eventFlyerPeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String get eventPeriodLabel => 'Contest period';

  @override
  String get eventFlyerHeadline =>
      'Looking for the bug handler who goes furthest';

  @override
  String get eventFlyerPrize => '1st place gets a real live beetle';

  @override
  String get eventFlyerPrizeNote =>
      'Ships within Korea, sent directly by the seller';

  @override
  String get eventFlyerHow => 'How to enter';

  @override
  String get eventFlyerHow1 => 'Enter with your single best-raised adult bug';

  @override
  String get eventFlyerHow2 => 'Choose one boost card after each wave';

  @override
  String get eventFlyerHow3 => 'The further you get, the higher you rank';

  @override
  String get eventFlyerRules => 'Good to know';

  @override
  String get eventFlyerRule1 =>
      'Your bug fights **as raised** — potential, train levels, breakthroughs and training points all count (same stats as Duels)';

  @override
  String get eventFlyerRule2 =>
      'Enemy elements change every wave — waves your bug is weak to are the hard ones';

  @override
  String get eventFlyerRule3 =>
      'Your bug gets injured and must rest in the recovery room — jelly heals it instantly';

  @override
  String eventFlyerRule4(int daily, int jelly, int extra) {
    return 'You get $daily tickets every morning, and can top up with $jelly jelly each, up to $extra more per day';
  }

  @override
  String get eventFlyerLogin =>
      'Sign in to appear in the ranking (guests can still play)';

  @override
  String get eventTitle => 'Bug King Trials';

  @override
  String eventBanner(Object n) {
    return 'Bug King Trials · $n tickets';
  }

  @override
  String get eventClosed => 'No contest is running';

  @override
  String get battleNeedServer => 'Duels need an online connection';

  @override
  String get eventQuitFailed =>
      'Couldn\'t quit — check your connection and try again';

  @override
  String get eventBugUnavailable =>
      'That bug can\'t enter — please pick another one';

  @override
  String get injuryHealConfirmTitle => 'Heal now';

  @override
  String injuryHealConfirm(int n) {
    return 'Spend $n Jelly to heal now?';
  }

  @override
  String get trainingInstantTitle => 'Finish training now';

  @override
  String get squadTrainingBadge => 'Training';

  @override
  String get eventNeedServer => 'The contest needs an online connection';

  @override
  String eventTickets(int n, int max) {
    return 'Tickets $n/$max';
  }

  @override
  String get eventBestRecord => 'Your best';

  @override
  String get eventNoRecord => 'No attempt yet';

  @override
  String eventWaveRecord(String n) {
    return 'Wave $n';
  }

  @override
  String eventScore(Object n) {
    return '$n pts';
  }

  @override
  String eventMyRank(Object n) {
    return 'Your rank #$n';
  }

  @override
  String get eventPickTeam => 'Pick 1 bug to enter';

  @override
  String get eventPickOrder =>
      'Face enemies one after another · throw gauge every bout · HP is your life';

  @override
  String get eventNormalizeTitle =>
      'The better you raise it, the stronger it is';

  @override
  String eventNormalizeBody(int pct) {
    return 'Fights with the same stats as Duels — potential, train levels, breakthroughs, training points and traits all count. Losing by ring-out or flip costs $pct% HP and you retry the same wave. When HP runs out, the run ends.';
  }

  @override
  String eventFatigueLeft(Object time) {
    return 'Ready in $time';
  }

  @override
  String eventRestHours(Object h) {
    return '⏳${h}h';
  }

  @override
  String eventRestMinutes(Object m) {
    return '⏳${m}m';
  }

  @override
  String get eventChallenge => 'Enter (1 ticket)';

  @override
  String get eventNoTicket => 'No tickets left';

  @override
  String get eventAdTicket => 'Claim free ticket';

  @override
  String get eventJellyTicket => 'Buy ticket';

  @override
  String get eventNoJelly => 'Not enough jelly';

  @override
  String get eventAdLimit => 'Today\'s free rewards are used up';

  @override
  String get eventTicketFull => 'Tickets are full';

  @override
  String eventResultTitle(Object n) {
    return 'Reached wave $n!';
  }

  @override
  String get eventLeadStrong => 'Strong';

  @override
  String get eventLeadWeak => 'Weak';

  @override
  String eventTicketBought(int n) {
    return 'Charged $n entry ticket(s)';
  }

  @override
  String eventTicketDaily(int used, int max) {
    return 'today $used/$max';
  }

  @override
  String get eventStopWipe => 'Your team was wiped out, so the run ends here.';

  @override
  String get eventStopJudge =>
      'Round 20 passed, so the wave was decided on remaining HP and you came up short. The run ends here even with bugs still standing.';

  @override
  String get eventStopMax => 'You cleared every wave to the last one!';

  @override
  String get eventNewBest => 'New best!';

  @override
  String eventKeptBest(Object n) {
    return 'Your best is wave $n';
  }

  @override
  String eventWaveCleared(Object n) {
    return 'Wave $n cleared!';
  }

  @override
  String get eventFastForward => 'Fast forward';

  @override
  String get eventNextWave => 'Next enemy';

  @override
  String get eventLead => 'Lead';

  @override
  String get eventSetLead => 'Set lead';

  @override
  String get eventLeadHint => 'Tap a bug to send it in first';

  @override
  String get eventRanking => 'Ranking';

  @override
  String get eventRankEmpty => 'No entries yet';

  @override
  String get eventAnonWarn =>
      'Guest accounts don\'t appear in the ranking. Sign in to take part.';

  @override
  String get eventKoreaOnly =>
      'Physical prizes ship within Korea only. Rankings and in-game rewards are open to everyone.';

  @override
  String get eventRules => 'Contest rules';

  @override
  String get storageFilterButton => 'Filter';

  @override
  String get storageFilterTitle => 'Choose minimum grade';

  @override
  String get autoReleaseTitle => 'Auto release';

  @override
  String get autoReleaseHint =>
      'Releases every bug matching the filter at once and turns it into materials. Equipped, incubating and trained bugs (training, breakthrough, enhancement) are never touched.';

  @override
  String get autoReleaseNone => 'No bugs match the filter';

  @override
  String autoReleaseDone(Object count, Object mats) {
    return 'Released $count bugs for $mats materials';
  }

  @override
  String autoReleaseDoneCount(int count) {
    return 'Dismantled $count';
  }

  @override
  String autoReleasePreview(Object count, Object mats) {
    return '$count bugs will be released for $mats materials';
  }

  @override
  String get autoReleaseRun => 'Release';

  @override
  String get autoFilterGrades => 'Target grades';

  @override
  String autoFilterPotential(Object n) {
    return 'Potential $n★ or lower';
  }

  @override
  String get autoFilterEmpty => 'Pick at least one grade';

  @override
  String get autoPreviewTitle => 'Bugs that will be gone';

  @override
  String autoPreviewMore(Object n) {
    return 'and $n more';
  }

  @override
  String autoPreviewLine(String name, int count) {
    return '$name ×$count';
  }

  @override
  String get storageExpandMaxed => 'Max size';

  @override
  String get storageExpandedSnack => 'Storage expanded!';

  @override
  String bugSize(String mm) {
    return '${mm}mm';
  }

  @override
  String bugPotential(int stars) {
    return '$stars★';
  }

  @override
  String get gradeCommon => 'Common';

  @override
  String get gradeUncommon => 'Uncommon';

  @override
  String get gradeRare => 'Rare';

  @override
  String get gradeEpic => 'Epic';

  @override
  String get gradeLegendary => 'Legendary';

  @override
  String get specialtyStrike => 'Strike';

  @override
  String get specialtyGrip => 'Grip';

  @override
  String get specialtyToss => 'Toss';

  @override
  String get temperamentAggressive => 'Aggressive';

  @override
  String get temperamentCautious => 'Cautious';

  @override
  String get temperamentCunning => 'Cunning';

  @override
  String get temperamentSteadfast => 'Steadfast';

  @override
  String get temperamentFickle => 'Fickle';

  @override
  String get traitFierce => 'Fierce';

  @override
  String get traitSturdy => 'Sturdy';

  @override
  String get traitVital => 'Vital';

  @override
  String get traitNoble => 'Noble';

  @override
  String get traitTitle => 'Bloodline trait';

  @override
  String get traitHint =>
      'Only bred bugs can have one. Matching parents always pass it on.';

  @override
  String get breedInheritTitle => 'Inherited';

  @override
  String get breedInheritHint =>
      'Element, temperament and bloodline trait pass from the parents. Pair parents that match to lock it in.';

  @override
  String get sexMale => 'Male';

  @override
  String get sexFemale => 'Female';

  @override
  String get materialChitin => 'Chitin';

  @override
  String get materialMineral => 'Mineral';

  @override
  String get materialSap => 'Sap Crystal';

  @override
  String get materialJelly => 'Bug Jelly';

  @override
  String get combatPowerLabel => 'Power';

  @override
  String get chatTitle => 'Global chat';

  @override
  String get chatPlaceholder => 'Global chat — tap to open';

  @override
  String get characterTitle => 'My Character';

  @override
  String get statCombatPower => 'Combat Power';

  @override
  String get statCrit => 'Critical';

  @override
  String get statMaxHp => 'Max HP';

  @override
  String get statDefense => 'Defense';

  @override
  String get rankingTitle => 'Ranking';

  @override
  String get roadmapTitle => 'Roadmap';

  @override
  String roadmapStageRange(int start, int end) {
    return 'STAGE $start–$end';
  }

  @override
  String roadmapProgress(int cur, int total) {
    return '$cur / $total';
  }

  @override
  String get roadmapCleared => 'Cleared';

  @override
  String get roadmapCurrent => 'In progress';

  @override
  String get roadmapLocked => 'Locked';

  @override
  String get roadmapFinalBoss => 'Final boss';

  @override
  String get roadmapEnter => 'Resume';

  @override
  String get roadmapReplay => 'Replay';

  @override
  String get chapterClearTitle => 'Hunting ground cleared! 🎉';

  @override
  String chapterClearZoneMsg(int zone, String boss) {
    return 'Hunting Ground $zone boss $boss defeated! The next one is open.';
  }

  @override
  String chapterClearMsg(String difficulty, String boss) {
    return 'Conquered $difficulty! Final boss $boss defeated!';
  }

  @override
  String get chapterClearReward => 'Clear reward';

  @override
  String get mailTitle => 'Mailbox';

  @override
  String get mailEmpty => 'No new mail';

  @override
  String get mailDailyTitle => 'Daily reward (twice a day)';

  @override
  String get dailyLunch => 'Lunch reward';

  @override
  String get dailyDinner => 'Dinner reward';

  @override
  String get dailyClaim => 'Claim';

  @override
  String get dailyClaimedToday => 'Claimed today';

  @override
  String get dailyClaimMore => 'Claim again';

  @override
  String get dailyMoreBody => 'You can claim the same reward one more time.';

  @override
  String dailyLockedUntil(int hour) {
    return 'from $hour:00';
  }

  @override
  String get dailyRewardSnack => 'Daily reward claimed!';

  @override
  String get giftSectionTitle => 'Surprise gifts (claim within 3h)';

  @override
  String get giftClaim => 'Claim';

  @override
  String get giftClaimAd => 'Claim x2';

  @override
  String giftExpiresIn(String time) {
    return 'expires in $time';
  }

  @override
  String get giftClaimedSnack => 'Gift claimed!';

  @override
  String get giftDoubledSnack => 'Double reward claimed!';

  @override
  String giftDoubledMult(String n) {
    return 'Reward x$n!';
  }

  @override
  String get giftAdMoreTitle => 'Today\'s free double!';

  @override
  String get giftAdMoreBody => 'Take this gift at double value.';

  @override
  String get giftAdMoreYes => 'Claim double';

  @override
  String get giftAdMoreLater => 'Claim as is';

  @override
  String get notifLunchTitle => 'Lunch reward is ready 🍱';

  @override
  String get notifDinnerTitle => 'Dinner reward is ready 🌙';

  @override
  String get notifRewardBody => 'Hop in and claim it!';

  @override
  String get notifOfflineTitle => 'Idle rewards are full 🐛';

  @override
  String notifOfflineBody(String hours) {
    return '$hours hours\' worth has piled up. Come collect it!';
  }

  @override
  String get giftNone => 'No gifts yet. Keep playing and they\'ll arrive!';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsBgm => 'Music';

  @override
  String get settingsSfx => 'Sound effects';

  @override
  String get settingsHaptic => 'Vibration';

  @override
  String get chatNewBadge => 'NEW';

  @override
  String get avatarPickTitle => 'Profile picture';

  @override
  String get avatarPickHint =>
      'Shown in chat, rankings, duels and the Bug King Trials';

  @override
  String get avatarChanged => 'Profile picture changed';

  @override
  String get settingsNickname => 'Nickname';

  @override
  String get settingsNicknameHint => 'Enter a name';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionNext => 'Next';

  @override
  String get actionClose => 'Close';

  @override
  String get exitTitle => 'Exit game';

  @override
  String get exitConfirm => 'Quit the game?';

  @override
  String get exitAction => 'Quit';

  @override
  String get settingsReset => 'Reset game data';

  @override
  String get settingsResetConfirm =>
      'All progress (bugs, currency, upgrades, zones) will be deleted. Reset for real?';

  @override
  String get settingsResetDone => 'Game data reset';

  @override
  String get questHunt => 'Monster Hunt';

  @override
  String get buffTitle => 'Buffs';

  @override
  String get buffSheetTitle => 'Activate a buff';

  @override
  String get buffSheetOfflineNote =>
      'Also applies while the app is closed (idle rewards)';

  @override
  String get buffWatchAd => 'Activate free';

  @override
  String buffMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String buffActivatedSnack(String buff, int minutes) {
    return '$buff active! (${minutes}m)';
  }

  @override
  String get buffGoldRush => 'Gold Rush';

  @override
  String get buffGoldRushDesc => 'Gold gain ×2';

  @override
  String get buffXpBoost => 'XP Boost';

  @override
  String get buffXpBoostDesc => 'XP gain ×2';

  @override
  String get buffFrenzy => 'Frenzy';

  @override
  String get buffFrenzyDesc => 'Attack & attack speed up';

  @override
  String get buffGatherer => 'Gatherer\'s Touch';

  @override
  String get buffGathererDesc =>
      'Material gain ×2 · stone & potion drop rate ×2';

  @override
  String get buffLuckyWind => 'Lucky Wind';

  @override
  String get buffLuckyWindDesc => 'Bug find rate ×2';

  @override
  String get enhanceTitle => 'Enhance Parts';

  @override
  String get partHornJaw => 'Horn/Jaw';

  @override
  String get partCuticle => 'Cuticle';

  @override
  String get partWing => 'Wings';

  @override
  String get partBuild => 'Build';

  @override
  String get enhanceAction => 'Enhance';

  @override
  String get enhanceMaxed => 'MAX';

  @override
  String enhanceCap(int cur, int max) {
    return 'Enhance $cur/$max';
  }

  @override
  String enhancePerLevel(String pct) {
    return '+$pct%/Lv';
  }

  @override
  String get equipTitle => 'Equipped Pets';

  @override
  String get equipEmpty => 'Empty';

  @override
  String get equipAction => 'Equip';

  @override
  String get unequipAction => 'Unequip';

  @override
  String get equipFull => 'Equip slots are full';

  @override
  String get equippedBadge => 'ON';

  @override
  String petBonus(String atk, String hp) {
    return 'Pet bonus · ATK +$atk% · HP +$hp%';
  }

  @override
  String get stageEgg => 'Egg';

  @override
  String get stageLarva => 'Larva';

  @override
  String get stagePupa => 'Pupa';

  @override
  String get stageNymph => 'Nymph';

  @override
  String get stageMolting => 'Molting';

  @override
  String get stageAdult => 'Adult';

  @override
  String bugDuelPower(String power) {
    return 'Duel power $power';
  }

  @override
  String get evolveTitle => 'Evolve';

  @override
  String evolveNext(String time, String next) {
    return '$time to $next';
  }

  @override
  String get evolveReady => 'Ready to evolve';

  @override
  String get evolveMaxed => 'Fully evolved (Adult)';

  @override
  String get accelerateAction => 'Speed up';

  @override
  String get synthTitle => 'Synthesis (★ up)';

  @override
  String get synthConfirm => 'These bugs will be consumed';

  @override
  String get synthConfirmTitle => 'Confirm fusion';

  @override
  String get synthDo => 'Synthesize';

  @override
  String synthDesc(int have, int need) {
    return 'Same species $have/$need · Potential +1';
  }

  @override
  String get synthMaxed => 'Max potential';

  @override
  String get synthSnack => 'Synthesis complete! Potential +1';

  @override
  String get petEffectTitle => 'Equip effect';

  @override
  String petAtkBonus(String v) {
    return 'Pet ATK +$v%';
  }

  @override
  String petHpBonus(String v) {
    return 'Pet HP +$v%';
  }

  @override
  String get trainTitle => 'Train';

  @override
  String get trainLevel => 'Train level';

  @override
  String get trainAction => 'Train';

  @override
  String get trainMaxed => 'Max level';

  @override
  String get trainFailed =>
      'Can\'t train right now — check the level cap or an ongoing breakthrough';

  @override
  String get trainSnack => 'Trained! Level +1';

  @override
  String trainJelly(int n) {
    return '$n jelly';
  }

  @override
  String trainJellySnack(int lv) {
    return 'Instant training! Level +$lv';
  }

  @override
  String get breakthroughTitle => 'Breakthrough';

  @override
  String breakthroughTier(int n) {
    return 'Tier $n';
  }

  @override
  String get breakthroughReady => 'Breakthrough ready · cap ↑';

  @override
  String breakthroughProgress(String time) {
    return 'Breaking through · $time';
  }

  @override
  String get breakthroughDone => 'Done! Collect it';

  @override
  String get breakthroughMaxed => 'Max tier reached';

  @override
  String get breakthroughDo => 'Break';

  @override
  String get breakthroughCollect => 'Collect';

  @override
  String breakthroughInstant(int n) {
    return 'Finish now · $n jelly';
  }

  @override
  String get breakthroughStartedSnack => 'Breakthrough started!';

  @override
  String get breakthroughDoneSnack => 'Breakthrough done! Level cap raised';

  @override
  String get incubatorTitle => 'Incubator';

  @override
  String incubatorSlots(int cur, int max) {
    return 'Slots $cur/$max';
  }

  @override
  String get incubatorPlace => 'Place';

  @override
  String incubatorHatching(String time) {
    return 'Hatching · $time';
  }

  @override
  String get incubatorReady => 'Hatched!';

  @override
  String get incubatorCollect => 'Collect';

  @override
  String get incubatorFull => 'Incubator full';

  @override
  String incubatorExpand(int n) {
    return 'Expand slot · $n jelly';
  }

  @override
  String get incubatorPlacedSnack => 'Incubation started!';

  @override
  String get incubatorCollectedSnack => 'Hatched into a larva!';

  @override
  String get incubatorCollectedNymphSnack => 'Hatched into a nymph!';

  @override
  String get incubatorExpandedSnack => 'Incubator slot added!';

  @override
  String get incubatorEmptySlot => 'Empty slot';

  @override
  String incubatorWaitingEggs(int n) {
    return 'Waiting eggs ($n)';
  }

  @override
  String get incubatorNoEggs => 'No eggs to hatch';

  @override
  String get incubatorIdleFullTidy =>
      'Your storage is full, so no eggs can come in.\nTap \'Tidy up\' below to get the incubator going again.';

  @override
  String get incubatorIdleFull =>
      'Your storage is full, so no eggs can come in.\nExtract or dismantle bugs, or add more slots.';

  @override
  String incubatorIdleFilter(String f) {
    return 'Your rarity filter is set to \'$f\', so very few eggs come in.';
  }

  @override
  String get incubatorIdleFilterBtn => 'Change filter';

  @override
  String get incubatorIdleNoEgg =>
      'No eggs are waiting.\nEggs come in faster while the game is open.';

  @override
  String get storageFullIncubatorIdle =>
      'Your storage is full\nNo eggs can come in, so the incubator is idle';

  @override
  String get incubatorHint =>
      'Eggs go in automatically when a slot is free and hatch on their own.\nWant one sooner? Open the egg in storage and tap \'Hatch this first\'.';

  @override
  String hatchNewView(String n) {
    return 'See $n newly hatched';
  }

  @override
  String hatchTidyBtn(String n) {
    return 'Tidy up ($n)';
  }

  @override
  String get hatchTidyTitle => 'Tidy up';

  @override
  String hatchTidyBody(String n) {
    return 'Feeds $n bugs to the rarest bug of the same species.\nEquipped, locked, defense-team, trained, gacha, variant and bred bugs are kept.\nLock any bug you want to breed first.';
  }

  @override
  String hatchTidyDone(String n, String ups) {
    return 'Tidied $n · $ups went up in rarity';
  }

  @override
  String get hatchTidyAuto => 'Tidy up automatically on hatch';

  @override
  String get hatchTidyAutoSub => 'Entomologist Pass perk';

  @override
  String get hatchAutoSwitch => 'Auto-hatch';

  @override
  String get hatchTidyAutoPassBody =>
      'Newly hatched bugs are fed to the rarest bug of the same species automatically.\nYou can turn this on with the Entomologist Pass.';

  @override
  String get incubatorHintManual =>
      'Tap an empty capsule to add an egg; tap a ready one to collect.';

  @override
  String get newbieTitle => '7-Day Starter';

  @override
  String get newbieSub =>
      'One set opens each day. No deadline, so take your time';

  @override
  String newbieDayN(String n) {
    return 'Day $n';
  }

  @override
  String get newbieGot => 'Claimed';

  @override
  String get newbieLocked => 'Not open yet';

  @override
  String get tierKeepTitle => 'You keep';

  @override
  String tierKeepBugs(int n) {
    return '$n bugs (training and grades too)';
  }

  @override
  String tierKeepGear(int n) {
    return '$n equipped gear';
  }

  @override
  String tierKeepDex(int n) {
    return '$n species in your dex';
  }

  @override
  String tierKeepSkill(int n) {
    return '$n unlocked skills';
  }

  @override
  String tierKeepResearch(int n) {
    return '$n total research levels';
  }

  @override
  String get tierKeepRest => 'Jelly, fossils and fairies';

  @override
  String get tierResetTitle => 'Starts over';

  @override
  String get tierResetBody =>
      'Level, stat upgrades, gold, materials (chitin, mineral, sap) and hunting ground.\n\nMonsters get tougher, but rewards grow too. Rankings look at difficulty first, so you move up even at a low level.';

  @override
  String get breedPreviewTitle => 'What the egg may get';

  @override
  String get breedPreviewTrait => 'Trait';

  @override
  String breedPreviewNewTrait(String p) {
    return 'New trait $p';
  }

  @override
  String get breedPreviewShiny => 'Variant';

  @override
  String get breedPreviewSize => 'Around the parents\' average';

  @override
  String get breedPreviewRarity => 'Rarity';

  @override
  String get breedPreviewRandom => 'Rolled fresh, not inherited';

  @override
  String upgradeLockedMore(int n) {
    return 'Beat bosses to unlock $n more upgrades';
  }

  @override
  String get unlockedNew => 'Newly unlocked!';

  @override
  String tabLocked(int n) {
    return 'Opens after more hunting-ground bosses: $n to go';
  }

  @override
  String get badgeNew => 'NEW';

  @override
  String get duelChestTitle => 'Daily duel chest';

  @override
  String get duelChestClaim => 'Claim';

  @override
  String get duelChestGot => 'Duel chest opened!';

  @override
  String get duelChestDone =>
      'You already opened today\'s chest. Come back tomorrow.';

  @override
  String duelChestHint(int n) {
    return 'Finish $n duels today to open it. Losses count too.';
  }

  @override
  String get defenseLogTitle => 'Defense log';

  @override
  String get defenseLogSub =>
      'The last 20 times others challenged your defense team. Your duel squad is your defense team.';

  @override
  String get defenseLogEmpty => 'No one has challenged you yet.';

  @override
  String get defenseHeld => 'Defended';

  @override
  String get defenseLost => 'Lost';

  @override
  String agoMinutes(int n) {
    return '${n}m ago';
  }

  @override
  String agoHours(int n) {
    return '${n}h ago';
  }

  @override
  String agoDays(int n) {
    return '${n}d ago';
  }

  @override
  String gachaPickupTitle(String name) {
    return 'This week\'s bug · $name';
  }

  @override
  String gachaPickupSub(String p, String left) {
    return '$p% chance on every draw · changes in $left';
  }

  @override
  String get eggOddsRarityHead => 'Rarity';

  @override
  String get eggOddsKindHead => 'Species';

  @override
  String eggOddsPickup(String name, String p) {
    return 'This week\'s bug $name $p%';
  }

  @override
  String eggOddsPickupRest(int n, String p) {
    return 'Each of the other $n species $p%';
  }

  @override
  String get eggOddsPickupNote =>
      'This week\'s bug changes every Monday at 9 AM (KST). Rarity, grade and variant odds stay the same.';

  @override
  String get dexTabSets => 'Sets';

  @override
  String get dexSetsHint =>
      'Complete a set\'s goals with every bug in it for a permanent hunting bonus. Each stage makes it bigger.';

  @override
  String get festivalTitle => 'Forest Festival';

  @override
  String festivalLeft(int n) {
    return 'Days left: $n';
  }

  @override
  String festivalShopOnly(int n) {
    return 'Tasks are over · Days left to exchange: $n';
  }

  @override
  String get festivalSub =>
      'Finish tasks to earn acorns, then trade them in the exchange. Tasks reset daily at midnight (KST). Leftover acorns don\'t carry over to the next festival.';

  @override
  String get festivalTasks => 'Festival tasks';

  @override
  String get festivalShop => 'Acorn exchange';

  @override
  String festivalStock(int n) {
    return '$n left';
  }

  @override
  String get festivalSoldOut => 'Sold out';

  @override
  String get festivalGot => 'Acorns received';

  @override
  String festivalBought(String name) {
    return 'Received $name';
  }

  @override
  String upgradeFxBossDps(String from, String to) {
    return 'Boss DPS $from → $to';
  }

  @override
  String offlineShort(String gold, String xp) {
    return 'While you were away: gold +$gold · XP +$xp';
  }

  @override
  String worldBossProgress(String goal, String pct, String damage) {
    return 'Goal $goal · $pct% reached · $damage dealt';
  }

  @override
  String festivalBuyAsk(int n) {
    return 'Trade $n acorns for this?';
  }

  @override
  String get festivalBuy => 'Trade';

  @override
  String seasonGoldToast(String gold) {
    return 'Last duel season reward · Gold +$gold';
  }

  @override
  String get festivalNeed => 'Not enough acorns';

  @override
  String get festivalEggNote => 'Boss eggs arrive when your storage has room';

  @override
  String get tierMoreTitle => 'Better in the new difficulty';

  @override
  String tierMoreRarity(String a, String b) {
    return 'Legendary rarity from found eggs $a% → $b%';
  }

  @override
  String tierMoreHatch(String p) {
    return 'Hatching takes $p% less time';
  }

  @override
  String guideRarityTier(String rows) {
    return 'Higher difficulties drop rarer eggs, and the higher you\'ve reached, the faster eggs hatch.\n$rows';
  }

  @override
  String dexSetStage(int n) {
    return 'Stage $n';
  }

  @override
  String dexSetGoal1(int level) {
    return 'raised to training Lv$level';
  }

  @override
  String dexSetGoal(String grade, int wins) {
    return 'grade $grade or higher · $wins duel wins each';
  }

  @override
  String dexSetGoalMax(String grade, int wins) {
    return 'grade $grade · $wins duel wins each';
  }

  @override
  String dexSetNext(String goal) {
    return 'Next stage: every bug $goal';
  }

  @override
  String dexSetWins(int now, int need) {
    return '$now/$need wins';
  }

  @override
  String get dexSetDone => 'All stages complete!';

  @override
  String get dexDuelWins => 'Duel rounds won';

  @override
  String get dexBig => 'Giant';

  @override
  String get dexBigStamp => 'Giant stamp';

  @override
  String dexBigNeed(int pct) {
    return '$pct% of max size or more';
  }

  @override
  String get dexNotFoundLater =>
      'You have not met this bug yet. It appears in the wild once you reach Normal, and you can already find it in the Egg Draw.';

  @override
  String get tierNewBugs => 'New species now appear in the wild';

  @override
  String get worldBossTitle => 'World Boss';

  @override
  String get worldBossOffline =>
      'Couldn\'t load the World Boss. Please check your connection.';

  @override
  String get worldBossRetry => 'Retry';

  @override
  String get worldBossGot => 'Chests claimed!';

  @override
  String get worldBossClosed =>
      'This week\'s boss is over · New boss on Monday';

  @override
  String get worldBossBadBug => 'One of these bugs can\'t join right now';

  @override
  String worldBossPick(int n) {
    return 'Choose bugs (up to $n)';
  }

  @override
  String get worldBossWeakTag => 'Weakness';

  @override
  String worldBossWeak(String element) {
    return 'Weak to $element';
  }

  @override
  String worldBossLeft(String time) {
    return '$time left';
  }

  @override
  String get worldBossTeam => 'Your team';

  @override
  String get worldBossNoAdult =>
      'You need an adult bug to fight. Raise one from the incubator.';

  @override
  String worldBossAttack(int left, int max) {
    return 'Attack ($left/$max left today)';
  }

  @override
  String worldBossNote(int n) {
    return 'Each attack gives $n fossils. Your bugs won\'t get hurt.';
  }

  @override
  String get worldBossBoxTitle => 'Shared chests';

  @override
  String get worldBossBoxNote =>
      'Chests open as everyone\'s damage adds up. Attack at least once this week to get every opened chest.';

  @override
  String get worldBossClaim => 'Claim opened chests';

  @override
  String worldBossRank(int n) {
    return 'Damage ranking ($n players)';
  }

  @override
  String get worldBossRankEmpty => 'No one has attacked yet. Be the first!';

  @override
  String get comebackTitle => 'Welcome back!';

  @override
  String comebackBody(int days) {
    return 'We\'ve been waiting for over $days days. Here\'s a gift to get you going again.';
  }

  @override
  String get comebackEggNote =>
      'Eggs go to your storage. Half the time they\'re the same as gacha eggs';

  @override
  String get comebackClaimed => 'Welcome-back gift received!';

  @override
  String get newbieClaimed => 'Starter mission reward received!';

  @override
  String get hatchCompareFirst => 'No other of this species to compare';

  @override
  String hatchCompareRarer(String g) {
    return 'Rarer than yours (best so far: $g)';
  }

  @override
  String hatchCompareLessRare(String g) {
    return 'You own a rarer one ($g)';
  }

  @override
  String hatchCompareBetter(String a, String b) {
    return 'Better than yours (avg $a → $b)';
  }

  @override
  String hatchCompareWorse(String a) {
    return 'Yours is as good or better (avg $a)';
  }

  @override
  String get bossEggGot => 'You got a boss egg!';

  @override
  String bossEggWaiting(String n) {
    return 'Your storage is full — boss eggs waiting: $n\nThey come in when there\'s room';
  }

  @override
  String get hatchOrderLabel => 'Auto-hatch order';

  @override
  String get hatchOrderFast => 'Fastest';

  @override
  String get hatchOrderRare => 'Rarest';

  @override
  String get hatchFirstPick => 'Hatch this first';

  @override
  String get hatchFirstSub => 'Goes in as soon as a slot frees up';

  @override
  String get hatchFirstOn => 'Queued to hatch first';

  @override
  String get hatchFirstCancel => 'Tap to cancel';

  @override
  String incubatorCollectAll(int n) {
    return 'Collect all ($n)';
  }

  @override
  String incubatorCollectAllDone(int n) {
    return 'Collected $n bugs';
  }

  @override
  String get incubatorPick => 'Choose an egg';

  @override
  String get disassembleTitle => 'Disassemble';

  @override
  String disassembleDesc(int n) {
    return 'Convert to $n jelly';
  }

  @override
  String get disassembleConfirm =>
      'This bug is hard to get back. Disassemble it?';

  @override
  String get disassembleAction => 'Disassemble';

  @override
  String get incubatingLabel => 'Incubating';

  @override
  String get hatchRevealGreat => 'Excellent stats!';

  @override
  String hatchRevealAvg(String avg) {
    return 'Stat average $avg';
  }

  @override
  String get hatchRevealOk => 'OK';

  @override
  String hatchRevealNext(String n) {
    return 'Next ($n left)';
  }

  @override
  String get hatchRevealSkipAll => 'Skip all';

  @override
  String hatchRevealGreatEssenceWarn(String avg) {
    return 'This bug has excellent stats (average $avg).\nConvert it to essence anyway?';
  }

  @override
  String get hatchRevealTitle => 'Hatched!';

  @override
  String get disassembleSnack => 'Disassembled';

  @override
  String get disassembleEquipped => 'Equipped bugs cannot be disassembled';

  @override
  String get disassembleIncubating =>
      'Eggs in the incubator cannot be disassembled';

  @override
  String get disassembleFailed => 'Cannot disassemble';

  @override
  String get bugDescTitle => 'About';

  @override
  String get onlyAdultTrain => 'Only adults can be trained';

  @override
  String get craftTitle => 'Craft';

  @override
  String get craftMake => 'Craft';

  @override
  String craftPotion(String buff) {
    return '$buff Potion';
  }

  @override
  String get craftAllPotion => 'All-in-One Potion';

  @override
  String craftedSnack(String name) {
    return 'Crafted $name!';
  }

  @override
  String missionJellyDoneToday(String n) {
    return 'You got all $n mission jelly rewards today — moved on to the next mission without jelly (more tomorrow)';
  }

  @override
  String get missionJellyDoneShort => 'Jelly done today · more tomorrow';

  @override
  String get missionSwapTitle => 'Change Mission';

  @override
  String missionSwapBody(String current, String next) {
    return 'Swap the $current mission\nfor $next?\n\nNo reward, and current progress will be lost.';
  }

  @override
  String missionSwapImpossible(String next) {
    return 'If the upgrade mission is too hard,\nyou can swap it for $next for free.\n\nNo reward, and current progress will be lost.';
  }

  @override
  String get missionSwapFreeShort => 'Tap to swap free';

  @override
  String get missionSwapAction => 'Swap';

  @override
  String get missionSwapFree => 'Swap free';

  @override
  String get missionSwapped => 'Mission changed';

  @override
  String get missionSwapFailed => 'Can\'t change the mission right now';

  @override
  String get missionsTitle => 'Missions';

  @override
  String get missionKillMonsters => 'Hunt Monsters';

  @override
  String get missionKillBosses => 'Defeat Bosses';

  @override
  String get missionBuyUpgrades => 'Upgrade Stats';

  @override
  String get missionForgeItems => 'Forge Gear';

  @override
  String get missionReachStage => 'Reach Stage';

  @override
  String get missionClaim => 'Claim';

  @override
  String get missionComplete => 'Complete! Tap to claim';

  @override
  String get missionClaimedSnack => 'Mission reward claimed!';

  @override
  String get upAttackDesc => 'Increases damage dealt per hit.';

  @override
  String get upAttackSpeedDesc => 'More attacks per second; faster hunting.';

  @override
  String get upCritDesc => 'Increases critical hit chance.';

  @override
  String get upCritDamageDesc =>
      'Increases the critical hit damage multiplier.';

  @override
  String get upBossDamageDesc => 'Extra damage dealt to bosses.';

  @override
  String get upMaxHpDesc => 'Increases max HP so you last longer.';

  @override
  String get upDefenseDesc => 'Reduces damage taken from enemies.';

  @override
  String get upRegenDesc =>
      'Recover a share of max HP every second. Lets you outlast hits.';

  @override
  String get upRewardDesc => 'More gold earned per monster kill.';

  @override
  String get upXpDesc => 'More XP earned per monster kill.';

  @override
  String get upBugFindDesc => 'Increases the chance to find bugs.';

  @override
  String get upMaterialFindDesc => 'Increases enhancement materials gained.';

  @override
  String get upEvadeDesc =>
      'Chance to dodge a monster\'s attack and take no damage. Works on bosses too.';

  @override
  String get upBoostDesc =>
      'Each tap fills the boost more, so you keep max boost with fewer taps.';

  @override
  String get upBugBuffDesc =>
      'Gold bonus grows with bugs owned + species discovered in the Codex (up to 50 combined).';

  @override
  String get tagCommonMaterial => 'Material';

  @override
  String get tagPremium => 'Premium';

  @override
  String get materialChitinDesc =>
      'A hard exoskeleton shard. Used for advanced upgrade costs, training points and breakthroughs.';

  @override
  String get materialMineralDesc =>
      'A hard mined mineral. Used for advanced upgrade costs, training points and breakthroughs.';

  @override
  String get materialSapDesc =>
      'Hardened crystallized tree sap. Used for advanced upgrade costs, training points and breakthroughs.';

  @override
  String get materialJellyDesc =>
      'A special currency for egg and skill draws, extra slots, and skipping waits.';

  @override
  String get materialFossil => 'Fossil Shard';

  @override
  String get materialFossilDesc =>
      'A shard of petrified insect. One is spent per hammer strike at the forge.';

  @override
  String get saveBrokenTitle => 'Couldn\'t open your save';

  @override
  String get saveBrokenUpdate =>
      'This account’s save is newer than the app.\nUpdate to the latest version to continue where you left off.';

  @override
  String get saveBrokenCorrupt =>
      'Your save couldn\'t be read.\nThe original is kept safely on this device and was not overwritten.';

  @override
  String get saveBrokenKeep =>
      'The game is paused to protect your progress. Continuing could erase your save.';

  @override
  String get saveBrokenSupport => 'Contact support';

  @override
  String get eventRewardTitle => 'Bug King Trials results are in';

  @override
  String eventRewardRank(String round, int rank) {
    return 'Round $round — rank $rank';
  }

  @override
  String get eventRewardNone =>
      'You didn\'t place this round. Here\'s your entry reward!';

  @override
  String get eventRewardPhysical =>
      'You placed for a real prize! Fill in the form below. Physical prizes ship to Korean addresses only — outside Korea you receive the in-game rewards.';

  @override
  String get eventRewardApply => 'Claim prize';

  @override
  String get eventRewardClaim => 'Collect';

  @override
  String badgeChampion(int round) {
    return 'R$round Champion';
  }

  @override
  String badgeSilver(int round) {
    return 'R$round 2nd';
  }

  @override
  String badgeBronze(int round) {
    return 'R$round 3rd';
  }

  @override
  String badgeFinalist(int round) {
    return 'R$round Finalist';
  }

  @override
  String get nicknameBadChars =>
      'Letters and numbers only (no emoji or stray marks)';

  @override
  String get nicknameSameName =>
      'Please pick a name different from your current one.';

  @override
  String get eventRewardsTitle => 'Rank rewards';

  @override
  String get eventRankOne => '1st';

  @override
  String eventRankRange(int a, int b) {
    return '$a–$b';
  }

  @override
  String get eventRewardRealBug => 'Real beetle (ships in Korea)';

  @override
  String eventRewardJelly(int n) {
    return 'Jelly ×$n';
  }

  @override
  String get eventRewardParticipationRow => 'Entry (1+ runs)';

  @override
  String buffCooldownAsk(String t, int n) {
    return 'Next free activation in $t.\nActivate now for $n jelly?';
  }

  @override
  String buffBtnFreeLeft(String t) {
    return 'Free in $t';
  }

  @override
  String buffBtnJelly(int n) {
    return 'Use $n';
  }

  @override
  String buffBtnPassLeft(int n) {
    return 'Pass: ${n}d left';
  }

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String eventRewardTitleAward(String name) {
    return 'Title “$name”';
  }

  @override
  String get stanceCycle => 'ATK › HEAL › DEF › ATK';

  @override
  String tierClearTitle(String name) {
    return '$name difficulty cleared!';
  }

  @override
  String tierNextTitle(String name) {
    return 'Entering $name difficulty';
  }

  @override
  String get tierNextBody =>
      'Zone, level, upgrades, gold and materials reset to the beginning.\n\nBugs, gear, the dex, jelly and skills all stay with you.\n\nRankings sort by difficulty first - moving up puts you above lower tiers even at a low level.\n\nMonsters get much stronger.';

  @override
  String get tierNextGo => 'Enter';

  @override
  String get tierStayHere => 'Stay a while';

  @override
  String get tierAllClear =>
      'You conquered every difficulty. A true entomologist!';

  @override
  String get tierEasy => 'Easy';

  @override
  String get tierNormal => 'Normal';

  @override
  String get tierHard => 'Hard';

  @override
  String get tierExtreme => 'Extreme';

  @override
  String get netLostTitle => 'Connection lost';

  @override
  String get netLostBody =>
      'Check your internet connection.\nProgress is only saved while connected.';

  @override
  String get netRetry => 'Retry';

  @override
  String get sessionTakenTitle => 'Playing on another device';

  @override
  String get sessionTakenBody =>
      'This account was opened on another device.\n\nContinue here to load the progress from that device.';

  @override
  String get sessionTakenContinue => 'Continue on this device';

  @override
  String get sessionTakenFailed =>
      'Couldn\'t load. Please try again in a moment.';

  @override
  String get netToTitle => 'Back to title';

  @override
  String get netStillDown => 'Still not connected';

  @override
  String get materialsHint =>
      'Materials — used for upgrades, training, breakthroughs & crafting (tap for details)';

  @override
  String get chatHint => 'Type a message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatEmpty => 'No messages yet. Say hello!';

  @override
  String get chatUnavailable => 'Chat isn\'t available right now';

  @override
  String get chatSendFailed => 'Couldn\'t send your message';

  @override
  String chatTooLong(int max) {
    return 'Message is too long (max $max)';
  }

  @override
  String get chatBlockedWord => 'That message contains blocked words';

  @override
  String get chatTooFast => 'Please slow down a little';

  @override
  String chatMuted(String time) {
    return 'You\'re muted in chat · $time left';
  }

  @override
  String get chatSpamWarning =>
      'This looks like spam. Keep going and you\'ll be muted for a while';

  @override
  String get chatBlockedList => 'Blocked users';

  @override
  String get chatBlockedListEmpty => 'You haven\'t blocked anyone';

  @override
  String chatUnblockTitle(String name) {
    return 'Unblock $name?';
  }

  @override
  String get chatUnblockBody => 'You\'ll see their messages again.';

  @override
  String get chatReport => 'Report';

  @override
  String get chatBlock => 'Block';

  @override
  String get chatUnblock => 'Unblock';

  @override
  String get chatDelete => 'Delete';

  @override
  String get chatDeleted => 'Message deleted';

  @override
  String get chatDeleteTitle => 'Delete this message?';

  @override
  String get chatDeleteBody =>
      'This removes your message for everyone. It can\'t be undone.';

  @override
  String get chatReported => 'Reported. We\'ll review it';

  @override
  String chatBlockedUser(String name) {
    return 'Blocked $name';
  }

  @override
  String chatUnblockedUser(String name) {
    return 'Unblocked $name';
  }

  @override
  String get chatBlockedMessage => 'Message from a blocked user';

  @override
  String get chatReportTitle => 'Report this message?';

  @override
  String get chatReportBody =>
      'Report abuse, spam or scams. Repeatedly reported users get restricted.';

  @override
  String chatBlockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get chatBlockBody =>
      'You won\'t see their messages anymore. You can undo this in settings.';

  @override
  String get chatTranslate => 'Translate';

  @override
  String get chatTranslated => 'Translated';

  @override
  String get chatShowOriginal => 'See original';

  @override
  String get chatShowTranslated => 'See translation';

  @override
  String get chatRules =>
      'Please be respectful. Abuse, ads and sharing personal info are not allowed.';

  @override
  String get nicknameBlockedWord => 'That nickname contains blocked words';

  @override
  String get nicknameTaken => 'That nickname is already in use';

  @override
  String get rankPopupTitle => 'Progress Ranking';

  @override
  String get rankSuffix => 'th';

  @override
  String get rankFirstCheck => 'First ranking check — good luck!';

  @override
  String get rankUnchanged => 'No change since last time';

  @override
  String rankChangedFromTo(int from, int to) {
    return '#$from → #$to';
  }

  @override
  String rankTopStreak(int days) {
    return 'Day $days at #1 👑';
  }

  @override
  String get nicknameRequiredTitle => 'Choose a nickname';

  @override
  String get nicknameRequiredBody =>
      'This is the name other collectors will see. You only set it once.';

  @override
  String get nicknameSuggestPrefix => 'Bug';

  @override
  String get nicknameSuggestedNote =>
      'We picked a name for you. Keep it or type your own.';

  @override
  String get bugDetailMore => 'Growth & stats details';

  @override
  String get bugDetailLess => 'Show less';

  @override
  String storeFirstBonus(int n) {
    return 'First purchase 2x! +$n bonus jelly';
  }

  @override
  String jellyShortHave(int n) {
    return 'You have $n jelly';
  }

  @override
  String get jellyShortFirstBonus =>
      'Jelly packs are 2x on your first purchase!';

  @override
  String get discoveryNewTitle => 'New bug discovered!';

  @override
  String get discoveryVariantTitle => 'Rare color found!';

  @override
  String get discoveryVariantNote => 'A very rare, differently colored bug!';

  @override
  String discoveryDexProgress(int n, int total) {
    return 'Bugdex $n / $total';
  }

  @override
  String get discoveryOk => 'Nice!';

  @override
  String get trialDuelHint =>
      'This is how a fully grown bug fights — want to try a round?';

  @override
  String get trialDuelButton => 'Try a duel';

  @override
  String get trialDuelAfter =>
      'That was a trial with a fully grown bug. Raise the bugs you catch to adults and you can battle other players in the Battle tab below.';

  @override
  String rarityAutoFeedBody(String ups, String fodder) {
    return 'Feeds bugs of the same species to raise rarity (lower-rarity bugs fill less).\nRarity ups: $ups · bugs used as material: $fodder';
  }

  @override
  String guideRarityFeed(String common, String epic, String legend) {
    return 'Rarity up: feeding bugs of the same species fills nutrients. Lower-rarity bugs fill a little (Common $common), higher-rarity bugs fill a lot (Epic $epic), and Legendary needs $legend. Bugs rarer than this one, and protected or invested bugs, are never fed. Trained stats stay.';
  }

  @override
  String rarityWorthBtn(int cur, int next) {
    return 'Nutrients $cur / $next';
  }

  @override
  String get rarityFeedTitle => 'Feed bugs';

  @override
  String get rarityFeedBody =>
      'Feeding bugs of the same species fills nutrients. Lower-rarity bugs fill a little, higher-rarity bugs fill a lot. When nutrients are full, the rarity goes up. Essence for grade-ups builds up at the same time.';

  @override
  String rarityFeedGauge(int cur, int next, String name) {
    return 'Nutrients $cur / $next → $name';
  }

  @override
  String rarityFeedToNext(int n, String to) {
    return 'To next: $n → $to';
  }

  @override
  String rarityFeedAll(int n, String to) {
    return 'Feed all: $n → $to';
  }

  @override
  String get rarityFeedNone => 'No same-species bugs to feed';

  @override
  String get rarityNeedOnline => 'Connect to the internet to raise rarity';

  @override
  String guideFairyFeed(
    String common,
    String epic,
    String mythic,
    String perLevel,
    String caps,
  ) {
    return 'Feeding fairies of the same kind fills nutrients; when full, the grade goes up. Lower-grade fairies fill a little (Common $common), higher-grade ones fill a lot (Epic $epic), and Mythic needs $mythic. Quality carries over when the grade rises. Busy (companion, helper, errand), bonded, leveled-up and higher-grade fairies are never used as material. +$perLevel stats per level · max level by grade $caps.';
  }

  @override
  String get fairyFeedBtn => 'Feed';

  @override
  String get fairyFeedTitle => 'Feed fairies';

  @override
  String get fairyFeedBody =>
      'Feeding fairies of the same kind fills nutrients. Lower-grade fairies fill a little, higher-grade ones fill a lot. When nutrients are full the grade goes up, and quality carries over.';

  @override
  String get fairyFeedNone => 'No fairies of the same kind to feed';

  @override
  String get fairyFeedNote =>
      'Fairies that are busy (companion, helper, errand), bonded, leveled-up or of a higher grade than this one are never fed.';

  @override
  String fairyFeedUp(String grade) {
    return 'Raised to $grade!';
  }

  @override
  String get fairyFeedStored => 'Nutrients stored';

  @override
  String get fairyFeedHubHint =>
      'Tap a fairy and use [Feed] to feed fairies of the same kind. Auto feed feeds the most valued fairy of each kind.';

  @override
  String get fairyAutoFeed => 'Auto feed';

  @override
  String fairyAutoFeedConfirm(String ups, String used) {
    return 'Grade ups: $ups · fairies used as material: $used';
  }

  @override
  String fairyAutoFeedDone(String ups) {
    return 'Grade up ×$ups';
  }

  @override
  String get guideStorageFeed =>
      'Disassemble unwanted bugs for materials, or extract them (buttons at the bottom of bug details). Extracting adds both nutrients and essence to that species\' bag: nutrients raise rarity, essence pays for grade-ups and passive rerolls. Locked bugs are never used as material. Equipped, hatching and training bugs are not used either.';

  @override
  String guidePassiveRerollFeed(String essence, String jelly) {
    return 'Reroll: spend $essence species essence or $jelly jelly to reroll the size, then keep the new or current value. The type never changes.';
  }

  @override
  String rarityFeedGrade(int n) {
    return 'Essence +$n';
  }

  @override
  String igGradeUpFunds(String have, String need) {
    return 'Essence $have / $need';
  }

  @override
  String igNeedMoreFunds(String n) {
    return 'Need $n more essence — extract bugs of the same species';
  }

  @override
  String igLegacyEssenceFirst(String n) {
    return 'Your $n leftover essence is used first';
  }

  @override
  String passiveRerollFundsHave(String have) {
    return 'Essence: $have';
  }

  @override
  String get rarityFeedNote =>
      'Protected or invested bugs, and bugs rarer than this one, are never fed.';

  @override
  String rarityFeedStored(int cur, int next) {
    return 'Nutrients stored ($cur / $next)';
  }

  @override
  String get renameForcedTitle => 'Please change your nickname';

  @override
  String get renameForcedBody =>
      'An operator asked you to change your nickname.\nIt is shown to other players, so it must follow the rules.\nThis change is free.';

  @override
  String get nicknameChangeTitle => 'Change nickname';

  @override
  String get nicknameChangeBody =>
      'Changing your nickname costs insect jelly. Proceed?';

  @override
  String get nicknameChangeConfirm => 'Change';

  @override
  String get nicknameFallback => 'Player';

  @override
  String get battleServerFailed =>
      'Couldn\'t confirm the battle result. Check your connection';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredBody =>
      'Please update to the latest version to keep playing.';

  @override
  String get updateAvailableTitle => 'New version available';

  @override
  String get updateAvailableBody => 'An improved version is ready. Update now?';

  @override
  String get updateNow => 'Update';

  @override
  String get updateLater => 'Later';

  @override
  String get maintenanceTitle => 'Under maintenance';

  @override
  String get maintenanceBody =>
      'The server is under maintenance. Please try again in a moment.';

  @override
  String get connectionRequiredTitle => 'Connection required';

  @override
  String get connectionRequiredBody =>
      'An internet connection is required to play. Check your network and try again.';

  @override
  String get retryButton => 'Retry';

  @override
  String get accountSignInApple => 'Sign in with Apple';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get titleStartGuest => 'Play as guest';

  @override
  String get titleOr => 'or';

  @override
  String get titleLoading => 'Loading…';

  @override
  String get guestNudgeTitle => 'Sign in before you start?';

  @override
  String get guestNudgeBody =>
      'Without signing in, your progress and rank can\'t be restored if you change devices or delete the app. Sign in to keep the bugs and the rank you earn.';

  @override
  String get guestNudgeSignIn => 'Sign in';

  @override
  String get guestNudgeContinue => 'Continue as guest';

  @override
  String get guestWarnTitle => 'You\'re playing as a guest';

  @override
  String get guestWarnBody =>
      'This is a temporary device account. If you delete the app or switch devices, your bugs and rank are gone. Sign in to keep them safe.';

  @override
  String get guestWarnPurchaseBody =>
      'Thanks for your purchase! You\'re playing as a guest, so deleting the app or switching devices will lose your purchases and progress. Link a Google (or Apple) account to keep them safe.';

  @override
  String get titleStoreName => 'Bug Champ';

  @override
  String get titleStoreTagline => 'Idle Collect & Battle';

  @override
  String nicknameChangeCostHint(int cost) {
    return 'Costs $cost jelly to change';
  }

  @override
  String incubatorAdSkip(int pct) {
    return '⏩ Free $pct% skip';
  }

  @override
  String get incubatorAdSkipDone => 'Hatching time reduced!';

  @override
  String get nicknameEditAction => 'Change nickname';

  @override
  String nicknameEditActionCost(int cost) {
    return 'Change for $cost jelly';
  }

  @override
  String get notifHatchTitle => 'Hatched!';

  @override
  String get notifHatchBody => 'An egg has hatched. Check your storage.';

  @override
  String get settingsNotify => 'Notifications';

  @override
  String get notifyOfflineFull => 'Offline rewards full';

  @override
  String get notifyHatchDone => 'Hatching complete';

  @override
  String get notifyDaily => 'Daily reward time';

  @override
  String get incubatorInstant => 'Hatch now';

  @override
  String get incubatorAdSkipBtn => 'Skip for free';

  @override
  String get notifyAll => 'Enable notifications';

  @override
  String get notEnoughMaterials => 'Not enough materials';

  @override
  String get notifGiftTitle => 'A gift arrived!';

  @override
  String get notifGiftBody =>
      'Gifts are waiting. Claim them before they expire.';

  @override
  String get notifyGift => 'Surprise gifts';

  @override
  String get notifyQuietHours => 'Quiet hours (10 PM - 8 AM)';

  @override
  String get pvpTicketTitle => 'Duel tickets';

  @override
  String pvpTicketCount(int tickets, int max) {
    return '$tickets/$max';
  }

  @override
  String pvpTicketNextIn(String time) {
    return 'Next in $time';
  }

  @override
  String get pvpTicketSettling => 'Settling\nNew season Mon 09:00 KST';

  @override
  String get pvpTicketFullLabel => 'Full';

  @override
  String get pvpTicketNone =>
      'You need a duel ticket to fight. Charge one below.';

  @override
  String pvpTicketAdBtn(int amount) {
    return 'Free refill +$amount';
  }

  @override
  String pvpTicketAdLeft(int used, int limit) {
    return '$used/$limit today';
  }

  @override
  String pvpTicketJellyBtn(int cost) {
    return 'Refill for $cost jelly';
  }

  @override
  String pvpTicketCharged(int amount) {
    return 'Tickets +$amount';
  }

  @override
  String get pvpTicketFilled => 'Tickets filled up';

  @override
  String get pvpTicketAlreadyFull =>
      'Tickets are full — no free refill was used';

  @override
  String get pvpTicketChargeFailed =>
      'Could not charge tickets. Try again in a moment.';

  @override
  String get pvpTicketWhy =>
      'Tickets keep the duel ranking about strength, not how many matches you grind.';

  @override
  String adDailyLimit(int limit) {
    return 'Today\'s free rewards are used up ($limit/day)';
  }

  @override
  String get noticeTitle => 'Notices';

  @override
  String get noticeEmpty => 'No notices right now.';

  @override
  String get noticeFailed => 'Couldn\'t load notices. Check your connection.';

  @override
  String get mailNoticeSection => 'From the team';

  @override
  String get mailClaim => 'Claim';

  @override
  String get mailClaimAll => 'Claim all';

  @override
  String get mailReadMore => 'Read more';

  @override
  String get mailConfirm => 'OK';

  @override
  String get gachaTitle => 'Egg Draw';

  @override
  String get gachaDesc =>
      'Potential 3★+ guaranteed (wild never gives 5★) · 10x variant odds';

  @override
  String gachaPityLeft(int n) {
    return 'Legendary guaranteed within $n draws';
  }

  @override
  String gachaDraw(int n) {
    return 'Draw for $n jelly';
  }

  @override
  String get gachaResultTitle => 'From the egg...';

  @override
  String get gachaPickTitle => 'Pick a card';

  @override
  String get gachaPickHint => 'One of three. You only find out by opening it';

  @override
  String get gachaResultHint => 'Put the egg in an incubator to raise it';

  @override
  String get gachaStorageFull => 'Storage is full';

  @override
  String get gachaOff => 'Not available right now';

  @override
  String get giftCodeTitle => 'Gift code';

  @override
  String get giftCodeHint => 'Enter a code from an event or announcement.';

  @override
  String get giftCodeField => 'CODE';

  @override
  String get giftCodeSubmit => 'Redeem';

  @override
  String get giftCodeChecking => 'Checking…';

  @override
  String get giftCodeOk => 'Rewards claimed!';

  @override
  String get giftCodeBad => 'That code doesn\'t exist';

  @override
  String get giftCodeExpired => 'That code has expired';

  @override
  String get giftCodeExhausted => 'That code has run out';

  @override
  String get giftCodeUsed => 'You\'ve already used this';

  @override
  String get giftCodeFailed =>
      'Couldn\'t reach the server. Try again in a moment.';

  @override
  String get reviewAction => 'Rate the game';

  @override
  String get chatAdminBadge => 'STAFF';

  @override
  String get autoEquip => 'Auto';

  @override
  String get autoEquipDone => 'Equipped your strongest bugs';

  @override
  String get autoEquipAlready => 'Already the best line-up';

  @override
  String get autoTeam => 'Auto';

  @override
  String get autoTeamDone => 'Picked your strongest team';

  @override
  String get autoTeamAlready => 'Already the best team';

  @override
  String teamPowerAura(String power) {
    return '(aura +$power)';
  }

  @override
  String teamPower(String power) {
    return 'Team power $power';
  }

  @override
  String get slotTool => 'Tool';

  @override
  String get slotHat => 'Hat';

  @override
  String get slotTop => 'Top';

  @override
  String get slotBottom => 'Legwear';

  @override
  String get slotShoes => 'Boots';

  @override
  String get slotNecklace => 'Necklace';

  @override
  String get slotRing => 'Ring';

  @override
  String get slotBox => 'Case';

  @override
  String get optAttack => 'Attack';

  @override
  String get optAttackSpeed => 'Attack Speed';

  @override
  String get optCritChance => 'Crit Chance';

  @override
  String get optCritDamage => 'Crit Damage';

  @override
  String get optMaxHp => 'Health';

  @override
  String get optDefense => 'Defense';

  @override
  String get optEvade => 'Evasion';

  @override
  String get optGold => 'Gold Gain';

  @override
  String get optMaterial => 'Material Gain';

  @override
  String get optBugFind => 'Bug Find';

  @override
  String get optBossDamage => 'Boss Damage';

  @override
  String get optSkillDamage => 'Skill Damage';

  @override
  String get optSkillCooldown => 'Skill Cooldown';

  @override
  String get optBoost => 'Tap Boost';

  @override
  String get optOffline => 'Idle Efficiency';

  @override
  String get optPet => 'Pet Power';

  @override
  String get charEquipment => 'Equipment';

  @override
  String get charPets => 'Pets';

  @override
  String get charSkills => 'Skills';

  @override
  String get charPower => 'Power';

  @override
  String get charEmptySlot => 'Empty';

  @override
  String get forgeTitle => 'Forge';

  @override
  String get forgeHammer => 'Smelt';

  @override
  String get forgeAuto => 'Auto forge';

  @override
  String get forgeResultKeep => 'Equip';

  @override
  String get forgeResultDrop => 'Sell';

  @override
  String forgeResultSell(String n) {
    return 'Sell for $n';
  }

  @override
  String get forgeCurrent => 'Equipped';

  @override
  String get forgeNoFossil => 'No fossil shards';

  @override
  String forgeLevel(int lv) {
    return 'Forge Lv.$lv';
  }

  @override
  String forgeStep(int cur, int max) {
    return 'Forge upgrade $cur/$max';
  }

  @override
  String get forgeUpgrading => 'Upgrading';

  @override
  String get forgeReady => 'Done!';

  @override
  String get forgeRush => 'Rush';

  @override
  String get forgeClaim => 'Claim';

  @override
  String get forgeNext => 'Next level odds';

  @override
  String get forgeMaxLevel => 'Max level';

  @override
  String get forgeAutoTarget => 'Wanted options';

  @override
  String get forgeStopOnHit => 'Stop when a match appears';

  @override
  String get skillLearn => 'Learn';

  @override
  String skillLevelUp(int lv, int next) {
    return 'Lv.$lv → $next';
  }

  @override
  String get skillEquipped => 'Equipped';

  @override
  String get skillSlotsFull => 'Skill slots are full';

  @override
  String get skillAuto => 'AUTO';

  @override
  String get skillTimingBonus => 'Perfect timing!';

  @override
  String skillReflect(String n) {
    return 'Reflect $n';
  }

  @override
  String get skillBlocked => 'Blocked';

  @override
  String get evadePop => 'Dodge!';

  @override
  String get skillGacha => 'Draw';

  @override
  String get skillGachaTitle => 'Skill Draw';

  @override
  String skillGachaFreeLeft(String n) {
    return '$n free today';
  }

  @override
  String skillGachaPityLeft(String grade, String n) {
    return '$grade guaranteed within $n';
  }

  @override
  String get skillGachaFree => 'Free draw';

  @override
  String skillGachaOne(String n) {
    return '1× · $n jelly';
  }

  @override
  String skillGachaTen(String n) {
    return '10× · $n jelly';
  }

  @override
  String skillTimes(String n) {
    return '×$n';
  }

  @override
  String get skillGachaOdds => 'View odds';

  @override
  String get skillGachaOddsTitle => 'Skill draw odds';

  @override
  String skillGachaOddsGrade(String grade, String p, String each) {
    return '$grade $p% · $each% per skill';
  }

  @override
  String skillGachaOddsNote(String n, String pity, String grade) {
    return 'Each draw gives $n shards of one skill. Draw #$pity is guaranteed $grade or better; the count restarts when $grade appears.';
  }

  @override
  String skillGachaResult(String name, String n) {
    return '$name shards +$n';
  }

  @override
  String get skillSweep => 'Sweep';

  @override
  String get skillSweepTitle => 'Boss Sweep';

  @override
  String skillSweepDesc(String tier, String n) {
    return 'Counts as defeating a boss again at your highest cleared difficulty ($tier) and gives $n skill shards (amount guaranteed; which skill is random).';
  }

  @override
  String skillSweepToday(String used, String max) {
    return 'Used $used/$max today';
  }

  @override
  String skillSweepFree(String n) {
    return 'Free sweep · $n left';
  }

  @override
  String skillSweepPaid(String n) {
    return 'Sweep · $n jelly';
  }

  @override
  String get skillSweepNoBoss =>
      'Defeat at least one\nhunting ground boss to sweep';

  @override
  String get skillSweepLocked => 'Beat a boss';

  @override
  String get skillGradeUpShort => 'Shard upgrade';

  @override
  String get skillShardsTitle => 'My shards';

  @override
  String get skillWildShort => 'Any';

  @override
  String get skillSweepLimit => 'No sweeps left today';

  @override
  String get skillSweepOddsTitle => 'Boss sweep odds';

  @override
  String skillSweepOddsNote(String n, String tier) {
    return 'Each sweep gives $n shards of one skill (amount guaranteed). The grade is drawn first, then every skill in that grade is equally likely. Based on your highest cleared difficulty ($tier).';
  }

  @override
  String skillShardPop(String n) {
    return 'Shard +$n';
  }

  @override
  String get skillMaterials => 'Skill materials';

  @override
  String skillGradeWild(String grade) {
    return '$grade wild';
  }

  @override
  String get skillGradeUp => 'Upgrade';

  @override
  String skillGradeUpTitle(String from, String to) {
    return '$from shards → $to wild shard';
  }

  @override
  String skillGradeUpDesc(String ratio, String from, String to) {
    return 'Turn $ratio $from shards into 1 $to wild shard, usable on any $to skill. Pick the shards to use.';
  }

  @override
  String skillGradeUpMake(String n) {
    return 'Make $n';
  }

  @override
  String skillGradeUpDone(String n, String grade) {
    return 'Made $n $grade wild shards';
  }

  @override
  String get skillGradeUpPick => 'Pick shards to use';

  @override
  String skillGradeUpHint(String grade, String n) {
    return 'Unused shards → $grade wild ×$n!';
  }

  @override
  String get skillGradeUpHintGo => 'Upgrade';

  @override
  String get skillEquip => 'Equip';

  @override
  String get skillUnequip => 'Unequip';

  @override
  String skillSlotsInfo(String n, String max) {
    return 'Equipped $n/$max';
  }

  @override
  String get skillNextSlotHint => 'More slots open at new difficulties';

  @override
  String skillShardProgressWild(String have, String wild, String need) {
    return 'Shards $have+$wild wild/$need';
  }

  @override
  String get skillUnlock => 'Unlock';

  @override
  String skillUnlockTitle(String name) {
    return 'Unlock $name';
  }

  @override
  String skillUnlockCostWithAny(String n, String any) {
    return '$n shards + $any wild';
  }

  @override
  String skillUnlocked(String name) {
    return '$name unlocked!';
  }

  @override
  String skillShardProgress(String have, String need) {
    return 'Shards $have/$need';
  }

  @override
  String get skillLocked => 'Locked';

  @override
  String get skillMaxLevel => 'MAX';

  @override
  String get skillTrain => 'Train';

  @override
  String skillTrainingNow(String name, String lv, String left) {
    return 'Training $name Lv.$lv · $left';
  }

  @override
  String get skillTrainClaim => 'Finish';

  @override
  String skillTrainInstant(String n) {
    return 'Finish now · $n jelly';
  }

  @override
  String get actionInstant => 'Finish now';

  @override
  String get skillTrainConfirmTitle => 'Finish training now';

  @override
  String skillTrainConfirm(String n) {
    return 'Spend $n jelly to finish now?';
  }

  @override
  String skillTrainCostShards(String n, String time) {
    return '$n shards · $time';
  }

  @override
  String skillTrainCostWithAny(String n, String any, String time) {
    return '$n shards + $any wild · $time';
  }

  @override
  String skillTrainTitle(String name) {
    return 'Train $name';
  }

  @override
  String skillLevelUpDone(String name, String lv) {
    return '$name reached Lv.$lv!';
  }

  @override
  String get skillErrNotEnoughShards => 'Not enough shards';

  @override
  String get skillErrTrainingBusy => 'Another skill is already training';

  @override
  String get skillActiveSoon => 'Active skills are coming soon';

  @override
  String get skillHowToGet =>
      'Skill shards drop from hunting ground bosses (guaranteed on first kill) and elite monsters';

  @override
  String skillCooldown(String s) {
    return 'Cooldown ${s}s';
  }

  @override
  String get skillKindActive => 'Active';

  @override
  String get skillKindPassive => 'Passive';

  @override
  String skillShardsGot(String list) {
    return 'Skill shards · $list';
  }

  @override
  String get skillReviveToast => 'Molting! You got back up';

  @override
  String skillFxMaterialFind(String v) {
    return 'Material gain +$v%';
  }

  @override
  String skillFxBugFind(String v) {
    return 'Bug find +$v%';
  }

  @override
  String skillFxBossDamage(String v) {
    return 'Boss damage +$v%';
  }

  @override
  String skillFxPerPetAttack(String v) {
    return 'Attack +$v% per equipped bug';
  }

  @override
  String skillFxKillHeal(String v) {
    return 'Heal on kill +$v%';
  }

  @override
  String skillFxRevive(String v) {
    return 'Revive at $v% HP when defeated';
  }

  @override
  String skillFxMaterialBurst(String v, String d) {
    return 'Materials ×$v for ${d}s';
  }

  @override
  String skillFxAttackSpeed(String v, String d) {
    return 'Attack speed ×$v for ${d}s';
  }

  @override
  String skillFxAreaDamage(String v) {
    return 'Hit everything for ${v}s of damage';
  }

  @override
  String skillFxPetPower(String v, String d) {
    return 'Bug power ×$v for ${d}s';
  }

  @override
  String skillFxBurstDamage(String v) {
    return 'A strike worth ${v}s of damage';
  }

  @override
  String skillFxInvulnerable(String d) {
    return 'Immune to damage for ${d}s';
  }

  @override
  String get charTabStats => 'Stats';

  @override
  String get charTabPets => 'Pets';

  @override
  String get charTabSkills => 'Skills';

  @override
  String get forgeGradeButton => 'Forge grade';

  @override
  String get statHp => 'Health';

  @override
  String get statLevelBonus => 'Level bonus (ATK·HP)';

  @override
  String get statGoldGain => 'Gold Gain';

  @override
  String get statMaterialGain => 'Material Gain';

  @override
  String get statBugFind => 'Bug Find';

  @override
  String get statEvade => 'Evasion';

  @override
  String get charNoPet => 'No pet';

  @override
  String get charPetHint => 'Manage pets in Storage';

  @override
  String get forgeAutoShort => 'Auto';

  @override
  String get forgeStackFull => 'The anvil is full';

  @override
  String get forgeStackHint => 'Tap to open';

  @override
  String get sceneCatchTap => 'Tap now!';

  @override
  String get forgeResultNew => 'New';

  @override
  String get forgeFilter => 'Filter';

  @override
  String get forgeFilterHint =>
      'Only results with at least one checked stat are kept.';

  @override
  String get forgeFilterGrade => 'Min grade';

  @override
  String get forgeFilterGradeHint =>
      'Anything below this grade becomes star material or is sold.';

  @override
  String forgeFilterRangeHint(String tier) {
    return 'Ranges show the max for $tier grade';
  }

  @override
  String get optPerfect => 'MAX';

  @override
  String get forgeFilterGradeAll => 'All';

  @override
  String get forgeFilterOption => 'Stats';

  @override
  String forgeStrikes(int n) {
    return 'x$n';
  }

  @override
  String get forgeStrikePick => 'Strikes per hammer';

  @override
  String get forgeStrikePickHint =>
      'How many to forge per hammer blow. Applies to manual taps too.';

  @override
  String forgeStrikeLocked(int n) {
    return 'Needs zone $n';
  }

  @override
  String get forgeStrikeAuto => 'Max';

  @override
  String get forgeReroll => 'Reroll';

  @override
  String get forgeExpand => 'Expand';

  @override
  String get forgeExpandMax => 'MAX';

  @override
  String get forgeRushTitle => 'Hammer rush';

  @override
  String forgeRushBody(int cost, int sec) {
    return 'Spend $cost jelly to hammer twice as fast for ${sec}s.\nUsing it again adds to the remaining time.';
  }

  @override
  String forgeRushLeft(int sec) {
    return '${sec}s left';
  }

  @override
  String polishKindHint(String mult) {
    return 'Pick a type for ×$mult cost';
  }

  @override
  String get polishTitle => 'Refine Option';

  @override
  String get polishNow => 'Now';

  @override
  String get polishOld => 'Before';

  @override
  String get polishNew => 'New';

  @override
  String polishStacks(String n, String max, String floor) {
    return 'Refined $n× (cost stops rising at $max) · now $floor% of max · the next value is always higher';
  }

  @override
  String get polishRandomKind => 'Random type';

  @override
  String polishHint(String have) {
    return 'Each polish costs more · $have fossils';
  }

  @override
  String get polishChooseHint =>
      'The new value is higher — keep the old one if you prefer its type';

  @override
  String get polishKeepOld => 'Keep old';

  @override
  String get polishTakeNew => 'Take new';

  @override
  String get polishNoFossil => 'Not enough fossils';

  @override
  String get polishBadKind => 'That type is already on the other line';

  @override
  String get polishFailed => 'Can\'t refine right now';

  @override
  String get starMaxed => 'Stars are maxed';

  @override
  String starFeedHint(String have, String need) {
    return 'Star material $have/$need — feed same-slot gear from the anvil (filtered auto-forge gear counts too)';
  }

  @override
  String starUpStart(String n, String time) {
    return 'Start ★$n · $time';
  }

  @override
  String starUpLeft(String n, String left) {
    return '★$n in progress · $left left';
  }

  @override
  String starUpFinish(String n) {
    return 'Finish ★$n';
  }

  @override
  String get starUpInstantTitle => 'Finish star upgrade now';

  @override
  String starUpInstantBody(String n) {
    return 'Spend jelly to finish ★$n now?';
  }

  @override
  String get starReady =>
      'Star materials ready — start the star upgrade from gear details';

  @override
  String forgeTranscendTitle(String n, String max) {
    return 'Forge Transcend $n (max $max)';
  }

  @override
  String forgeTranscendBody(String pct, String total) {
    return 'Transcending restarts the forge from Grass, but every grade’s option max rises by +$pct% (+$total% total after this step).';
  }

  @override
  String get forgeTranscendWarn =>
      '⚠️ All equipped and anvil gear disappears (including stars and refined options).';

  @override
  String get forgeTranscendAction => 'Transcend';

  @override
  String get forgeTranscendConfirmTitle => 'Really transcend?';

  @override
  String get forgeTranscendConfirmBody =>
      'All equipped and anvil gear will disappear,\nand the forge restarts from Grass.\n\nThis cannot be undone.';

  @override
  String get forgeTranscendDone => 'Forge transcended! Option max increased';

  @override
  String get forgeTranscendFailed => 'Can’t transcend right now';

  @override
  String forgeTranscendTimeNote(
    String hours,
    String gold,
    String time,
    String floorGold,
    String floorHours,
  ) {
    return 'Transcending takes ${hours}h (Jelly can finish it now). Each transcend raises forge upgrade gold ×$gold · time ×$time, and even low grades cost at least $floorGold gold · ${floorHours}h.';
  }

  @override
  String forgeTranscendStarted(String hours) {
    return 'Transcend started! Claim it in ${hours}h to raise option max';
  }

  @override
  String forgeTranscendInProgress(String n) {
    return 'Forge Transcend $n in progress';
  }

  @override
  String forgeTranscendInProgressBody(String total) {
    return 'Claim it when done to raise option max to +$total% total. You can keep forging and upgrading meanwhile.';
  }

  @override
  String get forgeTranscendClaim => 'Claim transcend';

  @override
  String get forgeTranscendRushTitle => 'Finish transcend now';

  @override
  String forgeTranscendRushConfirm(int jelly) {
    return 'Spend $jelly Jelly to finish the transcend now?';
  }

  @override
  String forgeTranscendMaxed(String pct) {
    return 'Forge fully transcended — option max +$pct%';
  }

  @override
  String get forgeStarLoseTitle => 'Stars will be lost';

  @override
  String forgeStarLoseBody(String stars, String exp) {
    return 'The $stars stars and $exp star materials on your current gear (and any upgrade in progress) will be lost. New gear starts at 0 stars.\n\nSwap anyway?';
  }

  @override
  String get forgeStarCarryTitle => 'Stars carry over';

  @override
  String forgeStarCarryBody(String stars, String exp) {
    return 'Same grade, so the new gear keeps your current gear\'s ★$stars stars and $exp star materials (and any upgrade in progress). Refine counts (cost steps) belong to the options, so the new gear keeps its own.\n\nSwap?';
  }

  @override
  String starBonus(String p) {
    return 'Effect +$p%';
  }

  @override
  String starCarry(String n) {
    return '+$n carried to next star';
  }

  @override
  String starProgress(String have, String need) {
    return 'Next star $have/$need';
  }

  @override
  String get forgeResultFeed => 'Star material';

  @override
  String forgeFeedHint(String slot, String have, String need) {
    return 'Can feed your equipped $slot as star material ($have/$need)';
  }

  @override
  String forgeStarUp(String n, String p) {
    return '$n stars! Option effect +$p%';
  }

  @override
  String get forgeRerollHint =>
      'Grade and slot stay · use Refine to improve an option';

  @override
  String forgeRushOn(int s) {
    return 'Rush ${s}s';
  }

  @override
  String forgeStackCount(int n, int max) {
    return 'Anvil $n/$max';
  }

  @override
  String get forgeNoJelly => 'Not enough jelly';

  @override
  String get upgradeMaxed => 'MAX';

  @override
  String get eliteLabel => 'ELITE';

  @override
  String gateGearHint(String cur, String need) {
    return 'Gear ×$cur · suggested ×$need';
  }

  @override
  String get gateGearWeak => 'Gear is weak — forge attack options';

  @override
  String get regionElementTitle => 'Region element';

  @override
  String get regionElementHint =>
      'Equip bugs whose element overcomes it and their hits get stronger. Bugs attack on their own timing, separately from you.';

  @override
  String get forgeStrikeStart => 'Start';

  @override
  String get forgeStopOnHitHint =>
      'Stops the auto-forge as soon as one passes your filter, saving the rest of your fossils.';

  @override
  String get forgeStopOnHitNoFilter =>
      'Set a filter first so there is something to stop on';

  @override
  String get forgeStoppedOnHit => 'Found what you were after';

  @override
  String get forgeStrikeAutoHint => 'Grows automatically as you clear zones';

  @override
  String get forgeFiltered => 'No match — used as star material or sold';

  @override
  String get elementWheelTitle => 'Elemental Chart';

  @override
  String elementWheelRestrain(String mult) {
    return 'Restrain: hitting the foe a red arrow points to deals ${mult}x damage';
  }

  @override
  String get traitNoneBadge => 'No trait';

  @override
  String get elementWheelHint =>
      'Example: Water → Fire. A Water bug deals more damage to a Fire bug in duels.';

  @override
  String get leagueRewardListTitle => 'First-time reward (once per rank)';

  @override
  String get sideMine => 'YOU';

  @override
  String get sideFoe => 'FOE';

  @override
  String get battleStarting => 'Battle start!';

  @override
  String get sideMineTeam => 'My team';

  @override
  String get sideFoeTeam => 'Opponent';

  @override
  String leagueNeedTrophy(int n) {
    return '$n stars';
  }

  @override
  String seasonRewardNow(String league) {
    return 'Season reward · now $league';
  }

  @override
  String get seasonRewardHint =>
      'Closes every Sunday 09:00 (KST) and pays by your league at that moment. Climb before it closes.';

  @override
  String eventOpensOn(String m, String d) {
    return 'Opens on $m/$d';
  }

  @override
  String eventOpensInDays(int n) {
    return 'D-$n';
  }

  @override
  String eventOpensInHours(int n) {
    return 'Starts in ${n}h';
  }

  @override
  String eventOpensInMinutes(int n) {
    return 'Starts in ${n}m';
  }

  @override
  String get eventSeeFlyer => 'See the flyer';

  @override
  String eventSoonBanner(String when) {
    return 'Bug King Trials · opens $when';
  }

  @override
  String get eventFlyerPrizeTag => '1st place prize';

  @override
  String adCooldown(int n) {
    return 'Next ad available in ${n}s';
  }

  @override
  String get jellyContinueTitle => 'Spend jelly';

  @override
  String jellyContinueAsk(int n) {
    return 'Today\'s free uses are gone. Continue for $n jelly?';
  }

  @override
  String get jellyContinueYes => 'Use jelly';

  @override
  String get giftDoubleCapTitle => 'Free double already used today';

  @override
  String get giftDoubleCapBody =>
      'With a Pass, every gift stays doubled\nand gets claimed automatically.';

  @override
  String get exchangeTitle => 'Exchange';

  @override
  String exchangeHint(String hours) {
    return 'Trade jelly for $hours hours of hunting at your current power';
  }

  @override
  String get exchangeToGold => 'To gold';

  @override
  String get exchangeToMaterial => 'To materials';

  @override
  String exchangeCost(int n) {
    return '$n jelly';
  }

  @override
  String exchangeGetGold(String amount) {
    return 'Get $amount gold';
  }

  @override
  String exchangeGetMaterial(String amount) {
    return 'Get $amount of each material';
  }

  @override
  String get exchangeDone => 'Exchanged!';

  @override
  String get curJelly => 'Jelly';

  @override
  String get exchangeHoldings => 'Your holdings';

  @override
  String get elementGuideBtn => 'Element chart';

  @override
  String get giftAdMoreFreeLine => 'Free double: once a day!';

  @override
  String get giftAdMorePassLine => 'With a Pass, every gift is doubled';

  @override
  String giftDoubleJellyLine(int min, int max) {
    return 'Today\'s first double bonus: $min–$max Bug Jelly!';
  }

  @override
  String get giftGoPassBtn => 'See the Pass';

  @override
  String get eventLegalTitle => 'Contest terms';

  @override
  String get eventLegalHost =>
      'This contest is hosted and run by the Bug Champ team (the developer), who is solely responsible for providing and shipping the prize.';

  @override
  String get eventLegalStores =>
      'Apple and Google are not sponsors of this contest and are not involved in any way.';

  @override
  String get eventLegalPrize =>
      'Rankings are finalized at the end of the contest. The winner will be contacted in-app about prize delivery (a shipping address may be requested). No purchase is necessary to participate or win.';

  @override
  String get eventLegalFair =>
      'Entries involving cheating (tampered data or abnormal access) may be excluded from rankings and prizes.';

  @override
  String get giftBuyPassBtn => 'Buy the Pass';

  @override
  String get supportTitle => 'Contact us';

  @override
  String get supportHint =>
      'Tell us about a bug or anything inconvenient. Your nickname and progress are sent along automatically.';

  @override
  String get supportSend => 'Send';

  @override
  String get supportSent => 'Sent. We will look into it!';

  @override
  String get supportFailed => 'Could not send. Please try again shortly.';

  @override
  String get supportTooFast => 'You can send another one in a moment.';

  @override
  String get zoneConquered => 'Conquered';

  @override
  String get zoneHere => 'You are here';

  @override
  String get zoneLocked => 'Locked';

  @override
  String badgeParticipant(int round) {
    return 'R$round Entrant';
  }

  @override
  String get eventWaitingTitle => 'Waiting for the next contest';

  @override
  String eventNextRound(int no, String date) {
    return 'Round $no opens $date';
  }

  @override
  String eventNextTbd(int no) {
    return 'Round $no schedule will be announced soon';
  }

  @override
  String eventBannerTbd(int no) {
    return 'Round $no · TBA';
  }

  @override
  String eventDateMd(int m, int d) {
    return '$m/$d';
  }

  @override
  String get eventHallTitle => 'Hall of Fame';

  @override
  String eventHallRound(int no, String n) {
    return 'Round $no · $n entrants';
  }

  @override
  String get eventHallEmpty => 'No one is in the Hall of Fame yet';

  @override
  String get eventHallTop10 => '4th–10th';

  @override
  String get eventHallEntrants => 'Everyone who took part';

  @override
  String get eventHallMore => 'and more';

  @override
  String get eventRewardBadgeLabel => 'Badge earned';

  @override
  String tierMoveTitle(String name) {
    return 'Move to $name';
  }

  @override
  String get tierMoveBody =>
      'Upgrades, currency and gear stay as they are.\nZone clear rewards are only given on your highest difficulty.';

  @override
  String get tierMoveGo => 'Move';

  @override
  String tierMoved(String name) {
    return 'Moved to $name';
  }

  @override
  String get pvpRankRewardTitle => 'Duel Season Rank Reward';

  @override
  String pvpRankRewardBody(int rank) {
    return 'You finished #$rank in last season\'s duels!';
  }

  @override
  String pvpRankN(int n) {
    return '#$n';
  }

  @override
  String pvpRankRewardHint(String list) {
    return 'Rank rewards (Jelly) $list';
  }

  @override
  String get duelThrowButton => 'Throw!';

  @override
  String duelGaugeHint(int pct) {
    return 'Tap anywhere to stop · the closer to green, the stronger your attack this bout (up to +$pct%)';
  }

  @override
  String duelBout(int n) {
    return 'Bout $n';
  }

  @override
  String get duelFinishRingOut => 'Ring out!';

  @override
  String get duelFinishFlip => 'Flipped!';

  @override
  String get duelFinishKnockout => 'Knockout!';

  @override
  String get duelFinishTimeUp => 'Decision!';

  @override
  String get duelBoutWin => 'Bout won!';

  @override
  String get duelBoutLose => 'Bout lost…';

  @override
  String get duelSkip => 'Skip';

  @override
  String duelTrophy(String delta) {
    return 'Stars $delta';
  }

  @override
  String get duelResultOk => 'OK';

  @override
  String get duelNeedThree => 'You need 3 bugs for a duel';

  @override
  String get duelOrderHint =>
      '#1, #2, #3 each fight one bout · this order is also your defense order';

  @override
  String get abyssName => 'Abyss';

  @override
  String abyssFloorLabel(int n) {
    return 'Abyss F$n';
  }

  @override
  String get abyssUnlockedTitle => 'The Abyss is open!';

  @override
  String get abyssUnlockedBody =>
      'Endless floors beyond Extreme. Your upgrades, gear and bugs come with you.\nEvery Monday 09:00 (KST) you start again from F1, and the deepest floor at the Sunday 09:00 close earns ranking Jelly.';

  @override
  String get abyssEnter => 'Enter the Abyss';

  @override
  String get abyssLater => 'Later';

  @override
  String get abyssLeave => 'Leave the Abyss';

  @override
  String abyssFloorClear(int n) {
    return 'F$n cleared!';
  }

  @override
  String abyssMilestone(int n, int fossil) {
    return 'First time reaching F$n! Fossils +$fossil';
  }

  @override
  String abyssBest(int n) {
    return 'Best F$n';
  }

  @override
  String abyssWeekReset(int n) {
    return 'A new week — Abyss starts at F$n!';
  }

  @override
  String get abyssRankRewardTitle => 'Abyss Weekly Rank Reward';

  @override
  String abyssRankRewardBody(int floor, int rank) {
    return 'Last week you reached Abyss F$floor and placed #$rank!';
  }

  @override
  String get boardTitle => 'Rankings';

  @override
  String get boardTabDuel => 'Duel League';

  @override
  String get boardTabAbyss => 'Abyss';

  @override
  String boardLeagueTitle(String league) {
    return '$league League';
  }

  @override
  String get boardAbyssTitle => 'Abyss Weekly Ranking';

  @override
  String boardSeasonEndsIn(String time) {
    return 'New season in: $time';
  }

  @override
  String boardTimeLeftDays(int d, int h, int m) {
    return '${d}d ${h}h ${m}m';
  }

  @override
  String boardTimeLeft(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String boardZonesHint(int promote, int demote) {
    return 'Top $promote promote · bottom $demote demote';
  }

  @override
  String get boardEmpty => 'No records this week yet';

  @override
  String get boardMeNone => 'Duel this week to appear in the ranking';

  @override
  String get boardAbyssMeNone =>
      'Clear Abyss F1 this week to appear in the ranking';

  @override
  String boardFloorShort(int n) {
    return 'F$n';
  }

  @override
  String boardRewardsTitle(String league) {
    return '$league League Rank Rewards';
  }

  @override
  String get boardAbyssRewardsTitle => 'Abyss Weekly Rank Rewards';

  @override
  String get boardOpen => 'Rankings';

  @override
  String get leagueResultTitle => 'League Results';

  @override
  String leagueResultUp(String league) {
    return 'Promoted to $league League!';
  }

  @override
  String leagueResultDown(String league) {
    return 'Moved down to $league League';
  }

  @override
  String leagueResultStay(String league) {
    return 'Staying in $league League';
  }

  @override
  String leagueResultRank(int rank, int total) {
    return 'Last week: #$rank of $total';
  }

  @override
  String get leagueResultInactive =>
      'You skipped duels last week, so you moved down one league';

  @override
  String leagueZoneHint(int min, int up, int down) {
    return 'Closes every Sunday 09:00 KST · in leagues of $min+ players, top $up% promote · bottom $down% demote';
  }

  @override
  String get duelSquadTitle => 'Squad';

  @override
  String get recoveryRoom => 'Recovery';

  @override
  String get trainingCenter => 'Training';

  @override
  String get trainingSoon => 'Training opens soon';

  @override
  String get leagueClaimPromo => 'Claim promotion reward';

  @override
  String get battleSeasonClosed => 'The season has ended!';

  @override
  String get recoveryEmpty => 'No bugs are recovering';

  @override
  String get opponentPickTitle => 'Choose an opponent';

  @override
  String opponentPickHint(String power) {
    return 'Your team power $power · Win to earn stars, lose nothing';
  }

  @override
  String get opponentWinOnly => 'on win';

  @override
  String boardSeasonClosesIn(String time) {
    return 'Season closes: $time';
  }

  @override
  String boardMyRankNow(int rank) {
    return 'Now #$rank — your reward';
  }

  @override
  String profileCombatPower(String power) {
    return 'Power $power';
  }

  @override
  String get profileNoTeam => 'No defense team yet';

  @override
  String duelAutoThrowIn(int n) {
    return 'Auto-throw in ${n}s';
  }

  @override
  String get duelRestrainHit => 'Counter!';

  @override
  String get duelCritHit => 'Critical!';

  @override
  String get duelWeakHit => 'Weak spot!';

  @override
  String pvpTicketJellyGive(int amount) {
    return 'Refill +$amount';
  }

  @override
  String get bugInfoAtk => 'Attack';

  @override
  String get bugInfoDef => 'Defense';

  @override
  String get bugInfoSpd => 'Speed';

  @override
  String get bugInfoSpecialty => 'Specialty';

  @override
  String get bugInfoTemperament => 'Temperament';

  @override
  String get bugInfoSize => 'Size';

  @override
  String get bugInfoPotential => 'Potential';

  @override
  String get squadDetailTitle => 'Squad';

  @override
  String get squadDeploy => 'Deploy';

  @override
  String get squadInjured =>
      'A bug is recovering — heal it in Recovery or swap it out';

  @override
  String squadOrder(int n) {
    return 'Fighter $n';
  }

  @override
  String get duelAttackBtn => 'Attack';

  @override
  String get squadRelease => 'Remove';

  @override
  String get squadSwap => 'Swap';

  @override
  String get trainAttack => 'Attack';

  @override
  String get trainDefense => 'Defense';

  @override
  String get trainEvade => 'Evade';

  @override
  String get trainCrit => 'Critical';

  @override
  String get trainRecovery => 'Recovery';

  @override
  String get trainingNone => 'No bug is training right now';

  @override
  String trainingNow(String stat, int level) {
    return 'Training $stat Lv$level';
  }

  @override
  String get trainingDone => 'Training complete!';

  @override
  String get trainingPickBug => 'Bug to train';

  @override
  String get trainingCapHint =>
      'Max levels differ by potential, temperament, specialty and bloodline trait';

  @override
  String trainingLevel(int lv, int cap) {
    return '$lv / $cap';
  }

  @override
  String get trainingStart => 'Train';

  @override
  String get trainingMaxed => 'Max';

  @override
  String get trainingBusy =>
      'One bug at a time — wait for the current training';

  @override
  String get trainingNoMaterials => 'Not enough materials';

  @override
  String get trainingReset => 'Reset training';

  @override
  String trainingResetAsk(String n) {
    return 'Reset all levels to 0 and get back half the materials ($n of each)';
  }

  @override
  String get trainingResetDone => 'Training reset';

  @override
  String get squadTraining => 'A training bug cannot be deployed';

  @override
  String get duelMiss => 'Miss!';

  @override
  String get breedingConfirm => 'Mate';

  @override
  String breedingTimeInfo(String t) {
    return 'Egg in $t';
  }

  @override
  String get incubatorStartConfirm => 'Start hatching';

  @override
  String incubatorTimeInfo(String t) {
    return 'Hatches in $t';
  }

  @override
  String get bugInfoSex => 'Sex';

  @override
  String get bugInfoElement => 'Element';

  @override
  String leagueInfoTitle(String league) {
    return '$league League';
  }

  @override
  String get leagueInfoRank => 'Weekly rank rewards (closes Sun 09:00 KST)';

  @override
  String get leagueInfoSeason => 'Season-end reward';

  @override
  String get leagueInfoAll => 'Rewards by league';

  @override
  String get leagueInfoCurrent => 'Now';

  @override
  String leagueInfoAllHint(int full) {
    return 'Jelly = 1st place in that league (with $full+ players) · Gold = season-end reward';
  }

  @override
  String get boardPromoteLine => '▲ Promotion zone above';

  @override
  String get boardDemoteLine => '▼ Demotion zone below';

  @override
  String get squadAutoFilled =>
      'Squad filled automatically. Check it and tap Start again';

  @override
  String get battleSeasonClosedShort => 'Season over';

  @override
  String leagueMyNow(int rank, int total) {
    return 'Now #$rank of $total';
  }

  @override
  String leagueMyPromote(String league) {
    return '▲ Promotion zone — $league League next week';
  }

  @override
  String get leagueMyStay => 'Safe — same league next week';

  @override
  String leagueMyDemote(String league) {
    return '▼ Demotion zone — $league League next week';
  }

  @override
  String get leagueMyIfEnds => 'Reward if the season ended now';

  @override
  String boardBossPct(int n) {
    return 'Boss $n%';
  }

  @override
  String get boardAbyssHint =>
      'Same floor? Higher max damage on the next floor boss (Boss %) ranks higher';

  @override
  String rankProgressAbyss(String tier, int floor) {
    return '$tier · Abyss F$floor';
  }

  @override
  String duelLaunchBonus(int pct) {
    return 'Great throw! Attack +$pct% this bout';
  }

  @override
  String eventWaveHeader(int n) {
    return 'Wave $n';
  }

  @override
  String get eventStopHp => 'Out of HP — the run ends here.';

  @override
  String get eventDevPreview =>
      'Developer preview — no server record, rewards, tickets or injuries';

  @override
  String get eventDevTry => 'Try the contest (dev)';

  @override
  String get eventEntryLabel => 'Your entry';

  @override
  String get eventEntryEmpty =>
      'Pick your best-raised bug below to put it on stage';

  @override
  String get eventBuffNow => 'Active boosts';

  @override
  String get eventCardMaxed => 'MAX';

  @override
  String get eventBuffNone => 'No boosts yet';

  @override
  String eventBuffRevive(int n) {
    return 'Revive $n';
  }

  @override
  String eventFallRetry(int pct) {
    return 'HP -$pct% · retry the same wave';
  }

  @override
  String get eventReviveRetry => 'Revived! Retry the same wave';

  @override
  String get cardAgile => 'Nimble';

  @override
  String get cardAgileDesc => 'Evade +8%p — chance to dodge a clash entirely';

  @override
  String get cardVital => 'Vital Strike';

  @override
  String get cardVitalDesc => 'Critical chance +10%p';

  @override
  String get cardBreath => 'Catch Breath';

  @override
  String get cardBreathDesc => 'Heal 10% more HP after each wave';

  @override
  String get cardHeft => 'Heavyweight';

  @override
  String get cardHeftDesc => 'Body +40% — heavier, harder to push out';

  @override
  String get cardBerserk => 'Berserk';

  @override
  String get cardBerserkDesc => 'Attack +35% · but Defense -21%';

  @override
  String get cardIronhide => 'Ironhide';

  @override
  String get cardIronhideDesc => 'Defense +40% · but Speed -16%';

  @override
  String get cardLastStand => 'Last Stand';

  @override
  String get cardLastStandDesc => 'Attack +40% in waves you enter below 50% HP';

  @override
  String get eventBuffEvade => 'Evade';

  @override
  String get eventBuffCrit => 'Crit';

  @override
  String get eventBuffRecover => 'Heal';

  @override
  String get eventBuffSize => 'Body';

  @override
  String get eventBuffSpd => 'Speed';

  @override
  String get eventBuffLastStand => 'Last Stand';

  @override
  String get eventQuit => 'Retreat';

  @override
  String get eventQuitTitle => 'Stop here?';

  @override
  String eventQuitBody(int n, int hp, int injury) {
    return 'Your record is locked in at $n waves cleared.\nHP now $hp% — injury lasts only $injury% of the maximum.\n(The more HP left, the shorter the rest)';
  }

  @override
  String get charTabFairy => 'Fairies';

  @override
  String get fairyCompanion => 'Companion';

  @override
  String get fairyNoCompanion => 'No companion yet — pick one below';

  @override
  String fairyBoxTitle(String n, String max) {
    return 'Fairies $n/$max';
  }

  @override
  String fairyEggCount(String n) {
    return '$n eggs';
  }

  @override
  String get fairyEmptyBox =>
      'No fairies yet. First boss kills and elites drop fairy eggs — they hatch in the nest!';

  @override
  String get fairyNest => 'Fairy Nest';

  @override
  String get fairyNestEmpty => 'The nest is empty — place an egg';

  @override
  String get fairyNestNoEgg => 'No eggs to place';

  @override
  String get fairyNestPut => 'Place in nest';

  @override
  String get fairyNestCollect => 'Collect';

  @override
  String get fairyNestReady => 'Hatched!';

  @override
  String fairyNestLeft(String t) {
    return '$t left';
  }

  @override
  String fairyNestKindHint(String n) {
    return 'The kind is random among $n';
  }

  @override
  String get fairyStone => 'Attribute Stone';

  @override
  String get fairyStoneNone => 'No stone';

  @override
  String fairyStoneHint(String p) {
    return 'With a stone, that bonus stat appears $p% of the time';
  }

  @override
  String get fairyAccel => 'Accelerator';

  @override
  String fairyAccelMinutes(String t) {
    return '-$t';
  }

  @override
  String get fairyUse => 'Use';

  @override
  String get fairyBuy => 'Buy';

  @override
  String fairyOwned(String n) {
    return 'Owned $n';
  }

  @override
  String get fairyDex => 'Fairy Codex';

  @override
  String fairyDexGrades(String n, String max) {
    return 'Grades $n/$max';
  }

  @override
  String fairyDexSubs(String n, String max) {
    return 'Bonus stats $n/$max';
  }

  @override
  String get fairyGacha => 'Fairy Egg Draw';

  @override
  String get fairyGachaOne => 'x1';

  @override
  String get fairyGachaTen => 'x10';

  @override
  String fairyGachaPity(String n) {
    return 'Legendary guaranteed within $n';
  }

  @override
  String get fairyGachaOdds => 'Odds';

  @override
  String get fairyGachaOddsNote =>
      'The draw sets only the egg grade. Type, bonus stat and quality are set when the egg goes into the nest. Mythic comes only from feeding.';

  @override
  String fairyGachaGot(String n) {
    return 'Got $n eggs';
  }

  @override
  String get fairyDust => 'Fairy Dust';

  @override
  String fairyLevel(String n) {
    return 'Lv.$n';
  }

  @override
  String get fairyLevelUp => 'Level up';

  @override
  String get fairyMaxLevel => 'Max level';

  @override
  String fairyQuality(String p) {
    return 'Quality $p%';
  }

  @override
  String get fairyStatMain => 'Base';

  @override
  String get fairyStatSub => 'Bonus';

  @override
  String get fairySkill => 'Skill';

  @override
  String fairyCooldown(String s) {
    return '${s}s cooldown';
  }

  @override
  String get fairyGoCompanion => 'Make companion';

  @override
  String get fairyIsCompanion => 'Companion';

  @override
  String get fairyMerge => 'Merge';

  @override
  String fairyMergeEpicNote(String n) {
    return 'Epic → Legendary merges need $n fairies.';
  }

  @override
  String fairyReroll(String left) {
    return 'Reroll ($left left)';
  }

  @override
  String get fairyRerollTitle => 'Fairy reroll';

  @override
  String get fairyRerollStoneTitle => 'Add attribute stone';

  @override
  String get fairyRerollStoneHint =>
      'Raises the chance of that bonus stat (uses 1 stone).';

  @override
  String get fairyRerollConfirm =>
      'Rerolls the base and bonus values. The bonus stat itself may change too. Values never go below the current ones, and you can keep the current result if you prefer.\n\nUses per day are limited.';

  @override
  String get fairyRerollPick => 'Which one do you want?';

  @override
  String get fairyRerollNow => 'Current';

  @override
  String get fairyRerollNew => 'New';

  @override
  String get fairyRerollKeep => 'Keep current';

  @override
  String get fairyRerollTake => 'Use new';

  @override
  String get fairyRerollCap => 'No rerolls left today. Try again tomorrow.';

  @override
  String get fairyRerollNetwork =>
      'Needs a server connection. Please try again shortly.';

  @override
  String fairyMergeHint(String n) {
    return '$n of the same type & grade → 1 of the next grade. Base and bonus stats are rolled fresh for the new grade. If all materials share the same bonus stat, it carries over.';
  }

  @override
  String fairyMergePick(String n, String max) {
    return 'Materials $n/$max';
  }

  @override
  String get fairyMergeNoMat => 'Not enough fairies of the same type & grade';

  @override
  String get fairyAutoMerge => 'Auto merge';

  @override
  String fairyAutoMergeConfirm(String used, String made) {
    return '$used fairies become $made. Companion and leveled fairies are skipped; lowest quality goes first. Results are rolled fresh.';
  }

  @override
  String get fairyAutoMergeNone => 'Nothing to auto merge';

  @override
  String get fairyRelease => 'Release';

  @override
  String get fairyNestBtn => 'Nest';

  @override
  String get fairyGachaBtn => 'Draw';

  @override
  String get fairyDexBtn => 'Codex';

  @override
  String get fairyMergeBtn => 'Merge';

  @override
  String get fairyReleaseBtn => 'Release';

  @override
  String fairyReleaseConfirm(String n) {
    return 'Releasing gives $n fairy dust.\nThis cannot be undone.';
  }

  @override
  String get fairyNew => 'New fairy!';

  @override
  String get fairyErrJelly => 'Not enough jelly';

  @override
  String get fairyErrDust => 'Not enough fairy dust';

  @override
  String get fairyErrGeneric => 'Can\'t do that right now';

  @override
  String get fairyGradeCommon => 'Common';

  @override
  String get fairyGradeRare => 'Rare';

  @override
  String get fairyGradeEpic => 'Epic';

  @override
  String get fairyGradeLegendary => 'Legendary';

  @override
  String get fairyGradeMythic => 'Mythic';

  @override
  String get fairyStatAttack => 'Attack';

  @override
  String get fairyStatHp => 'HP';

  @override
  String get fairyStatDefense => 'Damage taken';

  @override
  String get fairyStatAttackSpeed => 'Attack speed';

  @override
  String get fairyStatCritDamage => 'Crit damage';

  @override
  String get fairyStatBossDamage => 'Boss damage';

  @override
  String get fairyStatPetShare => 'Bug damage';

  @override
  String fairySkillBurst(String s) {
    return 'Deals ${s}s worth of damage at once';
  }

  @override
  String fairySkillHeal(String p) {
    return 'Heals $p% max HP when below 60%';
  }

  @override
  String fairySkillGuard(String d, String p) {
    return 'For ${d}s, -$p% damage taken';
  }

  @override
  String fairySkillHaste(String d, String p) {
    return 'For ${d}s, +$p% attack speed';
  }

  @override
  String fairySkillCrits(String s) {
    return 'All hits are critical for ${s}s';
  }

  @override
  String fairySkillBossBurst(String s) {
    return 'Deals ${s}s worth of damage to bosses';
  }

  @override
  String fairySkillPet(String d, String p) {
    return 'For ${d}s, +$p% bug damage';
  }

  @override
  String fairySkillStand(String p) {
    return 'Once, survive a fatal hit with $p% HP';
  }

  @override
  String fairyEggPop(String grade) {
    return 'Fairy egg · $grade';
  }

  @override
  String get guildTitle => 'Guild';

  @override
  String get guildIntro =>
      'Join a guild to take on missions and the guild boss together — plus check-ins, the guild shop and guild buffs.';

  @override
  String get guildUnavailable =>
      'Couldn\'t load guild info. Please try again in a moment.';

  @override
  String get guildRetry => 'Retry';

  @override
  String get guildSearchHint => 'Search guild name';

  @override
  String get guildEmptyList => 'No guilds found. Why not create one?';

  @override
  String get guildCreate => 'Create guild';

  @override
  String guildNameHint(int min, int max) {
    return 'Guild name ($min–$max chars)';
  }

  @override
  String get guildJoinModeOpen => 'Open — anyone can join instantly';

  @override
  String get guildJoinModeApproval => 'Approval — leaders review requests';

  @override
  String get guildJoinModeOpenShort => 'Open';

  @override
  String get guildJoinModeApprovalShort => 'Approval';

  @override
  String get guildJoin => 'Join';

  @override
  String get guildRequest => 'Request';

  @override
  String get guildCancelRequest => 'Cancel request';

  @override
  String get guildFull => 'Full';

  @override
  String guildMembersCount(int n, int max) {
    return '$n/$max members';
  }

  @override
  String guildAvgPower(String v) {
    return 'Avg. power $v';
  }

  @override
  String guildCooldown(String time) {
    return 'You can join another guild in $time';
  }

  @override
  String get guildTabMembers => 'Members';

  @override
  String get guildTabChat => 'Chat';

  @override
  String guildTabRequests(int n) {
    return 'Req. $n';
  }

  @override
  String get guildRoleLeader => 'Leader';

  @override
  String get guildRoleDeputy => 'Deputy';

  @override
  String get guildRoleMember => 'Member';

  @override
  String get guildLastSeenNow => 'Online recently';

  @override
  String guildLastSeenHours(int n) {
    return '${n}h ago';
  }

  @override
  String guildLastSeenDays(int n) {
    return '${n}d ago';
  }

  @override
  String get guildNoticeEmpty => 'No guild introduction yet';

  @override
  String get guildNoticeHint => 'Introduce your guild';

  @override
  String get guildEditNotice => 'Edit introduction';

  @override
  String get guildChangeJoinMode => 'Join mode';

  @override
  String get guildSave => 'Save';

  @override
  String get guildLeave => 'Leave guild';

  @override
  String guildLeaveConfirm(int hours) {
    return 'After leaving, you can\'t join another guild for $hours hours. Leave?';
  }

  @override
  String get guildLeaveLastConfirm =>
      'You\'re the last member — the guild will be disbanded. Leave?';

  @override
  String get guildLeaderLeaveNote =>
      'Leadership passes to a deputy (or the top contributor).';

  @override
  String get guildKick => 'Remove from guild';

  @override
  String guildKickConfirm(String name) {
    return 'Remove $name from the guild?';
  }

  @override
  String get guildMakeDeputy => 'Make deputy';

  @override
  String get guildRemoveDeputy => 'Remove deputy';

  @override
  String get guildTransfer => 'Transfer leadership';

  @override
  String guildTransferConfirm(String name) {
    return 'Make $name the guild leader?';
  }

  @override
  String get guildAccept => 'Accept';

  @override
  String get guildReject => 'Decline';

  @override
  String get guildNoRequests => 'No join requests';

  @override
  String get guildCreated => 'Guild created!';

  @override
  String get guildJoined => 'You joined the guild!';

  @override
  String get guildRequestSent => 'Join request sent';

  @override
  String get guildChatEmpty => 'No guild messages yet. Say hello!';

  @override
  String get guildErrNameTaken => 'That name is already taken';

  @override
  String get guildErrNameInvalid =>
      'That name can\'t be used (check length, characters and words)';

  @override
  String get guildErrCooldown => 'You can\'t join another guild yet';

  @override
  String get guildErrFull => 'This guild is full';

  @override
  String get guildErrTooManyRequests =>
      'Too many pending requests — cancel one first';

  @override
  String get guildErrRequestsFull =>
      'This guild has too many requests. Try again later';

  @override
  String get guildErrDeputyFull => 'No more deputy slots';

  @override
  String get guildErrNoticeInvalid => 'That introduction can\'t be used';

  @override
  String get guildErrGeneric => 'Something went wrong. Please try again';

  @override
  String guildCreateWithCost(int cost) {
    return 'Create guild · $cost jelly';
  }

  @override
  String guildCreateNeedJelly(int cost) {
    return 'You need $cost jelly to create a guild';
  }

  @override
  String get guildErrJelly => 'Not enough jelly';

  @override
  String get guildTabMissions => 'Missions';

  @override
  String get guildMissionForest => 'Forest survey';

  @override
  String get guildMissionCave => 'Cave expedition';

  @override
  String get guildMissionSwamp => 'Swamp search';

  @override
  String get guildMissionRuins => 'Ruins dig';

  @override
  String get guildMissionCanyon => 'Canyon patrol';

  @override
  String get guildMissionMeadow => 'Meadow gathering';

  @override
  String get guildMissionErrNoStarts => 'No missions left today';

  @override
  String get guildMissionErrRunning => 'You already have a mission in progress';

  @override
  String get guildMissionErrClosed => 'That mission has already ended';

  @override
  String get guildMissionErrHelped => 'You already helped this mission';

  @override
  String get guildMissionErrHelpersFull =>
      'This mission already has enough helpers';

  @override
  String get guildMissionErrOwn => 'You can\'t help your own mission';

  @override
  String get guildMissionErrNothing => 'No rewards to claim';

  @override
  String get guildMissionHelped => 'Helped! Your power was added';

  @override
  String get guildMissionSoloHint =>
      'You can clear this one alone — it succeeds instantly.';

  @override
  String get guildMissionClaimTitle => 'Mission rewards';

  @override
  String guildMissionCoins(int n) {
    return 'Guild coins +$n';
  }

  @override
  String guildMissionEgg(int n) {
    return 'Fairy egg ×$n!';
  }

  @override
  String guildMissionStartsLeft(int n, int max) {
    return 'Missions $n/$max';
  }

  @override
  String guildMissionHelpLeft(int n, int max) {
    return 'Help rewards $n/$max';
  }

  @override
  String guildMissionReset(String time) {
    return 'resets in $time';
  }

  @override
  String guildMissionClaimable(int n) {
    return '$n mission rewards ready';
  }

  @override
  String get guildMissionClaim => 'Claim';

  @override
  String get guildMissionActive => 'Help requests';

  @override
  String get guildMissionNoActive => 'No missions in progress right now';

  @override
  String get guildMissionBoard => 'Today\'s board';

  @override
  String get guildMissionRecent => 'Today\'s results';

  @override
  String get guildMissionMine => 'My mission';

  @override
  String guildMissionOwner(String name) {
    return '$name\'s mission';
  }

  @override
  String get guildMissionHelp => 'Help';

  @override
  String get guildMissionHelpedTag => 'Helped';

  @override
  String guildMissionPowers(String mine, String need) {
    return 'My power $mine / needs $need';
  }

  @override
  String guildMissionShort(String left) {
    return '$left power short — ask guildmates for help';
  }

  @override
  String get guildMissionEnough => 'You can clear this one alone';

  @override
  String guildMissionHelpHint(String left, int min, int max) {
    return 'You\'re $left power short. For $min min, up to $max guildmates can help. It ends right away once $max have joined; otherwise the result comes when time runs out.';
  }

  @override
  String guildMissionProgress(String total, String need, int n, int max) {
    return '$total / $need · $n/$max helping';
  }

  @override
  String get guildMissionAskHelp => 'Ask for help and start';

  @override
  String get guildGiveRank => 'Give a rank';

  @override
  String get guildGiveRankHint =>
      'Shown only when higher than the rank earned by contribution.';

  @override
  String get guildGiveRankNone => 'No given rank (contribution only)';

  @override
  String guildGiveRankDone(String name, String rank) {
    return '$name is now $rank';
  }

  @override
  String guildGiveRankCleared(String name) {
    return 'Removed the rank given to $name';
  }

  @override
  String get guildPermRanks => 'Give member ranks';

  @override
  String guildHelpChip(int n) {
    return 'Guild help: $n';
  }

  @override
  String get guildHelpTitle => 'Guild help requests';

  @override
  String get guildHelpEmpty => 'No requests to help right now';

  @override
  String get guildHelpEnough => 'Your help fills the power needed';

  @override
  String guildHelpReady(int max) {
    return 'Enough power — ends when $max have joined or time runs out';
  }

  @override
  String guildHelpShort(String left) {
    return '$left short — lend a hand';
  }

  @override
  String get guildMissionErrSlotDone =>
      'You already did this one today — each mission can be done once a day';

  @override
  String get guildMissionSlotDone => 'Done';

  @override
  String get guildMissionStart => 'Start';

  @override
  String get guildMissionSuccess => 'Success';

  @override
  String guildMissionPartial(int p) {
    return '$p%';
  }

  @override
  String get guildMissionChatMine => 'You asked your guild for help';

  @override
  String guildMissionChatAsk(String name) {
    return '$name needs help with a mission!';
  }

  @override
  String guildLevel(int n) {
    return 'Lv $n';
  }

  @override
  String guildCoins(int n) {
    return '$n guild coins';
  }

  @override
  String get guildDonate => 'Check in';

  @override
  String get guildDonateDoneShort => 'Checked';

  @override
  String get guildDonateOk => 'Checked in! Guild coins and guild EXP added';

  @override
  String get guildDonateDone => 'Already checked in today';

  @override
  String get guildSkills => 'Skills';

  @override
  String get guildShop => 'Shop';

  @override
  String get guildSkillAttack => 'Attack';

  @override
  String get guildSkillHp => 'HP';

  @override
  String get guildSkillGold => 'Gold';

  @override
  String get guildSkillMaterial => 'Material find';

  @override
  String get guildSkillXp => 'EXP';

  @override
  String get guildSkillMission => 'Mission rewards';

  @override
  String guildSkillHeader(int n) {
    return 'Skill points left: $n';
  }

  @override
  String get guildSkillNote =>
      'Buffs apply to every guildmate while hunting (offline gold too). They don\'t apply to duels or contests. Leaving the guild removes them. Guild level +1 = 1 point.';

  @override
  String guildSkillValue(String now, String max) {
    return '+$now% (max +$max%)';
  }

  @override
  String get guildSkillNoPoints => 'No skill points left';

  @override
  String get guildSkillMax => 'Already maxed';

  @override
  String get guildSkillForbidden => 'Only the leader can do this';

  @override
  String get guildSkillReset => 'Reset';

  @override
  String get guildSkillResetBody =>
      'Reset all guild skills and refund every point?';

  @override
  String get guildShopNote =>
      'Earn coins from missions, helping, check-ins, the guild boss and gifts.';

  @override
  String guildShopMaterials(String h) {
    return 'Materials (${h}h of hunting)';
  }

  @override
  String guildShopFossil(int n) {
    return 'Fossil ×$n';
  }

  @override
  String guildShopFairyDust(int n) {
    return 'Fairy dust ×$n';
  }

  @override
  String guildShopFairyEgg(int n) {
    return 'Fairy egg ×$n';
  }

  @override
  String guildShopSkillShard(String grade, int n) {
    return '$grade wild shard ×$n';
  }

  @override
  String guildShopLimitDay(int n, int max) {
    return 'Today $n/$max';
  }

  @override
  String guildShopLimitWeek(int n, int max) {
    return 'This week $n/$max';
  }

  @override
  String guildShopBought(String item) {
    return 'Bought: $item';
  }

  @override
  String get guildShopSoldOut => 'Purchase limit reached';

  @override
  String get guildShopSoldOutShort => 'Sold out';

  @override
  String get guildShopNoCoins => 'Not enough guild coins';

  @override
  String get guildTabBoss => 'Boss';

  @override
  String guildBossTitle(int n) {
    return 'Guild boss · Stage $n';
  }

  @override
  String guildBossAttack(int n) {
    return 'Attack ($n left today)';
  }

  @override
  String get guildBossNote =>
      'Damage comes from your duel defense team (fairies, skills and gear don\'t count). HP is shared by the whole guild and carries over all week.';

  @override
  String get guildBossNoTeam => 'You need 3 adult bugs to attack the boss.';

  @override
  String get guildBossNoAttacks => 'No attacks left today';

  @override
  String guildBossHit(String d) {
    return '$d damage';
  }

  @override
  String get guildBossKilled => 'Boss defeated! Next stage';

  @override
  String guildBossMine(String d) {
    return 'My damage this week: $d';
  }

  @override
  String guildBossRank(int n) {
    return 'Guild rank this week: #$n';
  }

  @override
  String get guildBossRankNone =>
      'Not ranked yet — attack to enter the ranking';

  @override
  String guildBossTopRow(int s, int p) {
    return 'Stage $s · $p%';
  }

  @override
  String guildBossLastWeek(int rank, int jelly) {
    return 'Last week #$rank — $jelly jelly';
  }

  @override
  String guildBossClaimed(int n) {
    return 'Received $n jelly!';
  }

  @override
  String get guildTabWar => 'War';

  @override
  String get guildWarBreed => 'Breeding';

  @override
  String get guildWarForge => 'Forging';

  @override
  String get guildWarHunt => 'Hunting';

  @override
  String get guildWarDuel => 'Duels';

  @override
  String get guildWarTrain => 'Training';

  @override
  String get guildWarBoss => 'Guild boss';

  @override
  String get guildWarClash => 'Power clash';

  @override
  String get guildWarBreedHint =>
      'Finish breeding, hatch eggs and synthesize. Longer tasks score more, and rushing with jelly counts the same.';

  @override
  String guildWarForgeHint(int n) {
    return 'Forge gear ($n Grass items = 1 point). Higher grades score a little more. Saved-up fossils pay off.';
  }

  @override
  String get guildWarHuntHint => 'Defeat elites and zone bosses.';

  @override
  String get guildWarDuelHint => 'Win duels. Practice duels don\'t count.';

  @override
  String guildWarDayLeft(String time) {
    return 'today\'s scoring ends in $time';
  }

  @override
  String guildWarMissionToo(int win, int help) {
    return 'Guild missions score every day too: success $win, help $help';
  }

  @override
  String get guildPermWar => 'Tactic cards, lineup, today\'s plan';

  @override
  String get guildWarTrainHint =>
      'Spend training points, finish skill training and break through. Longer tasks score more, and rushing with jelly counts the same.';

  @override
  String get guildWarBossHint => 'Attack the guild boss.';

  @override
  String get guildWarClashHint =>
      'Nothing to do today! Duel defense teams from both guilds fight 1:1 automatically. Results come in when you open this tab.';

  @override
  String guildWarTier(String tier, int gr) {
    return '$tier tier · $gr GR';
  }

  @override
  String get guildWarClosed => 'Guild wars aren\'t open yet.';

  @override
  String guildWarOpensOn(String date) {
    return 'Guild wars start the week of $date.';
  }

  @override
  String guildWarNeedMembers(int n) {
    return 'A guild needs at least $n members to enter this week\'s war.';
  }

  @override
  String guildWarVs(String name) {
    return 'vs $name';
  }

  @override
  String guildWarDayOf(int d, String theme) {
    return 'Day $d · $theme';
  }

  @override
  String guildWarVsWild(String name) {
    return 'vs $name · Wild Guild';
  }

  @override
  String guildWarWildBug(String bug) {
    return 'Wild $bug';
  }

  @override
  String guildWarCoins(int n) {
    return '$n coins';
  }

  @override
  String guildWarMembersToday(int n, int pct) {
    return '$n joined today · guild score +$pct% (+10% each, up to +100%)';
  }

  @override
  String guildWarNeedDays(int need, int n) {
    return 'Score on at least $need of the 6 days to earn the reward. So far: $n (if you joined after this week started, rewards begin next week)';
  }

  @override
  String get guildWarCards => 'Tactic cards';

  @override
  String get guildWarCardFocus => 'Focus';

  @override
  String get guildWarCardDisrupt => 'Disrupt';

  @override
  String get guildWarCardStakes => 'High Stakes';

  @override
  String guildWarCardFocusDesc(int pct) {
    return 'Your guild scores $pct% more that day.';
  }

  @override
  String get guildWarCardDisruptDesc =>
      'Cancels the card the other guild played that day. If they played none, nothing happens.';

  @override
  String guildWarCardStakesDesc(int n) {
    return 'That day is worth $n more war points, and whichever guild wins the day takes them.';
  }

  @override
  String get guildWarCardRule =>
      'The leader or a deputy picks one of days 2–6 before that day starts. One card per day, each kind once a week. The other guild sees it when the day starts.';

  @override
  String guildWarCardOn(int d) {
    return 'Day $d';
  }

  @override
  String get guildWarCardFree => 'Not played yet';

  @override
  String guildWarCardReplaces(String card) {
    return 'Removes $card';
  }

  @override
  String get guildWarCardClear => 'Take this card back';

  @override
  String get guildWarPlanSaved => 'Plan saved';

  @override
  String get guildWarPlanLate => 'Days that already started can\'t be changed';

  @override
  String get guildWarLineup => 'Day 7 lineup';

  @override
  String get guildWarLineupHint =>
      'Drag to reorder. Members with the same number fight 1:1, and you see the other guild\'s order only in the results. Members who joined after this week started don\'t fight.';

  @override
  String get guildWarLineupReset => 'By power';

  @override
  String guildWarDayPoints(int n) {
    return '$n war pts';
  }

  @override
  String get guildWarNote => 'Today\'s plan';

  @override
  String get guildWarNoteHint =>
      'Tell your guild what to do today. The other guild can\'t see this.';

  @override
  String get guildWarNoteWrite => 'Write';

  @override
  String get guildWarNoteEdit => 'Edit';

  @override
  String guildWarNoteDay(int d) {
    return 'Written on day $d';
  }

  @override
  String guildWarMyToday(int n) {
    return 'My points today $n';
  }

  @override
  String get guildWarWin => 'Victory';

  @override
  String get guildWarLose => 'Defeat';

  @override
  String get guildWarDraw => 'Draw';

  @override
  String guildWarPoints(int a, int b) {
    return 'War points $a : $b';
  }

  @override
  String guildWarClashResult(int a, int b) {
    return 'Day 7 duels $a : $b';
  }

  @override
  String guildWarReward(String result, String items) {
    return '$result reward — $items';
  }

  @override
  String guildWarClaimed(String items) {
    return 'Received $items!';
  }

  @override
  String duelPickDeployed(int n) {
    return 'In slot $n';
  }

  @override
  String get fairyDexHelp =>
      'The Fairy Codex records every fairy you have ever obtained. Each of the 8 fairies has two rows to fill:\n• Grade dots — a dot lights up the first time you get that fairy at that grade.\n• Attribute stones — a stone lights up the first time you get that fairy with that bonus stat.\nA fairy is recorded when it hatches from an egg in the nest or when feeding raises its grade, and records stay even if you release the fairy. Fill cells to earn rewards below (fairy dust, accelerators, fossils). It does not give stats.';

  @override
  String get fairyDexLegendGrades =>
      'Grade dots (lit = obtained at that grade)';

  @override
  String get fairyDexLegendSubs =>
      'Attribute stones (bright = obtained with that bonus stat)';

  @override
  String fairyDexRewards(int n, int max) {
    return 'Codex rewards · $n/$max collected';
  }

  @override
  String get fairyDexClaimed => 'Codex reward received!';

  @override
  String get fairyNestPickEgg => 'Pick an egg to place first';

  @override
  String get guideTitle => 'Guidebook';

  @override
  String get guideIntro =>
      'Every bug is different even within a species. Tap a topic to see what each term means.';

  @override
  String get guideElementTitle => 'Elements (Wood·Fire·Earth·Metal·Water)';

  @override
  String guideElementBody(String mult) {
    return 'Each bug has one element. In duels, when a bug clashes with an element it restrains, it deals ${mult}x damage. The red arrows show who beats whom. Arenas have an element too: bugs matching it gain HP/ATK/DEF and bugs the arena beats lose some (duels: changes every bout; contest: every wave).';
  }

  @override
  String guideElementLine(String a, String b) {
    return '$a beats $b';
  }

  @override
  String get guideSpecialtyTitle => 'Specialty (fighting style)';

  @override
  String get guideSpecialtyBody =>
      'Each species has a specialty that decides how it fights in duels.';

  @override
  String get guideSpecialtyStrike => 'Charges in to ram and flip the opponent.';

  @override
  String get guideSpecialtyGrip =>
      'Bites and holds on, pushing the opponent out.';

  @override
  String get guideSpecialtyToss => 'Lifts the opponent and throws it.';

  @override
  String get guideTemperamentTitle => 'Temperament (fighting tendency)';

  @override
  String get guideTemperamentBody =>
      'Temperament decides how a bug moves in duels and which training slots it can put more points into (slot caps).';

  @override
  String get guideTempAggressive => 'Charges often — an attacker.';

  @override
  String get guideTempCautious => 'Avoids the edge and sidesteps charges.';

  @override
  String get guideTempCunning => 'Circles to the side to hit weak spots.';

  @override
  String get guideTempSteadfast => 'Hard to push — a tank.';

  @override
  String get guideTempFickle => 'Mixes all styles.';

  @override
  String guideTrainCapMods(String mods) {
    return 'Training slot caps: $mods';
  }

  @override
  String get guideSizeTitle => 'Size (weight)';

  @override
  String guideSizeBody(String min, String max) {
    return 'Size is rolled within the species\' range. Bigger bugs give pet stats ×$min~×$max, and in duels they are heavier — harder to push and less likely to fall out of the ring (duel stats don\'t depend on size).';
  }

  @override
  String get guidePotentialTitle => 'Potential (1–5 stars)';

  @override
  String guidePotentialBody(int perStar, int fodder) {
    return 'More stars mean more training points ($perStar per star). Merge $fodder bugs of the same species to gain a star.';
  }

  @override
  String get guideTraitTitle => 'Bloodline traits (breeding only)';

  @override
  String get guideTraitBody =>
      'Only bugs born from breeding can have a trait — wild bugs never do. Traits work both as a pet and in duels.';

  @override
  String guideTraitEffect(String atk, String hp) {
    return 'Attack +$atk · HP +$hp';
  }

  @override
  String get guideBreedTitle => 'Breeding & inheritance';

  @override
  String guideBreedBody(String el, String tm, String tr) {
    return 'Pair a male and female adult of the same species to get an egg. The child inherits the parents\' element ($el) and temperament ($tm) with high chance, and a parent\'s trait ($tr). If both parents share the same element, temperament or trait, the child is guaranteed to get it — so you can build your own line.';
  }

  @override
  String get guideVariantTitle => 'Variant bugs';

  @override
  String guideVariantBody(
    String wild,
    String breed,
    String parent,
    String gacha,
    String pet,
    String duel,
  ) {
    return 'Very rarely a bug with different colors (rainbow / albino) appears. Chance: wild $wild · breeding $breed · variant parent $parent · egg draw $gacha. As a pet its stats are +$pet, in duels +$duel.';
  }

  @override
  String get guideLifeTitle => 'Life stages';

  @override
  String get guideLifeBody =>
      'Egg → Larva → Pupa → Adult. Eggs go into the incubator automatically and hatch into larvae. Larvae grow into adults over time. Only adults can be trained, bred and sent to duels. Mantises, grasshoppers and the giant water bug have no pupa — they grow by molting (Egg → Nymph → Molting → Adult).';

  @override
  String get guideDuelTitle => 'Duels';

  @override
  String guideDuelBody(int sec, String weak) {
    return 'A bout is a $sec-second 1:1 physical fight in a round arena. Win by ring-out, flipping, or knockout; when time runs out, remaining HP % decides. A match is 3 bugs, winner stays on. Hitting the side or back deals ×$weak damage, and critical hits and evasion also apply.';
  }

  @override
  String get guideTrainTitle => 'Training ground';

  @override
  String guideTrainBody(String perStar, String levels, String bt) {
    return 'Every bug earns training points — $perStar per potential star · 1 every $levels train levels · $bt per breakthrough tier. Spend them on the slots below. Each slot has a cap, and the caps add up to far more than your points, so you can\'t fill everything — what you pick is your strategy. Slot caps differ by temperament, specialty and bloodline trait.';
  }

  @override
  String bugInfoSizeDetail(String mm, String min, String max, String mult) {
    return '${mm}mm (range $min–$max) · stats ×$mult';
  }

  @override
  String get eventHudShort => 'King\nTrials';

  @override
  String fairyStoneName(String stat) {
    return '$stat stone';
  }

  @override
  String fairyStoneEffect(String stat, String p) {
    return 'The hatched fairy\'s bonus stat becomes $stat with $p% chance';
  }

  @override
  String fairyRerollStoneEffect(String stat, String p) {
    return 'The rerolled bonus stat becomes $stat with $p% chance';
  }

  @override
  String get fairyStoneBuyTitle => 'Buy attribute stone';

  @override
  String get fairyStoneBuyAction => 'Buy';

  @override
  String get fairyEquippedTag => 'Equipped';

  @override
  String get fairyMergeEquipped => 'Your companion fairy can\'t be merged';

  @override
  String get fairyAutoMergeDone => 'Merge results';

  @override
  String get exchangeToDust => 'Fairy dust';

  @override
  String get exchangeHintDust =>
      'Trade jelly for fairy dust (1 jelly = 1 dust)';

  @override
  String exchangeGetDust(String amount) {
    return 'Get $amount fairy dust';
  }

  @override
  String fairyStatRange(String grade, String lo, String hi) {
    return '($grade range $lo~$hi)';
  }

  @override
  String get fairyStopCompanion => 'Stop companion';

  @override
  String get fairyHelpTitle => 'Help';

  @override
  String get fairyHelpGradeHead => 'Base stat range by grade (Lv.1)';

  @override
  String fairyHelpGradeLine(String grade, String lo, String hi, String max) {
    return '$grade: $lo ~ $hi · max Lv.$max';
  }

  @override
  String fairyHelpLevel(String p) {
    return 'Each level adds +$p of the value (Lv.1 basis).';
  }

  @override
  String get fairyHelpSubHead => 'Bonus stat (one per fairy)';

  @override
  String fairyHelpSub(String p) {
    return 'Rolled at hatching from the list below — $p of the base range × the stat\'s weight. An attribute stone raises the chance of the one you want.';
  }

  @override
  String fairyHelpSubLine(String stat, String grade, String lo, String hi) {
    return '$stat: $grade $lo ~ $hi';
  }

  @override
  String get fairyHelpMergeHead => 'Merge';

  @override
  String fairyHelpMerge(String n) {
    return '$n fairies of the same kind and grade → 1 of the next grade. Base and bonus stats are rolled again, so you can aim for a better one.';
  }

  @override
  String fairyGachaOverflowWarn(String free, String lost) {
    return 'Your fairy box has $free free slots — $lost eggs will turn into fairy dust.';
  }

  @override
  String fairyOverflowToast(String n, String dust) {
    return 'Box full — $n eggs became $dust fairy dust';
  }

  @override
  String fairyOverflowPop(String dust) {
    return 'Box full · Fairy dust +$dust';
  }

  @override
  String fairyMergeInvestedConfirm(String n, String dust) {
    return '$n leveled-up fairies will be used. You get back $dust fairy dust (part of what you spent). Merge?';
  }

  @override
  String fairyMergeRefund(String dust) {
    return '$dust fairy dust returned';
  }

  @override
  String get fairyReleaseHint =>
      'Pick fairies and eggs to release. They turn into fairy dust.\n(Cannot be undone)';

  @override
  String fairyReleasePicked(String n) {
    return '$n picked';
  }

  @override
  String fairyReleaseAllOf(String grade, String n) {
    return 'All $grade ($n)';
  }

  @override
  String get fairyReleaseEquipped =>
      'Companion, helper and errand fairies can\'t be released';

  @override
  String fairyReleaseBulkConfirm(String n, String dust) {
    return 'Release $n for $dust fairy dust?\nThis cannot be undone.';
  }

  @override
  String fairyReleaseValuableNote(String n) {
    return 'Includes $n leveled or Legendary+ fairies.';
  }

  @override
  String fairyReleaseDone(String dust) {
    return 'Fairy dust +$dust';
  }

  @override
  String get fairyAutoReleaseTitle => 'Auto-release eggs';

  @override
  String get fairyAutoReleaseOff => 'Off';

  @override
  String fairyAutoReleaseUpTo(String grade) {
    return '$grade & below';
  }

  @override
  String get fairyAutoReleaseHelp =>
      'New eggs at or below this grade turn into fairy dust instead of entering the box. Eggs bought in the guild shop are kept.';

  @override
  String fairyAutoReleasePop(String dust) {
    return 'Egg auto-released · Fairy dust +$dust';
  }

  @override
  String fairyAutoReleaseToast(String n, String dust) {
    return 'Auto-released $n eggs for $dust fairy dust';
  }

  @override
  String exchangeDustLeft(String n) {
    return '$n left today';
  }

  @override
  String get exchangeDustCapReached => 'Today\'s limit reached';

  @override
  String get bugLock => 'Lock';

  @override
  String get bugLocked => 'Locked';

  @override
  String get bugUnlock => 'Unlock';

  @override
  String get bugLockedToast =>
      'Locked — it won\'t be used for merging or disassembly';

  @override
  String get bugUnlockedToast => 'Unlocked';

  @override
  String get disassembleLocked =>
      'Locked bugs can\'t be disassembled. Unlock it first.';

  @override
  String trainingSumShort(int n) {
    return 'Train Lv.$n';
  }

  @override
  String get reviewAskTitle => 'Enjoying Bug Champ?';

  @override
  String get reviewAskBody =>
      'If you have a moment, a store review would really help a solo developer.\nThank you for playing!';

  @override
  String get reviewAskLater => 'Later';

  @override
  String get trainingNoneShort => 'Untrained';

  @override
  String get guildComingSoonTitle => 'Coming soon';

  @override
  String get guildComingSoonBody =>
      'We are working on guild missions, a guild boss, a shop and weekly guild wars.';

  @override
  String get notifChannelName => 'Reward alerts';

  @override
  String get notifChannelDesc =>
      'Lunch/dinner rewards and full offline-reward alerts';

  @override
  String get eggOddsTitle => 'Bug egg draw odds';

  @override
  String get eggOddsGradeHead =>
      'Grade (each species in the grade is equally likely)';

  @override
  String get eggOddsPotentialHead => 'Potential';

  @override
  String eggOddsVariant(String p) {
    return 'Variant (rainbow/albino): $p%';
  }

  @override
  String eggOddsPity(String n, String grade) {
    return 'Within $n draws: grade $grade or higher guaranteed';
  }

  @override
  String get eggOddsNote =>
      'Odds are per draw. The pity counter resets only when its grade appears.';

  @override
  String eggOddsGradeLine(String grade, String p, String each) {
    return '$grade $p% · each species $each%';
  }

  @override
  String get variantRainbow => 'Rainbow';

  @override
  String get variantAlbino => 'Albino';

  @override
  String get jellyShortTitle => 'Not enough jelly';

  @override
  String get jellyShortBody => 'Get jelly in the shop and continue right away.';

  @override
  String get jellyShortGoShop => 'Go to shop';

  @override
  String pvpRefillLimit(int n) {
    return 'You can refill with jelly up to $n times a day';
  }

  @override
  String get pvpTicketRefillTitle => 'Refill tickets';

  @override
  String pvpTicketRefillBody(int n, int left) {
    return 'Get $n tickets with jelly. ($left left today)';
  }

  @override
  String get starterOfferTitle => 'Starter package';

  @override
  String get starterOfferBody =>
      'Only once per account — the best value in the shop!';

  @override
  String get starterOfferGo => 'See it';

  @override
  String mailGrantTitle(String name) {
    return '[From the team] $name';
  }

  @override
  String get mailGrantBody =>
      'A reward from the team. Tap Claim to receive it.';

  @override
  String get mailReplyTitle => '[Reply from the team]';

  @override
  String get jellyActExpand => 'Expand';

  @override
  String get jellyActCharge => 'Buy';

  @override
  String get jellyActExchange => 'Exchange';

  @override
  String get jellyActReroll => 'Reroll';

  @override
  String eventJellyTicketConfirm(int jelly, int n, int used, int max) {
    return 'Spend $jelly Jelly for +$n entry tickets?\n(Used today: $used/$max)';
  }

  @override
  String get storageExpandTitle => 'Expand storage';

  @override
  String storageExpandConfirm(int jelly, int n) {
    return 'Spend $jelly Jelly to add $n storage slots?';
  }

  @override
  String get fairyBoxExpandTitle => 'Expand fairy box';

  @override
  String fairyBoxExpandConfirm(int jelly, int n) {
    return 'Spend $jelly Jelly to add $n fairy box slots?';
  }

  @override
  String get fairyBoxExpanded => 'Fairy box expanded!';

  @override
  String fairyBoxExpandSlots(int n) {
    return '+$n slots';
  }

  @override
  String get breedingExpandTitle => 'Expand breeding slots';

  @override
  String get incubatorExpandTitle => 'Expand incubator';

  @override
  String slotExpandConfirm(int jelly) {
    return 'Spend $jelly Jelly to add 1 slot?';
  }

  @override
  String get breedingInstantTitle => 'Finish breeding now';

  @override
  String breedingInstantConfirm(int jelly) {
    return 'Spend $jelly Jelly to get the egg right now?';
  }

  @override
  String incubatorInstantConfirm(int jelly) {
    return 'Spend $jelly Jelly to hatch it right now?';
  }

  @override
  String get breakthroughInstantTitle => 'Finish breakthrough now';

  @override
  String breakthroughInstantConfirm(int jelly) {
    return 'Spend $jelly Jelly to finish the breakthrough now?';
  }

  @override
  String get evolveAccelTitle => 'Speed up evolution';

  @override
  String evolveAccelConfirm(int jelly, String next) {
    return 'Spend $jelly Jelly to evolve to the next stage ($next) now?';
  }

  @override
  String get forgeExpandTitle => 'Expand anvil';

  @override
  String forgeExpandConfirm(int jelly, int n) {
    return 'Spend $jelly Jelly to add $n anvil slots?';
  }

  @override
  String forgeRerollConfirm(int jelly, String option) {
    return 'Spend $jelly Jelly to reroll \'$option\'?\nGrade and slot stay the same.';
  }

  @override
  String get forgeUpRushTitle => 'Finish forge upgrade now';

  @override
  String forgeUpRushConfirm(int jelly, String grade) {
    return 'Spend $jelly Jelly to finish the $grade upgrade now?';
  }

  @override
  String exchangeConfirmGold(int jelly, String amount) {
    return 'Spend $jelly Jelly to get $amount gold?';
  }

  @override
  String exchangeConfirmMaterial(int jelly, String amount) {
    return 'Spend $jelly Jelly to get $amount of each of the 3 materials?';
  }

  @override
  String exchangeConfirmDust(int jelly, String amount) {
    return 'Spend $jelly Jelly to get $amount fairy dust?';
  }

  @override
  String zoneFellBack(String tier, String zone) {
    return 'You fell back to $tier · $zone. Defeat the boss again to climb back';
  }

  @override
  String abyssFellBack(int floor) {
    return 'You fell back to Abyss F$floor. Defeat the floor boss to climb back';
  }

  @override
  String get abyssFellOut =>
      'You were pushed out of the Abyss. Defeat the Extreme final boss again to re-enter';

  @override
  String get zoneReclaim => 'Reclaim it';

  @override
  String get guildNameFallback => 'Guild';

  @override
  String get guildErrAlreadyInGuild => 'You\'re already in a guild';

  @override
  String get guildErrNotFound =>
      'Couldn\'t find that guild. It may have been disbanded';

  @override
  String get guildErrNotInGuild => 'You\'re not in a guild';

  @override
  String get guildErrRequestNotFound => 'That request has already been handled';

  @override
  String get guildErrForbidden => 'You don\'t have permission to do that';

  @override
  String get guildErrStoreUnavailable =>
      'Guild features are temporarily unavailable. Please try again shortly';

  @override
  String get guildEmblemPick => 'Guild emblem';

  @override
  String get guildEmblemChange => 'Change emblem';

  @override
  String get guildEmblemChanged => 'Guild emblem changed';

  @override
  String get guildErrEmblemInvalid => 'That emblem can\'t be chosen';

  @override
  String get guildLeaveCoinsNote =>
      'Your guild coins are kept and returned when you join another guild. Contribution and the attendance card start over.';

  @override
  String get guildKickCoinsNote =>
      'The member\'s contribution will be lost for good. They keep their guild coins.';

  @override
  String get guildReport => 'Report guild';

  @override
  String get guildReportBody =>
      'If this guild\'s name or description is inappropriate, let our team know. We\'ll review it and take action.';

  @override
  String get guildReported => 'Reported. Our team will take a look';

  @override
  String get guildDeputyCanAccept => 'Deputies can accept requests';

  @override
  String get guildSwitchOn => 'On';

  @override
  String get guildSwitchOff => 'Off';

  @override
  String get guildRankRookie => 'Rookie';

  @override
  String get guildRankWorker => 'Worker';

  @override
  String get guildRankElite => 'Elite';

  @override
  String get guildRankElder => 'Elder';

  @override
  String guildMyRank(String rank, String points) {
    return 'My rank $rank · Contribution $points';
  }

  @override
  String guildRankNext(String rank, String left) {
    return 'To $rank: $left left';
  }

  @override
  String get guildRankMax => 'Top rank reached';

  @override
  String get guildPermsTitle => 'Role permissions';

  @override
  String get guildPermAccept => 'Accept/decline requests';

  @override
  String get guildPermKick => 'Kick';

  @override
  String get guildPermSettings => 'Intro · join mode';

  @override
  String get guildPermSkills => 'Assign/reset guild skills';

  @override
  String get guildPermRoles => 'Appoint/transfer roles';

  @override
  String guildPermDeputyNote(String state) {
    return 'Deputies can accept requests only if the leader allows it (now: $state).';
  }

  @override
  String get guildPermRanksNote =>
      'Member ranks rise automatically with the coins you earn in this guild (contribution), and the leader or a deputy can give a higher one. They are for display only, with no perks or permissions. Leaving the guild resets your contribution.';

  @override
  String get guildRecruitingTitle => 'Recruiting guilds';

  @override
  String get guildSearchResultTitle => 'Search results';

  @override
  String get guildRecruitingEmpty =>
      'No guilds are recruiting right now — why not create your own?';

  @override
  String get guildAttendTitle => 'Attendance card';

  @override
  String guildAttendNote(int cycle) {
    return 'Each day you check in fills one box (missed days don\'t reset it). After all $cycle boxes it starts over from Day 1. Changing guilds starts a new card.';
  }

  @override
  String guildAttendDay(int day) {
    return 'Day $day';
  }

  @override
  String guildAttendProgress(int n, int cycle) {
    return '$n / $cycle';
  }

  @override
  String guildAttendDaily(int coins, int exp) {
    return 'Every day: $coins coins · $exp guild EXP';
  }

  @override
  String get guildAttendBigNote =>
      'Big reward every 7th day (coins · fossils · fairy dust)';

  @override
  String get guildAttendButton => 'Check in today';

  @override
  String get guildAttendDoneToday => 'Checked in today — see you tomorrow';

  @override
  String guildAttendGot(int day) {
    return 'Day $day checked in!';
  }

  @override
  String guildMemberContribution(String n) {
    return 'Contribution $n';
  }

  @override
  String guildMemberLevel(int lv) {
    return 'Character Lv $lv';
  }

  @override
  String get guildMemberPets => 'Equipped bugs';

  @override
  String get guildMemberTeam => 'Duel defense team';

  @override
  String get guildMemberEquip => 'Equipment';

  @override
  String get guildMemberFairy => 'Companion fairy';

  @override
  String get guildMemberSkills => 'Equipped skills';

  @override
  String get guildMemberNone => 'None';

  @override
  String get guildMemberNoSave => 'Couldn\'t load this member\'s details';

  @override
  String get guildMemberFailed => 'Couldn\'t load member info';

  @override
  String get guildMissionOwnerTag => 'Host';

  @override
  String get guildMissionTeamTitle => 'Members on this mission';

  @override
  String get guildMissionRewardSuccess => 'Success reward';

  @override
  String guildMissionExpShort(int n) {
    return 'Guild EXP $n';
  }

  @override
  String guildMissionEggChance(String pct) {
    return 'Fairy egg $pct%';
  }

  @override
  String guildMissionFailRule(int pct) {
    return 'If it fails: reward × progress × $pct%';
  }

  @override
  String guildMissionHelperRule(int pct, int coins) {
    return 'Helpers: $pct% of materials/fossils (by their own zone) + $coins coins';
  }

  @override
  String get chatTabAll => 'All';

  @override
  String get chatTabGuild => 'Guild';

  @override
  String get trainSlotHp => 'HP';

  @override
  String get trainSlotPush => 'Push power';

  @override
  String get trainSlotMass => 'Weight class';

  @override
  String get trainSlotTech => 'Specialty skill';

  @override
  String get trainSlotGrit => 'Grit';

  @override
  String get trainSlotCommand => 'Command';

  @override
  String trainCommandEffect(String stat, String per, String total) {
    return 'Whole team $stat $per per point · this bug\'s aura $total';
  }

  @override
  String get trainCommandNoRole => 'This species has no team role — no aura';

  @override
  String get duelRoleAttack => 'Attacker';

  @override
  String get duelRoleDefense => 'Defender';

  @override
  String get duelRoleHp => 'Vitality';

  @override
  String duelRoleChip(String role, String pct) {
    return '$role $pct';
  }

  @override
  String duelTeamAura(String list) {
    return 'Team aura: $list';
  }

  @override
  String get duelCommanderBadge => 'Commander';

  @override
  String get duelTeamAuraHelpCommander =>
      'Each bug\'s Command grows the aura of its own role (all three count). The flag marks the bug with the most Command.';

  @override
  String get duelTeamAuraTitle => 'Team aura';

  @override
  String get duelTeamAuraNone => 'Team aura: none';

  @override
  String get duelTeamAuraHelp => 'Each bug you field boosts the whole team.';

  @override
  String duelTeamAuraHelpCap(String cap) {
    return 'Up to +$cap per stat\nThe Command slot in Training makes it bigger.';
  }

  @override
  String duelTeamAuraHelpRole(String stat) {
    return 'Team $stat ↑';
  }

  @override
  String get trainWeight => 'Weight';

  @override
  String trainPtShort(String n) {
    return 'Trained $n';
  }

  @override
  String trainPtUsed(String used, String budget) {
    return 'Points $used / $budget';
  }

  @override
  String trainPtBonus(String n) {
    return 'Bonus +$n';
  }

  @override
  String trainPtLeft(String n) {
    return '$n points left';
  }

  @override
  String trainPtFree(String n) {
    return '$n paid points unspent — they apply instantly for free';
  }

  @override
  String get trainPtNext => 'Next point';

  @override
  String get trainPtHowTitle => 'How to earn more points';

  @override
  String trainPtHowLevel(String lv, String k) {
    return 'Reach Lv.$lv → +1 (every $k levels)';
  }

  @override
  String trainPtHowLevelCap(String lv) {
    return 'Reach Lv.$lv → +1 (level cap — breakthrough first)';
  }

  @override
  String trainPtHowBreak(String n, String pts) {
    return 'Breakthrough $n → +$pts';
  }

  @override
  String trainPtHowPotential(String pts) {
    return 'Potential +1★ → +$pts (synthesis · breeding)';
  }

  @override
  String igTrainPtHowGrade(String pts) {
    return 'Grade up one step → +$pts (grade up)';
  }

  @override
  String get trainPtNoPoints =>
      'No points left — raise level, breakthrough or potential';

  @override
  String get trainPtMaxed => 'This slot is maxed';

  @override
  String get trainPtRespecBusy => 'Can\'t add points while a respec is pending';

  @override
  String trainPtJobNow(String slot, String n) {
    return 'Training $slot +$n';
  }

  @override
  String trainPtEffect(String per, String now) {
    return '$per per point · now $now';
  }

  @override
  String trainPtPer(String per) {
    return '$per/pt';
  }

  @override
  String trainMassPer(String w, String s) {
    return 'weight $w · speed $s';
  }

  @override
  String trainPushPer(String p) {
    return 'push force $p';
  }

  @override
  String get trainPresetTitle => 'Suggested builds';

  @override
  String get trainPresetBalanced => 'Balanced';

  @override
  String get trainPresetTank => 'Tank';

  @override
  String get trainPresetHeavy => 'Heavyweight';

  @override
  String get trainPresetHint =>
      'Builds that tested strong · ★ suggested for this specialty';

  @override
  String trainPresetNext(String slot) {
    return 'Next suggested slot: $slot';
  }

  @override
  String trainPresetFill(String n) {
    return 'Fill $n spare points as suggested';
  }

  @override
  String get trainPresetRespec => 'Respec to this build';

  @override
  String get trainPresetFilled => 'Filled with the suggested build';

  @override
  String get trainPresetApplied =>
      'Suggested build loaded — tap Apply to confirm';

  @override
  String get trainPresetNoRoom => 'All suggested slots are full';

  @override
  String get guideTrainPushNote =>
      'Push power — how hard your bug shoves on contact. It strengthens Strike flips and shoves, Grip bite-and-push, and Toss throws. Unlike Weight class it does not add weight (staying power). Points in the old Speed slot became Push power as-is.';

  @override
  String get guideTrainPresetBody =>
      'The Training Center\'s suggested builds are allocations that tested strong (Balanced · Tank · Heavyweight, ★ = suggested for that bug\'s specialty). Load one at once when respeccing; when adding new points it shows the next suggested slot.';

  @override
  String trainTechFlip(String v) {
    return 'Strike: flip chance $v';
  }

  @override
  String trainTechBite(String v) {
    return 'Grip: bite force $v';
  }

  @override
  String trainTechCooldown(String v) {
    return 'Toss: cooldown $v';
  }

  @override
  String trainGritDesc(String th, String uses, String hp) {
    return 'Tap counter — mash in a crisis to hold on. Threshold $th (lower is easier) · $uses× per bout · wake HP $hp';
  }

  @override
  String trainGritBonusUse(String n) {
    return '+1 use per bout from $n points';
  }

  @override
  String get trainBusyNote =>
      'Bugs training or waiting on a respec can\'t enter duels or the contest';

  @override
  String get trainRespec => 'Respec';

  @override
  String trainRespecHint(String n) {
    return 'Redistribute your $n paid points — no materials needed';
  }

  @override
  String trainRespecEditTitle(String n) {
    return 'New build — $n points left';
  }

  @override
  String get trainRespecApply => 'Apply';

  @override
  String trainRespecAskWait(String time) {
    return 'Switch to the new build. It takes $time, and this bug can\'t battle meanwhile. No materials needed.';
  }

  @override
  String get trainRespecAskFree =>
      'Switch to the new build. Your first respec is free with no wait.';

  @override
  String get trainRespecFreeBadge => 'First one free · no wait';

  @override
  String trainRespecWaitInfo(String time) {
    return 'Wait $time';
  }

  @override
  String trainRespecWaiting(String time) {
    return 'Respec pending · $time';
  }

  @override
  String get trainRespecCancel => 'Cancel wait';

  @override
  String get trainRespecCancelAsk => 'Cancelling keeps your current build';

  @override
  String get trainRespecSame => 'Nothing changed';

  @override
  String get trainRespecDone => 'Build changed';

  @override
  String get trainRespecStarted => 'Respec started';

  @override
  String get trainRespecInstantTitle => 'Finish respec now';

  @override
  String get trainRespecPending => 'New build (applies when the wait ends)';

  @override
  String get trainDuelSummary => 'Duel stats (training · level)';

  @override
  String get trainEditPreview => 'Editing — this is what you\'ll get';

  @override
  String get duelStoneTitle => 'Duel stones';

  @override
  String get duelStoneElement => 'Element stone';

  @override
  String get duelStoneTemperament => 'Temperament stone';

  @override
  String duelStoneOwned(String n) {
    return '×$n';
  }

  @override
  String get duelStoneChangeElement => 'Change element';

  @override
  String get duelStoneChangeTemperament => 'Change temperament';

  @override
  String duelStoneWhere(
    String elite,
    String bossEl,
    String bossTm,
    String every,
    String abEl,
    String abTm,
    String jEl,
    String jTm,
  ) {
    return 'Found from: elites (element $elite%, while idle only with Gatherer\'s Touch on) · repeat boss kills (element $bossEl% · temperament $bossTm%) · first clear of every $every abyss floors (element $abEl · temperament $abTm) · Gatherer\'s Touch doubles the chance · or jelly $jEl/$jTm';
  }

  @override
  String duelStoneElemInfo(String win, String lose, String mult) {
    return 'Strong vs $win, weak vs $lose (damage ×$mult)';
  }

  @override
  String duelStoneTempCaps(String caps) {
    return 'Training slot caps $caps';
  }

  @override
  String get duelStoneCurrent => 'Current';

  @override
  String get duelStoneHint =>
      'Set element or temperament to any value (bloodline trait stays). Changes are inherited by offspring.';

  @override
  String get duelStonePickElement => 'Pick a new element';

  @override
  String get duelStonePickTemperament => 'Pick a new temperament';

  @override
  String duelStoneAsk(String from, String to, String stone) {
    return 'Change $from → $to? Uses 1 $stone.';
  }

  @override
  String duelStoneBuyTitle(String stone) {
    return 'Buy $stone';
  }

  @override
  String duelStoneBuyBody(String stone, String n) {
    return 'You have no $stone. Buy one for $n jelly?';
  }

  @override
  String get duelStoneBuyAction => 'Buy';

  @override
  String get duelStoneDone => 'Changed!';

  @override
  String duelStonePop(String stone, String n) {
    return '$stone +$n';
  }

  @override
  String trainPtSummaryLine(String used, String budget) {
    return 'Training points $used / $budget';
  }

  @override
  String get trainGoCenter => 'Train at the center';

  @override
  String get duelClutchHold => 'Hold on!';

  @override
  String get duelClutchWake => 'Get up!';

  @override
  String get duelClutchTapHint => 'Tap the screen like crazy!';

  @override
  String get duelClutchCrisis => 'Crisis!';

  @override
  String get duelClutchTutorial => 'Tap rapidly to pass the white line';

  @override
  String get duelClutchTapToStart => 'Tap to start!';

  @override
  String get duelClutchSuccessMark => 'Success';

  @override
  String duelClutchChance(int k, int n) {
    return 'Chance $k/$n';
  }

  @override
  String get duelClutchSaved => 'Held on!';

  @override
  String get duelClutchWoke => 'Back up!';

  @override
  String get duelClutchFailed => 'Failed…';

  @override
  String duelClutchLeft(int n) {
    return 'Clutch $n';
  }

  @override
  String duelClutchPower(String p) {
    return 'Tap power ×$p';
  }

  @override
  String trainGritPower(String p) {
    return 'tap power ×$p';
  }

  @override
  String guideTrainGritPower(String p) {
    return 'tap power +$p';
  }

  @override
  String get guideTrainSlotsTitle => 'Slots (per point · base cap)';

  @override
  String guideTrainSlotLine(String slot, String effect, String cap) {
    return '$slot — $effect · cap $cap';
  }

  @override
  String guideTrainGritEffect(String th, String hp) {
    return 'tap counter threshold −$th · wake HP +$hp';
  }

  @override
  String get guideTrainCostBody =>
      'Materials (chitin, mineral, sap) and training time are paid only the first time you spend a point, rising a little each time. Jelly can skip the wait; a bug in training can\'t enter duels or the contest.';

  @override
  String guideTrainRespecBody(String base, String per, String max) {
    return 'Respec — redistribute your paid points. No materials are needed, but you wait $base min + $per min per point (up to $max h) and the bug can\'t fight meanwhile. Jelly can skip the wait.';
  }

  @override
  String guideTrainStoneBody(String el, String tm) {
    return 'Duel stones — an Element stone sets a bug\'s element and a Temperament stone its temperament to the value you choose (bloodline trait stays; the new value is inherited by offspring). Get them from elites, bosses and the Abyss, or buy with jelly (Element $el · Temper $tm).';
  }

  @override
  String get guideDuelPower =>
      'Combat power reflects real win chances — not just attack, HP and defense but also evasion, crit, recovery, push, weight, technique and grit. Twice the power wins about 67% of the time.';

  @override
  String get guideGearTitle => 'Gear — refining & stars';

  @override
  String guideGearPolishBody(
    String fossil,
    String jelly,
    String mult,
    String floor,
    String floorMax,
  ) {
    return 'Refining: reroll one option line. The new value is always higher (if the type changes you may keep the old one). Costs $fossil fossils per grade step or $jelly jelly; picking a type costs ×$mult. Each refine on the same line costs ×$floor more (stops rising at the ${floorMax}th). Lines already at max can\'t be refined.';
  }

  @override
  String guideGearStarBody(String need, String hours, String per, String max) {
    return 'Stars: feed same-slot gear as star material (the anvil button; filtered auto-forge gear counts too). After $need materials, an upgrade timer ($hours hours at Amber, shorter for lower grades) raises the star (jelly can skip it). Each star adds +$per to option effects (except evasion), up to $max. Swapping to gear of the same grade keeps the stars and saved materials; a different grade starts from zero.';
  }

  @override
  String guideGearTranscendBody(
    String level,
    String pct,
    String max,
    String crit,
    String evade,
    String cd,
  ) {
    return 'Forge Transcend: at forge grade $level (max), transcending removes all equipped and anvil gear and restarts the forge from Grass, but every grade’s option max rises by +$pct per step (up to $max steps). Transcending takes time (Jelly finishes it now) and the bonus applies when you claim it. Each transcend makes forge upgrades cost more gold and time. Crit chance ($crit), evasion ($evade) and skill cooldown reduction ($cd) have a combined cap across all gear that does not rise — you just need fewer pieces to reach it.';
  }

  @override
  String get guideHuntTitle => 'Hunting & missions';

  @override
  String get guideHuntDefenseBody =>
      'Monster attacks are fixed per zone. Raising Vitality (HP), Toughness (defense) and Recovery directly cuts the damage you take, and the stronger you get in a zone the less it hurts. Stuck on a boss? Upgrade more in that zone and try again.';

  @override
  String guideMissionRewardBody(String minutes, String times) {
    return 'Mission rewards equal $minutes minutes of hunting in your current zone (gold or chitin), so they fit any difficulty. Forge-mission jelly is given up to $times times a day; after that the mission moves on without jelly.';
  }

  @override
  String guideMissionSwapBody(String jelly) {
    return 'If a mission is too hard, tap it to swap to the next one for $jelly jelly (upgrade missions are free to swap once you have reached Extreme or have few upgrades left).';
  }

  @override
  String get guideTrainLegacyNote =>
      'Old part upgrades and training were converted into training points. Every bug now earns points by the same rules (potential, level, breakthrough); bugs above that were adjusted and got one free reset.';

  @override
  String get guideClutchTitle => 'Tap counter (grit)';

  @override
  String guideClutchBody(
    String sec,
    String th,
    String cost,
    String hp,
    String uses,
    String bonus,
  ) {
    return 'When your bug is about to lose (pushed out of the ring · flipped · HP hits 0), the bout pauses and a gauge appears. Mash the screen for ${sec}s — if your score reaches the threshold $th, you survive: holding on costs $cost of max HP and pulls you back inside, waking up gets you back on your feet with $hp HP. $uses× per bout (+1 from $bonus Grit). More points in Grit make each tap stronger, lower the threshold and raise wake HP. Opponent bugs counter automatically.';
  }

  @override
  String get upgradeBuyMax => 'MAX';

  @override
  String skillGachaConfirm(String times, String jelly) {
    return 'Skill draw ×$times — this spends $jelly jelly.';
  }

  @override
  String skillSweepConfirm(String jelly) {
    return 'Today\'s free sweeps are used up. Sweep for $jelly jelly?';
  }

  @override
  String get bugGradeLabel => 'Grade';

  @override
  String get bugRarityLabel => 'Rarity';

  @override
  String get bugGradeHelp =>
      'This bug\'s own grade (Common to Legendary). Raise it with essence of the same species. Higher grades mean stronger duel stats and pet bonuses.';

  @override
  String get bugRarityHelp =>
      'How rare this bug is. It is rolled for each bug, so the same species can be anything from Common to Legendary. Rarer bugs take longer to hatch and pair, but give stronger pet effects, bigger passives, better duel stats and more nutrients and essence when extracted.\n\nRarity is shown as a gem (◆) color and bug grade as a name tag — same names, different things.';

  @override
  String igSpeciesRarity(String grade) {
    return 'Rarity $grade';
  }

  @override
  String get eggPickRarity => 'Rarity';

  @override
  String get igGradeLabel => 'Grade';

  @override
  String get igDexMaxGrade => 'Best grade';

  @override
  String get igQualityTitle => 'Stat quality';

  @override
  String igQualityAvg(String pct) {
    return 'Avg $pct%';
  }

  @override
  String get igQualityHint =>
      'Set from the egg · each grade-up rerolls every stat and keeps the better value';

  @override
  String get igStatHp => 'HP';

  @override
  String get igStatAtk => 'ATK';

  @override
  String get igStatDef => 'DEF';

  @override
  String get igStatSpd => 'SPD';

  @override
  String get igStatSize => 'Size';

  @override
  String get igStatCrit => 'Crit';

  @override
  String get igStatEvade => 'Evade';

  @override
  String get igStatRecovery => 'Recovery';

  @override
  String get igStatPush => 'Push';

  @override
  String get igToEssence => 'Turn into essence';

  @override
  String get igToEssenceEgg => 'Hatch the egg first to turn it into essence';

  @override
  String get igToEssencePinned =>
      'Equipped, hatching, training or locked bugs can\'t be converted';

  @override
  String igToEssenceConfirm(String n, String name) {
    return 'You get $n $name essence. This bug will be gone.';
  }

  @override
  String get igToEssencePotionWarn => 'Stats raised with potions will be lost';

  @override
  String igEssenceGot(String name, String n) {
    return '$name essence +$n';
  }

  @override
  String get igGradeUp => 'Grade up';

  @override
  String igGradeUpDesc(String name, String have, String need) {
    return '$name essence $have / $need';
  }

  @override
  String get igGradeUpMax => 'Already at the top grade';

  @override
  String get igGradeUpEgg => 'Hatch the egg first to grade it up';

  @override
  String igPotionUse(String n, String have) {
    return 'Growth potions $n (own $have)';
  }

  @override
  String igPotionHint(String step) {
    return 'Each potion adds +$step to every stat after the grade up (up to 100). Potion gains stay all the way to Legendary.';
  }

  @override
  String igGradeUpDone(String grade) {
    return 'Now $grade!';
  }

  @override
  String igGradeUpImproved(String n) {
    return '$n stats improved';
  }

  @override
  String get igNoEssence => 'Not enough essence';

  @override
  String get igGradeFailed =>
      'Can\'t do that right now — please try again shortly';

  @override
  String get igVaultTitle => 'Nutrient & essence bags';

  @override
  String get igVaultButton => 'Essence';

  @override
  String get igVaultEmpty =>
      'Empty for now. Extract bugs to collect nutrients and essence here.';

  @override
  String get igVaultHint =>
      'Nutrients raise rarity, essence raises grade (same species only)';

  @override
  String igPotionOwned(String n) {
    return 'Growth potions: $n';
  }

  @override
  String get igBulkEssence => 'To essence';

  @override
  String igBulkDone(String n) {
    return 'Turned $n bugs into essence';
  }

  @override
  String igBulkSkipped(String eggs, String pinned) {
    return 'Skipped $eggs eggs · $pinned protected';
  }

  @override
  String get igBulkNone => 'No bugs to convert';

  @override
  String get igPotionShopTitle => 'Growth potion';

  @override
  String igPotionBuy(String n) {
    return 'Buy $n';
  }

  @override
  String igPotionBuyConfirm(String n, String jelly) {
    return '$n growth potions — this spends $jelly jelly.';
  }

  @override
  String igPotionBought(String n) {
    return 'Growth potion +$n';
  }

  @override
  String get igPotionDailyLimit =>
      'Today\'s purchase limit reached — buy again tomorrow';

  @override
  String gachaPityLeftGrade(int n, String grade) {
    return 'Within $n draws: grade $grade or better guaranteed';
  }

  @override
  String gachaDescGrade(String grade) {
    return 'Grade $grade or better guaranteed · Uncommon+ rarity · 10× variant chance';
  }

  @override
  String get eggOddsIndividualHead => 'Individual grade';

  @override
  String get eggOddsSpeciesHead => 'Rarity (every species is equally likely)';

  @override
  String get igFilterTitle => 'Choose rarity to keep';

  @override
  String igFilterSnack(String grade) {
    return 'Bugs below $grade rarity are released for materials';
  }

  @override
  String get igAutoFilterRarity => 'Target rarity';

  @override
  String igAutoFilterGrade(String grade) {
    return 'Individual grade $grade or lower';
  }

  @override
  String igBulkConfirm(String n) {
    return 'Turn $n bugs into essence. They will be gone.';
  }

  @override
  String igBulkConfirmTotal(String n) {
    return 'Essence gained: $n';
  }

  @override
  String igBulkPotionWarn(String n) {
    return 'Includes $n potion-raised bugs — their raised stats will be lost';
  }

  @override
  String igBulkDoneGain(String n, String e) {
    return 'Turned $n bugs into essence · +$e essence';
  }

  @override
  String get igPotionShopDescBase =>
      'Add them when grading up: +3 to every stat per potion.';

  @override
  String igPotionLeftToday(String n) {
    return '$n more available today';
  }

  @override
  String boardFewPartial(int n, int full) {
    return 'This league has $n players this week — at $full, promotion and full rewards open';
  }

  @override
  String boardFewNoReward(int n, int min) {
    return 'This league has $n players this week — with fewer than $min, there are no rank rewards';
  }

  @override
  String boardFewMerge(int n, int min) {
    return 'This league has $n players this week — with fewer than $min, there are no rank rewards and it merges into the league below at settlement';
  }

  @override
  String get leagueRewardsNone =>
      'No rank rewards are available with the current number of players';

  @override
  String leagueMyMerge(String league) {
    return '▼ Too few players — merging into $league League at settlement';
  }

  @override
  String guideDuelLeague(int min, int up, int down, int reward, int full) {
    return 'Each week you compete with your own league for stars (earned by winning, never lost). If $min+ players battled that week, the top $up% promote and the bottom $down% demote; with fewer than $min, nobody promotes. Rank jelly starts at $reward+ players and goes to the top half of players, reduced in proportion until there are $full. Leagues with fewer than $reward players merge into the league below at settlement, and skipping a week drops you one league.';
  }

  @override
  String get igEssenceWarnTitle => 'This bug is precious — converting loses:';

  @override
  String get igEssenceWarnVariant => 'Variant colors (very rare)';

  @override
  String igEssenceWarnLevel(String level) {
    return 'Training Lv$level';
  }

  @override
  String igEssenceWarnBreak(String tier) {
    return 'Breakthrough tier $tier';
  }

  @override
  String get igEssenceWarnEnhance => 'Part upgrades';

  @override
  String igEssenceVariantAgain(String name) {
    return 'Really convert the variant $name into essence?\nVariants can\'t be recovered.';
  }

  @override
  String igNeedMoreEssence(String n) {
    return '$n more essence needed';
  }

  @override
  String igRarityBadge(String grade) {
    return 'Rarity $grade';
  }

  @override
  String disassembleEssenceHint(String name, String n) {
    return 'Convert to $name essence instead (×$n) — used to raise the grade of the same species.';
  }

  @override
  String get forgeTranscendNotRunning =>
      'No transcendence in progress — already claimed';

  @override
  String get forgeTranscendNotReady => 'Transcendence isn\'t finished yet';

  @override
  String get guidePotentialTitleGrade => 'Individual grade (Common–Legendary)';

  @override
  String guidePotentialBodyGrade(int perGrade) {
    return 'Higher grades mean better stats and more training points ($perGrade per grade). Extract bugs of the same species for essence, then use Raise grade to climb one step at a time. Each raise rerolls stat quality and keeps the better value.';
  }

  @override
  String guideTrainBodyGrade(String perGrade, String levels, String bt) {
    return 'Every bug earns training points — $perGrade per individual grade · 1 every $levels train levels · $bt per breakthrough tier. Spend them on the slots below. Each slot has a cap, and the caps add up to far more than your points, so you can\'t fill everything — what you pick is your strategy. Slot caps differ by temperament, specialty and bloodline trait.';
  }

  @override
  String get guideTrainLegacyNoteGrade =>
      'Old part upgrades and training were converted into training points. Every bug now earns points by the same rules (grade, level, breakthrough); bugs above that were adjusted and got one free reset.';

  @override
  String get eventFlyerRule1Grade =>
      'Your bug fights **as raised** — grade, stat quality, train levels, breakthroughs and training points all count (same stats as Duels)';

  @override
  String eventNormalizeBodyGrade(int pct) {
    return 'Fights with the same stats as Duels — grade, stat quality, train levels, breakthroughs, training points and traits all count. Losing by ring-out or flip costs $pct% HP and you retry the same wave. When HP runs out, the run ends.';
  }

  @override
  String get bugLockedToastGrade =>
      'Locked — it won\'t be used for feeding, extracting or dismantling';

  @override
  String get trainPtNoPointsGrade =>
      'No points left — raise level, breakthrough or grade';

  @override
  String get guildWarBreedHintGrade =>
      'Finish breeding, hatch eggs and raise grades. Longer tasks score more, and rushing with jelly counts the same.';

  @override
  String get whatsNew20Grade =>
      'Every bug now has a grade (Common–Legendary). Turn same-species bugs into essence to grade up';

  @override
  String get whatsNew20Potion =>
      'Growth potions: add them when grading up for +3 to every stat each';

  @override
  String get whatsNew20Pet =>
      'Pet bonuses now follow the bug\'s grade — low-grade pets got weaker. Grade them up with essence to recover';

  @override
  String get whatsNew20Gacha =>
      'Egg draw: Epic+ within 10, Legendary within 50';

  @override
  String get whatsNew20Transcend =>
      'Forge Transcend now takes time (finish with jelly), and forge grade-ups cost more after each step';

  @override
  String get whatsNew20StarCarry =>
      'Swapping to gear of the same grade keeps its stars';

  @override
  String get whatsNew20Power => 'See each bug\'s duel power in the collection';

  @override
  String get whatsNew20League =>
      'League board shows this week\'s rewards and promotion zones for the number of players';

  @override
  String get whatsNew20Nymph =>
      'Mantises, grasshoppers and giant water bugs grow as nymphs and molt — no pupa';

  @override
  String get hiddenStatValue => '??';

  @override
  String get eggStatsHidden => 'Revealed when it hatches';

  @override
  String eggSizeHidden(String min, String max) {
    return '??mm (range $min–$max)';
  }

  @override
  String eggToIncubator(String time) {
    return 'Put in incubator · $time';
  }

  @override
  String eggIncubatorFullExpand(String n) {
    return 'Incubator full · +1 slot ($n jelly)';
  }

  @override
  String eggIncubatorFullWait(String time) {
    return 'Incubator full · next egg done in $time';
  }

  @override
  String get rarityFilterButton => 'Rarity filter';

  @override
  String get rarityFilterAll => 'All bugs';

  @override
  String rarityFilterAtLeast(String grade) {
    return '$grade+ rarity';
  }

  @override
  String rarityFilterOnly(String grade) {
    return '$grade bugs only';
  }

  @override
  String get rarityFilterHint =>
      'Filters by each bug\'s rarity — not by its grade. Bugs you already own are not affected.';

  @override
  String get storageViewButton => 'View';

  @override
  String get storageViewTitle => 'Filter storage view';

  @override
  String get storageViewHint =>
      'Only changes what\'s shown — your bugs are untouched';

  @override
  String get storageViewAll => 'All';

  @override
  String get storageViewStage => 'Stage';

  @override
  String get storageViewStageEgg => 'Eggs';

  @override
  String get storageViewStageAdult => 'Adults';

  @override
  String get storageViewStageOther => 'Larvae & pupae';

  @override
  String get storageViewGrade => 'Individual grade';

  @override
  String storageViewGradeAtLeast(String grade) {
    return '$grade+';
  }

  @override
  String get storageViewSpecies => 'Species';

  @override
  String get storageViewReset => 'Reset';

  @override
  String storageViewCount(String shown, String total) {
    return '$shown/$total bugs';
  }

  @override
  String get storageViewEmpty =>
      'No bugs match.\nTry changing the view filter.';

  @override
  String get passiveCardTitle => 'Pet passive';

  @override
  String get passiveCardHint => 'Grows with this bug\'s grade and rarity.';

  @override
  String get passiveNone => 'No passive';

  @override
  String get passiveReroll => 'Reroll passive';

  @override
  String get passiveRerollDesc =>
      'Rerolls the passive stat value. Which stat it boosts stays the same.\nThe cost is used whether you keep the new value or not.';

  @override
  String passiveRerollCurrent(String value) {
    return 'Current: $value';
  }

  @override
  String passiveRerollEssence(String n) {
    return 'Essence $n';
  }

  @override
  String passiveRerollEssenceHave(String name, String have) {
    return '$name essence owned: $have';
  }

  @override
  String get passiveRerollJellyConfirm =>
      'Reroll the passive stat value with jelly?\nThe jelly is used even if you keep the current value.';

  @override
  String get passiveRerollJellyAction => 'Reroll';

  @override
  String get passiveRerollPickTitle => 'Pick a value';

  @override
  String get passiveRerollNow => 'Current';

  @override
  String get passiveRerollNew => 'New';

  @override
  String get passiveRerollTakeNew => 'Take new';

  @override
  String get passiveRerollKeep => 'Keep current';

  @override
  String get passiveRerollPaid => 'The cost has already been used.';

  @override
  String get passiveRerollNoEssence => 'Not enough essence';

  @override
  String get passiveRerollEgg => 'Hatch it first to reroll';

  @override
  String get dexPassiveV2 =>
      'Pet passives differ per bug (they grow with the bug\'s grade and rarity)';

  @override
  String dexPassiveLegacy(String kind) {
    return 'Bugs from before the update: $kind';
  }

  @override
  String get storageViewPassive => 'Passive type';

  @override
  String get storageViewRole => 'Duel role';

  @override
  String get duelTeamAuraMaxed => ' (max)';

  @override
  String igGradeUpPassive(String kind, String from, String to) {
    return 'Pet passive $kind $from → $to';
  }

  @override
  String get guidePassiveTitle => 'Pet passive';

  @override
  String guidePassiveBody(String grade, String rarity, String roll) {
    return 'Only bugs equipped as pets raise one hunting stat (the same type from several pets adds up). The type differs per bug.\nSize = individual grade ($grade) × rarity ($rarity) × innate strength ($roll–100%). It grows as you grade up; the exact value shows after hatching.';
  }

  @override
  String guidePassiveReroll(String essence, String jelly) {
    return 'Reroll: spend $essence essence of that species or $jelly jelly to reroll the size, then keep the new or current value. The type never changes.';
  }

  @override
  String get guideAuraTitle => 'Team roles & Command';

  @override
  String get guideAuraBody =>
      'Each species has a duel role (Attacker, Defender, Vitality). Every bug in a 3-bug duel boosts its role stat for the whole team (not in contests).';

  @override
  String guideAuraSize(String base, String perPoint, String cap) {
    return 'Per bug = grade base $base + $perPoint per point in the \'Command\' training slot. The team total caps at $cap per stat — stacking one role hits the cap, so mix roles.';
  }

  @override
  String get whatsNew21Grade =>
      'Wild and bred eggs are all Common now. Grade them up with essence (cost lowered to 4/4/5/6)';

  @override
  String get whatsNew21Passive =>
      'Pet passives now grow with grade and rarity — most older bugs dropped, so each gets 5 free rerolls';

  @override
  String get whatsNew21Egg =>
      'Eggs can\'t be pets (equipped eggs were swapped for other bugs) · egg stats are revealed on hatching';

  @override
  String get whatsNew21Aura =>
      'New duel team role auras and a \'Command\' training slot — every bug gets one free respec (no wait)';

  @override
  String get whatsNew21Train =>
      'Training level-up costs went up (more at higher levels)';

  @override
  String get whatsNew21Duel =>
      'Strike specialty reworked and per-species duel scaling rebalanced';

  @override
  String get whatsNew21Gear =>
      'Gear \'Skill cooldown\' option · star materials carry over · attribute stones for fairy rerolls';

  @override
  String get whatsNew21Buff =>
      'Buffs now apply while the app is closed · Gatherer\'s Touch also doubles rare drops (attribute stones, duel stones, growth potions) · free activation takes 1 minute (instant with jelly or the Endless Buff Pass)';

  @override
  String get whatsNew21Stats =>
      'Gold, XP and crit damage bonuses now multiply instead of add, so they hit harder · gear and fairy crit damage now shows 1/10 the number (same or stronger effect) · home power now includes skills, fairies, dex, evasion and regen';

  @override
  String get whatsNew21Badge =>
      'Contest badges are now gold, silver, bronze, finalist and participant';

  @override
  String passiveRerollFree(String n) {
    return 'Free reroll ($n left)';
  }

  @override
  String passiveRerollFreeHint(String n) {
    return 'Bugs from before 1.0.21 get $n free passive-size rerolls.';
  }

  @override
  String passiveRerollTitleBug(String name) {
    return '$name · Reroll passive';
  }

  @override
  String get eggUnequipAutoToast =>
      'Eggs were removed from your pets and the slots were refilled';

  @override
  String get respecGift1021Toast =>
      '1.0.21 gift — every bug gets one free respec (no wait)';

  @override
  String get dexBestRarity => 'Best rarity';

  @override
  String rarityUpBtn(int have, int need) {
    return 'Raise rarity $have/$need';
  }

  @override
  String get rarityUpTitle => 'Raise rarity';

  @override
  String rarityUpConfirm(int n, String grade, String next) {
    return 'Uses $n bugs of the same species with $grade rarity to raise this bug to $next rarity.\nThe material bugs disappear (trained, graded-up, gacha, equipped and locked bugs are never used).';
  }

  @override
  String rarityUpNeed(int need, String grade, int have) {
    return 'Needs $need bugs of the same species with $grade rarity (you have $have · trained, graded-up, gacha, equipped and locked bugs don\'t count)';
  }

  @override
  String rarityUpDone(String grade) {
    return 'Rarity raised to $grade!';
  }

  @override
  String get rarityUpMax => 'Already the highest rarity';

  @override
  String get rarityUpGo => 'Raise';

  @override
  String arenaName(String arena) {
    return '$arena arena';
  }

  @override
  String arenaBugUp(String el, String pct) {
    return '$el bugs +$pct%';
  }

  @override
  String arenaBugDown(String el, String pct) {
    return '$el bugs −$pct%';
  }

  @override
  String get arenaStatsNote => '(HP/ATK/DEF)';

  @override
  String get arenaPerBoutHint => 'First bout\'s arena — it changes every bout';

  @override
  String get igLegacyRoll => 'Missed stat rolls';

  @override
  String igLegacyRollDesc(int n) {
    return 'Rolls this bug missed because its grade rose under the old rules — $n free rolls left (only better values stay)';
  }

  @override
  String get igLegacyRollGo => 'Roll';

  @override
  String get polishMaxed => 'This line is already at max';

  @override
  String get rarityUpFodderHead => 'Material bugs';

  @override
  String polishJellyConfirm(int jelly) {
    return 'Refine this line for $jelly jelly? The new value is always higher.';
  }

  @override
  String get polishApplied => 'The option got better!';

  @override
  String get polishChanged =>
      'The gear changed meanwhile, so the new value wasn\'t applied (the cost was already paid)';

  @override
  String get igNoPotion => 'Not enough growth potions';

  @override
  String get igLegacyRollNone => 'No free rolls left';

  @override
  String get passiveRerollNoFree => 'No free rerolls left';

  @override
  String get passiveRerollPending => 'Pick the previous reroll result first';

  @override
  String passiveRerollRange(String min, String max) {
    return 'Same kind · size rerolls between $min and $max';
  }

  @override
  String passiveRerollMaxNow(String max) {
    return 'Max at current grade & rarity: $max';
  }

  @override
  String igLegacyRollAllPotions(int n, String total) {
    return '\"Roll all $n\" uses $total potions in total';
  }

  @override
  String get duelOfferExpired =>
      'The opponents changed — tap Start Battle again';

  @override
  String get duelTeamInvalid => 'Pick your team again (adults only, 3 bugs)';

  @override
  String get trainAlreadyDone => 'Already finished';

  @override
  String get trainMaxAction => 'Max';

  @override
  String trainMaxSnack(int n) {
    return 'Trained +$n levels!';
  }

  @override
  String igLegacyRollAll(int n) {
    return 'All $n';
  }

  @override
  String get breedingExpandedSnack => 'Pairing slot added';

  @override
  String get maxShort => 'MAX';

  @override
  String get whatsNew22Rarity =>
      'Rarity is now rolled per bug — the same species can be Common to Legendary. Your existing bugs got a new rarity and passive type too';

  @override
  String get whatsNew22RarityUp =>
      'Raise rarity: use 3 bugs of the same species and rarity to raise one step. In storage the gem (◆) shows rarity, a green arrow means it can go up, and you can raise them all at once';

  @override
  String get whatsNew22Arena =>
      'Arenas now have an element — matching bugs +10%, bugs the arena beats −10% (duels: shown when picking an opponent; contest: changes every wave)';

  @override
  String get whatsNew22LegacyRoll =>
      'Bugs that were high grade before the update get their missed stat rolls for free (bug details → grade)';

  @override
  String get whatsNew22Polish =>
      'Gear refining now always gives a better value (the cost rises each time)';

  @override
  String get whatsNew22Convenience =>
      'Free ticket refills stop at full · hold ＋/－ when editing training · Max button for leveling · text overflow and messages fixed';

  @override
  String get whatsNew22Power =>
      'Duel species multipliers were rebalanced evenly, so most power numbers go up (win odds math is unchanged)';

  @override
  String get igLegacyRollDone => 'Stat quality improved';

  @override
  String igLegacyPotionHint(String n) {
    return 'Each potion adds +$n to every stat after the roll (up to 100) — values never go down';
  }

  @override
  String get fairyErrBoxMax => 'The fairy box is already at its maximum size';

  @override
  String get fairyErrNestBusy => 'There\'s already an egg in the nest';

  @override
  String get fairyErrNoEgg => 'You have no fairy eggs';

  @override
  String get fairyErrNoStone => 'You don\'t have that attribute stone';

  @override
  String get fairyErrNestEmpty => 'The nest is empty';

  @override
  String get fairyErrNotReady => 'It hasn\'t hatched yet';

  @override
  String get fairyErrAlreadyReady => 'It has already hatched — tap Collect';

  @override
  String get fairyErrNoAccel => 'You have no accelerators';

  @override
  String get fairyErrNoFairy => 'Fairy not found — please reopen this screen';

  @override
  String get fairyErrCompanion =>
      'Companion, helper and errand fairies can\'t be merged or released';

  @override
  String get fairyErrMismatch =>
      'Only fairies of the same kind and grade can be merged';

  @override
  String get fairyErrMaxGrade => 'Already at the highest grade';

  @override
  String get fairyErrMaxLevel => 'Already at max level';

  @override
  String get fairyErrRerollPending =>
      'Pick the result of your last reroll first';

  @override
  String get skillErrAlreadyOwned => 'You\'ve already unlocked this skill';

  @override
  String get skillErrNotOwned => 'Unlock this skill first';

  @override
  String get skillErrMaxLevel => 'Already at max level';

  @override
  String get skillErrNotReady => 'Training isn\'t finished yet';

  @override
  String get skillErrMaxGrade => 'The highest grade can\'t go any higher';

  @override
  String get skillErrNoFree => 'You\'ve already used today\'s free draw';

  @override
  String get injuryHealNotInjured => 'Already recovered';

  @override
  String get injuryHealNetwork =>
      'Contest injuries can only be healed while connected to the server. Please try again shortly';

  @override
  String injuryHealAll(Object n) {
    return 'Heal all · $n jelly';
  }

  @override
  String get injuryHealAllLabel => 'Heal all';

  @override
  String injuryHealAllConfirm(Object count, Object n) {
    return 'Heal all $count bugs now for $n jelly?';
  }

  @override
  String injuryHealAllDone(Object count) {
    return 'Healed $count bugs';
  }

  @override
  String fairyLevelUpMax(Object lv) {
    return 'To Lv.$lv';
  }

  @override
  String fairyLevelUpMaxDone(Object lv) {
    return 'Now Lv.$lv';
  }

  @override
  String gachaDrawMany(Object count, Object n) {
    return 'Draw $count · $n jelly';
  }

  @override
  String gachaDrawManyTitle(Object count) {
    return 'Draw $count';
  }

  @override
  String gachaDrawManyConfirm(String n, String count) {
    return 'Spend $n jelly to draw $count eggs at once?\nRates and pity are the same as drawing one at a time.';
  }

  @override
  String gachaStorageNeed(Object count, Object free) {
    return 'You need $count free storage slots (you have $free)';
  }

  @override
  String get rarityAutoTitle => 'Auto rarity up';

  @override
  String rarityAutoBody(String ups, String fodder) {
    return 'Gathers bugs of the same species and rarity to raise rarity.\nRarity ups: $ups · bugs used as material: $fodder';
  }

  @override
  String get rarityAutoSafe =>
      'Trained, locked, equipped, graded-up and gacha bugs are never used as material. Your most valued bugs go up first.';

  @override
  String get rarityAutoRun => 'Raise now';

  @override
  String get rarityAutoShowList => 'Show eligible bugs';

  @override
  String rarityAutoDone(Object ups) {
    return 'Rarity raised: $ups';
  }

  @override
  String get rarityAutoNone => 'No bugs can have their rarity raised right now';

  @override
  String get storageViewRarity => 'Rarity';

  @override
  String storageViewRarityAtLeast(Object grade) {
    return '◆$grade+';
  }

  @override
  String get storageViewRarityUp => 'Rarity up ready';

  @override
  String incubatorAutoPlace(Object n) {
    return 'Place best eggs ($n)';
  }

  @override
  String incubatorAutoPlaced(Object n) {
    return 'Eggs placed in the incubator: $n';
  }

  @override
  String get whatsNew22Convenience2 =>
      'Draw 10 eggs at once · Heal all in the recovery room · Place best eggs in the incubator · Level fairies up in one go · Hunting upgrade Grit renamed to Vitality';

  @override
  String get guideRarityTitle => 'Bug rarity (Common–Legendary)';

  @override
  String guideRarityBody(String wild, String gacha) {
    return 'Rarity is set per bug, not per species — the same species can be anywhere from Common to Legendary. Rarity shows as the gem (◆) color; individual grade shows on the name tag.\nWild · breeding: $wild\nEgg draw: $gacha';
  }

  @override
  String guideRarityEffect(String hunt, String duel) {
    return 'Higher rarity means a bigger hunting contribution as a pet ($hunt) and higher HP/ATK/DEF in duels and contests (Legendary $duel). As feeding material it also gives more essence, and it takes longer to hatch and breed.';
  }

  @override
  String guideRarityUp(String n) {
    return 'Rarity up: use $n bugs of the same species and rarity as material to raise one step (up to Legendary). Trained stats stay. Equipped, hatching, training, locked, variant and invested bugs are never used as material.';
  }

  @override
  String guidePotionCost(String costs, String max, String bonus) {
    return 'Same-species essence needed to grade up: $costs (from Common→Uncommon onward). Add up to $max growth potions per grade up — each adds +$bonus points to the new stat quality roll (max 100).';
  }

  @override
  String guidePotionCostFeed(String costs, String max, String bonus) {
    return 'Species essence needed to grade up: $costs (from Common→Uncommon onward). Add up to $max growth potions per grade up — each adds +$bonus points to the new stat quality roll (max 100).';
  }

  @override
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
  ) {
    return 'Buy growth potions for $jelly jelly each, up to $daily a day. Free sources: elites ($elite), first boss kill ($bossFirst), boss rematches ($bossChance), the first mission of the day, and every $every Abyss floors ($abyss). Random drops from elites and bosses stop at $cap a day, and the chance is ×$mult while Gatherer’s Touch is on.';
  }

  @override
  String get guideZoneTitle => 'Zones · bosses · difficulty · Abyss';

  @override
  String guideZoneBody(String zones, String kills, String mins) {
    return 'Each difficulty (Easy · Normal · Hard · Extreme) has $zones zones plus a final boss. Defeat $kills monsters in a zone to unlock the boss challenge; beat the boss to move on. Clearing a zone for the first time gives $mins minutes worth of that zone’s gold.';
  }

  @override
  String get guideZoneFall =>
      'Failing a boss challenge empties that zone’s gauge. Falling to a normal monster in your highest reachable zone drops you one zone back (with the boss challenge open) — beat that boss again to climb back. In Zone 1 only the gauge empties.';

  @override
  String guideZoneTier(String hours, String bonus) {
    return 'Entering a difficulty for the first time restarts upgrades, level, gold and common materials (jelly, fossils, bugs, gear, skills and the Bug Dex stay). Difficulties you have reached can be revisited freely from the roadmap. While the app is closed, hunting rewards pile up for up to $hours hours; gold you hunt with the app open gets +$bonus.';
  }

  @override
  String guideAbyssBody(String every, String fossil, String top) {
    return 'Abyss: endless floors that open after the Extreme final boss. Each floor makes monsters tougher and gold bigger. Reaching every ${every}th floor for the first time gives $fossil fossils, skill shards, duel stones and growth potions. It restarts from floor 1 every Monday 9 AM (KST), and top weekly ranks earn jelly (1st: $top). With few climbers that week, rank jelly shrinks. Every 10 floors you also pick 1 of 3 Abyss Blessings that last for that week\'s Abyss only.';
  }

  @override
  String get guideBuffTitle => 'Buffs';

  @override
  String guideBuffBody(String dur, String max) {
    return 'Each activation adds $dur minutes, stacking up to $max hours. Buffs keep working while the app is closed (idle rewards) until they expire.';
  }

  @override
  String guideBuffFree(String wait, String cd, String daily, String jelly) {
    return 'Free activation: wait $wait seconds. The same buff can be activated free again after $cd hours, up to $daily free activations a day in total. Otherwise activate instantly for $jelly jelly.';
  }

  @override
  String get guideSkillTitle => 'Character skills';

  @override
  String guideSkillBody(String n, String first, String max) {
    return 'There are $n skills (Common · Rare · Epic · Legendary); actives and passives share the same slots. You start with $first slots and gain one each time you first reach a new difficulty, up to $max. Skills cast automatically, and tapping them yourself can earn a timing bonus. Skills apply to hunting only — never to duels or contests.';
  }

  @override
  String guideSkillGrow(String unlock, String ratio) {
    return 'Unlock a skill with its shards ($unlock), then train (level up) it with shards and time. Grade up turns $ratio shards of one grade into 1 wild shard of the next grade; wild shards work for any skill of that grade.';
  }

  @override
  String guideSkillGet(
    String first,
    String repeat,
    String elite,
    String freeDraw,
    String jelly,
    String shards,
    String pity,
    String freeSweep,
  ) {
    return 'Shards drop from first boss kills ($first guaranteed), boss rematches ($repeat chance) and elites ($elite chance). Skill draws are free $freeDraw time(s) a day, then $jelly jelly for $shards shards of one skill, with a Legendary guaranteed on the ${pity}th draw. Boss sweeps give guaranteed shards based on the highest difficulty boss you have beaten — $freeSweep free a day.';
  }

  @override
  String get guideDexTitle => 'Bug Dex';

  @override
  String guideDexBody(String lv) {
    return 'Each species has three marks: Discovered (obtained once), Conquered (trained to level $lv) and Variant (got a variant). Fill all three for Complete (👑). Records stay even after you dismantle or extract a bug.';
  }

  @override
  String guideDexReward(String atk, String hp, String gold, String bosses) {
    return 'Filling the dex up to 20 species gives gold and fossils, plus jelly when all 20 are done. Each conquered species permanently adds ATK +$atk and HP +$hp, and each discovered species gold +$gold (up to 20 species). Bosses count separately per difficulty: collecting them gives fossils, plus jelly for all $bosses.';
  }

  @override
  String get guideStorageTitle => 'Managing storage';

  @override
  String guideStorageBody(String base, String step, String max) {
    return 'Storage starts at $base slots and expands by $step with jelly, up to $max. When it is full, new bugs cannot come in (gold and materials still do). Set a minimum rarity to receive, and lower-rarity bugs turn into materials instead.';
  }

  @override
  String get guideStorageEssence =>
      'Disassemble unwanted bugs for materials, or turn them into essence (larva or older). Essence is used to grade up that species. Lock a bug you want to keep and it is never used for disassembly, essence or rarity up. Equipped, hatching and training bugs cannot be converted either.';

  @override
  String get guideFairyTitle => 'Fairies';

  @override
  String get guideFairyBody =>
      'Fairies are companions that help you hunt. Your companion fairy’s base and bonus stats plus its skill are added to hunting (it casts the skill on its own). Fairies help hunting only — never duels, contests or guild bosses.';

  @override
  String guideFairyEgg(String hatch, String elite, String gacha, String pity) {
    return 'Hatch fairy eggs in the fairy nest (one slot) to get fairies. Hatching takes $hatch, shortened with accelerators. Eggs are guaranteed from first boss kills and drop from elites at $elite. Fairy egg draws ($gacha jelly) guarantee a Legendary within $pity draws. An egg’s grade is fixed from the start; its kind and bonus stat are set when it goes into the nest.';
  }

  @override
  String guideFairyStone(String stone, String reroll, String cap) {
    return 'Put an attribute stone in with the egg and that bonus stat appears with $stone chance. Fairies you own can be rerolled ($reroll jelly, $cap a day) for a new bonus stat and quality — quality never goes down, and you can keep the current result if you prefer.';
  }

  @override
  String guideFairyMerge(
    String merge,
    String mergeEpic,
    String level,
    String maxLv,
    String refund,
  ) {
    return 'Merge $merge fairies of the same kind and grade into one fairy of the next grade (Epic → Legendary takes $mergeEpic). If all materials share a bonus stat, it carries over. Level up with fairy dust (+$level stats per level); each grade has its own max level ($maxLv). Merging or releasing a leveled fairy refunds $refund of the dust spent.';
  }

  @override
  String guideFairyBox(String base, String step, String max, String dex) {
    return 'The fairy box holds $base fairies and eggs combined, expandable by $step with jelly up to $max. When it is full, new eggs become fairy dust. Release unwanted fairies and eggs into dust, or turn on auto-release so new eggs at or below the chosen grade become dust right away. Filling the Fairy Codex ($dex entries) rewards dust, accelerators and fossils.';
  }

  @override
  String get whatsNew23RedDot =>
      'Red dots now point out what you would miss — free daily draws and sweeps, empty incubator and breeding slots, finished timers, rewards to claim and duel tickets';

  @override
  String get whatsNew23Guide =>
      'The guide now explains rarity, growth potions, zones and the Abyss, buffs, skills, the Bug Dex, storage and fairies';

  @override
  String get whatsNew23Mail =>
      'You can now claim the lunch and dinner \"Claim again\" bonus later from the mailbox';

  @override
  String get whatsNew23Fix =>
      'Fixed some windows that could not be closed on iPhone (new close button). The Hall of Fame and next round notice stay visible after a contest ends';

  @override
  String get whatsNew24Art =>
      'Bug art redrawn to match the real insects — giant, flat and two-spotted stag beetles, lesser rhino beetle, relict and saw longhorns, jumping mantis, longheaded grasshopper, stag-horned chafer, species-specific grubs and pupae, and 4 skins';

  @override
  String get whatsNew24Polish =>
      'Gear refining is much cheaper — fossil cost cut by 60% and the price rises less each time you refine the same line (flat from the 7th)';

  @override
  String get whatsNew24Haptic => 'Vibration can now be turned off in Settings';

  @override
  String get whatsNew25Polish =>
      'Gear option values now show one decimal place, so a 0.1 gain from refining is visible right away (e.g. 68.3/69)';

  @override
  String get whatsNew25Trait =>
      'Bloodline traits (Sturdy, Fierce and more) are shown by name when picking bugs to breed';

  @override
  String get whatsNew25Fix =>
      'Fixed the contest banner stretching, the free ticket refill button size, and the red dot cut off on the Guide button in Settings';

  @override
  String get whatsNew26Lab =>
      'The Research Lab is here — 29 long-term researches paid with gold and materials boost hunting, nurturing and duels';

  @override
  String get whatsNew26Tabs =>
      'The bottom tabs now have two pages — tap the ⇄ button to switch between Gear, Skills, Fairies and the Lab';

  @override
  String get whatsNew26Pass =>
      'New offers: the Research Pass (research samples keep coming while the app is closed, research time −15%) and the All-in-One Pass (bundles four passes) · The Entomologist Pass now doubles idle gold';

  @override
  String get whatsNew26SexSize =>
      'Female bugs now show female art and female sizes — duel strength is unchanged';

  @override
  String get whatsNew26Account =>
      'Account: Google sign-in now works on iPhone too · Signing out starts this device fresh (your progress stays on your account and returns when you sign in again)';

  @override
  String get whatsNew27Arena =>
      'The duel arena now changes every bout — the first bout uses the arena shown when you pick an opponent, and each later bout gets a different one';

  @override
  String get whatsNew27Research =>
      'When a research finishes, a \'Complete\' button appears in its slot — tap it to collect the level';

  @override
  String get researchSamples => 'Research Samples';

  @override
  String get researchSlotEmpty => 'Empty';

  @override
  String researchSlotOpensAt(String tier) {
    return 'Opens at $tier';
  }

  @override
  String get researchSlotBuy => 'Unlock';

  @override
  String get researchSlotBuyTitle => 'Unlock research slot';

  @override
  String get researchSlotBuyBody =>
      'Permanently unlock one more research slot with jelly.';

  @override
  String researchSlotsTitle(String n, String max) {
    return 'Research slots $n/$max';
  }

  @override
  String researchSlotItem(String name, String lv) {
    return '$name Lv$lv';
  }

  @override
  String researchTimeCut(String pct) {
    return 'Research time −$pct%';
  }

  @override
  String researchLevel(String lv, String max) {
    return 'Lv $lv/$max';
  }

  @override
  String get researchMaxed => 'Max level';

  @override
  String get researchStart => 'Research';

  @override
  String get researchReady => 'Done!';

  @override
  String get researchRunning => 'In progress';

  @override
  String get researchInstantTitle => 'Finish research now';

  @override
  String researchInstantBody(String name, String lv) {
    return 'Finish $name Lv$lv now?';
  }

  @override
  String researchLockedReq(String name, String lv) {
    return 'Requires $name Lv$lv';
  }

  @override
  String researchCostMaterials(String n) {
    return 'Materials $n each';
  }

  @override
  String get researchHowToGet =>
      'Research Samples drop from elites and bosses. Gold and material costs are based on the highest hunting zone you have reached.';

  @override
  String get researchUnitPp => 'pp';

  @override
  String get researchErrMaxLevel => 'Already at max level';

  @override
  String get researchErrLocked => 'Level up the previous research first';

  @override
  String get researchErrSlotsFull => 'All research slots are busy';

  @override
  String get researchErrRunning => 'Already in progress';

  @override
  String get researchErrNotEnough => 'Not enough resources';

  @override
  String get researchErrMaxSlots => 'No more slots to unlock';

  @override
  String get researchErrStale => 'The price changed. Please try again';

  @override
  String get researchErrGeneric => 'Research is not available';

  @override
  String get notifResearchTitle => 'Research complete!';

  @override
  String get notifResearchBody =>
      'Your research is done. Start the next one in the Lab.';

  @override
  String get researchPassHint => 'All-in-One Pass: samples while closed';

  @override
  String get researchPassHintGo => 'Shop';

  @override
  String get passExpireTitle => 'Your pass is ending soon';

  @override
  String passExpireBody(String names, String days) {
    return '$names — $days days left. You can extend it in the Shop';
  }

  @override
  String passExpireToday(String names) {
    return '$names — ends today. You can extend it in the Shop';
  }

  @override
  String get passExpireGo => 'Go to Shop';

  @override
  String get notifPassTitle => 'Your pass is ending soon';

  @override
  String get notifPassBody => 'Extend it in the Shop to keep your benefits';

  @override
  String get notifyResearchDone => 'Research complete';

  @override
  String get researchBranchHunt => 'Hunt';

  @override
  String get researchBranchNurture => 'Nurture';

  @override
  String get researchBranchDuel => 'Duel';

  @override
  String get researchBranchGear => 'Gear';

  @override
  String get researchBranchEconomy => 'Economy';

  @override
  String get researchFxHuntAtk => 'Hunt ATK';

  @override
  String get researchFxHuntHpDef => 'Hunt HP & DEF';

  @override
  String get researchFxFind => 'Bug & material find';

  @override
  String get researchFxGold => 'Gold gain';

  @override
  String get researchFxBossDmg => 'Boss damage';

  @override
  String get researchFxOffline => 'Idle rewards';

  @override
  String get researchFxHatchTime => 'Hatch time';

  @override
  String get researchFxBreedTime => 'Laying time';

  @override
  String get researchFxTrainTime => 'Breakthrough & training time';

  @override
  String get researchFxResearchTime => 'Research time';

  @override
  String get researchFxDuelAtk => 'Duel ATK';

  @override
  String get researchFxDuelDef => 'Duel DEF';

  @override
  String get researchFxDuelHp => 'Duel HP';

  @override
  String get researchFxInjuryTime => 'Injury recovery time';

  @override
  String get researchFxHuntCritDmg => 'Hunt crit damage';

  @override
  String get researchFxHuntRegen => 'Hunt HP regen';

  @override
  String get researchFxHuntEvade => 'Hunt evasion';

  @override
  String get researchFxHuntExp => 'EXP gain (idle too)';

  @override
  String get researchFxSkillCooldown => 'Skill cooldown';

  @override
  String get researchFxForgeTime => 'Forge upgrade & transcend time';

  @override
  String get researchFxStarTime => 'Star upgrade time';

  @override
  String get researchFxPolishCost => 'Refine cost';

  @override
  String get researchFxTraitChance => 'New bloodline trait chance';

  @override
  String get researchFxPotionChance =>
      'Growth potion drop rate · daily cap +1 per 10 levels';

  @override
  String get researchFxSalvageMat => 'Salvage & release materials';

  @override
  String get researchFxExchangeGain => 'Exchange yield';

  @override
  String get researchFxGiftGold => 'Gift & daily reward gold, materials';

  @override
  String get researchFxDuelCrit => 'Duel crit chance';

  @override
  String get researchFxDuelGrit => 'Easier tap counter (threshold)';

  @override
  String get researchFxKillHeal => 'Kill heal';

  @override
  String get researchFxPetShare => 'Equipped pet bonus (atk·HP)';

  @override
  String abyssSporesGot(String n) {
    return 'Abyss spores +$n';
  }

  @override
  String get researchTabAbyss => 'Abyss';

  @override
  String get abyssSpores => 'Abyss spores';

  @override
  String get abyssLabInfo =>
      'Abyss spores drop from floor bosses you clear for the first time each week, plus a bonus each time you first reach a 10th floor. Abyss research only works inside the Abyss.';

  @override
  String get abyssLabLocked =>
      'Defeat the Extreme final boss to open the Abyss and research here.';

  @override
  String get abyssLabSlotTitle => 'Abyss research slot';

  @override
  String get abyssLabSlotEmpty => 'Empty — pick a research below';

  @override
  String get abyssLabNoSpores => 'Not enough abyss spores';

  @override
  String get researchFxAbyssShortcut =>
      'Weekly start floor (share of last week\'s best, in 10s)';

  @override
  String get researchFxAbyssFastFloor => 'Kills needed for an Abyss boss';

  @override
  String get researchFxMutationTame => 'Weekly mutation drawbacks';

  @override
  String get researchFxCrystalBonus => 'Abyss crystal gain';

  @override
  String get researchFxSporeBonus => 'Abyss spore gain';

  @override
  String get researchFxAbyssIdleGold => 'Abyss idle gold';

  @override
  String get upgradeRecommend => 'Top pick';

  @override
  String upgradeFxHits(String from, String to) {
    return 'Kill in $from → $to hits';
  }

  @override
  String upgradeFxBoss(String from, String to) {
    return 'Boss ~$from → $to';
  }

  @override
  String upgradeFxBite(String from, String to) {
    return 'Hit taken $from% → $to% HP';
  }

  @override
  String upgradeFxGold(String from, String to) {
    return 'Gold income +$from% → +$to%';
  }

  @override
  String upgradeFxXp(String from, String to) {
    return 'XP +$from% → +$to%';
  }

  @override
  String upgradeFxBugs(String from, String to) {
    return 'Bug finds +$from% → +$to%';
  }

  @override
  String upgradeFxMats(String from, String to) {
    return 'Materials +$from% → +$to%';
  }

  @override
  String upgradeFxSec(String n) {
    return '${n}s';
  }

  @override
  String upgradeFxMin(String n) {
    return '${n}m';
  }

  @override
  String upgradeAwakenNext(String level) {
    return 'Awaken Lv.$level';
  }

  @override
  String upgradeAwakenToast(String name, String n) {
    return 'Awakened! $name +$n bonus levels';
  }

  @override
  String upgradeLuckyToast(String n) {
    return 'Great success! +$n bonus level';
  }

  @override
  String upgradeAwakenInfo(String levels) {
    return 'Awaken: reaching Lv.$levels grants bonus levels.';
  }

  @override
  String bossLostRecommend(String name) {
    return 'Try upgrading: $name';
  }

  @override
  String get upgradeCapBreak => 'Break Limit';

  @override
  String upgradeCapNeed(String have, String need) {
    return 'Not enough Abyss Crystals ($have/$need) — earned every 10 Abyss floors';
  }

  @override
  String upgradeCapOpened(String name, String n) {
    return '$name cap +$n levels!';
  }

  @override
  String abyssCrystalsGot(String n) {
    return 'Abyss Crystals +$n';
  }

  @override
  String abyssMutationTitle(String name) {
    return 'This week in the Abyss: $name';
  }

  @override
  String get abyssImprintTitle => 'Abyss Imprint';

  @override
  String get abyssImprintBody =>
      'Spend crystals from every 10 Abyss floors on permanent stats. Maxed upgrades can also break their limit with crystals.';

  @override
  String abyssCrystalsHave(String n) {
    return '💠$n owned';
  }

  @override
  String abyssImprintLevel(String level, String pct) {
    return 'Lv.$level (+$pct%)';
  }

  @override
  String weekendEventBar(String name, String desc, String left) {
    return '🎉 $name · $desc · $left left';
  }

  @override
  String weekendHours(String n) {
    return '${n}h';
  }

  @override
  String get achievementsTitle => 'Achievements · Titles';

  @override
  String get achievementsBody =>
      'Tap a completed achievement to wear its title. Others see it on your profile.';

  @override
  String get achievementsWearing => 'Wearing';

  @override
  String get sizeRankButton => 'Size ranking';

  @override
  String sizeRankTitle(String name) {
    return '$name size ranking';
  }

  @override
  String get sizeRankEmpty =>
      'No records yet. Catch the biggest one and take first place!';

  @override
  String get sizeRankOffline =>
      'Could not load the ranking. Check your connection.';

  @override
  String sizeRankMine(String rank, String size) {
    return 'You: #$rank · ${size}mm';
  }

  @override
  String get practiceNoReward => 'Practice — no stars, rewards or injuries';

  @override
  String get practiceDuel => 'Practice duel';

  @override
  String get practiceOffline => 'Practice duels need a server connection.';

  @override
  String get practiceCooldown =>
      'Please wait a moment before the next practice duel.';

  @override
  String get practiceFailed => 'Couldn\'t load this player\'s defense team.';

  @override
  String get kotkTitle => 'King of Kings';

  @override
  String get kotkRulesTitle => 'Hard mode rules';

  @override
  String get kotkEntryTitle => 'My entry';

  @override
  String get leaderboardLoadFail =>
      'Could not load the rankings. Please try again in a moment.';

  @override
  String kotkMinNote(String n) {
    return 'Jelly, badge and crown are given only in weeks with $n+ entrants (fewer: materials only).';
  }

  @override
  String get kotkPendingNote =>
      'Results are confirmed Monday 09:00 (KST) — specimens and rewards apply then.';

  @override
  String kotkMinResult(String n) {
    return 'Fewer than $n entered this week, so only materials were given.';
  }

  @override
  String get notifKotkTitle => 'King of Kings closes soon';

  @override
  String get notifKotkBody =>
      'You haven\'t entered this week\'s King of Kings. Entries close tomorrow 09:00 (KST).';

  @override
  String get weeklyTitle => 'Last week';

  @override
  String get weeklySubtitle => 'A new week has begun!';

  @override
  String weeklyLevels(String n) {
    return 'Upgraded $n levels';
  }

  @override
  String weeklyLucky(String n) {
    return '$n lucky upgrades';
  }

  @override
  String weeklyAwaken(String n) {
    return '$n awakenings';
  }

  @override
  String weeklyAbyss(String n) {
    return 'Abyss best: floor $n';
  }

  @override
  String get kotkRewardNone => 'No reward';

  @override
  String get kotkWithdrawn => 'Entry withdrawn';

  @override
  String get kotkSpecimenOpen => 'Open specimen box';

  @override
  String get kotkHallIn => 'You made the Hall of Fame!';

  @override
  String get kotkPetWarn =>
      'This bug is equipped as a pet — if it loses, it is removed from your pets too.';

  @override
  String beginnerHatchTag(String left, String min) {
    return 'Newcomer bonus: $left left · max $min min';
  }

  @override
  String badgeKotk(String round) {
    return 'King of Kings R$round';
  }

  @override
  String kotkRound(String n) {
    return 'Round $n';
  }

  @override
  String get kotkPreparing => 'Coming soon';

  @override
  String kotkPreparingBody(String m1, String d1, String m2, String d2) {
    return 'The first King of Kings opens for entries on $m1/$d1 (Mon) 09:00 (KST), and results come out on $m2/$d2 (Sun) 09:00 (KST).';
  }

  @override
  String get kotkRewardsTitle => 'Rewards';

  @override
  String kotkRewardJelly(String n) {
    return 'Jelly $n';
  }

  @override
  String kotkRewardPotion(String n) {
    return 'Growth potion $n';
  }

  @override
  String kotkRewardFossil(String n) {
    return 'Fossil $n';
  }

  @override
  String kotkRewardElement(String n) {
    return 'Element stone $n';
  }

  @override
  String kotkRewardTemper(String n) {
    return 'Temperament stone $n';
  }

  @override
  String get kotkRewardChamp =>
      'Golden crown on the winning bug · profile badge';

  @override
  String get kotkResultTitle => 'King of Kings result';

  @override
  String get kotkResultNone =>
      'Your bug did not make the top-32 bracket. It is unchanged.';

  @override
  String get kotkResultRetired =>
      'The defeated bug became a specimen and went to the Specimen Case.';

  @override
  String get kotkResultChamp => 'Your winning bug now wears a golden crown!';

  @override
  String get kotkPreparingErr =>
      'Not open yet. You can enter from the first round.';

  @override
  String get kotkChampMark => 'King of Kings';

  @override
  String get kotkRules =>
      'Enter one bug per week. Entries close Sunday 09:00 (KST).\nThe top 32 by power fight a tournament. First to 2 wins moves on.\nEvery bug except the champion becomes a specimen (runner-up too). It can never duel, enter events, be a pet, breed or be fed again.\nBugs that miss the bracket are unchanged. Specimens take no storage slot.\nResults appear Sunday 09:00 (KST). Specimens and rewards are confirmed Monday 09:00.\nThe top 16 enter the Hall of Fame.\nEach specimen adds a little attack and HP while hunting.';

  @override
  String get kotkOpen => 'Entries open · close Sunday 09:00 (KST)';

  @override
  String get kotkClosedNow => 'This week\'s entries are closed';

  @override
  String kotkCount(String n, String max) {
    return '$n entered · top $max by power make the bracket';
  }

  @override
  String kotkMine(String name) {
    return 'Your entry: $name';
  }

  @override
  String get kotkEnter => 'Enter';

  @override
  String get kotkChange => 'Change bug';

  @override
  String get kotkWithdraw => 'Withdraw';

  @override
  String get kotkPickTitle => 'Choose your bug';

  @override
  String get kotkConfirmTitle => 'Enter for real?';

  @override
  String kotkConfirmBody(String name) {
    return 'Entering with: $name\nUnless it wins the whole tournament (runner-up included), it becomes a specimen and can never duel, enter events, be a pet, breed or be fed again. This cannot be undone.\nIf it does not make the top-32 bracket, nothing happens.';
  }

  @override
  String get kotkConfirmGo => 'Enter';

  @override
  String get kotkEntered => 'Entered the King of Kings!';

  @override
  String get kotkFailed => 'Couldn\'t enter. Please try again later.';

  @override
  String get kotkNoAdult => 'You have no adult bug that can enter.';

  @override
  String get kotkRetiredBug => 'Specimens can no longer be used.';

  @override
  String get kotkThisWeek => 'This week\'s results';

  @override
  String get kotkLastWeek => 'Last week\'s results';

  @override
  String get kotkBracket => 'View bracket';

  @override
  String get kotkBye => 'Bye';

  @override
  String kotkMyPlace(String place) {
    return 'Your result: $place';
  }

  @override
  String get kotkPlace1 => 'Champion';

  @override
  String get kotkPlace2 => 'Runner-up';

  @override
  String kotkPlaceN(String n) {
    return 'Top $n';
  }

  @override
  String get kotkFinal => 'Final';

  @override
  String get kotkHall => 'Hall of Fame (top 16)';

  @override
  String get kotkHallEmpty => 'No specimens on display yet.';

  @override
  String get kotkOffline =>
      'Couldn\'t load the King of Kings. Check your connection.';

  @override
  String kotkResultToast(String place) {
    return 'King of Kings result: $place';
  }

  @override
  String get specimenBoxTitle => 'Specimen Case';

  @override
  String get specimenBoxBody =>
      'Bugs that fell in the King of Kings rest here as specimens. They take no storage and can\'t fight, but each one adds a little strength while hunting.';

  @override
  String get specimenBoxEmpty => 'No specimens yet.';

  @override
  String get firstFreeInstant => 'First one free';

  @override
  String get growHowTitle => 'How to get stronger';

  @override
  String growHowBody(String time) {
    return 'This boss is hard to beat right now (about $time). These help a lot:';
  }

  @override
  String get growHowBuff => 'Turn on buffs — big gold & attack boost';

  @override
  String get growHowMail => 'Mailbox — claim gifts & daily rewards';

  @override
  String growHowUpgrade(String stat) {
    return 'Recommended upgrade: $stat';
  }

  @override
  String get growHowFight => 'Fight anyway';

  @override
  String get giftArrivedToast =>
      '🎁 A surprise gift arrived! Claim it in the mailbox within 3 hours';

  @override
  String giftExpiringToast(int min) {
    return '🎁 Your surprise gift expires in $min min — claim it in the mailbox';
  }

  @override
  String get tourUpgrades =>
      'Upgrade your stats with gold here. Buy the \"Top pick\" row first to grow fastest. Hold to buy repeatedly.';

  @override
  String get tourStage =>
      'Your current zone. Defeat 100 monsters to challenge the boss — beat it to open the next zone.';

  @override
  String get tourMission => 'Missions. Tap to claim the reward when complete.';

  @override
  String get tourNext => 'Next';

  @override
  String get tourDone => 'Start';

  @override
  String get tourSkip => 'Skip';

  @override
  String get missionGuideHunt =>
      'Your character hunts on its own. Tap the screen to hunt faster.';

  @override
  String get missionGuideUpgrade =>
      'Buy upgrades here to fill it. Start with the \"Recommended\" row.';

  @override
  String get missionGuideForge =>
      'Tap the anvil to forge gear with 1 fossil. Each forge counts.';

  @override
  String get missionGuideBoss =>
      'Defeat 100 monsters to challenge the boss here.';

  @override
  String upgradeFxSurvive(String from, String to) {
    return 'Survive $from monster hits → $to';
  }

  @override
  String get tabTourEquipScene =>
      'A little catching game — your character chases wild bugs. Tap when the chance comes to catch one.';

  @override
  String get tabTourEquipStats =>
      'Your current stats including gear. They change right away when you swap gear.';

  @override
  String get tabTourEquipGrid =>
      'Gear slots. Tap a slot to see and swap the equipped item.';

  @override
  String get tabTourEquipAnvil =>
      'Tap the anvil to forge an item with 1 fossil. New items stack above — tap to equip or sell.';

  @override
  String get tabTourEquipGrade =>
      'Raise the workshop grade to forge higher-grade gear. Costs gold and time.';

  @override
  String get tabTourEquipFilter =>
      'Filter — during auto forge, keep only the stats/grades you want and auto-sell the rest.';

  @override
  String get tabTourEquipRush =>
      'Rush — spend jelly to forge faster for a while.';

  @override
  String get tabTourEquipAuto =>
      'Auto — forges by itself while you have fossils.';

  @override
  String get tabTourStorageDex =>
      'Collection — every bug type you have caught. Collect types for rewards.';

  @override
  String get tabTourStorageMats =>
      'Your materials — used for upgrades, training and breakthroughs.';

  @override
  String get tabTourStorageCap =>
      'Storage slots. When full, new bugs stop coming in — clean up or expand with jelly.';

  @override
  String get tabTourStoragePets =>
      'Equipped pets. Bugs equipped as pets hunt with you and raise attack and HP.';

  @override
  String get tabTourStorageTools =>
      'Cleanup tools — \"Rarity filter\" turns low bugs into materials on arrival, \"Auto dismantle\" cleans up at once.';

  @override
  String get tabTourStorageGrid =>
      'Your bugs. Tap one to equip it as a pet, feed it (raise rarity), extract it (nutrients and essence) or dismantle it.';

  @override
  String get tabTourStorageBreed =>
      'Breeding — pair an adult male and female of the same species for an egg. It inherits traits.';

  @override
  String get tabTourStorageHatch =>
      'Incubator — eggs go in and hatch automatically. See your new bugs here.';

  @override
  String get tabTourBattleTicket =>
      'Duel tickets — 1 per match. They refill over time, with a few free refills a day.';

  @override
  String get tabTourBattleSquad =>
      'Your 3-bug squad. Put adults here — they fight in order, matches 1·2·3.';

  @override
  String get tabTourBattleStart =>
      'Start — pick an opponent in your league and duel. Wins give stars.';

  @override
  String get tabTourBattleRecovery =>
      'Recovery room — injured bugs rest here (jelly heals instantly).';

  @override
  String get tabTourBattleTraining =>
      'Training — spend training points (earned as bugs grow) on attack, defense, HP and more.';

  @override
  String get tabTourBattleBoard =>
      'League board — resets every Monday. Top 20% move up, bottom 20% move down.';

  @override
  String get tabTourShopTop =>
      'Featured products. Your first purchase of each jelly pack gives double.';

  @override
  String get tabTourShopGacha =>
      'Egg draw — spend jelly on bug eggs. Better grades than the wild, with a pity counter.';

  @override
  String get tabTourShopExchange =>
      'Exchange — trade jelly for gold or materials.';

  @override
  String get tabTourSkillGacha =>
      'Skill draw — get skill shards. One free draw a day.';

  @override
  String get tabTourSkillSweep =>
      'Sweep — instantly get shards from bosses you have beaten. 3 free a day.';

  @override
  String get tabTourSkillGrade =>
      'Grade up — turn 10 spare shards into 1 wild shard of the next grade.';

  @override
  String get tabTourSkillShards =>
      'Your skill shards — used to unlock and level skills.';

  @override
  String get tabTourSkillSlots =>
      'Equip slots — 2 at first, more as you reach new difficulties.';

  @override
  String get tabTourSkillList =>
      'Skill list — tap to unlock, level up and equip. Equipped skills fire automatically while hunting.';

  @override
  String get tabTourFairyCompanion =>
      'Your companion fairy. Its effect applies while hunting.';

  @override
  String get tabTourFairyNest =>
      'Nest — fairy eggs hatch here. When it\'s empty, the next egg goes in by itself.';

  @override
  String get tabTourFairyGacha => 'Fairy egg draw — spend jelly on fairy eggs.';

  @override
  String get tabTourFairyDex =>
      'Fairy collection — types you have collected and rewards.';

  @override
  String get tabTourFairyFeed =>
      'Feed — feed same-type fairies to raise the grade.';

  @override
  String get tabTourFairyRelease =>
      'Dismantle — turn unneeded fairies into fairy dust, used to level fairies.';

  @override
  String get tabTourResearchCurrency =>
      'Research costs. Research samples come from bosses and elites.';

  @override
  String get tabTourResearchSlots =>
      'Research slots. Tap an empty one to see a pick. Finished research applies right away and shows its result.';

  @override
  String get tabTourResearchTabs =>
      'Research branches — hunting, growth, duel, gear, economy. Tap to switch.';

  @override
  String get tabTourResearchTree =>
      'Research list — tap a card to start or level a research. Research is permanent.';

  @override
  String get tabTourResearchAbyss =>
      'Abyss — research that opens after clearing Extreme, paid with abyss spores.';

  @override
  String get bugUpChip => 'Raise';

  @override
  String nutGradeNeed(int need, int have) {
    return 'Essence needed $need · You have $have';
  }

  @override
  String get nutGradeShort =>
      'Not enough essence. Extract bugs of the same species to get more.';

  @override
  String nutRarityNeed(int need, int have) {
    return 'Nutrients to next rarity $need · In the bag $have';
  }

  @override
  String get nutRarityShort =>
      'Not enough nutrients. Extract bugs of the same species to get more.';

  @override
  String nutPutToNext(int n, String name) {
    return 'Add $n nutrients → $name';
  }

  @override
  String nutPutAll(int n) {
    return 'Add all $n nutrients';
  }

  @override
  String nutExtractFill(int n, String name) {
    return 'Extract $n of the same species → $name';
  }

  @override
  String get nutExtractFillHead => 'Bugs to extract';

  @override
  String nutPutDone(int n) {
    return 'Added $n nutrients';
  }

  @override
  String get extractAction => 'Extract';

  @override
  String get extractTitle => 'Extract';

  @override
  String extractBody(String name) {
    return 'This bug disappears and its value goes into the $name bag. You can give it to another bug of the same species later.';
  }

  @override
  String extractGainNut(int n) {
    return 'Nutrients +$n · for raising rarity';
  }

  @override
  String extractGainEss(int n) {
    return 'Essence +$n · for raising grade';
  }

  @override
  String get extractWarnHead =>
      'You\'ve invested in this bug. Extracting it will lose:';

  @override
  String extractDone(int nut, int ess) {
    return 'Extracted · Nutrients +$nut · Essence +$ess';
  }

  @override
  String get extractPinned =>
      'Equipped, hatching, training or locked bugs can\'t be extracted';

  @override
  String get extractEgg => 'Eggs can be extracted after hatching';

  @override
  String get disassembleBody => 'Disassembling removes this bug and gives:';

  @override
  String disassembleGainMat(int n) {
    return '$n materials (chitin, mineral or sap)';
  }

  @override
  String disassembleGainJelly(int n) {
    return 'Jelly +$n';
  }

  @override
  String get disassembleNoEssence =>
      'Disassembling gives no nutrients or essence. Extract instead to raise the same species.';

  @override
  String bagSummary(int nut, int ess) {
    return 'Nutrients $nut · Essence $ess';
  }

  @override
  String extractVariantAgain(String name) {
    return 'Really extract the variant $name?\nVariants can\'t be recovered.';
  }

  @override
  String researchBranchBonus(String cur, int next, String nextPct, int low) {
    return 'Field bonus +$cur% · All at Lv$next → +$nextPct% (lowest now Lv$low)';
  }

  @override
  String researchBranchBonusMax(String cur) {
    return 'Field bonus +$cur% active · Field complete';
  }

  @override
  String get researchBranchBonusDuel =>
      'Duel stats (attack, defense, HP, crit, grit) don\'t get the field bonus';

  @override
  String researchSheetBonus(String pct) {
    return 'Includes field bonus +$pct%';
  }

  @override
  String researchFxTough(String n) {
    return 'Toughness +$n%';
  }

  @override
  String researchFxNow(String fx) {
    return 'In your current zone: $fx';
  }

  @override
  String get researchDoneTitle => 'Research complete!';

  @override
  String researchDoneLevel(String name, int lv) {
    return '$name Lv$lv';
  }

  @override
  String researchBranchStepUp(String branch, int lv, String pct) {
    return 'Every $branch research reached Lv$lv! Field effects +$pct%';
  }

  @override
  String researchThemeBar(String branch, String pct) {
    return '🔥 This week\'s theme: $branch · research time −$pct%';
  }

  @override
  String researchThemeLine(String branch, String pct) {
    return 'Weekly theme ($branch) — research time −$pct%';
  }

  @override
  String researchInspiredLine(String pct) {
    return '✨ Inspiration — this level\'s time −$pct%';
  }

  @override
  String researchInspiredDone(int lv, String pct) {
    return '✨ Inspiration struck! Lv$lv research time −$pct%';
  }

  @override
  String get researchFxOnlineGold => 'Active hunt gold';

  @override
  String get researchFxInheritChance => 'Element & temper inherit';

  @override
  String get researchFxFossilCost => 'Fossil cost';

  @override
  String get researchFxResearchCost => 'Research gold/material cost';

  @override
  String get researchFxDuelLeadAtk => 'First fighter attack';

  @override
  String get researchFxDuelAnchorHp => 'Last fighter HP';

  @override
  String get researchFxTraitDuelCrit => 'Bloodline bug duel crit';

  @override
  String get researchFxIdleMaterial => 'Idle materials';

  @override
  String get researchDoctrineTitle => 'Crossroad Doctrines';

  @override
  String researchDoctrineHint(String hours) {
    return 'Pick one per pair. Your first pick turns on right away; switching turns the current one off and the new one turns on after $hours h.';
  }

  @override
  String researchDoctrineLocked(String name, int level) {
    return 'Unlocks at $name Lv$level';
  }

  @override
  String get researchDoctrineOn => 'On';

  @override
  String researchDoctrineWaiting(String time) {
    return 'On in $time';
  }

  @override
  String get researchDoctrinePick => 'Pick';

  @override
  String get researchDoctrineSwitchTitle => 'Switch doctrine';

  @override
  String researchDoctrineSwitchBody(String name, String hours) {
    return 'Switch to $name? The current doctrine turns off now and $name turns on in $hours h. This pair has no effect meanwhile.';
  }

  @override
  String get researchDoctrineSwitch => 'Switch';

  @override
  String get researchDoctrineInstant => 'Turn on now';

  @override
  String get researchDoctrineFailed =>
      'Couldn\'t change the doctrine. Check your connection and try again.';

  @override
  String get researchResonanceTitle => 'Resonance';

  @override
  String researchResonanceNeeds(String a, String b, int level) {
    return '$a · $b both Lv$level';
  }

  @override
  String get researchKeystoneTitle => 'Keystone';

  @override
  String researchKeystoneNeed(int level, int low) {
    return 'Unlocks when every research in this field is Lv$level+ (lowest now Lv$low)';
  }

  @override
  String get researchKeystoneOpen => 'Unlocked';

  @override
  String get researchKeyAutoUpgradeDesc =>
      'When on, buys the recommended upgrade whenever you have enough gold.';

  @override
  String get researchKeyBulkExtractDesc =>
      'Extract every bug of the same species at once from the extract dialog (skips protected, invested, variant and higher-rarity bugs).';

  @override
  String get researchKeyDuelPresetsDesc =>
      'Save up to 3 duel lineups and load them in one tap.';

  @override
  String get researchKeyAutoStarDesc =>
      'When on, starts star-ups automatically once materials are full and collects them when done.';

  @override
  String get researchKeyAutoDailyDesc =>
      'When on, collects the lunch and dinner rewards (including \'once more\'), the free skill draw and free boss sweeps as soon as they open (while the app is open).';

  @override
  String get researchKeystoneOnLabel => 'On';

  @override
  String get duelPresetTitle => 'Lineup presets';

  @override
  String get duelPresetHint =>
      'Tap to load · long-press to save the current lineup';

  @override
  String duelPresetSaved(int n) {
    return 'Saved to preset $n';
  }

  @override
  String duelPresetLoaded(int n) {
    return 'Loaded preset $n';
  }

  @override
  String get duelPresetEmpty =>
      'Empty preset — long-press to save the current lineup';

  @override
  String extractAllSame(int n) {
    return 'All $n of this species';
  }

  @override
  String get extractAllTitle => 'Bulk extract';

  @override
  String extractAllBody(String name, int n) {
    return 'Extract all $name ($n) at once? Protected, invested, variant and higher-rarity bugs are skipped.';
  }

  @override
  String extractAllDone(int n) {
    return 'Extracted $n bugs';
  }

  @override
  String get researchFxSampleCost => 'Research sample cost';

  @override
  String get whatsNew29Extract =>
      'Extract — extract bugs into that species\' nutrient and essence bags, then raise rarity or grade anytime with \'Raise\' on the bug\'s details';

  @override
  String get whatsNew29Lab =>
      'Lab — branch bonus when a whole branch is leveled evenly · a weekly research theme (−20% time) · occasional inspiration (−50% time)';

  @override
  String get whatsNew29Doctrine =>
      'Crossroad Doctrines — pick one side of 10 pairs (first pair of each field at research Lv5, the rest at Lv10) (switching takes 4 h) · two researches from different branches at Lv20 resonate';

  @override
  String get whatsNew29Keystone =>
      'Keystones — raise every research in a field to Lv15 for auto upgrade, bulk extract, lineup presets, auto star-up or auto daily freebies';

  @override
  String get whatsNew29Today =>
      'Today\'s To-Do — the button under Missions collects lunch/dinner rewards, missions, the free skill draw and boss sweeps in one go';

  @override
  String get whatsNew29Abyss =>
      'Abyss research — can now be finished instantly with jelly · higher levels take longer than before';

  @override
  String get bugUpChipMax => 'MAX';

  @override
  String get rarityUpEgg => 'Rarity can be raised after the egg hatches';

  @override
  String researchDoctrinePickBody(String name, String hours) {
    return 'Turn on $name? If you switch to the other side later, it turns on after $hours h.';
  }

  @override
  String get todayDailyTwice => 'Includes the second claim';

  @override
  String get todayTitle => 'To-Do';

  @override
  String get todaySub =>
      'Everything you collect daily, in one place. Turn buffs on yourself.';

  @override
  String todayOpensAt(String h) {
    return 'Opens at $h:00';
  }

  @override
  String get todayDone => 'Done';

  @override
  String get todayInProgress => 'In progress';

  @override
  String get todaySkillDraw => 'Free skill draw';

  @override
  String get todaySweep => 'Free boss sweep';

  @override
  String get todaySweepNoBoss => 'Opens after you defeat a boss';

  @override
  String todayBuffsOff(String n) {
    return '$n buffs off';
  }

  @override
  String get todayBuffsGo => 'Turn on';

  @override
  String get todayClaimedTitle => 'All collected!';

  @override
  String todayShards(String n) {
    return '$n skill shards';
  }

  @override
  String get todayNothing => 'Nothing to collect right now';

  @override
  String todayAutoGot(String n) {
    return 'Auto-collected $n daily freebies';
  }

  @override
  String offlinePassMissed(String gold) {
    return 'With the Entomologist Pass you\'d have earned +$gold more gold · See pass';
  }

  @override
  String get shopFreeTitle => 'Today\'s free gift';

  @override
  String get shopFreeTomorrow => 'Come back tomorrow';

  @override
  String shopFreeGot(String what) {
    return 'Received: $what';
  }

  @override
  String get firstGiftTitle => 'First purchase gift';

  @override
  String firstGiftBody(String what) {
    return 'Comes with your first purchase of any item: $what';
  }

  @override
  String firstGiftGot(String what) {
    return 'First purchase gift received: $what';
  }

  @override
  String tierBonusTitle(String pct) {
    return 'New difficulty bonus! Jelly packs +$pct%';
  }

  @override
  String tierBonusLeft(String time) {
    return '$time left';
  }

  @override
  String tierBonusLine(String n) {
    return 'New difficulty bonus! +$n jelly';
  }

  @override
  String get todayShopGo => 'Go';

  @override
  String tierBonusNote(String hours, String pct) {
    return 'New difficulty bonus! For the next $hours hours, jelly packs give $pct% more jelly.';
  }

  @override
  String get storeNotYet => 'Not available yet';

  @override
  String fundBuyNow(String n) {
    return 'Buy now and get $n jelly right away!';
  }

  @override
  String fundNext(String have, String next, String n) {
    return '$have bosses collected · at $next: $n jelly';
  }

  @override
  String fundClaim(String n) {
    return 'Claim $n jelly';
  }

  @override
  String fundClaimed(String n) {
    return 'Growth Fund: $n jelly received!';
  }

  @override
  String get fundAllDone => 'All fund rewards claimed';

  @override
  String piggyNow(String n, String cap) {
    return '$n / $cap jelly saved — buy to collect it all';
  }

  @override
  String piggyFull(String n) {
    return '$n jelly — full! Buy now so it can start filling again';
  }

  @override
  String piggyLow(String n, String cap, String min) {
    return '$n / $cap jelly saved · buyable from $min';
  }

  @override
  String seasonTitle(String day, String max) {
    return 'Attendance · $day/$max check-ins';
  }

  @override
  String get seasonCheckIn => 'Check in';

  @override
  String seasonChecked(String day) {
    return 'Check-in #$day reward received!';
  }

  @override
  String seasonBacklog(String days, String n) {
    return 'Buy the Attendance Pass now to instantly get pass rewards for your $days check-ins this round (incl. $n jelly)';
  }

  @override
  String get seasonNotOpen => 'Available once attendance opens';

  @override
  String get jellyShortHaveLabel => 'Jelly you have';

  @override
  String get attendanceTitle => 'Attendance';

  @override
  String attendanceProgress(String day, String max) {
    return '$day / $max check-ins';
  }

  @override
  String get attendanceFreeCol => 'Free';

  @override
  String get attendancePassCol => 'Pass';

  @override
  String attendanceDay(String n) {
    return '#$n';
  }

  @override
  String get attendanceCheckIn => 'Check in';

  @override
  String get attendanceDone => 'Checked in today';

  @override
  String get attendanceShopCan => 'Check in today for your reward';

  @override
  String get attendanceShopDone => 'Checked in today · see you tomorrow';

  @override
  String get fundDetail => 'View reward table';

  @override
  String get fundDetailTitle => 'Growth Fund rewards';

  @override
  String fundDetailNote(String n, String max) {
    return '$n bosses collected so far. Each first-time zone boss kill adds one (counted per difficulty, $max in all).';
  }

  @override
  String fundRowBoss(String n) {
    return '$n bosses';
  }

  @override
  String get fundGot => 'Claimed';

  @override
  String get fundReady => 'Ready';

  @override
  String get fundInstant => 'On purchase';

  @override
  String get kotkBracketHint => 'Drag to move, pinch to zoom';

  @override
  String get kotkBracketWhole => 'Fit all';

  @override
  String get kotkBracketZoom => 'Zoom in';

  @override
  String attendanceRoundNote(String max) {
    return 'Check in once a day · after $max check-ins it starts over. There is no deadline, so missed days are fine. The Attendance Pass applies to the current round.';
  }

  @override
  String get todayClaimedOne => 'Claimed!';

  @override
  String get attendanceRoundDone =>
      'Round complete! Your next check-in starts a new round.';

  @override
  String get attendanceNewRoundTitle => 'Start a new round?';

  @override
  String attendanceNewRoundBody(String n) {
    return 'Once you start a new round, the Attendance Pass rewards from the last round (incl. $n jelly) can no longer be claimed. Buy the Attendance Pass first if you want them.';
  }

  @override
  String get attendanceNewRoundGo => 'Start new round';

  @override
  String attendancePassStrip(String max) {
    return 'Jelly + extras on every check-in · for one round ($max)';
  }

  @override
  String jellyShortBonus(String n) {
    return 'First buy +$n';
  }

  @override
  String jellyShortTier(String n) {
    return 'Entry bonus +$n';
  }

  @override
  String get whatsNew29Attendance =>
      'Attendance — check in once a day for rewards · a round is 28 check-ins with no deadline, so missed days are fine';

  @override
  String get whatsNew29Shop =>
      'Shop — today\'s free gift · first purchase gift · +30% jelly packs for 48 h after reaching a new difficulty · Growth Fund, Jelly Piggy Bank, Attendance Pass';

  @override
  String get whatsNew29Polish =>
      'Quality of life — buy jelly right from the Not enough jelly window · King of Kings bracket drawn as a tree · refreshed icons and window art';

  @override
  String get shopSecToday => 'Today\'s perks';

  @override
  String get shopSecPick => 'Recommended';

  @override
  String get shopSecSpend => 'Spend jelly';

  @override
  String get shopSecJelly => 'Jelly';

  @override
  String get shopSecPass => 'Passes';

  @override
  String get shopSecPack => 'Packs';

  @override
  String get shopSecLook => 'Looks';

  @override
  String get skillFreePickBanner =>
      'First skill free! Pick any Common skill to unlock now';

  @override
  String get skillFreePickGo => 'Unlock free';

  @override
  String skillFreePickTitle(String name) {
    return 'Unlock $name for free';
  }

  @override
  String get skillFreePickBody =>
      'Your first skill can be any Common skill, free. You can only pick once.';

  @override
  String get skillChainPop => 'Combo!';

  @override
  String skillChainFound(String a, String b) {
    return 'New combo found! $a → $b';
  }

  @override
  String skillGoalLeft(String name, String n) {
    return 'Goal skill $name · $n more new boss(es)';
  }

  @override
  String skillGoalReady(String name) {
    return 'Goal skill $name · all shards collected';
  }

  @override
  String get skillGoalHintTab =>
      'Tap a skill and set it as your goal: first boss kills will give its shards';

  @override
  String get skillGoalHint =>
      'Set a goal skill in the Skills tab: first boss kills will give shards of that skill';

  @override
  String get skillGoalSet => 'Set as goal';

  @override
  String get skillGoalClear => 'Clear goal';

  @override
  String get skillGoalBadge => 'Goal';

  @override
  String skillGoalSetDone(String name) {
    return 'First boss kills now give $name shards';
  }

  @override
  String get skillErrGoalGrade =>
      'You can pick this grade as a goal once you reach a higher difficulty';

  @override
  String get skillSetHunt => 'Hunt set';

  @override
  String get skillSetBoss => 'Boss set';

  @override
  String get skillSetBossSame =>
      'Boss fights currently use your hunt set. Change anything here to create a separate boss set.';

  @override
  String get skillSetBossOwn => 'Switches to this set when a boss fight starts';

  @override
  String get skillSetReset => 'Same as hunt';

  @override
  String get skillOrderHint =>
      'Tap a slot to move it forward. Order creates combos.';

  @override
  String get skillChainsButton => 'Combos';

  @override
  String get skillChainsTitle => 'Skill combos';

  @override
  String get skillChainsBody =>
      'After the skill in one slot is used, the skill in the next slot gets one stronger cast. Works with auto-cast too. Combos you trigger are recorded here.';

  @override
  String skillChainPower(String v) {
    return 'Power +$v%';
  }

  @override
  String skillChainDuration(String v) {
    return 'Duration +$v%';
  }

  @override
  String skillChainBlocked(String v, String n) {
    return 'Power +$v% per blocked hit (up to $n)';
  }

  @override
  String skillChainMaterial(String v) {
    return 'Materials ×$v from monsters finished by it';
  }

  @override
  String skillAbyssWeekly(String names, String x) {
    return 'Boosted in the Abyss this week: $names (×$x)';
  }

  @override
  String get skillForkPick => 'Choose a path';

  @override
  String skillForkAt(String lv) {
    return 'Lv.$lv path';
  }

  @override
  String skillForkLocked(String lv) {
    return 'Opens at Lv.$lv';
  }

  @override
  String skillForkWait(String time) {
    return 'Active in $time';
  }

  @override
  String skillForkNote(String h) {
    return 'Your first pick is active right away. Changing it later is free but takes $h hours.';
  }

  @override
  String skillForkConfirm(String type, String h) {
    return 'Switch to $type? This path has no effect for $h hours.';
  }

  @override
  String get skillForkChange => 'Change';

  @override
  String skillModPower(String v) {
    return 'Power +$v%';
  }

  @override
  String skillModBossPower(String v) {
    return 'Power +$v% vs bosses';
  }

  @override
  String skillModHuntPower(String v) {
    return 'Power +$v% vs non-boss monsters';
  }

  @override
  String skillModLonger(String v) {
    return 'Duration +$v%';
  }

  @override
  String skillModShorter(String v) {
    return 'Duration -$v%';
  }

  @override
  String skillModCooldown(String v) {
    return 'Cooldown -$v%';
  }

  @override
  String skillModTiming(String v) {
    return 'Manual use only · timing bonus ×$v';
  }

  @override
  String skillModReflect(String v) {
    return 'Reflected damage ×$v';
  }

  @override
  String skillModRefund(String v) {
    return 'Cooldown refund ×$v';
  }

  @override
  String skillModGuard(String v) {
    return 'Invulnerable for ${v}s after reviving';
  }

  @override
  String skillModPets(String v) {
    return 'Always counts as $v bugs';
  }

  @override
  String get skillModAutoReflect => 'Reflects even on auto-cast';

  @override
  String get skillTimeTitle => 'Timing bonus (when you tap)';

  @override
  String skillTimeBossHp(String v) {
    return 'Boss HP at $v% or less';
  }

  @override
  String get skillTimeElite => 'Against an elite monster';

  @override
  String skillTimeEliteHp(String v) {
    return 'Elite HP at $v% or less';
  }

  @override
  String skillTimeFresh(String v) {
    return 'Within ${v}s of a monster appearing';
  }

  @override
  String skillTimePets(String v) {
    return 'With all $v bugs standing';
  }

  @override
  String skillTimeWindow(String v) {
    return 'Within ${v}s before a bite';
  }

  @override
  String skillTimePower(String v) {
    return 'power ×$v';
  }

  @override
  String skillTimeDuration(String v) {
    return 'duration ×$v';
  }

  @override
  String skillTimeReflect(String v) {
    return 'reflects damage and cuts cooldown by $v%';
  }

  @override
  String get skillElementTitle => 'Element bonus from your first bug';

  @override
  String get skillElementNone => 'Equip a bug to gain a bonus from its element';

  @override
  String skillElementFire(String s) {
    return 'Burning damage for ${s}s';
  }

  @override
  String skillElementWater(String v) {
    return 'Heals $v% of max HP';
  }

  @override
  String skillElementWood(String v) {
    return 'Duration +$v%';
  }

  @override
  String skillElementWoodBurst(String v) {
    return 'Power +$v%';
  }

  @override
  String skillElementMetal(String s, String v) {
    return 'For ${s}s, damage dealt +$v%';
  }

  @override
  String skillElementEarth(String s, String v) {
    return 'For ${s}s, damage taken -$v%';
  }

  @override
  String get skillTintTitle => 'Effect color';

  @override
  String get skillTintLocked =>
      'At max level, spend spare shards to change its color';

  @override
  String skillTintNote(String n) {
    return '$n shards per color · looks only, no change in power';
  }

  @override
  String skillTintConfirm(String name, String n) {
    return 'Get the $name color for $n shards?';
  }

  @override
  String get skillTintDefault => 'Default';

  @override
  String get skillDetailOpen => 'Details';

  @override
  String get guideSkillGoal =>
      'Set a goal skill in its details and every shard from first boss kills goes to that skill. Reaching new difficulties lets you pick higher grades as goals.';

  @override
  String guideSkillFork(String h) {
    return 'At Lv.5 and Lv.10 each skill offers a choice of two paths. Changing is free but takes $h hours to activate.';
  }

  @override
  String guideSkillChain(String n) {
    return 'Slot order matters: $n hidden combos make the skill in the next slot stronger once after the one before it is used. Set up a separate boss set and it switches in automatically for boss fights.';
  }

  @override
  String get guideSkillTiming =>
      'Tap a skill while its button shines for a timing bonus. Your first bug\'s element adds a small bonus to active skills, and two skills are boosted in the Abyss each week.';

  @override
  String get fairyHelper => 'Helper fairy';

  @override
  String get fairyIsHelper => 'Helper';

  @override
  String fairyHelperHint(String p) {
    return 'Adds no stats, but casts its skill at $p% power.';
  }

  @override
  String fairyHelperLocked(String tier) {
    return 'Opens at $tier';
  }

  @override
  String get fairyHelperEmpty => 'Pick a helper';

  @override
  String get fairyHelperSet => 'Make helper';

  @override
  String get fairyHelperUnset => 'Remove helper';

  @override
  String get fairyErrand => 'Errand';

  @override
  String get fairyErrandSend => 'Send on an errand';

  @override
  String get fairyErrandGo => 'Send';

  @override
  String fairyErrandHint(String n) {
    return 'Send $n resting fairies and they return with gifts. They bring more when all of them are good at it.';
  }

  @override
  String get fairyErrandBack => 'They\'re back!';

  @override
  String get fairyErrandClaim => 'Claim';

  @override
  String fairyErrandGot(String items) {
    return 'Received · $items';
  }

  @override
  String fairyErrandPick(String n, String max) {
    return 'Fairies $n/$max';
  }

  @override
  String get fairyErrandAuto => 'Auto-pick';

  @override
  String get fairyErrandGood => 'Good at it';

  @override
  String fairyErrandNeed(String n) {
    return 'Needs $n resting fairies';
  }

  @override
  String fairyErrandReward(String items) {
    return 'Reward · $items';
  }

  @override
  String fairyErrandStone(String n) {
    return 'Random attribute stone ×$n';
  }

  @override
  String fairyErrandAccel(String t, String n) {
    return '$t accelerator ×$n';
  }

  @override
  String fairyErrandDust(String n) {
    return 'Fairy dust ×$n';
  }

  @override
  String get fairyWish => 'Wished fairy';

  @override
  String get fairyWishNone => 'None';

  @override
  String fairyWishHint(String p, String q) {
    return 'From the next egg you place, the fairy you pick hatches $p% of the time ($q% without a pick). The others share the rest evenly.';
  }

  @override
  String get fairyNextEgg => 'Next egg';

  @override
  String get fairyNextAuto => 'Fastest egg first';

  @override
  String get fairyNextOff => 'Place by hand';

  @override
  String get fairyNextNote =>
      'Legendary eggs only go in by themselves if you reserve them.';

  @override
  String get fairyNextClear => 'Clear';

  @override
  String get fairyNextPut => 'Reserve';

  @override
  String get fairyNestAuto => 'Hatch the next egg automatically';

  @override
  String get fairyNewAuto => 'Your first fairy joins you right away!';

  @override
  String get fairyNewNow => 'Current';

  @override
  String fairyBond(String n, String max) {
    return 'Bond $n/$max';
  }

  @override
  String fairyBondNext(String t) {
    return '$t more hunting together to the next step';
  }

  @override
  String get fairyBondFull => 'You are the best of friends';

  @override
  String get fairyBondHint =>
      'It gives no power. It opens new lines and gestures, and at the end you can name your fairy.';

  @override
  String get fairyNameGive => 'Give a name';

  @override
  String fairyNameHint(String n) {
    return 'Up to $n letters · empty = original name';
  }

  @override
  String get fairyCastAuto => 'Cast skills automatically';

  @override
  String get fairyCastAutoHint =>
      'When off, tap the fairy while hunting to cast';

  @override
  String fairyTapBonus(String x, String when) {
    return 'Tap while hunting for ×$x · $when';
  }

  @override
  String fairyWhenSelfHp(String v) {
    return 'Your HP at $v% or less';
  }

  @override
  String get fairyWhenBig => 'Against an elite or boss';

  @override
  String get fairyWhenBoost => 'While tapping has you sped up';

  @override
  String get fairyWhenPets => 'With all your bugs standing';

  @override
  String get fairyErrLocked => 'Not open yet';

  @override
  String get fairyErrErrand =>
      'That fairy is on an errand — wait until it returns';

  @override
  String get fairyErrErrandBusy => 'An errand is already under way';

  @override
  String get fairyErrBadCount => 'Pick the right number of fairies';

  @override
  String get notifFairyNestTitle => 'A fairy has hatched!';

  @override
  String get notifFairyNestBody => 'A new fairy is waiting in the nest.';

  @override
  String get notifFairyErrandTitle => 'Your fairies are back!';

  @override
  String get notifFairyErrandBody => 'Come and collect what they brought.';

  @override
  String guideFairyFun(String x, String n, String tier, String p, String w) {
    return 'Tap your fairy while hunting to cast a ready skill; at the right moment it hits ×$x. Hunting together builds a bond that opens new lines. Send $n resting fairies on errands, and from $tier a helper fairy casts its skill at $p% power. Pick a wished fairy and it hatches $w% of the time.';
  }

  @override
  String researchGoalName(String name) {
    return 'Goal · $name';
  }

  @override
  String researchGoalNext(String n, String name) {
    return '$n levels to go · next: $name';
  }

  @override
  String researchGoalWait(String n) {
    return '$n levels to go · researching';
  }

  @override
  String get researchGoalReached => 'Goal reached! Tap to see it';

  @override
  String get researchGoalSet => 'Set as goal';

  @override
  String get researchGoalClear => 'Clear goal';

  @override
  String get researchSlotPick => 'See a pick';

  @override
  String researchShort(String list) {
    return 'Not enough: $list';
  }

  @override
  String get researchModeTitle => 'Research pace';

  @override
  String get researchModeNormal => 'Normal';

  @override
  String get researchModeRush => 'Rush';

  @override
  String get researchModeCareful => 'Careful';

  @override
  String researchModeHint(String t, String s) {
    return 'Time $t · samples $s';
  }

  @override
  String researchNextLevel(String n) {
    return 'Start Lv$n';
  }

  @override
  String get researchNextRunning => 'Running';

  @override
  String researchDoctrineNew(String branch) {
    return 'A new doctrine is ready — below the $branch list';
  }

  @override
  String get tabTourResearchExtras =>
      'Growing a branch opens more below the list. Doctrines: pick one of two. Resonance: raise two researches together. Keystone: raise the whole branch.';

  @override
  String get guideResearchTitle => 'Research lab';

  @override
  String get guideResearchBody =>
      'Research is permanent. There are five branches — hunting, growth, duel, gear and economy — paid with gold, materials, fossils, research samples and time. Finished research applies right away, and the lab shows you the results when you visit.';

  @override
  String get guideResearchSamples =>
      'Bosses and elites drop research samples. You start with one slot; Extreme and the Abyss each open one more (or buy one early with jelly).';

  @override
  String guideResearchModes(String rt, String rs, String ct, String cs) {
    return 'Choose a pace when you start. Rush: time $rt, samples $rs. Careful: time $ct, samples $cs.';
  }

  @override
  String guideResearchBonus(String theme, String steps) {
    return 'Each week one branch is the theme and takes $theme less time. Whenever every research in a branch reaches Lv$steps, that branch gets stronger (duel stats excluded).';
  }

  @override
  String guideResearchDoctrine(String lv, String hours) {
    return 'A doctrine is a fork: only one of the two is active. The first in each branch opens at Lv$lv. Switching is free but takes $hours hours.';
  }

  @override
  String guideResearchKeystone(String r, String k) {
    return 'Resonance turns on by itself when two researches from different branches both reach Lv$r. A keystone opens when every research in a branch reaches Lv$k and adds a convenience such as auto-upgrade. Set a doctrine or keystone as your goal and the lab tells you what to research next.';
  }

  @override
  String get gradeUpReady => 'Grade ↑';

  @override
  String gradeUpPotionTip(String n) {
    return 'Add $n potions';
  }

  @override
  String get titleGotTitle => 'New title earned!';

  @override
  String titleGotMore(String n) {
    return 'You also earned $n more — see My profile → Achievements.';
  }

  @override
  String get titleWear => 'Wear it';

  @override
  String titleNearest(String name, String n, String goal) {
    return 'Almost there · $name $n/$goal';
  }

  @override
  String wildWishNone(String pct) {
    return 'Pick a wanted bug and it hatches from $pct of wild eggs. Tap a bug to choose.';
  }

  @override
  String wildWishOn(String name, String pct) {
    return 'Wanted · $name ($pct of wild eggs)';
  }

  @override
  String get wildWishSet => 'Set as wanted';

  @override
  String get wildWishClear => 'Stop looking';

  @override
  String get wildWishLater => 'Appears in the wild from Normal';

  @override
  String get breedOrderTitle => 'This week’s breeding order';

  @override
  String breedOrderWant(String element, String temperament, String name) {
    return '$element · $temperament $name';
  }

  @override
  String get breedOrderHint =>
      'Breed one and raise it to an adult for the reward. You keep the bug. If both parents share an element or temper, so does the child.';

  @override
  String get breedOrderClaim => 'Claim';

  @override
  String get breedOrderDone =>
      'Done for this week! A new order arrives Monday 9:00 KST.';

  @override
  String get breedOrderGot => 'Order reward claimed!';

  @override
  String get abyssBlessingTitle => 'Abyss Blessings';

  @override
  String abyssBlessingBody(int n) {
    return 'Pick one card for every $n floors cleared this week. Blessings work only in this week\'s Abyss and can\'t be changed.';
  }

  @override
  String abyssBlessingFloor(int floor) {
    return 'Floor $floor blessing';
  }

  @override
  String abyssBlessingPending(int n) {
    return '$n Abyss blessings to pick';
  }

  @override
  String abyssBlessingOwned(int n) {
    return 'Blessings this week: $n';
  }

  @override
  String specimenBoxBonus(String now, String max, int cap) {
    return 'Specimen memory: hunting attack & HP +$now% (max +$max% · $cap specimens)';
  }

  @override
  String boardFewAbyss(int n, int full) {
    return '$n in the Abyss this week — full rank rewards at $full';
  }

  @override
  String boardFewAbyssNone(int n, int min) {
    return '$n in the Abyss this week — no rank rewards below $min';
  }

  @override
  String get practiceCounted =>
      'Counted toward today\'s duels (no stars or injuries)';

  @override
  String get practiceCountsNow =>
      'Practice duels count toward the duel chest and festival for now. Tap an opponent on the board.';

  @override
  String get battleNeedBugsHow =>
      'Eggs hatch in the incubator and grow into adults that can duel';

  @override
  String get battleGoStorage => 'See my bugs';

  @override
  String get todayGo => 'Go';

  @override
  String get tierBonusOnlyUsed =>
      'Applies to packs whose first-purchase double is used';

  @override
  String get gachaDrawFree => 'Draw 1 · first one free';

  @override
  String get whatsNew31Guild =>
      'Guilds are open — create or join one and grow together';

  @override
  String get whatsNew31Mission =>
      'Guild missions — up to 3 guildmates can help with the hard ones';

  @override
  String get whatsNew31Boss =>
      'Guild boss — take it down together and earn guild coins';

  @override
  String get whatsNew31Shop =>
      'Check-ins, guild shop, guild buffs and guild gifts make you a little stronger every day';

  @override
  String get whatsNew31Chat =>
      'Chat translation — messages in other languages appear in yours';

  @override
  String get whatsNew33Incubator =>
      'If your incubator is idle, it now tells you why and how to fix it';

  @override
  String get whatsNew33Tidy =>
      'Tidy up now covers bugs you already had, freeing up storage';

  @override
  String get whatsNew33Chat =>
      'Chat: you can unblock users, and spamming gets you muted for a while';

  @override
  String get whatsNew32Abyss =>
      'Many more materials in the Abyss — and the deeper you go, the more you get';

  @override
  String get whatsNew32Idle =>
      'Materials gathered while you\'re away now grow with your hunting ground';

  @override
  String get whatsNew32Mission =>
      'Once you\'ve reached Extreme, you can swap upgrade missions for free';

  @override
  String get whatsNew30Hatch =>
      'Auto-hatch — eggs go in and hatch by themselves. Tidy up new bugs all at once';

  @override
  String get whatsNew30Bugs =>
      '10 new species · bug of the week · collection set bonuses · bosses give an egg the first time';

  @override
  String get whatsNew30Boss =>
      'World Boss — fight one giant boss together each week and share the chests';

  @override
  String get whatsNew30Festival =>
      'Collect acorns in the Forest Festival, and open a duel chest with 3 duels a day';

  @override
  String get whatsNew30Skill =>
      'Skills — target skill, timing bonuses, chains, branches and a boss set';

  @override
  String get whatsNew30Fairy =>
      'Fairies — errands, bonds, a helper, and tap-to-use skills';

  @override
  String get whatsNew30Growth =>
      'Upgrade forks, Abyss blessings, research modes and goals · finished research applies by itself';

  @override
  String get whatsNew30Change =>
      'Changes — fewer eggs drop while hunting · gifts and daily rewards give less gold, but zones go faster · duel research is weaker and there are now 3 leagues';

  @override
  String get guildGift => 'Gifts';

  @override
  String get guildGiftTitle => 'Guild gift box';

  @override
  String guildGiftNote(int max, int days) {
    return 'When a guildmate makes a real-money purchase in the shop, everyone gets a box. Claim up to $max a day, within $days days.';
  }

  @override
  String guildGiftFrom(String name) {
    return 'Gift from $name';
  }

  @override
  String get guildGiftAnon => 'Gift from a guildmate';

  @override
  String get guildGiftMine => 'Gift from you';

  @override
  String get guildGiftShowName => 'Show my name';

  @override
  String get guildGiftHideName => 'Hide my name';

  @override
  String get guildGiftEmpty => 'No gifts yet';

  @override
  String get guildGiftClaim => 'Claim all';

  @override
  String get guildGiftNothing => 'Nothing to claim right now';

  @override
  String get guildGiftLimit => 'You\'ve claimed today\'s limit';

  @override
  String guildPassNow(int n) {
    return 'Active Guild Passes: $n';
  }

  @override
  String guildPassReady(String list) {
    return 'Ready to claim: $list';
  }

  @override
  String guildPassLeft(int d) {
    return 'Your Guild Pass: ${d}d left';
  }

  @override
  String guildPassBuy(String price) {
    return 'Get Guild Pass $price';
  }

  @override
  String get guildPassNeedGuild => 'Join a guild first to buy this';
}
