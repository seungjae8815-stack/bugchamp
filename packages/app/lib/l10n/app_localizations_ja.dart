// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => '昆虫チャンプ';

  @override
  String get navHome => 'ホーム';

  @override
  String get navCollect => '採集';

  @override
  String get navStorage => '採集箱';

  @override
  String get navStorageShort => '採集箱';

  @override
  String get navBattle => '戦闘';

  @override
  String get battleTitle => '虫の決闘';

  @override
  String battleTrophies(int n) {
    return '星 $n';
  }

  @override
  String get battleMyTeam => 'マイチーム (3)';

  @override
  String get autoBattleRunning => '自動戦闘中';

  @override
  String get battleStart => '戦闘開始';

  @override
  String get battleNeedBugs => '決闘には成虫が必要です';

  @override
  String get battlePickTitle => '虫を選択（成虫）';

  @override
  String get battleEmptySlot => '空きスロット';

  @override
  String get battleWin => '勝利！';

  @override
  String get battleLose => '敗北…';

  @override
  String get battleDraw => '引き分け';

  @override
  String get battleReward => '報酬';

  @override
  String get battleVs => 'VS';

  @override
  String get battleRestrain => '相克！';

  @override
  String get battleFoe => '相手';

  @override
  String get battleLog => '戦闘ログ';

  @override
  String get battleAgain => 'もう一度挑戦';

  @override
  String get battleTeamEmpty => 'チームに虫を入れてください';

  @override
  String get battleSkip => 'スキップ';

  @override
  String battleHpPct(String v) {
    return '体力 $v%';
  }

  @override
  String get battleAuto => '自動戦闘';

  @override
  String get battleManual => '手動戦闘';

  @override
  String get battleManualDesc => '心理戦・毎手を自分で選択';

  @override
  String get battleYourMove => '手を選んでください';

  @override
  String get battleEnergy => '気力';

  @override
  String get battleClashWin => '機先を制した！';

  @override
  String get battleClashLose => '不意を突かれた';

  @override
  String get battleClashEven => '互角の探り合い';

  @override
  String get injuryTitle => '回復中';

  @override
  String get injuryDesc => '回復するまで決闘に編成できません';

  @override
  String injuryHealJelly(int n) {
    return 'ゼリー$nで即時回復';
  }

  @override
  String get notEnoughJelly => '昆虫ゼリーが足りません';

  @override
  String get scoutBoard => 'スカウトボード';

  @override
  String get scoutRefresh => '更新';

  @override
  String get scoutRefreshFree => '更新 (無料)';

  @override
  String scoutRefreshJelly(int n) {
    return '更新 (ゼリー$n)';
  }

  @override
  String get scoutRefreshDone => '本日の更新は終了';

  @override
  String get scoutEasy => '弱い';

  @override
  String get scoutEven => '互角';

  @override
  String get scoutHard => '強い';

  @override
  String get leagueBronze => 'ブロンズ';

  @override
  String get leagueSilver => 'シルバー';

  @override
  String get leagueGold => 'ゴールド';

  @override
  String get leaguePlatinum => 'プラチナ';

  @override
  String get leagueDiamond => 'ダイヤ';

  @override
  String leagueToNext(int n, String name) {
    return '$nameまで $n🏆';
  }

  @override
  String get leagueMaxRank => '最高ランク';

  @override
  String get leagueClaimReward => '昇格報酬を受け取る';

  @override
  String get leaguePromoTitle => '昇格報酬';

  @override
  String get seasonEndTitle => 'シーズン終了！';

  @override
  String seasonPeak(String name) {
    return '終了時の等級: $name';
  }

  @override
  String seasonTrophyReset(int from, int to) {
    return '星 $from → $to';
  }

  @override
  String seasonEndsIn(String time) {
    return 'シーズン残り $time';
  }

  @override
  String get synergyLabel => '相生';

  @override
  String get synergyHint => '虫を2匹以上配置・前の虫が後ろの虫を強めるとチームが強くなります（順番が大事）';

  @override
  String get teamReorderHint => 'ドラッグで並び替え';

  @override
  String get leagueSeasonTitle => 'リーグ・シーズン';

  @override
  String get modeManual => '投げる';

  @override
  String get modeAuto => 'クイック';

  @override
  String get opponentWild => '野生';

  @override
  String get opponentPick => '相手を選ぶ';

  @override
  String get accountTitle => 'アカウント';

  @override
  String get accountAnonymous => '現在は端末の仮アカウントです';

  @override
  String accountSignedIn(String email) {
    return '$email でログイン中';
  }

  @override
  String get accountSignIn => 'Googleでログイン';

  @override
  String get accountDelete => 'アカウント削除';

  @override
  String get accountDeleteTitle => '本当にアカウントを削除しますか？';

  @override
  String accountDeleteBody(String word) {
    return '虫・通貨・決闘・ペアリングの記録がすべて消え、元に戻せません。\n\n確認のため、下に «$word» と入力してください。';
  }

  @override
  String get accountDeleteWord => '削除';

  @override
  String get accountDeleteConfirm => '完全に削除';

  @override
  String get accountDeleteDone => 'アカウントとデータを削除しました';

  @override
  String get accountDeleteFailed => '削除できませんでした。しばらくしてからもう一度お試しください';

  @override
  String get accountDeleteOffline => 'オンライン接続がないため削除できません';

  @override
  String get accountDeleteWarnPurchase => '購入した商品は返金されず、復元もできなくなります。';

  @override
  String get accountSignOut => 'ログアウト';

  @override
  String get accountSignedOut => 'ログアウトしました';

  @override
  String get accountSignOutTitle => 'ログアウトしますか？';

  @override
  String get accountSignOutBody =>
      '進行状況はアカウントに保存されています。ログアウトするとこの端末では最初から始まり、同じアカウントで再ログインすると進行が戻ります。';

  @override
  String get accountSignOutUploadFailed =>
      'サーバーに保存できなかったためログアウトを中止しました。しばらくしてからもう一度お試しください';

  @override
  String get accountSignInFailed => 'ログインできませんでした';

  @override
  String get accountWhy => 'ログインすると、スマホを変えても進行状況を引き継げます。';

  @override
  String get accountUnavailable => 'このビルドではログインを利用できません';

  @override
  String get accountAnonRisk => 'ログインしないと、機種変更やアプリ削除のときに進行状況を復元できません。';

  @override
  String get loginNudge => 'ゲスト · ログイン';

  @override
  String get accountSyncTitle => 'どちらの進行状況を使いますか？';

  @override
  String get accountSyncBody => 'このアカウントには保存された進行状況があります。どちらを使うか選んでください。';

  @override
  String get accountKeepDevice => 'この端末のデータ';

  @override
  String get accountUseCloud => '保存データを読み込む';

  @override
  String get cloudTitle => 'クラウドバックアップ';

  @override
  String get cloudBackup => 'バックアップ';

  @override
  String get cloudRestore => '復元';

  @override
  String get cloudBackupDone => 'クラウドにバックアップしました';

  @override
  String get cloudRestoreDone => 'バックアップから復元しました';

  @override
  String get cloudRestoreConfirm => '現在の進行状況をバックアップの内容で上書きします。元に戻せません。';

  @override
  String get cloudFailed => '失敗しました。しばらくしてからもう一度お試しください';

  @override
  String get cloudNoBackup => 'まだバックアップがありません';

  @override
  String cloudLastBackup(String when) {
    return '最終バックアップ: $when';
  }

  @override
  String get cloudUnavailable => 'オンライン接続がないためバックアップを利用できません';

  @override
  String get cloudAnonWarning =>
      '現在は端末の仮アカウントのため、アプリを削除するとバックアップも失われます。ログインすると他の端末でも続けられます。';

  @override
  String get tabCraft => 'クラフト';

  @override
  String get tabStore => 'ショップ';

  @override
  String get adNotReady => '現在、広告の準備ができていません。しばらくしてからもう一度お試しください';

  @override
  String get adDismissed => '報酬を受け取るには広告を最後まで見てください';

  @override
  String get adFailed => '広告を読み込めませんでした';

  @override
  String get adLoading => '広告を読み込み中…';

  @override
  String get storeOwned => '所持中';

  @override
  String get storeRestore => '購入を復元';

  @override
  String get storeRestoreDone => '購入履歴を復元しました';

  @override
  String storeBought(String name) {
    return '$name を購入しました！';
  }

  @override
  String get storeFailed => '購入できませんでした';

  @override
  String get storeCanceled => '購入をキャンセルしました';

  @override
  String get storePending =>
      '決済を確認しています。確認できると自動で付与されます。数分待っても届かない場合はショップの「購入を復元」を押してください';

  @override
  String get storeUnavailable => 'この端末では課金を利用できません';

  @override
  String get storeNotRegistered => 'まだ販売準備中の商品です';

  @override
  String get storeDevMode => '開発モード — 実際の決済ではなく、すぐに付与されます';

  @override
  String storePassLeft(int days) {
    return '残り $days 日';
  }

  @override
  String get storePurchased => '購入済み';

  @override
  String get storeStorageFull => '採集箱がいっぱいでおまけの卵を受け取れません。枠を空けてから購入してください。';

  @override
  String get storeWeeklyDone => '今週は購入済み';

  @override
  String get storeWeeklyNext => '来週月曜9時にまた購入できます';

  @override
  String get biomeForest => '森';

  @override
  String get biomeVolcano => '溶岩洞';

  @override
  String get biomeBadlands => '荒野';

  @override
  String get biomeCity => '廃墟都市';

  @override
  String get biomeDeep => '深海';

  @override
  String locationAffinity(String element) {
    return '$element の虫を強化';
  }

  @override
  String get breedingTitle => 'ペアリング';

  @override
  String breedingSlotsLabel(int used, int cap) {
    return '$used/$cap';
  }

  @override
  String get breedingNew => '新しいペアリング';

  @override
  String get breedingPickMother => '母虫を選ぶ（♀ 成虫）';

  @override
  String get breedingPickFather => '父虫を選ぶ（♂・同じ種類）';

  @override
  String get breedingNoFemales => 'ペアリングできる母虫（♀ 成虫）がいません';

  @override
  String get breedingNoMate => '同じ種類の父虫（♂ 成虫）がいません';

  @override
  String get breedingInProgress => '産卵中';

  @override
  String breedCooldownLeft(Object time) {
    return '$time後に可能';
  }

  @override
  String get breedingGotEgg => '卵が生まれました！孵化器に入れて育てましょう';

  @override
  String get leaderboardLocalNote => 'ローカルランキング・オンライン連携準備中';

  @override
  String get leaderboardOnlineNote => 'オンラインランキング・リアルタイム反映';

  @override
  String get backendOnline => 'オンライン';

  @override
  String get backendLocal => 'ローカル';

  @override
  String get backendServer => 'サーバー接続';

  @override
  String settingsBuildLabel(String label) {
    return 'ビルド $label';
  }

  @override
  String get rankKindTrophies => '星';

  @override
  String get leaderboardUnranked => '圏外';

  @override
  String get rankKindLevel => 'レベル';

  @override
  String get rankKindStage => '進行度';

  @override
  String leaderboardMyRank(int n) {
    return '自分の順位 #$n';
  }

  @override
  String get stanceAttack => '攻撃';

  @override
  String get stanceDefend => '防御';

  @override
  String get stanceHeal => '回復';

  @override
  String get elementFire => '火';

  @override
  String get elementWater => '水';

  @override
  String get elementWood => '木';

  @override
  String get elementMetal => '金';

  @override
  String get elementEarth => '土';

  @override
  String get homeTitle => 'トラップ状況';

  @override
  String get homeMaterialsTitle => '素材';

  @override
  String slotLabel(int index) {
    return 'スロット $index';
  }

  @override
  String get slotEmpty => '空き';

  @override
  String get slotInstallCta => 'トラップを設置';

  @override
  String elapsedLabel(String duration) {
    return '経過 $duration / 最大8時間';
  }

  @override
  String get collectButton => '回収';

  @override
  String collectResultSnack(int materialCount, int bugCount) {
    return '素材 $materialCount個、昆虫 $bugCount匹 獲得!';
  }

  @override
  String get collectNothingSnack => 'まだ回収できるものがありません';

  @override
  String get homeYard => 'わたしの採集場';

  @override
  String get collecting => '採集中';

  @override
  String get readyLabel => '回収可能';

  @override
  String get collectAll => 'すべて回収';

  @override
  String get comingSoon => '準備中です';

  @override
  String offlineBanner(int materialCount, int bugCount) {
    return 'おかえり!素材 $materialCount・昆虫 $bugCount 待機中';
  }

  @override
  String chapterTitle(int n) {
    return '第$n章';
  }

  @override
  String chapterRemaining(int count) {
    return '次の章まであと昆虫 $count匹';
  }

  @override
  String get statusForaging => '採集中…';

  @override
  String get statusIdle => 'トラップを設置すると採集を始めます';

  @override
  String get navUpgrade => '強化';

  @override
  String get navShop => 'ショップ';

  @override
  String get navEquip => '装備';

  @override
  String get navSkills => 'スキル';

  @override
  String get navFairy => '妖精';

  @override
  String get navResearch => '研究所';

  @override
  String get navSwitch => '切替';

  @override
  String get upgradeTitle => '能力強化';

  @override
  String get retreat => '撤退!';

  @override
  String offlineReward(String gold, String xp) {
    return 'おかえり!💰$gold・🔷$xp 獲得';
  }

  @override
  String get offlineTitle => 'おかえりなさい！';

  @override
  String offlineBugsBlocked(int count) {
    return '採集箱がいっぱいで\n新しい卵を受け取れませんでした';
  }

  @override
  String get fairyRerollPending => '再抽選の結果を選ぶ';

  @override
  String offlineBugs(int count) {
    return '🥚 虫の卵を$count個採集しました';
  }

  @override
  String offlineElapsed(String time) {
    return '$time の間に貯まった放置報酬です';
  }

  @override
  String get offlineGoldLabel => 'ゴールド';

  @override
  String get offlineColNoBuffGot => 'バフなしで獲得';

  @override
  String get offlineColBuffWould => 'バフがあれば';

  @override
  String get offlineColNoBuffWould => 'バフがなければ';

  @override
  String get offlineColBuffGot => 'バフで獲得';

  @override
  String offlineApprox(String value) {
    return '約$value';
  }

  @override
  String get offlineRowEggs => '虫の卵';

  @override
  String get offlineRowMaterials => '素材';

  @override
  String get offlineRowFairyStone => '属性石';

  @override
  String get offlineRowDuelStone => '決闘石';

  @override
  String get offlineRowPotion => '成長ポーション';

  @override
  String buffWaitTitle(String name) {
    return '$name 発動中…';
  }

  @override
  String get buffWaitHint => '最後まで待つと無料で発動します。\n画面を閉じたりアプリを離れるとキャンセルされます。';

  @override
  String buffWaitJelly(int cost) {
    return 'ゼリー$cost個ですぐ発動';
  }

  @override
  String get offlineRareBuffOnly => 'バフ時のみ';

  @override
  String offlineRareNote(int hours) {
    return '属性石・決闘石・成長ポーションは、放置中「採集の手」バフが有効なときだけ出ます · 1日 = 放置$hours時間';
  }

  @override
  String offlineRareDaily(String count) {
    return '1日 約$count個';
  }

  @override
  String get offlineXpLabel => '経験値';

  @override
  String offlineRareLine(String items) {
    return '✨ 精鋭から $items';
  }

  @override
  String offlineRareFairyStone(int count) {
    return '属性石 $count';
  }

  @override
  String offlineRareDuelStone(int count) {
    return '決闘石 $count';
  }

  @override
  String offlineRarePotion(int count) {
    return '成長ポーション $count';
  }

  @override
  String get offlineBuffBonusTitle => 'バフのおかげで多くもらえました';

  @override
  String get offlineBuffMissedTitle => 'バフが付いていたら、もっともらえました';

  @override
  String get offlineBuffMissedButton => 'バフを発動しに行く';

  @override
  String offlineGainGold(String amount) {
    return 'ゴールド +$amount';
  }

  @override
  String offlineGainXp(String amount) {
    return '経験値 +$amount';
  }

  @override
  String offlineGainMaterials(String count) {
    return '素材 約+$count';
  }

  @override
  String offlineGainBugs(int count) {
    return '虫 約$count匹';
  }

  @override
  String offlineGainBugsRare(int count, int rare) {
    return '虫 約$count匹（レア以上 約$rare）';
  }

  @override
  String offlineGainFairyStones(int count) {
    return '属性石 約+$count';
  }

  @override
  String offlineGainDuelStones(int count) {
    return '決闘石 約+$count';
  }

  @override
  String offlineGainPotions(int count) {
    return '成長ポーション 約+$count';
  }

  @override
  String durationHm(int h, int m) {
    return '$h時間 $m分';
  }

  @override
  String durationH(int h) {
    return '$h時間';
  }

  @override
  String durationM(int m) {
    return '$m分';
  }

  @override
  String durationS(int s) {
    return '$s秒';
  }

  @override
  String get upAttack => '採集力';

  @override
  String get upAttackSpeed => '手さばき';

  @override
  String get upCrit => '急所狙い';

  @override
  String get upCritDamage => '強打';

  @override
  String get upBossDamage => '闘志';

  @override
  String get upMaxHp => '体力';

  @override
  String get upDefense => '打たれ強さ';

  @override
  String get upRegen => '回復力';

  @override
  String get upReward => '商才';

  @override
  String get upXp => '採集知識';

  @override
  String get upBugFind => '虫の勘';

  @override
  String get upMaterialFind => '丁寧な採取';

  @override
  String get upEvade => '回避';

  @override
  String get upBoost => '集中力';

  @override
  String get upBugBuff => '図鑑の達人';

  @override
  String get statAttack => '攻撃力';

  @override
  String get statAttackSpeed => '攻撃速度';

  @override
  String get statReward => 'ゴールド倍率';

  @override
  String get notEnoughGold => 'ゴールドが足りません';

  @override
  String get curGold => 'ゴールド';

  @override
  String get rewardGained => '獲得報酬';

  @override
  String get bossLabel => 'ボス';

  @override
  String zoneLabel(int n) {
    return '狩場 $n';
  }

  @override
  String get zoneFinalLabel => '最終狩場';

  @override
  String get bossChallenge => 'ボスに挑戦';

  @override
  String bossChallengeLocked(int n) {
    return '挑戦まであと$n体';
  }

  @override
  String get bossChallengeFailed => 'ボスに押し返されました。強くなって再挑戦しましょう';

  @override
  String bossAutoCountdown(int n) {
    return '$n秒後に自動挑戦';
  }

  @override
  String get bossIntroTitle => 'ボスが現れた！';

  @override
  String get bossIntroBody => '倒すと次の狩場へ進めます。';

  @override
  String get bossIntroAuto =>
      '自動挑戦をオンにしておきますか？ゲージがたまると少しあとで自動でボスに挑戦します。設定でいつでも変更できます。';

  @override
  String get bossIntroOk => 'わかりました';

  @override
  String get settingsGameplay => 'ゲーム';

  @override
  String get settingsAutoBoss => 'ボス自動挑戦';

  @override
  String get bossFlee => '逃げる';

  @override
  String get bossFleeTitle => '逃げますか？';

  @override
  String get bossFleeDesc => '狩場ゲージが空になります。\n倒れたときと同じです。';

  @override
  String get bossFled => '逃げました · ゲージが空に';

  @override
  String bossChallengeFailedHp(int pct) {
    return 'ボスに押し返されました · ボス体力 残り$pct%';
  }

  @override
  String bossAutoPaused(int pct) {
    return 'ボスはまだ強いです — ボス体力 残り$pct%。強くなってから押してください';
  }

  @override
  String get bossAutoPausedShort => '自動停止中';

  @override
  String get bossIntroKeepOn => 'オンのまま';

  @override
  String get bossIntroTurnOff => 'オフにする';

  @override
  String get whatsNewTitle => 'アップデート内容';

  @override
  String whatsNewSubtitle(String version) {
    return 'v$version の変更点';
  }

  @override
  String get whatsNewOk => 'OK';

  @override
  String get whatsNewAvatar =>
      'プロフィール画像 — ホーム左上の肖像 → カードの画像をタップして21種から選べます(チャット・ランキング・決闘・大会に表示)';

  @override
  String get whatsNewDuelPower => '決闘の戦闘力がすべての能力値を反映した実戦戦闘力になりました';

  @override
  String get whatsNewPolish => '装備の磨き — オプションの種類を選び、以前の値と新しい値のどちらを残すか選べます';

  @override
  String get whatsNewStar => '星強化 — 同じ部位の装備を素材に星を上げるとオプション効果が上がります(最大5つ星)';

  @override
  String get whatsNewTranscend => '工房超越 — 工房の最大等級で超越するとオプション最大値が上がります';

  @override
  String get whatsNewHuntDefense => '狩りの体力・防御・回復の強化がはっきり効きます(狩場のモンスター数値を変更)';

  @override
  String get whatsNewMissionSwap =>
      'ミッション目標に上限 · 報酬は今の狩場10分分 · ゼリー5個で別のミッションに変更できます';

  @override
  String get whatsNewTrainEqual => '訓練ポイントはすべての虫が同じ基準(最大102)になりました';

  @override
  String get whatsNewSkillUnlock => '万能のかけらでスキル解放 · 蛹の防壁がレベルごとに長くなります';

  @override
  String zoneKillsLabel(int n, int m) {
    return '討伐 $n/$m';
  }

  @override
  String get tapBoostHint => 'タップでブースト!';

  @override
  String levelBadge(int n) {
    return 'Lv $n';
  }

  @override
  String get collectTitle => '採集フィールド';

  @override
  String get collectPickTrap => 'トラップ選択';

  @override
  String get collectPickSlot => 'スロット選択';

  @override
  String collectInstalledSnack(String trap, String field) {
    return '$fieldに$trapを設置しました';
  }

  @override
  String get locked => 'ロック';

  @override
  String get install => '設置';

  @override
  String get storageTitle => '採集箱';

  @override
  String get storageEmpty => 'まだ昆虫がいません。\n採集で集めましょう!';

  @override
  String storageCount(int count) {
    return '$count匹';
  }

  @override
  String storageCapacityCount(int used, int cap) {
    return '$used/$cap';
  }

  @override
  String storageCapacityLabel(int used, int cap) {
    return '採集箱 $used / $cap枠';
  }

  @override
  String get storageFullBanner => '採集箱が満杯です\n虫が入りません';

  @override
  String get storageFullSnack => '採集箱がいっぱいです。分解するか拡張してください。';

  @override
  String storageExpand(int n, int jelly) {
    return '+$n枠・ゼリー$jelly';
  }

  @override
  String get dexTitle => '昆虫図鑑';

  @override
  String get dexDiscovered => '発見';

  @override
  String get dexConquered => '制覇';

  @override
  String get dexVariant => '色違い';

  @override
  String get dexComplete => 'この種はコンプリート';

  @override
  String get dexCompleteShort => 'コンプ';

  @override
  String get dexConqueredYes => '完了';

  @override
  String get dexConqueredNo => 'まだ';

  @override
  String dexConquerNeed(int need, int now) {
    return 'Lv$need必要 (現在$now)';
  }

  @override
  String get dexMaxSize => '最大サイズ';

  @override
  String dexMaxSizeFemale(String mm) {
    return 'メス最大 ${mm}mm';
  }

  @override
  String get dexMaxPotential => '最高ポテンシャル';

  @override
  String get dexNotFound => 'まだ出会っていない虫です。採集で探してみましょう！';

  @override
  String dexClaim(Object n) {
    return '図鑑報酬 $n件を受け取る';
  }

  @override
  String dexClaimedSnack(Object gold, Object jelly) {
    return '図鑑報酬獲得！ゴールド$gold・ゼリー$jelly';
  }

  @override
  String get dexTabBugs => '昆虫';

  @override
  String get dexTabBosses => 'ボス';

  @override
  String get dexBosses => 'ボス収集';

  @override
  String get dexBossNotFound => 'まだ倒していないボスです。この難易度の狩場でボスを倒すと記録されます。';

  @override
  String get dexBossHint => '難易度ごとに別々に集めます。下の難易度に戻って倒しても記録されます。';

  @override
  String dexClaimedFossil(Object fossil) {
    return '化石$fossil個も獲得';
  }

  @override
  String dexBonusSummary(String atk, String hp, String gold) {
    return '図鑑ボーナス — 攻撃 +$atk% · 体力 +$hp% · ゴールド +$gold%';
  }

  @override
  String get speciesPassiveTitle => '種族固有能力';

  @override
  String get speciesPassiveHint =>
      'この虫をペットとして装備すると付きます。同じ種類のパッシブを複数装備すると重なります。';

  @override
  String get storageFilterLabel => '受け取る等級';

  @override
  String get storageFilterAll => 'すべて';

  @override
  String storageFilterSnack(Object grade) {
    return '$grade 未満は自動で逃がして素材に変えます';
  }

  @override
  String get autoSynthTitle => '自動合成';

  @override
  String autoSynthHint(Object n) {
    return '同じ種が $n 匹たまると自動で合成してポテンシャルを上げます。装備中・孵化中の虫は使いません。';
  }

  @override
  String get autoSynthNone => '合成できる虫がありません';

  @override
  String autoSynthPreview(Object count, Object used) {
    return '$count体が合成されます（$used匹使用）';
  }

  @override
  String autoSynthDone(Object count, Object used) {
    return '$count 回合成しました（$used 匹使用）';
  }

  @override
  String get autoSynthRun => '自動合成';

  @override
  String get eventIntroTitle => '王虫選抜大会とは？';

  @override
  String get eventIntroStart => 'はじめる';

  @override
  String get eventHelp => '大会の説明を見る';

  @override
  String eventCardTitle(Object n) {
    return '$nウェーブ突破！\n1つ選んでください';
  }

  @override
  String get eventCardHint => '選んだ強化はこの挑戦が終わるまで残ります';

  @override
  String get cardHeal_s => '応急処置';

  @override
  String get cardHeal_sDesc => '体力を30%回復します';

  @override
  String get cardHeal_l => '完全回復';

  @override
  String get cardHeal_lDesc => '体力を70%回復します';

  @override
  String get cardAtk_s => '鋭い顎';

  @override
  String get cardAtk_sDesc => '攻撃力 +12%';

  @override
  String get cardAtk_l => '猛攻';

  @override
  String get cardAtk_lDesc => '攻撃力 +28%';

  @override
  String get cardDef_s => '硬い外皮';

  @override
  String get cardDef_sDesc => '防御力 +18%';

  @override
  String get cardHp_s => '強靭な体格';

  @override
  String get cardHp_sDesc => '最大体力 +15%';

  @override
  String get cardRevive => '命の露';

  @override
  String get cardReviveDesc => '体力が尽きても一度だけ、体力50%で起き上がり同じウェーブに再挑戦';

  @override
  String get cardSkip => '迂回路';

  @override
  String get cardSkipDesc => '次のウェーブを戦わずに通過します';

  @override
  String eventFlyerPeriod(String start, String end) {
    return '$start ~ $end';
  }

  @override
  String get eventPeriodLabel => '大会期間';

  @override
  String get eventFlyerHeadline => '最も遠くまで進む虫使いを探しています';

  @override
  String get eventFlyerPrize => '1位には本物の昆虫をお届けします';

  @override
  String get eventFlyerPrizeNote => '韓国国内配送・販売店から直接発送';

  @override
  String get eventFlyerHow => '参加方法';

  @override
  String get eventFlyerHow1 => '一番育てた成虫1匹を選んで出場';

  @override
  String get eventFlyerHow2 => 'ウェーブ突破ごとに強化カードを1枚選択';

  @override
  String get eventFlyerHow3 => 'より遠くまで進んだ人が上位';

  @override
  String get eventFlyerRules => '必ずご確認ください';

  @override
  String get eventFlyerRule1 =>
      '**育てたまま**戦います — ポテンシャル・修練・突破・訓練ポイントがすべて反映(決闘と同じ能力値)';

  @override
  String get eventFlyerRule2 => '敵の五行はウェーブごとに変わります — 自分が苦手な色のウェーブが山場です';

  @override
  String get eventFlyerRule3 => '出場すると虫がケガをして回復室で休みます — ゼリーですぐ回復できます';

  @override
  String eventFlyerRule4(int daily, int jelly, int extra) {
    return '参加券は毎朝$daily枚補充され、ゼリー$jelly個で1日$extra枚まで追加チャージできます';
  }

  @override
  String get eventFlyerLogin => '順位に載るにはログインが必要です（ゲストは参加のみ可能）';

  @override
  String get eventTitle => '王虫選抜大会';

  @override
  String eventBanner(Object n) {
    return '王虫選抜大会 開催中・参加券$n枚';
  }

  @override
  String get eventClosed => '現在開催中の大会はありません';

  @override
  String get battleNeedServer => '決闘にはオンライン接続が必要です';

  @override
  String get eventQuitFailed => 'やめられませんでした — 接続を確認してもう一度押してください';

  @override
  String get eventBugUnavailable => 'その昆虫では挑戦できません — 別の昆虫を選んでください';

  @override
  String get injuryHealConfirmTitle => '即時回復';

  @override
  String injuryHealConfirm(int n) {
    return 'ゼリー$n個を使って今すぐ回復しますか？';
  }

  @override
  String get trainingInstantTitle => '訓練を即時完了';

  @override
  String get squadTrainingBadge => '訓練中';

  @override
  String get eventNeedServer => '大会にはオンライン接続が必要です';

  @override
  String eventTickets(int n, int max) {
    return '参加券 $n/$max';
  }

  @override
  String get eventBestRecord => '自己ベスト';

  @override
  String get eventNoRecord => 'まだ挑戦していません';

  @override
  String eventWaveRecord(String n) {
    return '$nウェーブ';
  }

  @override
  String eventScore(Object n) {
    return '$n点';
  }

  @override
  String eventMyRank(Object n) {
    return '自分の順位 #$n';
  }

  @override
  String get eventPickTeam => '出場する虫を1匹選んでください';

  @override
  String get eventPickOrder => '敵と1匹ずつ連続で戦います · 毎試合投げゲージ · 体力が命です';

  @override
  String get eventNormalizeTitle => '育てた分だけ強い';

  @override
  String eventNormalizeBody(int pct) {
    return '決闘と同じ能力値で戦います — ポテンシャル・修練・突破・訓練ポイント・特性がすべて反映されます。場外・ひっくり返しで負けると体力が$pct%減って同じウェーブに再挑戦。体力が尽きたら終了です。';
  }

  @override
  String eventFatigueLeft(Object time) {
    return '$time後に出場可能';
  }

  @override
  String eventRestHours(Object h) {
    return '⏳$h時間';
  }

  @override
  String eventRestMinutes(Object m) {
    return '⏳$m分';
  }

  @override
  String get eventChallenge => '挑戦（参加券1枚）';

  @override
  String get eventNoTicket => '参加券がありません';

  @override
  String get eventAdTicket => '無料参加券を受け取る';

  @override
  String get eventJellyTicket => '参加券を購入';

  @override
  String get eventNoJelly => 'ゼリーが足りません';

  @override
  String get eventAdLimit => '本日の無料報酬は受け取り済みです';

  @override
  String get eventTicketFull => '参加券が満杯です';

  @override
  String eventResultTitle(Object n) {
    return '$nウェーブ到達！';
  }

  @override
  String get eventLeadStrong => '有利';

  @override
  String get eventLeadWeak => '不利';

  @override
  String eventTicketBought(int n) {
    return '参加券を$n枚チャージしました';
  }

  @override
  String eventTicketDaily(int used, int max) {
    return '本日 $used/$max';
  }

  @override
  String get eventStopWipe => 'チームが全滅したのでここで終了です。';

  @override
  String get eventStopJudge => '20ラウンドが過ぎ、残りHPの判定で及ばずでした。虫が残っていてもここで終了します。';

  @override
  String get eventStopMax => '最後のウェーブまですべてクリアしました！';

  @override
  String get eventNewBest => '自己ベスト更新！';

  @override
  String eventKeptBest(Object n) {
    return '自己ベストは$nウェーブです';
  }

  @override
  String eventWaveCleared(Object n) {
    return '$nウェーブ突破！';
  }

  @override
  String get eventFastForward => '早送り';

  @override
  String get eventNextWave => '次の敵の属性';

  @override
  String get eventLead => '先鋒';

  @override
  String get eventSetLead => '先鋒に';

  @override
  String get eventLeadHint => '虫をタップして次の先鋒を決めます';

  @override
  String get eventRanking => '順位';

  @override
  String get eventRankEmpty => 'まだ順位がありません';

  @override
  String get eventAnonWarn => 'ゲストアカウントは順位に載りません。ログインすると参加できます。';

  @override
  String get eventKoreaOnly => '実物賞品は韓国国内のみ配送されます。順位とゲーム内報酬は誰でも参加できます。';

  @override
  String get eventRules => '大会ルール';

  @override
  String get storageFilterButton => 'フィルター';

  @override
  String get storageFilterTitle => '受け取る等級を選ぶ';

  @override
  String get autoReleaseTitle => '自動分解';

  @override
  String get autoReleaseHint =>
      '条件に合う虫をまとめて分解し、素材に変えます。装着中・孵化中・育てた虫（修練・突破・強化）は対象外です。';

  @override
  String get autoReleaseNone => '条件に合う虫がいません';

  @override
  String autoReleaseDone(Object count, Object mats) {
    return '$count匹を分解して素材$mats個を獲得しました';
  }

  @override
  String autoReleaseDoneCount(int count) {
    return '$count匹を分解しました';
  }

  @override
  String autoReleasePreview(Object count, Object mats) {
    return '$count匹を分解して素材$mats個を獲得します';
  }

  @override
  String get autoReleaseRun => '分解する';

  @override
  String get autoFilterGrades => '対象の等級';

  @override
  String autoFilterPotential(Object n) {
    return 'ポテンシャル$n★以下のみ';
  }

  @override
  String get autoFilterEmpty => '等級を1つ以上選んでください';

  @override
  String get autoPreviewTitle => '今回いなくなる虫';

  @override
  String autoPreviewMore(Object n) {
    return 'ほか$n匹';
  }

  @override
  String autoPreviewLine(String name, int count) {
    return '$name $count匹';
  }

  @override
  String get storageExpandMaxed => '拡張上限';

  @override
  String get storageExpandedSnack => '採集箱が広がりました！';

  @override
  String bugSize(String mm) {
    return '${mm}mm';
  }

  @override
  String bugPotential(int stars) {
    return '$stars★';
  }

  @override
  String get gradeCommon => '一般';

  @override
  String get gradeUncommon => '上級';

  @override
  String get gradeRare => 'レア';

  @override
  String get gradeEpic => '英雄';

  @override
  String get gradeLegendary => '伝説';

  @override
  String get specialtyStrike => '打撃';

  @override
  String get specialtyGrip => 'はさみ';

  @override
  String get specialtyToss => '投げ';

  @override
  String get temperamentAggressive => '好戦的';

  @override
  String get temperamentCautious => '慎重';

  @override
  String get temperamentCunning => '狡猾';

  @override
  String get temperamentSteadfast => '実直';

  @override
  String get temperamentFickle => '気まぐれ';

  @override
  String get traitFierce => '猛烈';

  @override
  String get traitSturdy => '強靭';

  @override
  String get traitVital => '強健';

  @override
  String get traitNoble => '高貴';

  @override
  String get traitTitle => '血統特性';

  @override
  String get traitHint => 'ペアリングで生まれた虫だけが持てます。両親が同じ特性なら必ず受け継ぎます。';

  @override
  String get breedInheritTitle => '受け継ぐもの';

  @override
  String get breedInheritHint => '両親の五行・気質・血統特性を受け継ぎます。同じ値の親同士を組ませると確実になります。';

  @override
  String get sexMale => 'オス';

  @override
  String get sexFemale => 'メス';

  @override
  String get materialChitin => 'キチン片';

  @override
  String get materialMineral => 'ミネラル';

  @override
  String get materialSap => '樹液結晶';

  @override
  String get materialJelly => '昆虫ゼリー';

  @override
  String get combatPowerLabel => '戦闘力';

  @override
  String get chatTitle => '全体チャット';

  @override
  String get chatPlaceholder => '全体チャット — タップで開く';

  @override
  String get characterTitle => 'マイキャラクター';

  @override
  String get statCombatPower => '戦闘力';

  @override
  String get statCrit => '会心';

  @override
  String get statMaxHp => '最大体力';

  @override
  String get statDefense => '防御';

  @override
  String get rankingTitle => 'ランキング';

  @override
  String get roadmapTitle => 'ロードマップ';

  @override
  String roadmapStageRange(int start, int end) {
    return 'STAGE $start–$end';
  }

  @override
  String roadmapProgress(int cur, int total) {
    return '$cur / $total';
  }

  @override
  String get roadmapCleared => 'クリア';

  @override
  String get roadmapCurrent => '進行中';

  @override
  String get roadmapLocked => 'ロック中';

  @override
  String get roadmapFinalBoss => '最終ボス';

  @override
  String get roadmapEnter => '続きから';

  @override
  String get roadmapReplay => '再挑戦';

  @override
  String get chapterClearTitle => '狩場クリア！🎉';

  @override
  String chapterClearZoneMsg(int zone, String boss) {
    return '狩場$zoneのボス $boss を撃破！次の狩場が開きました';
  }

  @override
  String chapterClearMsg(String difficulty, String boss) {
    return '$difficulty 制覇！最終ボス $boss を撃破！';
  }

  @override
  String get chapterClearReward => 'クリア報酬';

  @override
  String get mailTitle => 'メールボックス';

  @override
  String get mailEmpty => '新しいメールはありません';

  @override
  String get mailDailyTitle => 'デイリー報酬（1日2回）';

  @override
  String get dailyLunch => 'ランチ報酬';

  @override
  String get dailyDinner => 'ディナー報酬';

  @override
  String get dailyClaim => '受け取る';

  @override
  String get dailyClaimedToday => '本日受取済み';

  @override
  String get dailyClaimMore => 'もう一度受け取る';

  @override
  String get dailyMoreBody => '同じ報酬をもう一度受け取れます。';

  @override
  String dailyLockedUntil(int hour) {
    return '$hour時から';
  }

  @override
  String get dailyRewardSnack => 'デイリー報酬を受け取りました！';

  @override
  String get giftSectionTitle => 'サプライズギフト（3時間以内に受取）';

  @override
  String get giftClaim => '受け取る';

  @override
  String get giftClaimAd => '2倍受け取る';

  @override
  String giftExpiresIn(String time) {
    return '$time 後に期限切れ';
  }

  @override
  String get giftClaimedSnack => 'ギフトを受け取りました！';

  @override
  String get giftDoubledSnack => '報酬2倍獲得！';

  @override
  String giftDoubledMult(String n) {
    return '報酬 x$n 獲得!';
  }

  @override
  String get giftAdMoreTitle => '本日の無料2倍！';

  @override
  String get giftAdMoreBody => 'このギフトを2倍で受け取れます。';

  @override
  String get giftAdMoreYes => '2倍で受け取る';

  @override
  String get giftAdMoreLater => 'そのまま受け取る';

  @override
  String get notifLunchTitle => 'ランチ報酬が届きました 🍱';

  @override
  String get notifDinnerTitle => 'ディナー報酬が届きました 🌙';

  @override
  String get notifRewardBody => '今すぐログインして受け取りましょう！';

  @override
  String get notifOfflineTitle => '放置報酬がいっぱいです 🐛';

  @override
  String notifOfflineBody(String hours) {
    return '$hours時間分が貯まりました。ログインして受け取りましょう！';
  }

  @override
  String get giftNone => 'まだ届いたギフトはありません。プレイしていると届きます！';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSound => 'サウンド';

  @override
  String get settingsBgm => 'BGM';

  @override
  String get settingsSfx => '効果音';

  @override
  String get settingsHaptic => '振動';

  @override
  String get chatNewBadge => 'NEW';

  @override
  String get avatarPickTitle => 'プロフィール画像';

  @override
  String get avatarPickHint => 'チャット・ランキング・決闘・王虫選抜大会に表示されます';

  @override
  String get avatarChanged => 'プロフィール画像を変更しました';

  @override
  String get settingsNickname => 'ニックネーム';

  @override
  String get settingsNicknameHint => '名前を入力してください';

  @override
  String get actionSave => '保存';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionNext => '次へ';

  @override
  String get actionClose => '閉じる';

  @override
  String get exitTitle => 'ゲーム終了';

  @override
  String get exitConfirm => 'ゲームを終了しますか？';

  @override
  String get exitAction => '終了';

  @override
  String get settingsReset => 'ゲームデータ初期化';

  @override
  String get settingsResetConfirm => 'すべての進行状況（虫・通貨・強化・狩り場）が削除されます。本当に初期化しますか？';

  @override
  String get settingsResetDone => '初期化しました';

  @override
  String get questHunt => 'モンスター狩り';

  @override
  String get buffTitle => 'バフ';

  @override
  String get buffSheetTitle => 'バフを発動';

  @override
  String get buffSheetOfflineNote => 'アプリを閉じている間（放置報酬）にも適用されます';

  @override
  String get buffWatchAd => '無料で発動';

  @override
  String buffMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String buffActivatedSnack(String buff, int minutes) {
    return '$buff 発動！（$minutes分）';
  }

  @override
  String get buffGoldRush => 'ゴールドラッシュ';

  @override
  String get buffGoldRushDesc => 'ゴールド獲得 ×2';

  @override
  String get buffXpBoost => '成長加速';

  @override
  String get buffXpBoostDesc => '経験値 ×2';

  @override
  String get buffFrenzy => '狂乱';

  @override
  String get buffFrenzyDesc => '攻撃力・攻撃速度アップ';

  @override
  String get buffGatherer => '採集の手';

  @override
  String get buffGathererDesc => '素材獲得 ×2・属性石・決闘石・成長ポーション確率 ×2';

  @override
  String get buffLuckyWind => '幸運の風';

  @override
  String get buffLuckyWindDesc => '虫の発見率 ×2';

  @override
  String get enhanceTitle => '部位強化';

  @override
  String get partHornJaw => '角・大顎';

  @override
  String get partCuticle => '表皮';

  @override
  String get partWing => '翅';

  @override
  String get partBuild => '体格';

  @override
  String get enhanceAction => '強化';

  @override
  String get enhanceMaxed => '最大';

  @override
  String enhanceCap(int cur, int max) {
    return '強化 $cur/$max';
  }

  @override
  String enhancePerLevel(String pct) {
    return '+$pct%/Lv';
  }

  @override
  String get equipTitle => '装備中のペット';

  @override
  String get equipEmpty => '空きスロット';

  @override
  String get equipAction => '装備';

  @override
  String get unequipAction => '解除';

  @override
  String get equipFull => '装備スロットがいっぱいです';

  @override
  String get equippedBadge => '装備中';

  @override
  String petBonus(String atk, String hp) {
    return '攻撃 +$atk% · 体力 +$hp%';
  }

  @override
  String get stageEgg => '卵';

  @override
  String get stageLarva => '幼虫';

  @override
  String get stagePupa => 'さなぎ';

  @override
  String get stageNymph => '若虫';

  @override
  String get stageMolting => '脱皮中';

  @override
  String get stageAdult => '成虫';

  @override
  String bugDuelPower(String power) {
    return '決闘戦闘力 $power';
  }

  @override
  String get evolveTitle => '進化';

  @override
  String evolveNext(String time, String next) {
    return '$nextまで $time';
  }

  @override
  String get evolveReady => '進化準備完了';

  @override
  String get evolveMaxed => '最終進化（成虫）';

  @override
  String get accelerateAction => '促進';

  @override
  String get synthTitle => '合成（★強化）';

  @override
  String get synthConfirm => '以下の虫が消えます';

  @override
  String get synthConfirmTitle => '合成の確認';

  @override
  String get synthDo => '合成';

  @override
  String synthDesc(int have, int need) {
    return '同じ種 $have/$need匹・ポテンシャル +1';
  }

  @override
  String get synthMaxed => '最大ポテンシャル';

  @override
  String get synthSnack => '合成完了！ポテンシャル +1';

  @override
  String get petEffectTitle => '装備効果';

  @override
  String petAtkBonus(String v) {
    return 'ペット攻撃力 +$v%';
  }

  @override
  String petHpBonus(String v) {
    return 'ペット体力 +$v%';
  }

  @override
  String get trainTitle => '修練';

  @override
  String get trainLevel => '修練レベル';

  @override
  String get trainAction => '修練';

  @override
  String get trainMaxed => '最大レベル';

  @override
  String get trainFailed => '今は修練できません — レベル上限・突破中か確認してください';

  @override
  String get trainSnack => '修練完了！レベル +1';

  @override
  String trainJelly(int n) {
    return 'ゼリー$n';
  }

  @override
  String trainJellySnack(int lv) {
    return '即時修練！レベル+$lv';
  }

  @override
  String get breakthroughTitle => '突破';

  @override
  String breakthroughTier(int n) {
    return 'ティア $n';
  }

  @override
  String get breakthroughReady => '突破可能・レベル上限 ↑';

  @override
  String breakthroughProgress(String time) {
    return '突破中・$time';
  }

  @override
  String get breakthroughDone => '突破完了！受け取りましょう';

  @override
  String get breakthroughMaxed => '最高ティア達成';

  @override
  String get breakthroughDo => '突破';

  @override
  String get breakthroughCollect => '受け取る';

  @override
  String breakthroughInstant(int n) {
    return '即完了・ゼリー$n';
  }

  @override
  String get breakthroughStartedSnack => '突破を開始しました！';

  @override
  String get breakthroughDoneSnack => '突破完了！レベル上限が上がりました';

  @override
  String get incubatorTitle => '孵化器';

  @override
  String incubatorSlots(int cur, int max) {
    return 'スロット $cur/$max';
  }

  @override
  String get incubatorPlace => '入れる';

  @override
  String incubatorHatching(String time) {
    return '孵化中・$time';
  }

  @override
  String get incubatorReady => '孵化完了！';

  @override
  String get incubatorCollect => '受け取る';

  @override
  String get incubatorFull => '孵化器がいっぱい';

  @override
  String incubatorExpand(int n) {
    return 'スロット拡張・ゼリー$n';
  }

  @override
  String get incubatorPlacedSnack => '孵化を開始しました！';

  @override
  String get incubatorCollectedSnack => '幼虫に孵化しました！';

  @override
  String get incubatorCollectedNymphSnack => '若虫に孵化しました！';

  @override
  String get incubatorExpandedSnack => '孵化器のスロットが増えました！';

  @override
  String get incubatorEmptySlot => '空きスロット';

  @override
  String incubatorWaitingEggs(int n) {
    return '待機中の卵 $n';
  }

  @override
  String get incubatorNoEggs => '孵化する卵がありません';

  @override
  String get incubatorIdleFullTidy =>
      '採集箱が満杯で卵が入りません。\n下の「まとめて整理」を押すと孵化器がまた動きます。';

  @override
  String get incubatorIdleFull => '採集箱が満杯で卵が入りません。\n虫を抽出・分解するか、枠を増やしてください。';

  @override
  String incubatorIdleFilter(String f) {
    return 'レア度フィルターが「$f」のため、卵がほとんど入りません。';
  }

  @override
  String get incubatorIdleFilterBtn => 'フィルターを変更';

  @override
  String get incubatorIdleNoEgg => '待っている卵がありません。\nゲームを開いて狩りをすると卵が早く集まります。';

  @override
  String get storageFullIncubatorIdle => '採集箱が満杯です\n卵が入らず孵化器が休んでいます';

  @override
  String get incubatorHint =>
      '卵は枠が空くと自動で入り、時間が来ると自動で孵化します。\n先に見たい卵は採集箱で「先に孵化させる」を押してください。';

  @override
  String hatchNewView(String n) {
    return '新しく孵化した虫 $n匹を見る';
  }

  @override
  String hatchTidyBtn(String n) {
    return 'まとめて整理（$n匹）';
  }

  @override
  String get hatchTidyTitle => 'まとめて整理';

  @override
  String hatchTidyBody(String n) {
    return '同じ種のいちばんレアな虫に$n匹を食べさせます。\n装着中・ロック・防衛チーム・育てた虫・ガチャ・色違い・交配で生まれた虫は残します。\n交配に使う虫は先にロックしてください。';
  }

  @override
  String hatchTidyDone(String n, String ups) {
    return '$n匹を整理しました · 希少度が上がった虫 $ups匹';
  }

  @override
  String get hatchTidyAuto => '孵化したら自動で整理';

  @override
  String get hatchTidyAutoSub => '昆虫学者パス特典';

  @override
  String get hatchAutoSwitch => '自動孵化';

  @override
  String get hatchTidyAutoPassBody =>
      '孵化した虫を同じ種のいちばんレアな虫に自動で食べさせます。\n昆虫学者パスがあるとオンにできます。';

  @override
  String get incubatorHintManual => '空のカプセルをタップして卵を入れ、完了したらタップして受け取りましょう';

  @override
  String get newbieTitle => '新人7日ミッション';

  @override
  String get newbieSub => '1日に1つずつ開きます。期限はないのでゆっくりどうぞ';

  @override
  String newbieDayN(String n) {
    return '$n日目';
  }

  @override
  String get newbieGot => '受取済み';

  @override
  String get newbieLocked => 'まだ開いていません';

  @override
  String get tierKeepTitle => 'そのまま引き継ぐもの';

  @override
  String tierKeepBugs(int n) {
    return '昆虫$n匹（訓練・等級もそのまま）';
  }

  @override
  String tierKeepGear(int n) {
    return '装備中の装備$n個';
  }

  @override
  String tierKeepDex(int n) {
    return '図鑑$n種';
  }

  @override
  String tierKeepSkill(int n) {
    return '解放済みスキル$n個';
  }

  @override
  String tierKeepResearch(int n) {
    return '研究レベル合計$n';
  }

  @override
  String get tierKeepRest => 'ゼリー・化石・妖精';

  @override
  String get tierResetTitle => '最初から上げ直すもの';

  @override
  String get tierResetBody =>
      'レベル・能力強化・ゴールド・素材（キチン・ミネラル・樹液）・狩場\n\nモンスターは強くなりますが報酬も増えます。ランキングは難易度が優先なので、レベルが低くても上位に上がります。';

  @override
  String get breedPreviewTitle => '子どもの予想';

  @override
  String get breedPreviewTrait => '特性';

  @override
  String breedPreviewNewTrait(String p) {
    return '新しい特性 $p';
  }

  @override
  String get breedPreviewShiny => '色違い';

  @override
  String get breedPreviewSize => '両親の平均前後';

  @override
  String get breedPreviewRarity => '希少度';

  @override
  String get breedPreviewRandom => '両親に関係なく新しく決まります';

  @override
  String upgradeLockedMore(int n) {
    return 'ボスを倒すと強化があと$n種解放されます';
  }

  @override
  String get unlockedNew => '新しく解放！';

  @override
  String tabLocked(int n) {
    return '狩場のボスをあと$n体倒すと解放されます';
  }

  @override
  String get badgeNew => 'NEW';

  @override
  String get duelChestTitle => '毎日の決闘箱';

  @override
  String get duelChestClaim => '受け取る';

  @override
  String get duelChestGot => '決闘箱を開けました！';

  @override
  String get duelChestDone => '今日の箱は受け取りました。また明日開けられます。';

  @override
  String duelChestHint(int n) {
    return '今日の決闘を$n回終えると開きます。負けても数えます。';
  }

  @override
  String get defenseLogTitle => '防衛記録';

  @override
  String get defenseLogSub =>
      '他のプレイヤーがあなたの防衛チームに挑んだ直近20試合です。出場昆虫がそのまま防衛チームになります。';

  @override
  String get defenseLogEmpty => 'まだ挑戦してきたプレイヤーはいません。';

  @override
  String get defenseHeld => '防衛成功';

  @override
  String get defenseLost => '防衛失敗';

  @override
  String agoMinutes(int n) {
    return '$n分前';
  }

  @override
  String agoHours(int n) {
    return '$n時間前';
  }

  @override
  String agoDays(int n) {
    return '$n日前';
  }

  @override
  String gachaPickupTitle(String name) {
    return '今週の昆虫 · $name';
  }

  @override
  String gachaPickupSub(String p, String left) {
    return '1回ごとに$p%の確率で出ます · $left後に交代';
  }

  @override
  String get eggOddsRarityHead => '希少度';

  @override
  String get eggOddsKindHead => '昆虫の種類';

  @override
  String eggOddsPickup(String name, String p) {
    return '今週の昆虫 $name $p%';
  }

  @override
  String eggOddsPickupRest(int n, String p) {
    return 'ほかの$n種はそれぞれ$p%';
  }

  @override
  String get eggOddsPickupNote =>
      '今週の昆虫は毎週月曜午前9時(韓国時間)に替わります。希少度・等級・色違いの確率は変わりません。';

  @override
  String get dexTabSets => 'セット';

  @override
  String get dexSetsHint =>
      'セットの昆虫すべてで条件を満たすと、狩りのボーナスを永続で獲得します。段階が上がるほどボーナスも大きくなります。';

  @override
  String get festivalTitle => '森のお祭り';

  @override
  String festivalLeft(int n) {
    return '残り$n日';
  }

  @override
  String festivalShopOnly(int n) {
    return 'お題は終了 · 交換は残り$n日';
  }

  @override
  String get festivalSub =>
      'お題をこなしてどんぐりを集め、交換所で交換しましょう。お題は毎日0時(韓国時間)に更新されます。余ったどんぐりは次のお祭りに持ち越せません。';

  @override
  String get festivalTasks => 'お祭りのお題';

  @override
  String get festivalShop => 'どんぐり交換所';

  @override
  String festivalStock(int n) {
    return '残り$n回';
  }

  @override
  String get festivalSoldOut => '交換済み';

  @override
  String get festivalGot => 'どんぐりを受け取りました';

  @override
  String festivalBought(String name) {
    return '$nameを受け取りました';
  }

  @override
  String upgradeFxBossDps(String from, String to) {
    return 'ボス毎秒ダメージ $from → $to';
  }

  @override
  String offlineShort(String gold, String xp) {
    return '留守の間に ゴールド +$gold · 経験値 +$xp';
  }

  @override
  String worldBossProgress(String goal, String pct, String damage) {
    return '目標 $goal の $pct% · みんなのダメージ $damage';
  }

  @override
  String festivalBuyAsk(int n) {
    return 'どんぐり$n個と交換しますか？';
  }

  @override
  String get festivalBuy => '交換する';

  @override
  String seasonGoldToast(String gold) {
    return '前の決闘シーズン報酬 · ゴールド +$gold';
  }

  @override
  String get festivalNeed => 'どんぐりが足りません';

  @override
  String get festivalEggNote => 'ボスの卵は採集箱に空きができると届きます';

  @override
  String get tierMoreTitle => '新しい難易度で良くなること';

  @override
  String tierMoreRarity(String a, String b) {
    return '拾った卵が伝説の希少度になる確率 $a% → $b%';
  }

  @override
  String tierMoreHatch(String p) {
    return '孵化時間 $p%短縮';
  }

  @override
  String guideRarityTier(String rows) {
    return '難易度が高いほど拾える卵は珍しく、到達した難易度が高いほど孵化が早くなります。\n$rows';
  }

  @override
  String dexSetStage(int n) {
    return '$n段階';
  }

  @override
  String dexSetGoal1(int level) {
    return '制覇する（修練Lv$level）';
  }

  @override
  String dexSetGoal(String grade, int wins) {
    return '等級$grade以上・決闘$wins勝ずつ';
  }

  @override
  String dexSetGoalMax(String grade, int wins) {
    return '等級$grade・決闘$wins勝ずつ';
  }

  @override
  String dexSetNext(String goal) {
    return '次の段階：すべて$goal';
  }

  @override
  String dexSetWins(int now, int need) {
    return '$now/$need勝';
  }

  @override
  String get dexSetDone => '最後まで達成しました！';

  @override
  String get dexDuelWins => '決闘で勝った回数';

  @override
  String get dexBig => '大物';

  @override
  String get dexBigStamp => '大物スタンプ';

  @override
  String dexBigNeed(int pct) {
    return '最大サイズの$pct%以上';
  }

  @override
  String get dexNotFoundLater =>
      'まだ出会っていない虫です。難易度「ふつう」に入ると野生に現れます。虫の卵ガチャなら今でも出会えます。';

  @override
  String get tierNewBugs => '新しい虫が野生に現れます';

  @override
  String get worldBossTitle => 'ワールドボス';

  @override
  String get worldBossOffline => 'ワールドボスを読み込めませんでした。接続を確認してください。';

  @override
  String get worldBossRetry => '再試行';

  @override
  String get worldBossGot => '宝箱を受け取りました！';

  @override
  String get worldBossClosed => '今週のボスは終了 · 月曜に新しいボス';

  @override
  String get worldBossBadBug => '今は出せない虫がいます';

  @override
  String worldBossPick(int n) {
    return '出す虫を選ぶ（最大$n匹）';
  }

  @override
  String get worldBossWeakTag => '弱点';

  @override
  String worldBossWeak(String element) {
    return '弱点 $element';
  }

  @override
  String worldBossLeft(String time) {
    return '残り $time';
  }

  @override
  String get worldBossTeam => '出撃する虫';

  @override
  String get worldBossNoAdult => '戦うには成虫が必要です。孵化器で虫を育てましょう。';

  @override
  String worldBossAttack(int left, int max) {
    return '攻撃する（今日 $left/$max）';
  }

  @override
  String worldBossNote(int n) {
    return '攻撃すると化石を$n個もらえます。虫はけがをしません。';
  }

  @override
  String get worldBossBoxTitle => 'みんなで開ける宝箱';

  @override
  String get worldBossBoxNote =>
      '全員のダメージがたまると宝箱が開きます。今週一度でも攻撃すれば、開いた宝箱をすべてもらえます。';

  @override
  String get worldBossClaim => '開いた宝箱を受け取る';

  @override
  String worldBossRank(int n) {
    return 'ダメージ順位（参加$n人）';
  }

  @override
  String get worldBossRankEmpty => 'まだ誰も攻撃していません。最初の一撃をどうぞ！';

  @override
  String get comebackTitle => 'おかえりなさい！';

  @override
  String comebackBody(int days) {
    return '$days日以上お待ちしていました。再スタートに使えるプレゼントです。';
  }

  @override
  String get comebackEggNote => '卵は採集箱に入ります。半分の確率で卵ガチャと同じ卵が出ます';

  @override
  String get comebackClaimed => '復帰プレゼントを受け取りました！';

  @override
  String get newbieClaimed => '新人ミッションの報酬を受け取りました！';

  @override
  String get hatchCompareFirst => '比べられる同じ種がいません';

  @override
  String hatchCompareRarer(String g) {
    return '手持ちよりレアです（今の最高 $g）';
  }

  @override
  String hatchCompareLessRare(String g) {
    return '手持ちの方がレアです（最高 $g）';
  }

  @override
  String hatchCompareBetter(String a, String b) {
    return '手持ちより良いです（平均 $a → $b）';
  }

  @override
  String hatchCompareWorse(String a) {
    return '手持ちの方が良いか同じです（平均 $a）';
  }

  @override
  String get bossEggGot => 'ボスの卵を1個受け取りました！';

  @override
  String bossEggWaiting(String n) {
    return '採集箱がいっぱいでボスの卵$n個が待っています\n空きができると入ります';
  }

  @override
  String get hatchOrderLabel => '自動孵化の順番';

  @override
  String get hatchOrderFast => '早い順';

  @override
  String get hatchOrderRare => 'レア順';

  @override
  String get hatchFirstPick => '先に孵化させる';

  @override
  String get hatchFirstSub => '枠が空いたらこの卵から入れます';

  @override
  String get hatchFirstOn => '先に孵化を予約中';

  @override
  String get hatchFirstCancel => 'タップで取り消し';

  @override
  String incubatorCollectAll(int n) {
    return 'すべて受け取る ($n)';
  }

  @override
  String incubatorCollectAllDone(int n) {
    return '$n匹を受け取りました';
  }

  @override
  String get incubatorPick => '孵化する卵を選択';

  @override
  String get disassembleTitle => '分解';

  @override
  String disassembleDesc(int n) {
    return 'ゼリー $n個に還元';
  }

  @override
  String get disassembleConfirm => 'この昆虫は取り戻しにくいです。本当に分解しますか?';

  @override
  String get disassembleAction => '分解';

  @override
  String get incubatingLabel => '孵化中';

  @override
  String get hatchRevealGreat => 'とても良い能力値です！';

  @override
  String hatchRevealAvg(String avg) {
    return '能力値の平均 $avg';
  }

  @override
  String get hatchRevealOk => 'OK';

  @override
  String hatchRevealNext(String n) {
    return '次へ（残り$n匹）';
  }

  @override
  String get hatchRevealSkipAll => 'すべてスキップ';

  @override
  String hatchRevealGreatEssenceWarn(String avg) {
    return '能力値がとても良い虫です（平均$avg点）。\nそれでもエッセンスに変えますか？';
  }

  @override
  String get hatchRevealTitle => '孵化しました！';

  @override
  String get disassembleSnack => '分解完了';

  @override
  String get disassembleEquipped => '装備中の虫は分解できません';

  @override
  String get disassembleIncubating => '孵化中の卵は分解できません';

  @override
  String get disassembleFailed => '分解できません';

  @override
  String get bugDescTitle => '説明';

  @override
  String get onlyAdultTrain => '成虫のみ修練できます';

  @override
  String get craftTitle => '製作';

  @override
  String get craftMake => '製作';

  @override
  String craftPotion(String buff) {
    return '$buffの薬';
  }

  @override
  String get craftAllPotion => 'オールインワン薬';

  @override
  String craftedSnack(String name) {
    return '$name を製作！';
  }

  @override
  String missionJellyDoneToday(String n) {
    return '今日のミッションゼリー$n回をすべて受け取りました — ゼリーなしで次のミッションへ進みました(明日また受け取れます)';
  }

  @override
  String get missionJellyDoneShort => '今日のゼリー受取済 · 明日また';

  @override
  String get missionSwapTitle => 'ミッション変更';

  @override
  String missionSwapBody(String current, String next) {
    return '$currentミッションを\n$nextミッションに変えますか？\n\n報酬はなく、これまでの進行度は消えます。';
  }

  @override
  String missionSwapImpossible(String next) {
    return '強化ミッションが難しければ、\n無料で$nextミッションに変えられます。\n\n報酬はなく、これまでの進行度は消えます。';
  }

  @override
  String get missionSwapFreeShort => 'タップで無料変更';

  @override
  String get missionSwapAction => '変更';

  @override
  String get missionSwapFree => '無料で変更';

  @override
  String get missionSwapped => 'ミッションを変更しました';

  @override
  String get missionSwapFailed => '今はミッションを変更できません';

  @override
  String get missionsTitle => 'ミッション';

  @override
  String get missionKillMonsters => 'モンスター狩り';

  @override
  String get missionKillBosses => 'ボス討伐';

  @override
  String get missionBuyUpgrades => '能力強化';

  @override
  String get missionForgeItems => '装備製錬';

  @override
  String get missionReachStage => 'ステージ到達';

  @override
  String get missionClaim => '受取';

  @override
  String get missionComplete => '完了！タップして受け取る';

  @override
  String get missionClaimedSnack => 'ミッション報酬を獲得！';

  @override
  String get upAttackDesc => '一撃で与えるダメージ量が増えます。';

  @override
  String get upAttackSpeedDesc => '秒間の攻撃回数が増え、狩りが速くなります。';

  @override
  String get upCritDesc => '会心の発生確率が上がります。';

  @override
  String get upCritDamageDesc => '会心時の追加ダメージ倍率が大きくなります。';

  @override
  String get upBossDamageDesc => 'ボスに与えるダメージがさらに増えます。';

  @override
  String get upMaxHpDesc => '最大体力が増え、より長く持ちこたえます。';

  @override
  String get upDefenseDesc => '敵から受けるダメージが減ります。';

  @override
  String get upRegenDesc => '毎秒、最大体力の一定割合を回復します。攻撃に耐える時間が伸びます。';

  @override
  String get upRewardDesc => 'モンスター撃破時に得られるゴールドが増えます。';

  @override
  String get upXpDesc => 'モンスター撃破時に得られる経験値が増えます。';

  @override
  String get upBugFindDesc => '虫（個体）を発見する確率が上がります。';

  @override
  String get upMaterialFindDesc => '強化素材の獲得量が増えます。';

  @override
  String get upEvadeDesc => 'モンスターの攻撃を一定確率でかわし、ダメージを受けません。ボスの攻撃もかわせます。';

  @override
  String get upBoostDesc => '1回のタップでブーストが多くたまり、少ないタップで最大ブーストを長く保てます。';

  @override
  String get upBugBuffDesc =>
      '所持している虫の数＋図鑑で発見した種の数（合計最大50）に応じてゴールドボーナスが大きくなります。';

  @override
  String get tagCommonMaterial => '一般素材';

  @override
  String get tagPremium => 'プレミアム通貨';

  @override
  String get materialChitinDesc =>
      '虫の硬い外骨格の欠片。上級ステータス強化の追加コストと訓練ポイント・突破に使われます。';

  @override
  String get materialMineralDesc =>
      '地中から採掘した硬い鉱物。上級ステータス強化の追加コストと訓練ポイント・突破に使われます。';

  @override
  String get materialSapDesc => '固まって結晶になった樹液。上級ステータス強化の追加コストと訓練ポイント・突破に使われます。';

  @override
  String get materialJellyDesc => '特別な通貨です。卵・スキルのガチャ、枠の拡張、待ち時間の短縮に使います。';

  @override
  String get materialFossil => '化石のかけら';

  @override
  String get materialFossilDesc => '昆虫が固まって残ったかけら。工房で一振りにつき一つ使う。';

  @override
  String get saveBrokenTitle => 'セーブを開けませんでした';

  @override
  String get saveBrokenUpdate => 'このアカウントのセーブがアプリより新しいです。\n最新版に更新すると続きから遊べます。';

  @override
  String get saveBrokenCorrupt =>
      'セーブを読み込めませんでした。\n元のデータは端末に安全に保管され、上書きしていません。';

  @override
  String get saveBrokenKeep => '進行を守るためにゲームを停止しました。このまま続けるとセーブが消える可能性があります。';

  @override
  String get saveBrokenSupport => 'お問い合わせ';

  @override
  String get eventRewardTitle => '大会の結果が出ました';

  @override
  String eventRewardRank(String round, int rank) {
    return '第$round回 $rank位';
  }

  @override
  String get eventRewardNone => '今回は入賞できませんでした。参加報酬をお受け取りください！';

  @override
  String get eventRewardPhysical =>
      '実物賞品の対象です！下の申込フォームをご記入ください。実物の配送は韓国国内の住所のみで、海外の方はゲーム内報酬のみとなります。';

  @override
  String get eventRewardApply => '賞品を申し込む';

  @override
  String get eventRewardClaim => '受け取る';

  @override
  String badgeChampion(int round) {
    return '第$round回 チャンピオン';
  }

  @override
  String badgeSilver(int round) {
    return '第$round回 2位';
  }

  @override
  String badgeBronze(int round) {
    return '第$round回 3位';
  }

  @override
  String badgeFinalist(int round) {
    return '第$round回 入賞';
  }

  @override
  String get nicknameBadChars => '文字と数字のみ使えます（絵文字・単独の記号は不可）';

  @override
  String get nicknameSameName => '今の名前とは違う名前を入力してください。';

  @override
  String get eventRewardsTitle => '順位報酬';

  @override
  String get eventRankOne => '1位';

  @override
  String eventRankRange(int a, int b) {
    return '$a~$b位';
  }

  @override
  String get eventRewardRealBug => '本物の昆虫（韓国国内配送）';

  @override
  String eventRewardJelly(int n) {
    return 'ゼリー $n';
  }

  @override
  String get eventRewardParticipationRow => '参加（1回以上）';

  @override
  String buffCooldownAsk(String t, int n) {
    return '次の無料発動まで $t。\nゼリー $n個で今すぐ発動しますか？';
  }

  @override
  String buffBtnFreeLeft(String t) {
    return '無料まで $t';
  }

  @override
  String buffBtnJelly(int n) {
    return '$n個で発動';
  }

  @override
  String buffBtnPassLeft(int n) {
    return 'パス残り$n日';
  }

  @override
  String get settingsLanguage => '言語';

  @override
  String get languageSystem => '端末の設定';

  @override
  String eventRewardTitleAward(String name) {
    return '称号「$name」';
  }

  @override
  String get stanceCycle => '攻 › 回 › 防 › 攻';

  @override
  String tierClearTitle(String name) {
    return '$name難易度をすべてクリア！';
  }

  @override
  String tierNextTitle(String name) {
    return '$name難易度に進みます';
  }

  @override
  String get tierNextBody =>
      '狩り場・レベル・強化・ゴールド・素材が最初に戻ります。\n\n昆虫・装備・図鑑・ゼリー・スキルはそのまま残ります。\n\nランキングは難易度が優先です — 難易度を上げるとレベルが低くても上位になります。\n\nモンスターがずっと強くなります。';

  @override
  String get tierNextGo => '進む';

  @override
  String get tierStayHere => 'もう少し残る';

  @override
  String get tierAllClear => 'すべての難易度を制覇しました！最高の昆虫学者です。';

  @override
  String get tierEasy => 'やさしい';

  @override
  String get tierNormal => 'ふつう';

  @override
  String get tierHard => 'むずかしい';

  @override
  String get tierExtreme => '極限';

  @override
  String get netLostTitle => '接続が切れました';

  @override
  String get netLostBody => 'インターネット接続を確認してください。\n接続中のみ進行が保存されます。';

  @override
  String get netRetry => '再試行';

  @override
  String get sessionTakenTitle => '別の端末で接続中です';

  @override
  String get sessionTakenBody =>
      '別の端末から\n同じアカウントで接続されました。\n\nこの端末で続けると\n別の端末の進行を読み込みます。';

  @override
  String get sessionTakenContinue => 'この端末で続ける';

  @override
  String get sessionTakenFailed => '読み込めませんでした。少し待ってから再試行してください。';

  @override
  String get netToTitle => 'タイトルへ';

  @override
  String get netStillDown => 'まだ接続できていません';

  @override
  String get materialsHint => '素材 — ステータス強化・訓練・突破とクラフトに使用（タップで詳細）';

  @override
  String get chatHint => 'メッセージを入力してください';

  @override
  String get chatSend => '送信';

  @override
  String get chatEmpty => 'まだ会話がありません。まず挨拶してみましょう！';

  @override
  String get chatUnavailable => '現在チャットを利用できません';

  @override
  String get chatSendFailed => 'メッセージを送信できませんでした';

  @override
  String chatTooLong(int max) {
    return 'メッセージが長すぎます（$max文字まで）';
  }

  @override
  String get chatBlockedWord => '使用できない表現が含まれています';

  @override
  String get chatTooFast => 'もう少しゆっくり送ってください';

  @override
  String chatMuted(String time) {
    return 'チャット禁止中です · 残り $time';
  }

  @override
  String get chatSpamWarning => '連投とみなされました。続けるとしばらくチャットできなくなります';

  @override
  String get chatBlockedList => 'ブロックしたユーザー';

  @override
  String get chatBlockedListEmpty => 'ブロックしたユーザーはいません';

  @override
  String chatUnblockTitle(String name) {
    return '$name さんのブロックを解除しますか？';
  }

  @override
  String get chatUnblockBody => 'このユーザーのメッセージが再び表示されます。';

  @override
  String get chatReport => '通報';

  @override
  String get chatBlock => 'ブロック';

  @override
  String get chatUnblock => 'ブロック解除';

  @override
  String get chatDelete => '削除';

  @override
  String get chatDeleted => 'メッセージを削除しました';

  @override
  String get chatDeleteTitle => 'このメッセージを削除しますか？';

  @override
  String get chatDeleteBody => '自分のこのメッセージを全員から削除します。元に戻せません。';

  @override
  String get chatReported => '通報しました。確認のうえ対応します';

  @override
  String chatBlockedUser(String name) {
    return '$name さんをブロックしました';
  }

  @override
  String chatUnblockedUser(String name) {
    return '$name さんのブロックを解除しました';
  }

  @override
  String get chatBlockedMessage => 'ブロックしたユーザーのメッセージです';

  @override
  String get chatReportTitle => 'このメッセージを通報しますか？';

  @override
  String get chatReportBody =>
      '暴言・広告・詐欺などの不適切な内容を通報できます。繰り返し通報されたユーザーは利用が制限されます。';

  @override
  String chatBlockTitle(String name) {
    return '$name さんをブロックしますか？';
  }

  @override
  String get chatBlockBody => 'このユーザーのメッセージが表示されなくなります。設定からいつでも解除できます。';

  @override
  String get chatTranslate => '自動翻訳';

  @override
  String get chatTranslated => '翻訳済み';

  @override
  String get chatShowOriginal => '原文を見る';

  @override
  String get chatShowTranslated => '翻訳を見る';

  @override
  String get chatRules => 'お互いを尊重した会話をお願いします。暴言・広告・個人情報の共有は制限されます。';

  @override
  String get nicknameBlockedWord => 'ニックネームに使用できない表現が含まれています';

  @override
  String get nicknameTaken => 'そのニックネームは既に使われています';

  @override
  String get rankPopupTitle => '進行度ランキング';

  @override
  String get rankSuffix => '位';

  @override
  String get rankFirstCheck => '初めてのランキング確認です。がんばってください！';

  @override
  String get rankUnchanged => '前回と同じ順位です';

  @override
  String rankChangedFromTo(int from, int to) {
    return '$from位 → $to位';
  }

  @override
  String rankTopStreak(int days) {
    return '1位を$days日連続キープ 👑';
  }

  @override
  String get nicknameRequiredTitle => 'ニックネームを決めてください';

  @override
  String get nicknameRequiredBody => '他の採集者に表示される名前です。最初の一度だけ設定します。';

  @override
  String get nicknameSuggestPrefix => '採集家';

  @override
  String get nicknameSuggestedNote => 'おすすめの名前を入れておきました。そのままでも変えてもOKです。';

  @override
  String get bugDetailMore => '成長・能力の詳細';

  @override
  String get bugDetailLess => '簡単に表示';

  @override
  String storeFirstBonus(int n) {
    return '初回購入2倍！ゼリー+$nおまけ';
  }

  @override
  String jellyShortHave(int n) {
    return '所持ゼリー $n';
  }

  @override
  String get jellyShortFirstBonus => 'ゼリーパックは初回購入で2倍もらえます！';

  @override
  String get discoveryNewTitle => '新しい昆虫を発見！';

  @override
  String get discoveryVariantTitle => '色違いを発見！';

  @override
  String get discoveryVariantNote => 'とても珍しい、色の違う個体です！';

  @override
  String discoveryDexProgress(int n, int total) {
    return '図鑑 $n / $total種';
  }

  @override
  String get discoveryOk => 'やった！';

  @override
  String get trialDuelHint => '成虫になるとこう戦います — 一戦やってみますか？';

  @override
  String get trialDuelButton => '決闘を体験';

  @override
  String get trialDuelAfter =>
      '今のは成虫での体験です。捕まえた虫を成虫まで育てると、下の「戦闘」タブで他のプレイヤーと戦えます。';

  @override
  String rarityAutoFeedBody(String ups, String fodder) {
    return '同じ種の昆虫を食べさせて希少度を上げます（希少度が低い昆虫ほど少しだけたまります）。\nアップ$ups回・素材として消える昆虫$fodder匹';
  }

  @override
  String guideRarityFeed(String common, String epic, String legend) {
    return '希少度アップ：同じ種の昆虫を食べさせると養分がたまります。希少度が低いほど少し（一般$common）、高いほど多く（英雄$epic）たまり、伝説には$legend必要です。この昆虫より希少度が高い昆虫と、保護・育成した昆虫は食べさせません。育てた能力はそのままです。';
  }

  @override
  String rarityWorthBtn(int cur, int next) {
    return '養分 $cur / $next';
  }

  @override
  String get rarityFeedTitle => '昆虫を食べさせる';

  @override
  String get rarityFeedBody =>
      '同じ種の昆虫を食べさせると養分がたまります。希少度が低いほど少し、高いほど多くたまります。養分が満タンになると希少度が上がり、等級アップに使うエッセンスも同時にたまります。';

  @override
  String rarityFeedGauge(int cur, int next, String name) {
    return '養分 $cur / $next → $name';
  }

  @override
  String rarityFeedToNext(int n, String to) {
    return '次の段階まで $n匹 → $to';
  }

  @override
  String rarityFeedAll(int n, String to) {
    return '全部食べさせる $n匹 → $to';
  }

  @override
  String get rarityFeedNone => '食べさせられる同じ種の昆虫がいません';

  @override
  String get rarityNeedOnline => 'インターネットに接続した状態で上げられます';

  @override
  String guideFairyFeed(
    String common,
    String epic,
    String mythic,
    String perLevel,
    String caps,
  ) {
    return '同じ種類の妖精を食べさせると養分がたまり、満タンで等級が上がります。等級が低いほど少し（一般$common）、高いほど多く（英雄$epic）たまり、神話には養分$mythicが必要です。等級が上がっても品質は引き継ぎます。同行・お手伝い・おつかい中の妖精、きずなが深い妖精、レベルを上げた妖精と、より高い等級の妖精は素材になりません。レベル1ごとに能力+$perLevel・等級別の最大レベル$caps。';
  }

  @override
  String get fairyFeedBtn => '食べさせる';

  @override
  String get fairyFeedTitle => '妖精に食べさせる';

  @override
  String get fairyFeedBody =>
      '同じ種類の妖精を食べさせると養分がたまります。等級が低い妖精ほど少し、高いほど多くたまります。養分が満タンになると等級が上がり、品質はそのまま引き継ぎます。';

  @override
  String get fairyFeedNone => '食べさせられる同じ種類の妖精がいません';

  @override
  String get fairyFeedNote =>
      '同行・お手伝い・おつかい中の妖精、きずなが深い妖精、レベルを上げた妖精、この妖精より等級が高い妖精は食べさせません。';

  @override
  String fairyFeedUp(String grade) {
    return '$gradeに上がりました！';
  }

  @override
  String get fairyFeedStored => '養分がたまりました';

  @override
  String get fairyFeedHubHint =>
      '妖精をタップして［食べさせる］で同じ種類の妖精を食べさせられます。自動では種類ごとに一番大事な妖精に食べさせます。';

  @override
  String get fairyAutoFeed => '自動で食べさせる';

  @override
  String fairyAutoFeedConfirm(String ups, String used) {
    return '等級アップ$ups回・素材として消える妖精$used匹';
  }

  @override
  String fairyAutoFeedDone(String ups) {
    return '等級が$ups回上がりました';
  }

  @override
  String get guideStorageFeed =>
      'いらない昆虫は分解（素材）するか抽出します（昆虫詳細の下のボタン）。抽出するとその種の養分とエッセンスが袋にたまり、養分は希少度アップに、エッセンスは等級アップ・パッシブ再抽選に使います。大事な昆虫はロックすれば素材になりません。装備中・孵化中・訓練中の昆虫も素材になりません。';

  @override
  String guidePassiveRerollFeed(String essence, String jelly) {
    return '再抽選：その種のエッセンス$essence個またはゼリー$jelly個で大きさを決め直し、新しい値と今の値から選びます。種類は変わりません。';
  }

  @override
  String rarityFeedGrade(int n) {
    return 'エッセンス +$n';
  }

  @override
  String igGradeUpFunds(String have, String need) {
    return 'エッセンス $have / $need';
  }

  @override
  String igNeedMoreFunds(String n) {
    return 'エッセンスがあと$n必要です — 同じ種の昆虫を抽出するとたまります';
  }

  @override
  String igLegacyEssenceFirst(String n) {
    return '残っている旧エッセンス$n個を先に使います';
  }

  @override
  String passiveRerollFundsHave(String have) {
    return '所持エッセンス $have';
  }

  @override
  String get rarityFeedNote => '保護・育成した昆虫と、この昆虫より希少度が高い昆虫は食べさせません。';

  @override
  String rarityFeedStored(int cur, int next) {
    return '養分がたまりました（$cur / $next）';
  }

  @override
  String get renameForcedTitle => 'ニックネームを変更してください';

  @override
  String get renameForcedBody =>
      '運営がニックネームの変更を求めています。\n他のプレイヤーに表示される名前のため、ルールに沿う必要があります。\n今回の変更は無料です。';

  @override
  String get nicknameChangeTitle => 'ニックネーム変更';

  @override
  String get nicknameChangeBody => 'ニックネームの変更には昆虫ゼリーが必要です。変更しますか？';

  @override
  String get nicknameChangeConfirm => '変更';

  @override
  String get nicknameFallback => 'プレイヤー';

  @override
  String get battleServerFailed => '戦闘結果を確認できませんでした。接続を確認してください';

  @override
  String get updateRequiredTitle => 'アップデートが必要です';

  @override
  String get updateRequiredBody => '快適にプレイするため、最新バージョンに更新してください。';

  @override
  String get updateAvailableTitle => '新しいバージョンがあります';

  @override
  String get updateAvailableBody => '改善されたバージョンが準備できました。今すぐ更新しますか？';

  @override
  String get updateNow => 'アップデート';

  @override
  String get updateLater => 'あとで';

  @override
  String get maintenanceTitle => 'メンテナンス中';

  @override
  String get maintenanceBody => 'ただいまサーバーメンテナンス中です。しばらくしてからもう一度お試しください。';

  @override
  String get connectionRequiredTitle => 'インターネット接続が必要です';

  @override
  String get connectionRequiredBody =>
      'プレイするにはインターネット接続が必要です。接続を確認してもう一度お試しください。';

  @override
  String get retryButton => '再試行';

  @override
  String get accountSignInApple => 'Appleでサインイン';

  @override
  String get termsOfUse => '利用規約';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get titleStartGuest => 'ゲストで始める';

  @override
  String get titleOr => 'または';

  @override
  String get titleLoading => '読み込み中…';

  @override
  String get guestNudgeTitle => 'ログインしてから始めますか？';

  @override
  String get guestNudgeBody =>
      'ログインしないと、機種変更やアプリ削除のときに進行状況と順位を戻せません。集めた虫と順位を守るためにログインしてください。';

  @override
  String get guestNudgeSignIn => 'ログインする';

  @override
  String get guestNudgeContinue => 'ゲストで続ける';

  @override
  String get guestWarnTitle => 'ゲストでプレイ中です';

  @override
  String get guestWarnBody =>
      '現在は端末の仮アカウントです。アプリを削除したり機種を変更すると、集めた虫と順位が消えます。ログインしておくと安全に引き継げます。';

  @override
  String get guestWarnPurchaseBody =>
      'ご購入ありがとうございます！今はゲストアカウントなので、アプリを削除したり機種変更すると購入品と記録がすべて失われます。Google（iPhoneはApple）アカウントを連携して守ってください。';

  @override
  String get titleStoreName => '昆虫チャンプ';

  @override
  String get titleStoreTagline => '放置コレクトバトル';

  @override
  String nicknameChangeCostHint(int cost) {
    return '変更にゼリー$cost消費';
  }

  @override
  String incubatorAdSkip(int pct) {
    return '⏩ 無料$pct%短縮';
  }

  @override
  String get incubatorAdSkipDone => '孵化時間が短くなりました！';

  @override
  String get nicknameEditAction => 'ニックネーム変更';

  @override
  String nicknameEditActionCost(int cost) {
    return 'ゼリー$costで変更';
  }

  @override
  String get notifHatchTitle => '孵化完了！';

  @override
  String get notifHatchBody => '卵が孵化しました。採集箱で確認してください。';

  @override
  String get settingsNotify => '通知';

  @override
  String get notifyOfflineFull => '放置報酬が満タン';

  @override
  String get notifyHatchDone => '孵化完了';

  @override
  String get notifyDaily => 'デイリー報酬の時間';

  @override
  String get incubatorInstant => 'すぐ孵化';

  @override
  String get incubatorAdSkipBtn => '無料で短縮';

  @override
  String get notifyAll => '通知を受け取る';

  @override
  String get notEnoughMaterials => '素材が足りません';

  @override
  String get notifGiftTitle => 'サプライズギフト到着！';

  @override
  String get notifGiftBody => 'ギフトが待っています。消える前に受け取ってください。';

  @override
  String get notifyGift => 'サプライズギフト';

  @override
  String get notifyQuietHours => 'おやすみ時間（22時〜8時）';

  @override
  String get pvpTicketTitle => '決闘チケット';

  @override
  String pvpTicketCount(int tickets, int max) {
    return '$tickets/$max';
  }

  @override
  String pvpTicketNextIn(String time) {
    return '次の回復 $time';
  }

  @override
  String get pvpTicketSettling => '精算中です\n月曜9時に新シーズン';

  @override
  String get pvpTicketFullLabel => '満タン';

  @override
  String get pvpTicketNone => '決闘にはチケットが必要です。下から補充できます。';

  @override
  String pvpTicketAdBtn(int amount) {
    return '無料チャージ+$amount枚';
  }

  @override
  String pvpTicketAdLeft(int used, int limit) {
    return '本日 $used/$limit回';
  }

  @override
  String pvpTicketJellyBtn(int cost) {
    return 'ゼリー$costでチャージ';
  }

  @override
  String pvpTicketCharged(int amount) {
    return 'チケット+$amount枚';
  }

  @override
  String get pvpTicketFilled => 'チケットを満タンにしました';

  @override
  String get pvpTicketAlreadyFull => 'チケットは満タンです — 無料チャージ回数は使っていません';

  @override
  String get pvpTicketChargeFailed => 'チケットを補充できませんでした。しばらくしてからお試しください';

  @override
  String get pvpTicketWhy => 'チケットは決闘ランキングを「回数」ではなく「戦力」で決めるための仕組みです。';

  @override
  String adDailyLimit(int limit) {
    return '本日の無料報酬は受け取り済みです（1日$limit回）';
  }

  @override
  String get noticeTitle => 'お知らせ';

  @override
  String get noticeEmpty => '現在お知らせはありません。';

  @override
  String get noticeFailed => 'お知らせを読み込めませんでした。接続を確認してください。';

  @override
  String get mailNoticeSection => '運営からのメール';

  @override
  String get mailClaim => '受け取る';

  @override
  String get mailClaimAll => 'すべて受け取る';

  @override
  String get mailReadMore => '全文を見る';

  @override
  String get mailConfirm => '確認';

  @override
  String get gachaTitle => '虫の卵ガチャ';

  @override
  String get gachaDesc => 'ポテンシャル3★以上確定 (野生では5★が出ません) · 色違い確率10倍';

  @override
  String gachaPityLeft(int n) {
    return 'あと$n回で伝説確定';
  }

  @override
  String gachaDraw(int n) {
    return 'ゼリー$n個で引く';
  }

  @override
  String get gachaResultTitle => '卵から出たのは…';

  @override
  String get gachaPickTitle => 'カードを選んでください';

  @override
  String get gachaPickHint => '3枚から1枚。開けるまで分かりません';

  @override
  String get gachaResultHint => '卵は孵化器で育てましょう';

  @override
  String get gachaStorageFull => '採集箱がいっぱいです';

  @override
  String get gachaOff => '現在利用できません';

  @override
  String get giftCodeTitle => 'ギフトコード';

  @override
  String get giftCodeHint => 'イベント・お知らせで配布されたコードを入力してください。';

  @override
  String get giftCodeField => 'コード入力';

  @override
  String get giftCodeSubmit => '使用する';

  @override
  String get giftCodeChecking => '確認中…';

  @override
  String get giftCodeOk => '報酬を受け取りました！';

  @override
  String get giftCodeBad => '存在しないコードです';

  @override
  String get giftCodeExpired => '期限切れのコードです';

  @override
  String get giftCodeExhausted => '配布数が上限に達しました';

  @override
  String get giftCodeUsed => 'すでに使用済みです';

  @override
  String get giftCodeFailed => 'サーバーに接続できませんでした。しばらくしてからお試しください';

  @override
  String get reviewAction => 'ゲームを評価する';

  @override
  String get chatAdminBadge => '運営';

  @override
  String get autoEquip => '自動装着';

  @override
  String get autoEquipDone => '最も強い虫を装着しました';

  @override
  String get autoEquipAlready => 'すでに最適な組み合わせです';

  @override
  String get autoTeam => '自動編成';

  @override
  String get autoTeamDone => '最も強いチームを編成しました';

  @override
  String get autoTeamAlready => 'すでに最適なチームです';

  @override
  String teamPowerAura(String power) {
    return '（オーラ +$power）';
  }

  @override
  String teamPower(String power) {
    return 'チーム戦力 $power';
  }

  @override
  String get slotTool => '採集道具';

  @override
  String get slotHat => '帽子';

  @override
  String get slotTop => '上着';

  @override
  String get slotBottom => '脚衣';

  @override
  String get slotShoes => '靴';

  @override
  String get slotNecklace => '首飾り';

  @override
  String get slotRing => '指輪';

  @override
  String get slotBox => '標本箱';

  @override
  String get optAttack => '攻撃力';

  @override
  String get optAttackSpeed => '攻撃速度';

  @override
  String get optCritChance => '会心率';

  @override
  String get optCritDamage => '会心ダメージ';

  @override
  String get optMaxHp => '体力';

  @override
  String get optDefense => '防御';

  @override
  String get optEvade => '回避';

  @override
  String get optGold => 'ゴールド獲得';

  @override
  String get optMaterial => '素材獲得';

  @override
  String get optBugFind => '昆虫発見率';

  @override
  String get optBossDamage => 'ボスダメージ';

  @override
  String get optSkillDamage => 'スキルダメージ';

  @override
  String get optSkillCooldown => 'スキル再使用短縮';

  @override
  String get optBoost => 'タップブースト';

  @override
  String get optOffline => '放置効率';

  @override
  String get optPet => 'ペット効果';

  @override
  String get charEquipment => '装備';

  @override
  String get charPets => 'ペット';

  @override
  String get charSkills => 'スキル';

  @override
  String get charPower => '戦闘力';

  @override
  String get charEmptySlot => '空き';

  @override
  String get forgeTitle => '工房';

  @override
  String get forgeHammer => '製錬';

  @override
  String get forgeAuto => '自動製錬';

  @override
  String get forgeResultKeep => '装備';

  @override
  String get forgeResultDrop => '売る';

  @override
  String forgeResultSell(String n) {
    return '売る · $n';
  }

  @override
  String get forgeCurrent => '装備中';

  @override
  String get forgeNoFossil => '化石のかけらがありません';

  @override
  String forgeLevel(int lv) {
    return '工房レベル $lv';
  }

  @override
  String forgeStep(int cur, int max) {
    return '工房アップグレード $cur/$max';
  }

  @override
  String get forgeUpgrading => 'アップグレード中';

  @override
  String get forgeReady => '完了！';

  @override
  String get forgeRush => '加速';

  @override
  String get forgeClaim => '受け取る';

  @override
  String get forgeNext => '次のレベルの確率';

  @override
  String get forgeMaxLevel => '最高レベル';

  @override
  String get forgeAutoTarget => '希望オプション';

  @override
  String get forgeStopOnHit => '目当てが出たら止める';

  @override
  String get skillLearn => '習得';

  @override
  String skillLevelUp(int lv, int next) {
    return 'レベル $lv → $next';
  }

  @override
  String get skillEquipped => '装備中';

  @override
  String get skillSlotsFull => 'スキル枠がいっぱいです';

  @override
  String get skillAuto => 'オート';

  @override
  String get skillTimingBonus => 'タイミングボーナス！';

  @override
  String skillReflect(String n) {
    return '反射 $n';
  }

  @override
  String get skillBlocked => 'ブロック';

  @override
  String get evadePop => '回避!';

  @override
  String get skillGacha => 'ガチャ';

  @override
  String get skillGachaTitle => 'スキルガチャ';

  @override
  String skillGachaFreeLeft(String n) {
    return '本日無料 $n回';
  }

  @override
  String skillGachaPityLeft(String grade, String n) {
    return '$n回以内に$grade確定';
  }

  @override
  String get skillGachaFree => '無料ガチャ';

  @override
  String skillGachaOne(String n) {
    return '1回 · ゼリー $n';
  }

  @override
  String skillGachaTen(String n) {
    return '10回 · ゼリー $n';
  }

  @override
  String skillTimes(String n) {
    return '×$n';
  }

  @override
  String get skillGachaOdds => '確率を見る';

  @override
  String get skillGachaOddsTitle => 'スキルガチャの確率';

  @override
  String skillGachaOddsGrade(String grade, String p, String each) {
    return '$grade $p% · スキル1種あたり $each%';
  }

  @override
  String skillGachaOddsNote(String n, String pity, String grade) {
    return '1回でスキル1種のかけらが$n個出ます。$pity回目は$grade以上が確定し、$gradeが出ると回数がリセットされます。';
  }

  @override
  String skillGachaResult(String name, String n) {
    return '$nameのかけら +$n';
  }

  @override
  String get skillSweep => '掃討';

  @override
  String get skillSweepTitle => 'ボス掃討';

  @override
  String skillSweepDesc(String tier, String n) {
    return '倒したことのある最も高い難易度（$tier）のボスを再び倒したものとして、スキルのかけらを$n個受け取ります（個数確定・どのスキルかは確率）。';
  }

  @override
  String skillSweepToday(String used, String max) {
    return '本日 $used/$max回 使用';
  }

  @override
  String skillSweepFree(String n) {
    return '無料掃討 · 残り$n回';
  }

  @override
  String skillSweepPaid(String n) {
    return '掃討 · ゼリー $n';
  }

  @override
  String get skillSweepNoBoss => '狩場のボスを1体以上\n倒すと掃討できます';

  @override
  String get skillSweepLocked => 'ボス撃破が先';

  @override
  String get skillGradeUpShort => 'かけら昇級';

  @override
  String get skillShardsTitle => '所持かけら';

  @override
  String get skillWildShort => '万能';

  @override
  String get skillSweepLimit => '本日の掃討はすべて使いました';

  @override
  String get skillSweepOddsTitle => 'ボス掃討の確率';

  @override
  String skillSweepOddsNote(String n, String tier) {
    return '1回でスキル1種のかけらが$n個出ます（個数確定）。先に等級が決まり、同じ等級のスキルはすべて同じ確率です。倒したことのある最も高い難易度（$tier）が基準です。';
  }

  @override
  String skillShardPop(String n) {
    return 'かけら +$n';
  }

  @override
  String get skillMaterials => 'スキル素材';

  @override
  String skillGradeWild(String grade) {
    return '$grade万能';
  }

  @override
  String get skillGradeUp => '昇級';

  @override
  String skillGradeUpTitle(String from, String to) {
    return '$fromのかけら → $to万能のかけら';
  }

  @override
  String skillGradeUpDesc(String ratio, String from, String to) {
    return '$fromのかけら$ratio個で$to万能のかけらを1個作ります。万能のかけらはどの$toスキルにも使えます。材料にするかけらを選んでください。';
  }

  @override
  String skillGradeUpMake(String n) {
    return '$n個作る';
  }

  @override
  String skillGradeUpDone(String n, String grade) {
    return '$grade万能のかけらを$n個作りました';
  }

  @override
  String get skillGradeUpPick => '材料にするかけらを選んでください';

  @override
  String skillGradeUpHint(String grade, String n) {
    return '使っていないかけらで$gradeの万能のかけらが$n個作れます！';
  }

  @override
  String get skillGradeUpHintGo => '昇級';

  @override
  String get skillEquip => '装備';

  @override
  String get skillUnequip => '外す';

  @override
  String skillSlotsInfo(String n, String max) {
    return '装備 $n/$max';
  }

  @override
  String get skillNextSlotHint => '新しい難易度で枠が増えます';

  @override
  String skillShardProgressWild(String have, String wild, String need) {
    return 'かけら $have+万能 $wild/$need';
  }

  @override
  String get skillUnlock => '解放';

  @override
  String skillUnlockTitle(String name) {
    return '$name 解放';
  }

  @override
  String skillUnlockCostWithAny(String n, String any) {
    return 'かけら $n + 万能 $any';
  }

  @override
  String skillUnlocked(String name) {
    return '$name 解放！';
  }

  @override
  String skillShardProgress(String have, String need) {
    return 'かけら $have/$need';
  }

  @override
  String get skillLocked => '未解放';

  @override
  String get skillMaxLevel => 'MAX';

  @override
  String get skillTrain => '修練';

  @override
  String skillTrainingNow(String name, String lv, String left) {
    return '$name Lv.$lv 修練中 · $left';
  }

  @override
  String get skillTrainClaim => '修練完了';

  @override
  String skillTrainInstant(String n) {
    return '今すぐ完了 · ゼリー $n';
  }

  @override
  String get actionInstant => '即時完了';

  @override
  String get skillTrainConfirmTitle => '修練を今すぐ完了';

  @override
  String skillTrainConfirm(String n) {
    return 'ゼリー$n個で今すぐ完了しますか？';
  }

  @override
  String skillTrainCostShards(String n, String time) {
    return 'かけら $n · $time';
  }

  @override
  String skillTrainCostWithAny(String n, String any, String time) {
    return 'かけら $n + 万能 $any · $time';
  }

  @override
  String skillTrainTitle(String name) {
    return '$nameの修練';
  }

  @override
  String skillLevelUpDone(String name, String lv) {
    return '$name Lv.$lv 達成！';
  }

  @override
  String get skillErrNotEnoughShards => 'かけらが足りません';

  @override
  String get skillErrTrainingBusy => '修練中のスキルがあります';

  @override
  String get skillActiveSoon => 'アクティブスキルは近日公開';

  @override
  String get skillHowToGet => '狩場のボス（初回撃破で確定）と精鋭モンスターからスキルのかけらが手に入ります';

  @override
  String skillCooldown(String s) {
    return 'クールタイム $s秒';
  }

  @override
  String get skillKindActive => 'アクティブ';

  @override
  String get skillKindPassive => 'パッシブ';

  @override
  String skillShardsGot(String list) {
    return 'スキルのかけら獲得 · $list';
  }

  @override
  String get skillReviveToast => '脱皮！倒れずに立ち上がりました';

  @override
  String skillFxMaterialFind(String v) {
    return '素材獲得 +$v%';
  }

  @override
  String skillFxBugFind(String v) {
    return '昆虫発見 +$v%';
  }

  @override
  String skillFxBossDamage(String v) {
    return 'ボスダメージ +$v%';
  }

  @override
  String skillFxPerPetAttack(String v) {
    return '装備した昆虫1匹につき攻撃 +$v%';
  }

  @override
  String skillFxKillHeal(String v) {
    return '撃破回復 +$v%';
  }

  @override
  String skillFxRevive(String v) {
    return '倒れると体力$v%で復活';
  }

  @override
  String skillFxMaterialBurst(String v, String d) {
    return '$d秒間 素材 ×$v';
  }

  @override
  String skillFxAttackSpeed(String v, String d) {
    return '$d秒間 攻撃速度 ×$v';
  }

  @override
  String skillFxAreaDamage(String v) {
    return '画面全体に$v秒分のダメージ';
  }

  @override
  String skillFxPetPower(String v, String d) {
    return '$d秒間 昆虫効果 ×$v';
  }

  @override
  String skillFxBurstDamage(String v) {
    return '$v秒分のダメージの一撃';
  }

  @override
  String skillFxInvulnerable(String d) {
    return '$d秒間 ダメージ無効';
  }

  @override
  String get charTabStats => '能力値';

  @override
  String get charTabPets => 'ペット';

  @override
  String get charTabSkills => 'スキル';

  @override
  String get forgeGradeButton => '工房等級';

  @override
  String get statHp => '体力';

  @override
  String get statLevelBonus => 'レベルボーナス（攻撃・体力）';

  @override
  String get statGoldGain => 'ゴールド獲得';

  @override
  String get statMaterialGain => '素材獲得';

  @override
  String get statBugFind => '昆虫発見率';

  @override
  String get statEvade => '回避';

  @override
  String get charNoPet => 'ペットなし';

  @override
  String get charPetHint => 'ペットの編成は採集箱で行います';

  @override
  String get forgeAutoShort => '自動';

  @override
  String get forgeStackFull => '金床がいっぱいです';

  @override
  String get forgeStackHint => 'タップで確認';

  @override
  String get sceneCatchTap => '今タップ！';

  @override
  String get forgeResultNew => '新しい装備';

  @override
  String get forgeFilter => 'フィルタ';

  @override
  String get forgeFilterHint => 'チェックした能力が1つ以上付いたものだけ残します。';

  @override
  String get forgeFilterGrade => '最低グレード';

  @override
  String get forgeFilterGradeHint => 'このグレード未満は星素材にするか売却します。';

  @override
  String forgeFilterRangeHint(String tier) {
    return '範囲は$tierグレードの最大値です';
  }

  @override
  String get optPerfect => '完璧';

  @override
  String get forgeFilterGradeAll => 'すべて';

  @override
  String get forgeFilterOption => '能力値';

  @override
  String forgeStrikes(int n) {
    return 'x$n';
  }

  @override
  String get forgeStrikePick => 'ハンマーごとの個数';

  @override
  String get forgeStrikePickHint => '一度叩くたびに作る個数です。手動タップにも適用されます。';

  @override
  String forgeStrikeLocked(int n) {
    return '狩り場$nが必要';
  }

  @override
  String get forgeStrikeAuto => '最大';

  @override
  String get forgeReroll => '再抽選';

  @override
  String get forgeExpand => '枠拡張';

  @override
  String get forgeExpandMax => '最大';

  @override
  String get forgeRushTitle => 'ハンマー加速';

  @override
  String forgeRushBody(int cost, int sec) {
    return 'ゼリー$cost個で$sec秒間、ハンマーが2倍速に。\n加速中に使うと残り時間に加算されます。';
  }

  @override
  String forgeRushLeft(int sec) {
    return '残り$sec秒';
  }

  @override
  String polishKindHint(String mult) {
    return '種類を選ぶとコスト×$mult';
  }

  @override
  String get polishTitle => 'オプション磨き';

  @override
  String get polishNow => '現在';

  @override
  String get polishOld => '以前';

  @override
  String get polishNew => '新しい値';

  @override
  String polishStacks(String n, String max, String floor) {
    return '磨いた回数 $n回（費用は$max回目から同じ）・今は最大の$floor%・次は必ずもっと高く';
  }

  @override
  String get polishRandomKind => '種類もランダム';

  @override
  String polishHint(String have) {
    return '磨くたびに費用が上がります・化石 $have個';
  }

  @override
  String get polishChooseHint => '新しい値の方が高いです — 種類が変わった場合は前の値を残すこともできます';

  @override
  String get polishKeepOld => '以前の値を残す';

  @override
  String get polishTakeNew => '新しい値にする';

  @override
  String get polishNoFossil => '化石が足りません';

  @override
  String get polishBadKind => '他の行にある種類は選べません';

  @override
  String get polishFailed => '今は磨けません';

  @override
  String get starMaxed => '星強化は最大です';

  @override
  String starFeedHint(String have, String need) {
    return '星素材 $have/$need — 金床で同じ部位の装備を星素材に(自動製錬で除外された装備もたまります)';
  }

  @override
  String starUpStart(String n, String time) {
    return '$nつ星強化開始 · $time';
  }

  @override
  String starUpLeft(String n, String left) {
    return '$nつ星強化中 · 残り$left';
  }

  @override
  String starUpFinish(String n) {
    return '$nつ星強化完了';
  }

  @override
  String get starUpInstantTitle => '星強化を即完了';

  @override
  String starUpInstantBody(String n) {
    return 'ゼリーで残り時間を短縮して$nつ星を完成させますか？';
  }

  @override
  String get starReady => '星素材がそろいました — 装備詳細で星強化を始めてください';

  @override
  String forgeTranscendTitle(String n, String max) {
    return '工房超越 $n段階（最大$max）';
  }

  @override
  String forgeTranscendBody(String pct, String total) {
    return '超越すると工房は草等級からやり直しですが、すべての等級のオプション最大値が+$pct%上がります(この段階まで合計+$total%)。';
  }

  @override
  String get forgeTranscendWarn => '⚠️ 装備中と金床の上の装備がすべて消えます(星・磨いたオプションを含む)。';

  @override
  String get forgeTranscendAction => '工房超越';

  @override
  String get forgeTranscendConfirmTitle => '本当に超越しますか？';

  @override
  String get forgeTranscendConfirmBody =>
      '装備中と金床の上の装備がすべて消え、\n工房は草等級からやり直しです。\n\n元に戻せません。';

  @override
  String get forgeTranscendDone => '工房を超越しました！オプション最大値が上がりました';

  @override
  String get forgeTranscendFailed => '今は超越できません';

  @override
  String forgeTranscendTimeNote(
    String hours,
    String gold,
    String time,
    String floorGold,
    String floorHours,
  ) {
    return '超越には$hours時間かかります(ゼリーで即完了可)。超越すると工房アップグレードのゴールド×$gold・時間×$time(段階ごと)、低い等級でも最低$floorGoldゴールド・$floorHours時間からです。';
  }

  @override
  String forgeTranscendStarted(String hours) {
    return '超越を開始しました！$hours時間後に受け取るとオプション最大値が上がります';
  }

  @override
  String forgeTranscendInProgress(String n) {
    return '工房超越 $n段階 進行中';
  }

  @override
  String forgeTranscendInProgressBody(String total) {
    return '完了して受け取るとオプション最大値が合計+$total%になります。その間も製錬・アップグレードはできます。';
  }

  @override
  String get forgeTranscendClaim => '超越を受け取る';

  @override
  String get forgeTranscendRushTitle => '工房超越を即完了';

  @override
  String forgeTranscendRushConfirm(int jelly) {
    return 'ゼリー$jelly個で超越を今すぐ終えますか？';
  }

  @override
  String forgeTranscendMaxed(String pct) {
    return '工房超越完了 — オプション最大値+$pct%';
  }

  @override
  String get forgeStarLoseTitle => '星が消えます';

  @override
  String forgeStarLoseBody(String stars, String exp) {
    return '今の装備の星$stars個と集めた星素材$exp個(強化中ならその時間も)が消え、新しい装備は星0からです。\n\nそれでも替えますか？';
  }

  @override
  String get forgeStarCarryTitle => '星を引き継ぎます';

  @override
  String forgeStarCarryBody(String stars, String exp) {
    return '同じ等級の装備なので、今の装備の星★$starsと集めた星素材$exp個(強化中ならその時間も)を新しい装備がそのまま引き継ぎます。磨いた回数（磨き費用の段階）はオプションに付くものなので新しい装備のままです。\n\n替えますか？';
  }

  @override
  String starBonus(String p) {
    return '効果 +$p%';
  }

  @override
  String starCarry(String n) {
    return '次の星へ +$n 繰り越し';
  }

  @override
  String starProgress(String have, String need) {
    return '次の星 $have/$need';
  }

  @override
  String get forgeResultFeed => '星素材';

  @override
  String forgeFeedHint(String slot, String have, String need) {
    return '装備中の$slotの星素材にできます（$have/$need）';
  }

  @override
  String forgeStarUp(String n, String p) {
    return '$nつ星達成！オプション効果 +$p%';
  }

  @override
  String get forgeRerollHint => '等級と部位はそのまま · 磨きボタンでオプションをより良くします';

  @override
  String forgeRushOn(int s) {
    return '加速 $s秒';
  }

  @override
  String forgeStackCount(int n, int max) {
    return '金床 $n/$max';
  }

  @override
  String get forgeNoJelly => 'ゼリーが足りません';

  @override
  String get upgradeMaxed => '最大';

  @override
  String get eliteLabel => '精鋭';

  @override
  String gateGearHint(String cur, String need) {
    return '装備 ×$cur · 推奨 ×$need';
  }

  @override
  String get gateGearWeak => '装備が弱いです — 製錬で攻撃オプションを集めましょう';

  @override
  String get regionElementTitle => '地域の属性';

  @override
  String get regionElementHint =>
      'この属性を克する昆虫を装備すると、その攻撃が強くなります。昆虫はキャラクターとは別に、自分の速さで攻撃します。';

  @override
  String get forgeStrikeStart => '開始';

  @override
  String get forgeStopOnHitHint => 'フィルターに合うものが出たら自動を止めます。残りの化石を使いません。';

  @override
  String get forgeStopOnHitNoFilter => '先にフィルターを設定してください';

  @override
  String get forgeStoppedOnHit => '目当ての装備が出ました';

  @override
  String get forgeStrikeAutoHint => '狩り場をクリアするたびに自動で増えます';

  @override
  String get forgeFiltered => '条件に合わず、星素材にするか売却しました';

  @override
  String get elementWheelTitle => '五行相性';

  @override
  String elementWheelRestrain(String mult) {
    return '相克 — 赤い矢印の先の相手にぶつかるとダメージ$mult倍';
  }

  @override
  String get traitNoneBadge => '特性なし';

  @override
  String get elementWheelHint => '例）水 → 火：水属性の虫は火属性の虫に大きなダメージを与えます。';

  @override
  String get leagueRewardListTitle => '初回達成報酬（等級ごと1回）';

  @override
  String get sideMine => '自分';

  @override
  String get sideFoe => '相手';

  @override
  String get battleStarting => '決闘開始！';

  @override
  String get sideMineTeam => '自分のチーム';

  @override
  String get sideFoeTeam => '相手チーム';

  @override
  String leagueNeedTrophy(int n) {
    return '星$n';
  }

  @override
  String seasonRewardNow(String league) {
    return 'シーズン報酬・現在 $league';
  }

  @override
  String get seasonRewardHint => '毎週日曜9時に締め切り、その瞬間のリーグで支給されます。締め切り前に上げておきましょう。';

  @override
  String eventOpensOn(String m, String d) {
    return '$m月$d日に開幕';
  }

  @override
  String eventOpensInDays(int n) {
    return 'D-$n';
  }

  @override
  String eventOpensInHours(int n) {
    return '$n時間後に開始';
  }

  @override
  String eventOpensInMinutes(int n) {
    return '$n分後に開始';
  }

  @override
  String get eventSeeFlyer => '大会案内を見る';

  @override
  String eventSoonBanner(String when) {
    return '王虫選抜大会 待機中・$when 開幕';
  }

  @override
  String get eventFlyerPrizeTag => '1位の賞品';

  @override
  String adCooldown(int n) {
    return '次の広告まで$n秒';
  }

  @override
  String get jellyContinueTitle => 'ゼリーを使う';

  @override
  String jellyContinueAsk(int n) {
    return '本日の無料回数を使い切りました。ゼリー$n個で続けますか？';
  }

  @override
  String get jellyContinueYes => 'ゼリーを使う';

  @override
  String get giftDoubleCapTitle => '本日の無料2倍は受け取り済み';

  @override
  String get giftDoubleCapBody => 'パスがあればすべてのギフトがずっと2倍、\n受け取りも自動です。';

  @override
  String get exchangeTitle => '交換所';

  @override
  String exchangeHint(String hours) {
    return 'ゼリーを今の能力で$hours時間狩りをした分に交換します';
  }

  @override
  String get exchangeToGold => 'ゴールドへ';

  @override
  String get exchangeToMaterial => '素材へ';

  @override
  String exchangeCost(int n) {
    return 'ゼリー$n';
  }

  @override
  String exchangeGetGold(String amount) {
    return '$amount ゴールド獲得';
  }

  @override
  String exchangeGetMaterial(String amount) {
    return '素材3種を各$amount獲得';
  }

  @override
  String get exchangeDone => '交換しました！';

  @override
  String get curJelly => 'ゼリー';

  @override
  String get exchangeHoldings => '所持状況';

  @override
  String get elementGuideBtn => '五行の相性';

  @override
  String get giftAdMoreFreeLine => '無料2倍は1日1回！';

  @override
  String get giftAdMorePassLine => 'パスがあればいつでも2倍';

  @override
  String giftDoubleJellyLine(int min, int max) {
    return '本日初の2倍ボーナス：昆虫ゼリー$min〜$max個！';
  }

  @override
  String get giftGoPassBtn => 'パスを見る';

  @override
  String get eventLegalTitle => '大会の規定';

  @override
  String get eventLegalHost =>
      '本大会はBug Champ運営チーム（開発元）が主催・運営し、賞品の提供・発送の責任も運営チームにあります。';

  @override
  String get eventLegalStores =>
      'AppleおよびGoogleは本大会のスポンサーではなく、いかなる形でも関与していません。';

  @override
  String get eventLegalPrize =>
      '順位は大会終了時点の記録で確定し、1位の方にはアプリ内のお知らせで賞品の受け取り方法をご案内します（受け取りのため配送先の確認が必要な場合があります）。賞品の獲得に購入は必要ありません。';

  @override
  String get eventLegalFair =>
      '不正行為（改ざんデータ・異常なアクセス）が確認された場合、順位および賞品の対象から除外されることがあります。';

  @override
  String get giftBuyPassBtn => 'パスを購入';

  @override
  String get supportTitle => '運営に問い合わせ';

  @override
  String get supportHint => '不具合や不便な点を教えてください。ニックネームと進行状況も自動で送られます。';

  @override
  String get supportSend => '送信';

  @override
  String get supportSent => '送信しました。確認して対応します！';

  @override
  String get supportFailed => '送信できませんでした。しばらくしてからお試しください。';

  @override
  String get supportTooFast => '少し経ってからもう一度送れます。';

  @override
  String get zoneConquered => '制圧済み';

  @override
  String get zoneHere => '現在地';

  @override
  String get zoneLocked => 'ロック';

  @override
  String badgeParticipant(int round) {
    return '第$round回 参加';
  }

  @override
  String get eventWaitingTitle => '次の大会を準備中';

  @override
  String eventNextRound(int no, String date) {
    return '第$no回大会・$date 開幕';
  }

  @override
  String eventNextTbd(int no) {
    return '第$no回の日程は後日お知らせします';
  }

  @override
  String eventBannerTbd(int no) {
    return '第$no回 後日告知';
  }

  @override
  String eventDateMd(int m, int d) {
    return '$m月$d日';
  }

  @override
  String get eventHallTitle => '殿堂';

  @override
  String eventHallRound(int no, String n) {
    return '第$no回・参加 $n名';
  }

  @override
  String get eventHallEmpty => 'まだ殿堂入りした人はいません';

  @override
  String get eventHallTop10 => '4〜10位';

  @override
  String get eventHallEntrants => '参加した皆さん';

  @override
  String get eventHallMore => 'ほか多数';

  @override
  String get eventRewardBadgeLabel => '獲得バッジ';

  @override
  String tierMoveTitle(String name) {
    return '$name難易度へ移動';
  }

  @override
  String get tierMoveBody => '強化・通貨・装備はそのままです。\n狩場クリア報酬は到達した最高難易度でのみ受け取れます。';

  @override
  String get tierMoveGo => '移動';

  @override
  String tierMoved(String name) {
    return '$name難易度へ移動しました';
  }

  @override
  String get pvpRankRewardTitle => '決闘シーズン順位報酬';

  @override
  String pvpRankRewardBody(int rank) {
    return '前シーズンの決闘で$rank位になりました！';
  }

  @override
  String pvpRankN(int n) {
    return '$n位';
  }

  @override
  String pvpRankRewardHint(String list) {
    return '順位報酬（ゼリー） $list';
  }

  @override
  String get duelThrowButton => '投げる！';

  @override
  String duelGaugeHint(int pct) {
    return '画面のどこでもタップで停止 · 緑に近いほどこの試合の攻撃力が上がる(最大+$pct%)';
  }

  @override
  String duelBout(int n) {
    return '第$n戦';
  }

  @override
  String get duelFinishRingOut => '場外！';

  @override
  String get duelFinishFlip => 'ひっくり返し！';

  @override
  String get duelFinishKnockout => '気絶！';

  @override
  String get duelFinishTimeUp => '判定！';

  @override
  String get duelBoutWin => '勝った！';

  @override
  String get duelBoutLose => '負けた…';

  @override
  String get duelSkip => 'スキップ';

  @override
  String duelTrophy(String delta) {
    return '星 $delta';
  }

  @override
  String get duelResultOk => 'OK';

  @override
  String get duelNeedThree => '決闘には昆虫が3匹必要です';

  @override
  String get duelOrderHint => '1・2・3番が1戦ずつ戦います・この順番が防衛の順番になります';

  @override
  String get abyssName => '深淵';

  @override
  String abyssFloorLabel(int n) {
    return '深淵 $n階';
  }

  @override
  String get abyssUnlockedTitle => '深淵が開きました！';

  @override
  String get abyssUnlockedBody =>
      '極限の先に果てしなく続く階層です。強化・装備・昆虫はそのまま持っていけます。\n毎週月曜9時に1階からやり直し、日曜9時の締め切りで最も深く潜った順位でゼリーがもらえます。';

  @override
  String get abyssEnter => '深淵へ';

  @override
  String get abyssLater => 'あとで';

  @override
  String get abyssLeave => '深淵から出る';

  @override
  String abyssFloorClear(int n) {
    return '$n階突破！';
  }

  @override
  String abyssMilestone(int n, int fossil) {
    return '$n階に初到達！化石 +$fossil';
  }

  @override
  String abyssBest(int n) {
    return '最高 $n階';
  }

  @override
  String abyssWeekReset(int n) {
    return '新しい週です — 深淵$n階から！';
  }

  @override
  String get abyssRankRewardTitle => '深淵 週間順位報酬';

  @override
  String abyssRankRewardBody(int floor, int rank) {
    return '先週は深淵$floor階・$rank位でした！';
  }

  @override
  String get boardTitle => 'ランキング';

  @override
  String get boardTabDuel => '決闘リーグ';

  @override
  String get boardTabAbyss => '深淵';

  @override
  String boardLeagueTitle(String league) {
    return '$leagueリーグ';
  }

  @override
  String get boardAbyssTitle => '深淵 週間ランキング';

  @override
  String boardSeasonEndsIn(String time) {
    return '新シーズンまで：$time';
  }

  @override
  String boardTimeLeftDays(int d, int h, int m) {
    return '$d日$h時間$m分';
  }

  @override
  String boardTimeLeft(int h, int m) {
    return '$h時間$m分';
  }

  @override
  String boardZonesHint(int promote, int demote) {
    return '上位$promote人昇格・下位$demote人降格';
  }

  @override
  String get boardEmpty => '今週の記録はまだありません';

  @override
  String get boardMeNone => '今週決闘するとランキングに載ります';

  @override
  String get boardAbyssMeNone => '今週深淵1階を突破するとランキングに載ります';

  @override
  String boardFloorShort(int n) {
    return '$n階';
  }

  @override
  String boardRewardsTitle(String league) {
    return '$leagueリーグ 順位報酬';
  }

  @override
  String get boardAbyssRewardsTitle => '深淵 週間順位報酬';

  @override
  String get boardOpen => 'ランキング';

  @override
  String get leagueResultTitle => 'リーグ決算';

  @override
  String leagueResultUp(String league) {
    return '$leagueリーグに昇格！';
  }

  @override
  String leagueResultDown(String league) {
    return '$leagueリーグに降格しました';
  }

  @override
  String leagueResultStay(String league) {
    return '$leagueリーグ残留';
  }

  @override
  String leagueResultRank(int rank, int total) {
    return '先週 $total人中 $rank位';
  }

  @override
  String get leagueResultInactive => '先週決闘を休んだため1段階降格しました';

  @override
  String leagueZoneHint(int min, int up, int down) {
    return '毎週日曜9時締切・$min人以上のリーグで上位$up%昇格・下位$down%降格';
  }

  @override
  String get duelSquadTitle => '出陣昆虫';

  @override
  String get recoveryRoom => '回復室';

  @override
  String get trainingCenter => '訓練所';

  @override
  String get trainingSoon => '訓練所はまもなくオープン';

  @override
  String get leagueClaimPromo => '昇格報酬を受け取る';

  @override
  String get battleSeasonClosed => 'シーズンが終了しました！';

  @override
  String get recoveryEmpty => '回復中の昆虫はいません';

  @override
  String get opponentPickTitle => '対戦相手を選ぶ';

  @override
  String opponentPickHint(String power) {
    return 'チーム戦闘力 $power・勝てば星を獲得、負けても失わない';
  }

  @override
  String get opponentWinOnly => '勝利時';

  @override
  String boardSeasonClosesIn(String time) {
    return 'シーズン締切：$time';
  }

  @override
  String boardMyRankNow(int rank) {
    return '現在$rank位 — 獲得報酬';
  }

  @override
  String profileCombatPower(String power) {
    return '戦闘力 $power';
  }

  @override
  String get profileNoTeam => 'まだ防衛チームがありません';

  @override
  String duelAutoThrowIn(int n) {
    return '$n秒後に自動で投げます';
  }

  @override
  String get duelRestrainHit => '相克！';

  @override
  String get duelCritHit => '会心！';

  @override
  String get duelWeakHit => '弱点！';

  @override
  String pvpTicketJellyGive(int amount) {
    return '+$amount枚チャージ';
  }

  @override
  String get bugInfoAtk => '攻撃力';

  @override
  String get bugInfoDef => '防御力';

  @override
  String get bugInfoSpd => '素早さ';

  @override
  String get bugInfoSpecialty => '得意技';

  @override
  String get bugInfoTemperament => '気質';

  @override
  String get bugInfoSize => 'サイズ';

  @override
  String get bugInfoPotential => 'ポテンシャル';

  @override
  String get squadDetailTitle => '出陣昆虫';

  @override
  String get squadDeploy => '出陣';

  @override
  String get squadInjured => '回復中の昆虫がいます — 回復室で回復するか入れ替えてください';

  @override
  String squadOrder(int n) {
    return '$n番目';
  }

  @override
  String get duelAttackBtn => '攻撃';

  @override
  String get squadRelease => '解除';

  @override
  String get squadSwap => '交代';

  @override
  String get trainAttack => '攻撃';

  @override
  String get trainDefense => '防御';

  @override
  String get trainEvade => '回避';

  @override
  String get trainCrit => '会心';

  @override
  String get trainRecovery => '回復力';

  @override
  String get trainingNone => '訓練中の昆虫はいません';

  @override
  String trainingNow(String stat, int level) {
    return '$stat $level段階 訓練中';
  }

  @override
  String get trainingDone => '訓練完了！';

  @override
  String get trainingPickBug => '訓練する昆虫';

  @override
  String get trainingCapHint => '最大段階はポテンシャル・気質・得意技・血統特性で昆虫ごとに違います';

  @override
  String trainingLevel(int lv, int cap) {
    return '$lv / $cap段階';
  }

  @override
  String get trainingStart => '訓練';

  @override
  String get trainingMaxed => '最大';

  @override
  String get trainingBusy => '訓練所が空いてから始められます（一度に1匹）';

  @override
  String get trainingNoMaterials => '素材が足りません';

  @override
  String get trainingReset => '訓練リセット';

  @override
  String trainingResetAsk(String n) {
    return 'すべての段階を0に戻し、使った素材の半分（各$n）を返します';
  }

  @override
  String get trainingResetDone => '訓練をリセットしました';

  @override
  String get squadTraining => '訓練中の昆虫は出陣できません';

  @override
  String get duelMiss => 'ミス！';

  @override
  String get breedingConfirm => 'ペアリング';

  @override
  String breedingTimeInfo(String t) {
    return '産卵まで $t';
  }

  @override
  String get incubatorStartConfirm => '孵化開始';

  @override
  String incubatorTimeInfo(String t) {
    return '孵化まで $t';
  }

  @override
  String get bugInfoSex => '性別';

  @override
  String get bugInfoElement => '五行';

  @override
  String leagueInfoTitle(String league) {
    return '$leagueリーグ';
  }

  @override
  String get leagueInfoRank => '週間順位報酬（日曜9時締切）';

  @override
  String get leagueInfoSeason => 'シーズン終了報酬';

  @override
  String get leagueInfoAll => 'リーグ別報酬';

  @override
  String get leagueInfoCurrent => '現在';

  @override
  String leagueInfoAllHint(int full) {
    return 'ゼリー＝そのリーグの1位報酬（$full人以上のとき）・ゴールド＝シーズン終了報酬';
  }

  @override
  String get boardPromoteLine => '▲ ここより上は昇格圏';

  @override
  String get boardDemoteLine => '▼ ここより下は降格圏';

  @override
  String get squadAutoFilled => '出陣昆虫を自動で編成しました。確認してもう一度開始を押してください';

  @override
  String get battleSeasonClosedShort => 'シーズン終了';

  @override
  String leagueMyNow(int rank, int total) {
    return '現在 $total人中 $rank位';
  }

  @override
  String leagueMyPromote(String league) {
    return '▲ 昇格圏 — 来週 $leagueリーグ';
  }

  @override
  String get leagueMyStay => '残留圏 — 来週も同じリーグ';

  @override
  String leagueMyDemote(String league) {
    return '▼ 降格圏 — 来週 $leagueリーグ';
  }

  @override
  String get leagueMyIfEnds => '今終わった場合の報酬';

  @override
  String boardBossPct(int n) {
    return 'ボス $n%';
  }

  @override
  String get boardAbyssHint => '同じ階なら次の階のボスに与えた最大ダメージ（ボス%）が大きい方が上';

  @override
  String rankProgressAbyss(String tier, int floor) {
    return '$tier・深淵 $floor階';
  }

  @override
  String duelLaunchBonus(int pct) {
    return 'ナイス投げ！この試合の攻撃 +$pct%';
  }

  @override
  String eventWaveHeader(int n) {
    return 'ウェーブ $n';
  }

  @override
  String get eventStopHp => '体力が尽きてここで終了です。';

  @override
  String get eventDevPreview => '開発者体験 — サーバー記録・報酬・参加券・ケガなし';

  @override
  String get eventDevTry => '大会体験(開発者)';

  @override
  String get eventEntryLabel => '出場する虫';

  @override
  String get eventEntryEmpty => '下から一番育てた虫を選んで舞台に上げよう';

  @override
  String get eventBuffNow => '今受けている強化';

  @override
  String get eventCardMaxed => '最大値';

  @override
  String get eventBuffNone => '強化なし';

  @override
  String eventBuffRevive(int n) {
    return '復活 $n';
  }

  @override
  String eventFallRetry(int pct) {
    return '体力 -$pct% · 同じウェーブに再挑戦';
  }

  @override
  String get eventReviveRetry => '復活！同じウェーブに再挑戦';

  @override
  String get cardAgile => '身軽さ';

  @override
  String get cardAgileDesc => '回避 +8%p — ぶつかりダメージを丸ごと避ける確率';

  @override
  String get cardVital => '急所狙い';

  @override
  String get cardVitalDesc => '会心確率 +10%p';

  @override
  String get cardBreath => '息を整える';

  @override
  String get cardBreathDesc => 'ウェーブ突破ごとに体力を10%多く回復';

  @override
  String get cardHeft => '重みを乗せる';

  @override
  String get cardHeftDesc => '体格 +40% — 重くなって場外に押し出されにくい';

  @override
  String get cardBerserk => '狂暴化';

  @override
  String get cardBerserkDesc => '攻撃力 +35% · 代わりに防御力 -21%';

  @override
  String get cardIronhide => '鉄甲';

  @override
  String get cardIronhideDesc => '防御力 +40% · 代わりに速度 -16%';

  @override
  String get cardLastStand => '背水の陣';

  @override
  String get cardLastStandDesc => '体力50%未満で入るウェーブで攻撃力 +40%';

  @override
  String get eventBuffEvade => '回避';

  @override
  String get eventBuffCrit => '会心';

  @override
  String get eventBuffRecover => '回復';

  @override
  String get eventBuffSize => '体格';

  @override
  String get eventBuffSpd => '速度';

  @override
  String get eventBuffLastStand => '背水';

  @override
  String get eventQuit => 'ここでやめる';

  @override
  String get eventQuitTitle => 'ここでやめますか？';

  @override
  String eventQuitBody(int n, int hp, int injury) {
    return 'ここまで突破した$nウェーブで記録を確定します。\n今の体力 $hp% — ケガは最大の$injury%だけ休みます。\n(体力が多く残るほど休みが短い)';
  }

  @override
  String get charTabFairy => '妖精';

  @override
  String get fairyCompanion => '同行の妖精';

  @override
  String get fairyNoCompanion => '同行の妖精がいません — 下から選んでください';

  @override
  String fairyBoxTitle(String n, String max) {
    return '妖精 $n/$max';
  }

  @override
  String fairyEggCount(String n) {
    return '卵 $n個';
  }

  @override
  String get fairyEmptyBox => 'まだ妖精がいません。ボスの初撃破や精鋭から妖精の卵が出ます。卵は巣で孵ります！';

  @override
  String get fairyNest => '妖精の巣';

  @override
  String get fairyNestEmpty => '巣が空です — 卵を置いてください';

  @override
  String get fairyNestNoEgg => '置く卵がありません';

  @override
  String get fairyNestPut => '巣に置く';

  @override
  String get fairyNestCollect => '取り出す';

  @override
  String get fairyNestReady => '孵化しました！';

  @override
  String fairyNestLeft(String t) {
    return '残り $t';
  }

  @override
  String fairyNestKindHint(String n) {
    return '種類は$n種からランダムです';
  }

  @override
  String get fairyStone => '属性石';

  @override
  String get fairyStoneNone => '属性石なし';

  @override
  String fairyStoneHint(String p) {
    return '属性石を置くとその付加能力が$p%の確率で出ます';
  }

  @override
  String get fairyAccel => '加速器';

  @override
  String fairyAccelMinutes(String t) {
    return '$t 短縮';
  }

  @override
  String get fairyUse => '使う';

  @override
  String get fairyBuy => '買う';

  @override
  String fairyOwned(String n) {
    return '所持 $n';
  }

  @override
  String get fairyDex => '妖精図鑑';

  @override
  String fairyDexGrades(String n, String max) {
    return '等級 $n/$max';
  }

  @override
  String fairyDexSubs(String n, String max) {
    return '付加能力 $n/$max';
  }

  @override
  String get fairyGacha => '妖精の卵ガチャ';

  @override
  String get fairyGachaOne => '1回';

  @override
  String get fairyGachaTen => '10回';

  @override
  String fairyGachaPity(String n) {
    return '$n回以内に伝説確定';
  }

  @override
  String get fairyGachaOdds => '確率表示';

  @override
  String get fairyGachaOddsNote =>
      'ガチャは卵の等級だけを決めます。種類・付加能力・個体値は卵を巣に入れたときに決まります。神話は食べさせることでのみ手に入ります。';

  @override
  String fairyGachaGot(String n) {
    return '卵を$n個入手';
  }

  @override
  String get fairyDust => '妖精の粉';

  @override
  String fairyLevel(String n) {
    return 'Lv.$n';
  }

  @override
  String get fairyLevelUp => 'レベルアップ';

  @override
  String get fairyMaxLevel => '最大レベル';

  @override
  String fairyQuality(String p) {
    return '品質 $p%';
  }

  @override
  String get fairyStatMain => '基本';

  @override
  String get fairyStatSub => '付加';

  @override
  String get fairySkill => 'スキル';

  @override
  String fairyCooldown(String s) {
    return 'クール$s秒';
  }

  @override
  String get fairyGoCompanion => '同行させる';

  @override
  String get fairyIsCompanion => '同行中';

  @override
  String get fairyMerge => '合成';

  @override
  String fairyMergeEpicNote(String n) {
    return '英雄 → 伝説の合成には$n体必要です。';
  }

  @override
  String fairyReroll(String left) {
    return '再抽選（残り$left回）';
  }

  @override
  String get fairyRerollTitle => '妖精の再抽選';

  @override
  String get fairyRerollStoneTitle => '属性石を入れる';

  @override
  String get fairyRerollStoneHint => '入れた属性石の付加能力が出る確率が上がります（1個使用）。';

  @override
  String get fairyRerollConfirm =>
      '基本・付加能力の数値を\n再抽選します。\n付加能力の種類も変わることがあります。\n\n個体値は今より下がらず、\n結果が気に入らなければ\n今の値を残せます。\n\n1日の回数に上限があります。';

  @override
  String get fairyRerollPick => 'どちらにしますか？';

  @override
  String get fairyRerollNow => '現在';

  @override
  String get fairyRerollNew => '新しい結果';

  @override
  String get fairyRerollKeep => '今の値を残す';

  @override
  String get fairyRerollTake => '新しい値にする';

  @override
  String get fairyRerollCap => '今日の再抽選はすべて使いました。明日また使えます。';

  @override
  String get fairyRerollNetwork => 'サーバー接続が必要です。少し待ってから再試行してください。';

  @override
  String fairyMergeHint(String n) {
    return '同じ種類・等級$n体 → 同じ種類の1段階上1体。基本・付加能力は新しい等級で改めて決まります。素材の付加能力がすべて同じなら、その付加能力を引き継ぎます。';
  }

  @override
  String fairyMergePick(String n, String max) {
    return '素材 $n/$max';
  }

  @override
  String get fairyMergeNoMat => '同じ種類・等級の妖精が足りません';

  @override
  String get fairyAutoMerge => '自動合成';

  @override
  String fairyAutoMergeConfirm(String used, String made) {
    return '$used体を合わせて$made体になります。同行中・レベルを上げた妖精は除外し、品質の低い妖精から使います。結果の能力は新しく決まります。';
  }

  @override
  String get fairyAutoMergeNone => '自動合成できる妖精がいません';

  @override
  String get fairyRelease => '分解';

  @override
  String get fairyNestBtn => '巣';

  @override
  String get fairyGachaBtn => 'ガチャ';

  @override
  String get fairyDexBtn => '図鑑';

  @override
  String get fairyMergeBtn => '合成';

  @override
  String get fairyReleaseBtn => '分解';

  @override
  String fairyReleaseConfirm(String n) {
    return '分解すると妖精の粉を$n個得ます。\n元に戻せません。';
  }

  @override
  String get fairyNew => '新しい妖精！';

  @override
  String get fairyErrJelly => 'ゼリーが足りません';

  @override
  String get fairyErrDust => '妖精の粉が足りません';

  @override
  String get fairyErrGeneric => '今はできません';

  @override
  String get fairyGradeCommon => '一般';

  @override
  String get fairyGradeRare => 'レア';

  @override
  String get fairyGradeEpic => '英雄';

  @override
  String get fairyGradeLegendary => '伝説';

  @override
  String get fairyGradeMythic => '神話';

  @override
  String get fairyStatAttack => '攻撃力';

  @override
  String get fairyStatHp => '体力';

  @override
  String get fairyStatDefense => '被ダメージ軽減';

  @override
  String get fairyStatAttackSpeed => '攻撃速度';

  @override
  String get fairyStatCritDamage => '会心ダメージ';

  @override
  String get fairyStatBossDamage => 'ボスダメージ';

  @override
  String get fairyStatPetShare => '昆虫ダメージ';

  @override
  String fairySkillBurst(String s) {
    return '$s秒分のダメージを一気に';
  }

  @override
  String fairySkillHeal(String p) {
    return '体力60%未満で最大体力の$p%回復';
  }

  @override
  String fairySkillGuard(String d, String p) {
    return '$d秒間 被ダメージ−$p%';
  }

  @override
  String fairySkillHaste(String d, String p) {
    return '$d秒間 攻撃速度+$p%';
  }

  @override
  String fairySkillCrits(String s) {
    return '$s秒間 すべての攻撃が会心';
  }

  @override
  String fairySkillBossBurst(String s) {
    return 'ボスに$s秒分のダメージ';
  }

  @override
  String fairySkillPet(String d, String p) {
    return '$d秒間 昆虫ダメージ+$p%';
  }

  @override
  String fairySkillStand(String p) {
    return '倒れる時に一度耐え、体力$p%で立ち上がる';
  }

  @override
  String fairyEggPop(String grade) {
    return '妖精の卵・$grade';
  }

  @override
  String get guildTitle => 'ギルド';

  @override
  String get guildIntro =>
      'ギルドに入ると、メンバーと一緒にミッションやギルドボスに挑戦でき、出席・ギルドショップ・ギルドバフも使えます。';

  @override
  String get guildUnavailable => 'ギルド情報を読み込めませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get guildRetry => '再試行';

  @override
  String get guildSearchHint => 'ギルド名で検索';

  @override
  String get guildEmptyList => '条件に合うギルドがありません。自分で作ってみましょう！';

  @override
  String get guildCreate => 'ギルドを作る';

  @override
  String guildNameHint(int min, int max) {
    return 'ギルド名（$min〜$max文字）';
  }

  @override
  String get guildJoinModeOpen => '公開 — 誰でもすぐ加入';

  @override
  String get guildJoinModeApproval => '承認制 — マスター(許可時はサブマスターも)が承認';

  @override
  String get guildJoinModeOpenShort => '公開';

  @override
  String get guildJoinModeApprovalShort => '承認制';

  @override
  String get guildJoin => '加入';

  @override
  String get guildRequest => '加入申請';

  @override
  String get guildCancelRequest => '申請取消';

  @override
  String get guildFull => '満員';

  @override
  String guildMembersCount(int n, int max) {
    return 'メンバー $n/$max';
  }

  @override
  String guildAvgPower(String v) {
    return '平均戦闘力 $v';
  }

  @override
  String guildCooldown(String time) {
    return '$time後に他のギルドに加入できます';
  }

  @override
  String get guildTabMembers => 'メンバー';

  @override
  String get guildTabChat => 'チャット';

  @override
  String guildTabRequests(int n) {
    return '申請 $n';
  }

  @override
  String get guildRoleLeader => 'マスター';

  @override
  String get guildRoleDeputy => 'サブマスター';

  @override
  String get guildRoleMember => 'メンバー';

  @override
  String get guildLastSeenNow => '最近ログイン';

  @override
  String guildLastSeenHours(int n) {
    return '$n時間前';
  }

  @override
  String guildLastSeenDays(int n) {
    return '$n日前';
  }

  @override
  String get guildNoticeEmpty => 'ギルド紹介がありません';

  @override
  String get guildNoticeHint => 'ギルドを紹介してください';

  @override
  String get guildEditNotice => '紹介を編集';

  @override
  String get guildChangeJoinMode => '加入方式';

  @override
  String get guildSave => '保存';

  @override
  String get guildLeave => 'ギルド脱退';

  @override
  String guildLeaveConfirm(int hours) {
    return '脱退すると$hours時間は他のギルドに加入できません。脱退しますか？';
  }

  @override
  String get guildLeaveLastConfirm => '最後のメンバーなので、脱退するとギルドが解散します。脱退しますか？';

  @override
  String get guildLeaderLeaveNote => 'マスターはサブマスター（いなければ貢献度の高いメンバー）に引き継がれます。';

  @override
  String get guildKick => '追放';

  @override
  String guildKickConfirm(String name) {
    return '$nameさんをギルドから追放しますか？';
  }

  @override
  String get guildMakeDeputy => 'サブマスターに任命';

  @override
  String get guildRemoveDeputy => 'サブマスター解除';

  @override
  String get guildTransfer => 'マスター委任';

  @override
  String guildTransferConfirm(String name) {
    return '$nameさんにマスターを譲りますか？';
  }

  @override
  String get guildAccept => '承認';

  @override
  String get guildReject => '拒否';

  @override
  String get guildNoRequests => '加入申請はありません';

  @override
  String get guildCreated => 'ギルドを作りました！';

  @override
  String get guildJoined => 'ギルドに加入しました！';

  @override
  String get guildRequestSent => '加入申請を送りました';

  @override
  String get guildChatEmpty => 'まだギルドの会話がありません。あいさつしてみましょう！';

  @override
  String get guildErrNameTaken => 'すでに使われている名前です';

  @override
  String get guildErrNameInvalid => '使えない名前です（文字数・文字・禁止語を確認）';

  @override
  String get guildErrCooldown => 'まだ他のギルドに加入できません';

  @override
  String get guildErrFull => 'ギルドの人数がいっぱいです';

  @override
  String get guildErrTooManyRequests => '申請中のギルドが多すぎます。1つ取り消してください';

  @override
  String get guildErrRequestsFull => 'このギルドは申請が混み合っています。しばらくしてから申請してください';

  @override
  String get guildErrDeputyFull => 'サブマスターの枠がいっぱいです';

  @override
  String get guildErrNoticeInvalid => '使えない紹介文です';

  @override
  String get guildErrGeneric => '処理できませんでした。しばらくしてからもう一度お試しください';

  @override
  String guildCreateWithCost(int cost) {
    return 'ギルドを作る · ゼリー $cost';
  }

  @override
  String guildCreateNeedJelly(int cost) {
    return 'ギルドを作るにはゼリーが$cost個必要です';
  }

  @override
  String get guildErrJelly => 'ゼリーが足りません';

  @override
  String get guildTabMissions => 'ミッション';

  @override
  String get guildMissionForest => '森の探索';

  @override
  String get guildMissionCave => '洞窟の調査';

  @override
  String get guildMissionSwamp => '沼地の捜索';

  @override
  String get guildMissionRuins => '遺跡の発掘';

  @override
  String get guildMissionCanyon => '峡谷の偵察';

  @override
  String get guildMissionMeadow => '草原の採集';

  @override
  String get guildMissionErrNoStarts => '今日の出発回数を使い切りました';

  @override
  String get guildMissionErrRunning => 'すでに進行中のミッションがあります';

  @override
  String get guildMissionErrClosed => 'すでに終わったミッションです';

  @override
  String get guildMissionErrHelped => 'すでに手伝ったミッションです';

  @override
  String get guildMissionErrHelpersFull => '手伝える枠が埋まっています';

  @override
  String get guildMissionErrOwn => '自分のミッションは手伝えません';

  @override
  String get guildMissionErrNothing => '受け取れる報酬がありません';

  @override
  String get guildMissionHelped => '手伝いました！戦闘力が加わりました';

  @override
  String get guildMissionSoloHint => 'ひとりでも十分です — 出発するとすぐ成功します。';

  @override
  String get guildMissionClaimTitle => 'ミッション報酬';

  @override
  String guildMissionCoins(int n) {
    return 'ギルドコイン +$n';
  }

  @override
  String guildMissionEgg(int n) {
    return '妖精の卵 $n個！';
  }

  @override
  String guildMissionStartsLeft(int n, int max) {
    return '出発 $n/$max';
  }

  @override
  String guildMissionHelpLeft(int n, int max) {
    return '手伝い報酬 $n/$max';
  }

  @override
  String guildMissionReset(String time) {
    return '$time後にリセット';
  }

  @override
  String guildMissionClaimable(int n) {
    return '受け取れる報酬 $n件';
  }

  @override
  String get guildMissionClaim => '報酬を受け取る';

  @override
  String get guildMissionActive => '手伝い依頼';

  @override
  String get guildMissionNoActive => '進行中のミッションはありません';

  @override
  String get guildMissionBoard => '今日の掲示板';

  @override
  String get guildMissionRecent => '今日の結果';

  @override
  String get guildMissionMine => '自分のミッション';

  @override
  String guildMissionOwner(String name) {
    return '$nameさんのミッション';
  }

  @override
  String get guildMissionHelp => '手伝う';

  @override
  String get guildMissionHelpedTag => '手伝い済み';

  @override
  String guildMissionPowers(String mine, String need) {
    return '自分の戦闘力 $mine / 必要 $need';
  }

  @override
  String guildMissionShort(String left) {
    return 'あと$left足りません — 仲間の手伝いが必要です';
  }

  @override
  String get guildMissionEnough => 'ひとりですぐクリアできます';

  @override
  String guildMissionHelpHint(String left, int min, int max) {
    return '戦闘力が$left足りません。$min分間、仲間$max人まで手伝えます。$max人そろうとすぐ終わり、そろわなければ時間切れのときに結果が出ます。';
  }

  @override
  String guildMissionProgress(String total, String need, int n, int max) {
    return '$total / $need · 手伝い$n/$max人';
  }

  @override
  String get guildMissionAskHelp => '手伝いを依頼して出発';

  @override
  String get guildGiveRank => 'ランクを与える';

  @override
  String get guildGiveRankHint => '貢献度で得たランクより高いときだけ表示されます。';

  @override
  String get guildGiveRankNone => '与えない（貢献度どおり）';

  @override
  String guildGiveRankDone(String name, String rank) {
    return '$nameさんに$rankランクを与えました';
  }

  @override
  String guildGiveRankCleared(String name) {
    return '$nameさんに与えたランクを取り消しました';
  }

  @override
  String get guildPermRanks => 'メンバーランクの付与';

  @override
  String guildHelpChip(int n) {
    return 'ギルドの手伝い $n件';
  }

  @override
  String get guildHelpTitle => 'ギルドの手伝い依頼';

  @override
  String get guildHelpEmpty => 'いま手伝える依頼はありません';

  @override
  String get guildHelpEnough => '手伝えば戦闘力が足ります';

  @override
  String guildHelpReady(int max) {
    return '戦闘力は十分 — $max人そろうか時間になると終わります';
  }

  @override
  String guildHelpShort(String left) {
    return '$left足りません — 一緒に手伝いましょう';
  }

  @override
  String get guildMissionErrSlotDone => 'このミッションは今日すでに出発しました — 同じミッションは1日1回です';

  @override
  String get guildMissionSlotDone => '出発済み';

  @override
  String get guildMissionStart => '出発';

  @override
  String get guildMissionSuccess => '成功';

  @override
  String guildMissionPartial(int p) {
    return '達成 $p%';
  }

  @override
  String get guildMissionChatMine => 'ギルドに手伝いを依頼しました';

  @override
  String guildMissionChatAsk(String name) {
    return '$nameさんがミッションの手伝いを求めています！';
  }

  @override
  String guildLevel(int n) {
    return 'ギルド Lv $n';
  }

  @override
  String guildCoins(int n) {
    return 'コイン $n';
  }

  @override
  String get guildDonate => '出席';

  @override
  String get guildDonateDoneShort => '出席済み';

  @override
  String get guildDonateOk => '出席しました！コインとギルド経験値を受け取りました';

  @override
  String get guildDonateDone => '今日はすでに出席しました';

  @override
  String get guildSkills => 'スキル';

  @override
  String get guildShop => 'ショップ';

  @override
  String get guildSkillAttack => '攻撃力';

  @override
  String get guildSkillHp => '体力';

  @override
  String get guildSkillGold => 'ゴールド獲得';

  @override
  String get guildSkillMaterial => '素材発見';

  @override
  String get guildSkillXp => '経験値';

  @override
  String get guildSkillMission => 'ミッション報酬';

  @override
  String guildSkillHeader(int n) {
    return '残りスキルポイント $n';
  }

  @override
  String get guildSkillNote =>
      'メンバー全員の狩り中に適用されます（オフラインのゴールドも含む）。決闘・大会には適用されず、ギルドを抜けると消えます。ギルドレベル +1 = ポイント 1。';

  @override
  String guildSkillValue(String now, String max) {
    return '+$now%（最大 +$max%）';
  }

  @override
  String get guildSkillNoPoints => 'スキルポイントが残っていません';

  @override
  String get guildSkillMax => 'すでに最大段階です';

  @override
  String get guildSkillForbidden => 'マスターのみ操作できます';

  @override
  String get guildSkillReset => 'リセット';

  @override
  String get guildSkillResetBody => 'ギルドスキルをすべてリセットしてポイントを戻しますか？';

  @override
  String get guildShopNote => 'コインはミッション・手伝い・出席・ギルドボス・ギフトで貯まります。';

  @override
  String guildShopMaterials(String h) {
    return '素材セット（狩り$h時間分）';
  }

  @override
  String guildShopFossil(int n) {
    return '化石のかけら $n個';
  }

  @override
  String guildShopFairyDust(int n) {
    return '妖精の粉 $n';
  }

  @override
  String guildShopFairyEgg(int n) {
    return '妖精の卵 $n個';
  }

  @override
  String guildShopSkillShard(String grade, int n) {
    return '$grade万能のかけら $n個';
  }

  @override
  String guildShopLimitDay(int n, int max) {
    return '今日 $n/$max';
  }

  @override
  String guildShopLimitWeek(int n, int max) {
    return '今週 $n/$max';
  }

  @override
  String guildShopBought(String item) {
    return '購入しました：$item';
  }

  @override
  String get guildShopSoldOut => '購入上限に達しました';

  @override
  String get guildShopSoldOutShort => '売り切れ';

  @override
  String get guildShopNoCoins => 'コインが足りません';

  @override
  String get guildTabBoss => 'ボス';

  @override
  String guildBossTitle(int n) {
    return 'ギルドボス · $n段階';
  }

  @override
  String guildBossAttack(int n) {
    return '攻撃する（今日あと$n回）';
  }

  @override
  String get guildBossNote =>
      'ダメージは決闘の防衛チームの戦闘力で決まります（妖精・スキル・装備は含まれません）。体力はギルド全体で共有し、1週間引き継がれます。';

  @override
  String get guildBossNoTeam => 'ボスを攻撃するには成虫が3匹必要です。';

  @override
  String get guildBossNoAttacks => '今日の攻撃回数を使い切りました';

  @override
  String guildBossHit(String d) {
    return 'ダメージ $d';
  }

  @override
  String get guildBossKilled => 'ボス撃破！次の段階へ';

  @override
  String guildBossMine(String d) {
    return '今週の自分のダメージ $d';
  }

  @override
  String guildBossRank(int n) {
    return '今週のギルド順位 $n位';
  }

  @override
  String get guildBossRankNone => 'まだ圏外です — 攻撃すると順位に載ります';

  @override
  String guildBossTopRow(int s, int p) {
    return '$s段階 · $p%';
  }

  @override
  String guildBossLastWeek(int rank, int jelly) {
    return '先週 $rank位 — ゼリー $jelly個';
  }

  @override
  String guildBossClaimed(int n) {
    return 'ゼリーを$n個受け取りました！';
  }

  @override
  String get guildTabWar => 'ギルド戦';

  @override
  String get guildWarBreed => '育成';

  @override
  String get guildWarForge => '製錬';

  @override
  String get guildWarHunt => '狩り';

  @override
  String get guildWarDuel => '決闘';

  @override
  String get guildWarTrain => '修練';

  @override
  String get guildWarBoss => 'ギルドボス';

  @override
  String get guildWarClash => '戦闘力対決';

  @override
  String get guildWarBreedHint =>
      'ペアリングの受け取り・孵化・合成でポイントを獲得。時間のかかる作業ほどポイントが大きく、ゼリーで即完了しても同じように数えます。';

  @override
  String guildWarForgeHint(int n) {
    return '装備を製錬するとポイント（草の葉の装備$n個で1ポイント）。高い等級ほど少し多くもらえます。貯めた化石が力になります。';
  }

  @override
  String get guildWarHuntHint => '精鋭と狩場のボスを倒すとポイント。';

  @override
  String get guildWarDuelHint => '決闘に勝つとポイント。練習決闘は対象外です。';

  @override
  String guildWarDayLeft(String time) {
    return '今日の締め切りまで $time';
  }

  @override
  String guildWarMissionToo(int win, int help) {
    return 'ギルドミッションも毎日ポイント：成功 $win・手伝い $help';
  }

  @override
  String get guildPermWar => '作戦カード・出場順・今日の作戦';

  @override
  String get guildWarTrainHint =>
      '訓練ポイントの割り振り・スキル修練・突破でポイントを獲得。時間のかかる作業ほどポイントが大きく、ゼリーで即完了しても同じように数えます。';

  @override
  String get guildWarBossHint => 'ギルドボスを攻撃するとポイント。';

  @override
  String get guildWarClashHint =>
      '今日はやることがありません！決闘の防衛チーム同士の1対1の対決が自動で行われ、このタブを開くと結果が出ます。';

  @override
  String guildWarTier(String tier, int gr) {
    return '$tierティア · ランクポイント $gr';
  }

  @override
  String get guildWarClosed => 'ギルド戦はまだ始まっていません。';

  @override
  String guildWarOpensOn(String date) {
    return 'ギルド戦は$dateの週から始まります。';
  }

  @override
  String guildWarNeedMembers(int n) {
    return '今週のギルド戦に出るにはメンバーが$n人以上必要です。';
  }

  @override
  String guildWarVs(String name) {
    return 'vs $name';
  }

  @override
  String guildWarDayOf(int d, String theme) {
    return '$d日目 · $theme';
  }

  @override
  String guildWarVsWild(String name) {
    return 'vs $name · 野生ギルド';
  }

  @override
  String guildWarWildBug(String bug) {
    return '野生の$bug';
  }

  @override
  String guildWarCoins(int n) {
    return 'コイン $n';
  }

  @override
  String guildWarMembersToday(int n, int pct) {
    return '今日の参加 $n人 · ギルドポイント +$pct%（1人につき+10%、最大+100%）';
  }

  @override
  String guildWarNeedDays(int need, int n) {
    return '6日のうち$need日以上ポイントを獲得すると報酬がもらえます。現在 $n日（今週の開始後に加入した場合は来週から対象）';
  }

  @override
  String get guildWarCards => '作戦カード';

  @override
  String get guildWarCardFocus => '集中';

  @override
  String get guildWarCardDisrupt => '妨害';

  @override
  String get guildWarCardStakes => '勝負手';

  @override
  String guildWarCardFocusDesc(int pct) {
    return 'その日の自分たちのギルドポイントが$pct%増えます。';
  }

  @override
  String get guildWarCardDisruptDesc =>
      'その日に相手が使ったカードを無効にします。相手がカードを使っていなければ何も起こりません。';

  @override
  String guildWarCardStakesDesc(int n) {
    return 'その日の勝ち点が$n増えます。どちらのギルドでも、その日に勝った方が獲得します。';
  }

  @override
  String get guildWarCardRule =>
      'マスターかサブマスターが2〜6日目から1日を選び、その日が始まる前に使います。1日1枚、種類ごとに週1回です。相手にはその日が始まると見えます。';

  @override
  String guildWarCardOn(int d) {
    return '$d日目に使用';
  }

  @override
  String get guildWarCardFree => 'まだ使っていません';

  @override
  String guildWarCardReplaces(String card) {
    return '$cardカードが外れます';
  }

  @override
  String get guildWarCardClear => 'このカードを外す';

  @override
  String get guildWarPlanSaved => '作戦を保存しました';

  @override
  String get guildWarPlanLate => 'すでに始まった日は変更できません';

  @override
  String get guildWarLineup => '7日目の出場順';

  @override
  String get guildWarLineupHint =>
      'ドラッグして順番を変えます。同じ番号同士が1対1で戦い、相手の順番は結果が出てから見えます。今週が始まった後に加入したメンバーは出場しません。';

  @override
  String get guildWarLineupReset => '戦闘力順にする';

  @override
  String guildWarDayPoints(int n) {
    return '勝ち点$n';
  }

  @override
  String get guildWarNote => '今日の作戦';

  @override
  String get guildWarNoteHint => '今日やることをメンバーに伝えましょう。相手ギルドには見えません。';

  @override
  String get guildWarNoteWrite => '書く';

  @override
  String get guildWarNoteEdit => '編集';

  @override
  String guildWarNoteDay(int d) {
    return '$d日目に投稿';
  }

  @override
  String guildWarMyToday(int n) {
    return '今日の自分のポイント $n';
  }

  @override
  String get guildWarWin => '勝利';

  @override
  String get guildWarLose => '敗北';

  @override
  String get guildWarDraw => '引き分け';

  @override
  String guildWarPoints(int a, int b) {
    return '勝ち点 $a : $b';
  }

  @override
  String guildWarClashResult(int a, int b) {
    return '7日目の対決 $a : $b';
  }

  @override
  String guildWarReward(String result, String items) {
    return '$result報酬 — $items';
  }

  @override
  String guildWarClaimed(String items) {
    return '$itemsを受け取りました！';
  }

  @override
  String duelPickDeployed(int n) {
    return '出陣中 · $n番';
  }

  @override
  String get fairyDexHelp =>
      '妖精図鑑は、これまでに手に入れた妖精を記録します。妖精8種それぞれに2つの項目があります。\n• 等級の点 — その妖精をその等級で初めて手に入れると、その色の点が灯ります。\n• 属性石 — その妖精をその付加能力で初めて手に入れると、その属性石が明るくなります。\n巣で卵を孵化させるか、食べさせて等級が上がると記録され、分解しても記録は残ります。マスを集めるほど下の報酬（妖精の粉・加速器・化石）がもらえます。能力値は上がりません。';

  @override
  String get fairyDexLegendGrades => '等級の点（点灯 = その等級で入手済み）';

  @override
  String get fairyDexLegendSubs => '属性石（明るい = その付加能力で入手済み）';

  @override
  String fairyDexRewards(int n, int max) {
    return '図鑑報酬 · $n/$maxマス';
  }

  @override
  String get fairyDexClaimed => '図鑑報酬を受け取りました！';

  @override
  String get fairyNestPickEgg => '入れる卵を先に選んでください';

  @override
  String get guideTitle => '攻略ガイド';

  @override
  String get guideIntro => '同じ種でも虫ごとに能力が違います。気になる項目をタップして用語の意味を確認しましょう。';

  @override
  String get guideElementTitle => '五行の相性（木・火・土・金・水）';

  @override
  String guideElementBody(String mult) {
    return '虫にはそれぞれ五行属性が一つあります。決闘で相剋の相手にぶつかるとダメージが$mult倍になります。赤い矢印が勝つ向きです。土俵にも五行があり、土俵と同じ五行の虫は体力・攻撃・防御が上がり、土俵が勝つ五行の虫は下がります（決闘は毎戦、大会はウェーブごとに変わります）。';
  }

  @override
  String guideElementLine(String a, String b) {
    return '$aは$bに強い';
  }

  @override
  String get guideSpecialtyTitle => '得意技（戦い方）';

  @override
  String get guideSpecialtyBody => '種ごとに決まった得意技が決闘での戦い方を決めます。';

  @override
  String get guideSpecialtyStrike => '突進して体当たりし、相手をひっくり返します。';

  @override
  String get guideSpecialtyGrip => 'かみついて離さず、相手を押し出します。';

  @override
  String get guideSpecialtyToss => '相手を持ち上げて投げ飛ばします。';

  @override
  String get guideTemperamentTitle => '気質（戦いの傾向）';

  @override
  String get guideTemperamentBody =>
      '気質は決闘での動き方の傾向で、訓練所でどの枠にポイントを多く振れるか（枠の上限）も決めます。';

  @override
  String get guideTempAggressive => '突進が多い攻撃型です。';

  @override
  String get guideTempCautious => '端を避け、相手の突進を横にかわします。';

  @override
  String get guideTempCunning => '横に回り込んで弱点を狙います。';

  @override
  String get guideTempSteadfast => '押されにくい耐久型です。';

  @override
  String get guideTempFickle => 'いろいろな戦法を混ぜて使います。';

  @override
  String guideTrainCapMods(String mods) {
    return '訓練枠の上限：$mods';
  }

  @override
  String get guideSizeTitle => 'サイズ（重さ）';

  @override
  String guideSizeBody(String min, String max) {
    return 'サイズは種ごとの範囲内で決まります。大きいほどペットの能力値が×$min〜×$maxに上がり、決闘では重くなって押されにくく場外に落ちにくくなります（決闘の能力値はサイズに関係ありません）。';
  }

  @override
  String get guidePotentialTitle => 'ポテンシャル（1〜5つ星）';

  @override
  String guidePotentialBody(int perStar, int fodder) {
    return '星が多いほど訓練ポイントが増えます（星1つにつき${perStar}pt）。同じ種$fodder匹を合成すると星が1つ上がります。';
  }

  @override
  String get guideTraitTitle => '血統特性（ペアリングのみ）';

  @override
  String get guideTraitBody =>
      'ペアリングで生まれた虫だけが持てます。野生の虫にはありません。ペット装着時と決闘の両方で効果があります。';

  @override
  String guideTraitEffect(String atk, String hp) {
    return '攻撃 +$atk・体力 +$hp';
  }

  @override
  String get guideBreedTitle => 'ペアリングと遺伝';

  @override
  String guideBreedBody(String el, String tm, String tr) {
    return '同じ種のオス・メスの成虫をペアリングさせると卵が手に入ります。子は親の五行（$el）と気質（$tm）を高い確率で、親の特性（$tr）を受け継ぎます。両親の五行・気質・特性が同じなら子も必ず同じになるので、好みの系統を代々つないでいけます。';
  }

  @override
  String get guideVariantTitle => '色違い個体';

  @override
  String guideVariantBody(
    String wild,
    String breed,
    String parent,
    String gacha,
    String pet,
    String duel,
  ) {
    return 'ごくまれに色の違う虫（レインボー・アルビノ）が出ます。確率は野生 $wild・ペアリング $breed・親が色違いなら $parent・卵ガチャ $gacha。ペット装着で能力値 +$pet、決闘では +$duelです。';
  }

  @override
  String get guideLifeTitle => '成長段階';

  @override
  String get guideLifeBody =>
      '卵 → 幼虫 → さなぎ → 成虫の順に育ちます。卵は自動で孵化器に入って幼虫になり、幼虫からは時間が経つと自然に成虫になります。修練・ペアリング・決闘は成虫だけができます。カマキリ・バッタの仲間・タガメはさなぎにならず脱皮で育ちます(卵 → 若虫 → 脱皮中 → 成虫)。';

  @override
  String get guideDuelTitle => '決闘';

  @override
  String guideDuelBody(int sec, String weak) {
    return '1戦は円形の闘技場で行う$sec秒の1対1の取っ組み合いです。場外・ひっくり返し・気絶で勝ち、時間切れなら残り体力%で判定します。1試合は3匹の勝ち抜き戦です。横・後ろにぶつかるとダメージ×$weak、会心と回避もあります。';
  }

  @override
  String get guideTrainTitle => '訓練所';

  @override
  String guideTrainBody(String perStar, String levels, String bt) {
    return '虫ごとに訓練ポイントが貯まります — ポテンシャルの星1つにつき${perStar}pt · 修練$levelsレベルごとに1pt · 突破段階ごとに${bt}pt。ポイントを下の枠に選んで振ります。枠ごとに上限があり、上限の合計はポイントよりずっと多いので全部は振れません — 何に振るかが戦略です。枠の上限は気質・得意技・血統特性によって虫ごとに違います。';
  }

  @override
  String bugInfoSizeDetail(String mm, String min, String max, String mult) {
    return '${mm}mm（範囲 $min〜$max）・能力値 ×$mult';
  }

  @override
  String get eventHudShort => '王虫\n選抜大会';

  @override
  String fairyStoneName(String stat) {
    return '$statの属性石';
  }

  @override
  String fairyStoneEffect(String stat, String p) {
    return '孵化した妖精の付加能力が$p%の確率で「$stat」になります';
  }

  @override
  String fairyRerollStoneEffect(String stat, String p) {
    return '再抽選した付加能力が$p%の確率で「$stat」になります';
  }

  @override
  String get fairyStoneBuyTitle => '属性石の購入';

  @override
  String get fairyStoneBuyAction => '購入';

  @override
  String get fairyEquippedTag => '装着中';

  @override
  String get fairyMergeEquipped => '同行中の妖精は合成できません';

  @override
  String get fairyAutoMergeDone => '合成結果';

  @override
  String get exchangeToDust => '妖精の粉へ';

  @override
  String get exchangeHintDust => 'ゼリーを妖精の粉に交換します（ゼリー1 = 粉1）';

  @override
  String exchangeGetDust(String amount) {
    return '妖精の粉 $amount を受け取る';
  }

  @override
  String fairyStatRange(String grade, String lo, String hi) {
    return '（$gradeの範囲 $lo〜$hi）';
  }

  @override
  String get fairyStopCompanion => '同行解除';

  @override
  String get fairyHelpTitle => 'ヘルプ';

  @override
  String get fairyHelpGradeHead => '等級別の基本能力範囲（Lv.1）';

  @override
  String fairyHelpGradeLine(String grade, String lo, String hi, String max) {
    return '$grade：$lo 〜 $hi・最大Lv.$max';
  }

  @override
  String fairyHelpLevel(String p) {
    return 'レベルが1上がるごとに能力値がLv.1の値の$pずつ増えます。';
  }

  @override
  String get fairyHelpSubHead => '付加能力（妖精ごとに1つ）';

  @override
  String fairyHelpSub(String p) {
    return '孵化時に下のうち1つが付きます。大きさは基本範囲の$p×能力ごとの比重です。属性石を入れると狙った付加能力が出やすくなります。';
  }

  @override
  String fairyHelpSubLine(String stat, String grade, String lo, String hi) {
    return '$stat：$grade $lo 〜 $hi';
  }

  @override
  String get fairyHelpMergeHead => '合成';

  @override
  String fairyHelpMerge(String n) {
    return '同じ種類・等級$n体 → 1つ上の等級1体。基本・付加能力は新しく決まるので、合成のたびにより良い妖精を狙えます。';
  }

  @override
  String fairyGachaOverflowWarn(String free, String lost) {
    return '妖精ボックスの空きが$free枠なので、卵$lost個は妖精の粉になります。';
  }

  @override
  String fairyOverflowToast(String n, String dust) {
    return 'ボックスが満杯で卵$n個が妖精の粉$dustになりました';
  }

  @override
  String fairyOverflowPop(String dust) {
    return 'ボックス満杯・妖精の粉 +$dust';
  }

  @override
  String fairyMergeInvestedConfirm(String n, String dust) {
    return 'レベルを上げた妖精$n体が素材になります。使った粉のうち$dustが戻ります。合成しますか？';
  }

  @override
  String fairyMergeRefund(String dust) {
    return '妖精の粉$dustが戻りました';
  }

  @override
  String get fairyReleaseHint => '分解する妖精・卵を選んでください。妖精の粉になります。\n（元に戻せません）';

  @override
  String fairyReleasePicked(String n) {
    return '$n個選択';
  }

  @override
  String fairyReleaseAllOf(String grade, String n) {
    return '$gradeすべて（$n）';
  }

  @override
  String get fairyReleaseEquipped => '同行・お手伝い・おつかい中の妖精は分解できません';

  @override
  String fairyReleaseBulkConfirm(String n, String dust) {
    return '$n個を分解して妖精の粉$dustを受け取ります。\n元に戻せません。';
  }

  @override
  String fairyReleaseValuableNote(String n) {
    return 'レベルを上げた妖精、または伝説以上の妖精が$n体含まれています。';
  }

  @override
  String fairyReleaseDone(String dust) {
    return '妖精の粉 +$dust';
  }

  @override
  String get fairyAutoReleaseTitle => '卵の自動分解';

  @override
  String get fairyAutoReleaseOff => 'オフ';

  @override
  String fairyAutoReleaseUpTo(String grade) {
    return '$grade以下';
  }

  @override
  String get fairyAutoReleaseHelp =>
      '新しく手に入る卵のうち、選んだ等級以下はボックスに入れず妖精の粉にします。ギルドショップで買った卵はそのまま入ります。';

  @override
  String fairyAutoReleasePop(String dust) {
    return '卵を自動分解・妖精の粉 +$dust';
  }

  @override
  String fairyAutoReleaseToast(String n, String dust) {
    return '卵$n個を自動分解し、妖精の粉$dustを受け取りました';
  }

  @override
  String exchangeDustLeft(String n) {
    return '本日あと$n';
  }

  @override
  String get exchangeDustCapReached => '本日の交換上限です';

  @override
  String get bugLock => 'ロック';

  @override
  String get bugLocked => 'ロック中';

  @override
  String get bugUnlock => 'ロック解除';

  @override
  String get bugLockedToast => 'ロックしました — 合成・分解の素材に使いません';

  @override
  String get bugUnlockedToast => 'ロックを解除しました';

  @override
  String get disassembleLocked => 'ロック中の虫は分解できません。先にロックを解除してください。';

  @override
  String trainingSumShort(int n) {
    return '訓練 Lv.$n';
  }

  @override
  String get reviewAskTitle => '昆虫チャンプ、楽しんでいますか？';

  @override
  String get reviewAskBody =>
      '少しお時間があれば、ストアにレビューをいただけると一人で作っているゲームの大きな励みになります。\n遊んでくれてありがとう！';

  @override
  String get reviewAskLater => 'あとで';

  @override
  String get trainingNoneShort => '未訓練';

  @override
  String get guildComingSoonTitle => '準備中です';

  @override
  String get guildComingSoonBody => 'ギルドミッション・ギルドボス・ギルドショップ・週間ギルド戦を準備しています。';

  @override
  String get notifChannelName => '報酬のお知らせ';

  @override
  String get notifChannelDesc => '昼・夜の報酬、オフライン報酬が満タンになったときのお知らせ';

  @override
  String get eggOddsTitle => '虫の卵ガチャ確率';

  @override
  String get eggOddsGradeHead => '等級（同じ等級の種はすべて同じ確率）';

  @override
  String get eggOddsPotentialHead => 'ポテンシャル';

  @override
  String eggOddsVariant(String p) {
    return '色違い（レインボー・アルビノ）：$p%';
  }

  @override
  String eggOddsPity(String n, String grade) {
    return '$n回目は等級$grade以上確定';
  }

  @override
  String get eggOddsNote => '確率は1回あたりです。天井の回数はその等級が出たときだけリセットされます。';

  @override
  String eggOddsGradeLine(String grade, String p, String each) {
    return '$grade $p%・種ごとに $each%';
  }

  @override
  String get variantRainbow => 'レインボー';

  @override
  String get variantAlbino => 'アルビノ';

  @override
  String get jellyShortTitle => 'ゼリーが足りません';

  @override
  String get jellyShortBody => 'ショップでゼリーを購入すると、すぐに続けられます。';

  @override
  String get jellyShortGoShop => 'ショップへ';

  @override
  String pvpRefillLimit(int n) {
    return 'ゼリーでの補充は1日$n回までです';
  }

  @override
  String get pvpTicketRefillTitle => 'チケット補充';

  @override
  String pvpTicketRefillBody(int n, int left) {
    return 'ゼリーでチケット$n枚を受け取ります。（本日あと$left回）';
  }

  @override
  String get starterOfferTitle => 'スターターパッケージ';

  @override
  String get starterOfferBody => '1アカウント1回だけ、ショップで一番お得なセットです！';

  @override
  String get starterOfferGo => '見に行く';

  @override
  String mailGrantTitle(String name) {
    return '[運営からの付与] $name';
  }

  @override
  String get mailGrantBody => '運営からの報酬です。受け取るをタップしてください。';

  @override
  String get mailReplyTitle => '[運営からの返信]';

  @override
  String get jellyActExpand => '拡張';

  @override
  String get jellyActCharge => 'チャージ';

  @override
  String get jellyActExchange => '交換';

  @override
  String get jellyActReroll => '再抽選';

  @override
  String eventJellyTicketConfirm(int jelly, int n, int used, int max) {
    return 'ゼリー$jelly個で参加券$n枚をチャージしますか？\n（本日 $used/$max回使用）';
  }

  @override
  String get storageExpandTitle => '採集箱の拡張';

  @override
  String storageExpandConfirm(int jelly, int n) {
    return 'ゼリー$jelly個で採集箱を$n枠増やしますか？';
  }

  @override
  String get fairyBoxExpandTitle => '妖精ボックス拡張';

  @override
  String fairyBoxExpandConfirm(int jelly, int n) {
    return 'ゼリー$jelly個で妖精ボックスを$n枠増やしますか？';
  }

  @override
  String get fairyBoxExpanded => '妖精ボックスが増えました！';

  @override
  String fairyBoxExpandSlots(int n) {
    return '+$n枠';
  }

  @override
  String get breedingExpandTitle => 'ペアリングスロットの拡張';

  @override
  String get incubatorExpandTitle => '孵化器の拡張';

  @override
  String slotExpandConfirm(int jelly) {
    return 'ゼリー$jelly個でスロットを1つ増やしますか？';
  }

  @override
  String get breedingInstantTitle => 'ペアリングを即完了';

  @override
  String breedingInstantConfirm(int jelly) {
    return 'ゼリー$jelly個で今すぐ卵を受け取りますか？';
  }

  @override
  String incubatorInstantConfirm(int jelly) {
    return 'ゼリー$jelly個で今すぐ孵化させますか？';
  }

  @override
  String get breakthroughInstantTitle => '突破を即完了';

  @override
  String breakthroughInstantConfirm(int jelly) {
    return 'ゼリー$jelly個で今すぐ突破を終えますか？';
  }

  @override
  String get evolveAccelTitle => '進化の促進';

  @override
  String evolveAccelConfirm(int jelly, String next) {
    return 'ゼリー$jelly個で今すぐ次の段階（$next）へ進化させますか？';
  }

  @override
  String get forgeExpandTitle => '金床の拡張';

  @override
  String forgeExpandConfirm(int jelly, int n) {
    return 'ゼリー$jelly個で金床を$n枠増やしますか？';
  }

  @override
  String forgeRerollConfirm(int jelly, String option) {
    return 'ゼリー$jelly個で「$option」を再抽選しますか？\n等級・部位はそのままです。';
  }

  @override
  String get forgeUpRushTitle => '工房アップグレードを即完了';

  @override
  String forgeUpRushConfirm(int jelly, String grade) {
    return 'ゼリー$jelly個で$gradeへのアップグレードを今すぐ終えますか？';
  }

  @override
  String exchangeConfirmGold(int jelly, String amount) {
    return 'ゼリー$jelly個で$amountゴールドを受け取りますか？';
  }

  @override
  String exchangeConfirmMaterial(int jelly, String amount) {
    return 'ゼリー$jelly個で素材3種を各$amountずつ受け取りますか？';
  }

  @override
  String exchangeConfirmDust(int jelly, String amount) {
    return 'ゼリー$jelly個で妖精の粉$amountを受け取りますか？';
  }

  @override
  String zoneFellBack(String tier, String zone) {
    return '耐えきれず$tier・$zoneまで後退しました。ボスを再び倒すと戻れます';
  }

  @override
  String abyssFellBack(int floor) {
    return '耐えきれず深淵$floor階へ後退しました。階層ボスを倒すと戻れます';
  }

  @override
  String get abyssFellOut => '耐えきれず深淵から押し出されました。極限の最終ボスを再び倒すと入れます';

  @override
  String get zoneReclaim => '取り戻す必要あり';

  @override
  String get guildNameFallback => 'ギルド';

  @override
  String get guildErrAlreadyInGuild => 'すでにギルドに入っています';

  @override
  String get guildErrNotFound => 'ギルドが見つかりません。解散した可能性があります';

  @override
  String get guildErrNotInGuild => 'ギルドに入っていません';

  @override
  String get guildErrRequestNotFound => 'この加入申請はすでに処理されています';

  @override
  String get guildErrForbidden => 'この操作をする権限がありません';

  @override
  String get guildErrStoreUnavailable => 'ギルド機能が一時的に使えません。しばらくしてからもう一度お試しください';

  @override
  String get guildEmblemPick => 'ギルドの紋章';

  @override
  String get guildEmblemChange => '紋章を変更';

  @override
  String get guildEmblemChanged => 'ギルドの紋章を変更しました';

  @override
  String get guildErrEmblemInvalid => '選べない紋章です';

  @override
  String get guildLeaveCoinsNote =>
      'ギルドコインは保管され、次のギルドに入ると戻ってきます。貢献度と出席表は最初からになります。';

  @override
  String get guildKickCoinsNote => '追放したメンバーの貢献度は失われ、元に戻せません。ギルドコインは本人に残ります。';

  @override
  String get guildReport => 'ギルドを通報';

  @override
  String get guildReportBody => 'このギルドの名前や紹介が不適切な場合は運営にお知らせください。確認のうえ対応します。';

  @override
  String get guildReported => '通報しました。運営が確認します';

  @override
  String get guildDeputyCanAccept => 'サブマスターの加入承認を許可';

  @override
  String get guildSwitchOn => 'オン';

  @override
  String get guildSwitchOff => 'オフ';

  @override
  String get guildRankRookie => '新人';

  @override
  String get guildRankWorker => '働き手';

  @override
  String get guildRankElite => '精鋭';

  @override
  String get guildRankElder => '長老';

  @override
  String guildMyRank(String rank, String points) {
    return '私のランク $rank · 貢献度 $points';
  }

  @override
  String guildRankNext(String rank, String left) {
    return '$rankまであと $left';
  }

  @override
  String get guildRankMax => '最高ランクです';

  @override
  String get guildPermsTitle => '役職ごとの権限';

  @override
  String get guildPermAccept => '加入申請の承認・拒否';

  @override
  String get guildPermKick => '追放';

  @override
  String get guildPermSettings => '紹介・加入方式';

  @override
  String get guildPermSkills => 'ギルドスキルの割り振り・初期化';

  @override
  String get guildPermRoles => '役職の任命・委任';

  @override
  String guildPermDeputyNote(String state) {
    return 'サブマスターの加入承認はマスターが許可した場合のみです(現在: $state)。';
  }

  @override
  String get guildPermRanksNote =>
      'メンバーランクはこのギルドで獲得したコイン（貢献度）で自動的に上がり、マスター・サブマスターがより高いランクを与えることもできます。表示のみで、特典・権限はありません。ギルドを抜けると貢献度とともに消えます。';

  @override
  String get guildRecruitingTitle => 'メンバー募集中のギルド';

  @override
  String get guildSearchResultTitle => '検索結果';

  @override
  String get guildRecruitingEmpty => '募集中のギルドがありません — 自分で作ってみましょう！';

  @override
  String get guildAttendTitle => '出席カード';

  @override
  String guildAttendNote(int cycle) {
    return '出席した日ごとに1マス埋まります(休んでも続きから)。$cycleマス埋めると1日目に戻ります。ギルドを移ると最初からです。';
  }

  @override
  String guildAttendDay(int day) {
    return '$day日目';
  }

  @override
  String guildAttendProgress(int n, int cycle) {
    return '$n / $cycleマス';
  }

  @override
  String guildAttendDaily(int coins, int exp) {
    return '毎日: コイン$coins · ギルド経験値$exp';
  }

  @override
  String get guildAttendBigNote => '7日目ごとに大きな報酬(コイン · 化石 · 妖精の粉)';

  @override
  String get guildAttendButton => '今日の出席';

  @override
  String get guildAttendDoneToday => '今日は出席済み — また明日';

  @override
  String guildAttendGot(int day) {
    return '$day日目 出席！';
  }

  @override
  String guildMemberContribution(String n) {
    return '貢献度 $n';
  }

  @override
  String guildMemberLevel(int lv) {
    return 'キャラクター Lv $lv';
  }

  @override
  String get guildMemberPets => '装備中の昆虫';

  @override
  String get guildMemberTeam => '決闘の防衛チーム';

  @override
  String get guildMemberEquip => '装備';

  @override
  String get guildMemberFairy => '同行の妖精';

  @override
  String get guildMemberSkills => '装備スキル';

  @override
  String get guildMemberNone => 'なし';

  @override
  String get guildMemberNoSave => 'このメンバーの詳細を読み込めません';

  @override
  String get guildMemberFailed => 'メンバー情報を読み込めませんでした';

  @override
  String get guildMissionOwnerTag => '出発者';

  @override
  String get guildMissionTeamTitle => '参加中のメンバー';

  @override
  String get guildMissionRewardSuccess => '成功報酬';

  @override
  String guildMissionExpShort(int n) {
    return 'ギルド経験値 $n';
  }

  @override
  String guildMissionEggChance(String pct) {
    return '妖精の卵 $pct%';
  }

  @override
  String guildMissionFailRule(int pct) {
    return '失敗時: 報酬 × 達成率 × $pct%';
  }

  @override
  String guildMissionHelperRule(int pct, int coins) {
    return '手伝った仲間: 自分の狩場基準で素材・化石$pct% + コイン$coins';
  }

  @override
  String get chatTabAll => '全体';

  @override
  String get chatTabGuild => 'ギルド';

  @override
  String get trainSlotHp => '体力';

  @override
  String get trainSlotPush => '押し出す力';

  @override
  String get trainSlotMass => '体格';

  @override
  String get trainSlotTech => '得意技';

  @override
  String get trainSlotGrit => '根性';

  @override
  String get trainSlotCommand => '指揮';

  @override
  String trainCommandEffect(String stat, String per, String total) {
    return '1pt チーム全体 $stat $per · この虫のオーラ $total';
  }

  @override
  String get trainCommandNoRole => '役割のない種なのでオーラはありません';

  @override
  String get duelRoleAttack => '攻撃型';

  @override
  String get duelRoleDefense => '防御型';

  @override
  String get duelRoleHp => '体力型';

  @override
  String duelRoleChip(String role, String pct) {
    return '$role $pct';
  }

  @override
  String duelTeamAura(String list) {
    return 'チームオーラ: $list';
  }

  @override
  String get duelCommanderBadge => '指揮官';

  @override
  String get duelTeamAuraHelpCommander =>
      '指揮を振った虫は、それぞれ自分の役割のオーラを大きくします（3匹とも）。旗は指揮を一番多く振った虫です。';

  @override
  String get duelTeamAuraTitle => 'チームオーラ';

  @override
  String get duelTeamAuraNone => 'チームオーラ: なし';

  @override
  String get duelTeamAuraHelp => '出場した虫ごとにチーム全体の能力が上がります。';

  @override
  String duelTeamAuraHelpCap(String cap) {
    return '能力ごとに最大 +$cap\n訓練所の「指揮」枠で大きくなります。';
  }

  @override
  String duelTeamAuraHelpRole(String stat) {
    return 'チームの$stat ↑';
  }

  @override
  String get trainWeight => '重さ';

  @override
  String trainPtShort(String n) {
    return '訓練 ${n}pt';
  }

  @override
  String trainPtUsed(String used, String budget) {
    return 'ポイント $used / $budget';
  }

  @override
  String trainPtBonus(String n) {
    return 'ボーナス +$n';
  }

  @override
  String trainPtLeft(String n) {
    return '残りポイント $n';
  }

  @override
  String trainPtFree(String n) {
    return '素材支払い済みのポイント $n — 押すとすぐ無料で振れます';
  }

  @override
  String get trainPtNext => '次の1pt';

  @override
  String get trainPtHowTitle => 'ポイントが増える条件';

  @override
  String trainPtHowLevel(String lv, String k) {
    return '修練 Lv.$lv 到達 → +1 ($kレベルごと)';
  }

  @override
  String trainPtHowLevelCap(String lv) {
    return '修練 Lv.$lv 到達 → +1 (レベル上限 — 先に突破)';
  }

  @override
  String trainPtHowBreak(String n, String pts) {
    return '突破 $n段 → +$pts';
  }

  @override
  String trainPtHowPotential(String pts) {
    return 'ポテンシャル +1★ → +$pts (合成・ペアリング)';
  }

  @override
  String igTrainPtHowGrade(String pts) {
    return '等級が1段階上がると → +$pts (等級アップ)';
  }

  @override
  String get trainPtNoPoints => '残りポイントがありません — 修練・突破・ポテンシャルで増えます';

  @override
  String get trainPtMaxed => 'この枠は最大です';

  @override
  String get trainPtRespecBusy => '振り直し待機中は振れません';

  @override
  String trainPtJobNow(String slot, String n) {
    return '$slot +$n 訓練中';
  }

  @override
  String trainPtEffect(String per, String now) {
    return '1pt $per · 現在 $now';
  }

  @override
  String trainPtPer(String per) {
    return '$per/pt';
  }

  @override
  String trainMassPer(String w, String s) {
    return '重さ $w · 速度 $s';
  }

  @override
  String trainPushPer(String p) {
    return '押す力 $p';
  }

  @override
  String get trainPresetTitle => 'おすすめ配分';

  @override
  String get trainPresetBalanced => 'バランス';

  @override
  String get trainPresetTank => '体力防御';

  @override
  String get trainPresetHeavy => '重量型';

  @override
  String get trainPresetHint => '測定で強かった配分 · ★ この虫の得意技におすすめ';

  @override
  String trainPresetNext(String slot) {
    return '次のおすすめ枠: $slot';
  }

  @override
  String trainPresetFill(String n) {
    return '残り${n}ptをおすすめで埋める';
  }

  @override
  String get trainPresetRespec => 'この配分で振り直す';

  @override
  String get trainPresetFilled => 'おすすめで埋めました';

  @override
  String get trainPresetApplied => 'おすすめ配分を入れました — 適用で確定します';

  @override
  String get trainPresetNoRoom => 'おすすめ枠がすべて満杯です';

  @override
  String get guideTrainPushNote =>
      '押し出す力 — ぶつかった時に相手を押す力です。打撃のひっくり返し・押し、はさみの噛みつき押し、投げの投げる力が強くなります。体格と違い重さ(踏ん張り)は増えません。以前の速度枠のポイントはそのまま押し出す力になりました。';

  @override
  String get guideTrainPresetBody =>
      '訓練所の「おすすめ配分」は測定で強かった配分です(バランス · 体力防御 · 重量型、★ = その虫の得意技におすすめ)。振り直しで一度に入れられ、新しく振る時は次のおすすめ枠を教えてくれます。';

  @override
  String trainTechFlip(String v) {
    return '打撃: ひっくり返し確率 $v';
  }

  @override
  String trainTechBite(String v) {
    return 'はさみ: 噛む力 $v';
  }

  @override
  String trainTechCooldown(String v) {
    return '投げ: クールタイム $v';
  }

  @override
  String trainGritDesc(String th, String uses, String hp) {
    return 'タップ反撃 — ピンチに連打して踏ん張る。しきい値 $th(低いほど簡単) · 1戦 $uses回 · 起き上がり体力 $hp';
  }

  @override
  String trainGritBonusUse(String n) {
    return '${n}ptから1戦 +1回';
  }

  @override
  String get trainBusyNote => '訓練中・振り直し待機中の昆虫は決闘・大会に出られません';

  @override
  String get trainRespec => '振り直し';

  @override
  String trainRespecHint(String n) {
    return '支払い済み ${n}pt の中で配分だけ変えます — 素材は不要';
  }

  @override
  String trainRespecEditTitle(String n) {
    return '新しい配分 — 残り ${n}pt';
  }

  @override
  String get trainRespecApply => 'この配分にする';

  @override
  String trainRespecAskWait(String time) {
    return '新しい配分に変えます。$time 待つ必要があり、その間この昆虫は出場できません。素材は不要です。';
  }

  @override
  String get trainRespecAskFree => '新しい配分に変えます。初回の振り直しなので待ち時間なしで無料です。';

  @override
  String get trainRespecFreeBadge => '初回無料・待ちなし';

  @override
  String trainRespecWaitInfo(String time) {
    return '待機 $time';
  }

  @override
  String trainRespecWaiting(String time) {
    return '振り直し待機中 · $time';
  }

  @override
  String get trainRespecCancel => '待機キャンセル';

  @override
  String get trainRespecCancelAsk => 'キャンセルすると今の配分のままです';

  @override
  String get trainRespecSame => '変更がありません';

  @override
  String get trainRespecDone => '配分を変更しました';

  @override
  String get trainRespecStarted => '振り直しを開始しました';

  @override
  String get trainRespecInstantTitle => '振り直し即完了';

  @override
  String get trainRespecPending => '新しい配分(待機後に適用)';

  @override
  String get trainDuelSummary => '決闘能力値 (訓練・修練反映)';

  @override
  String get trainEditPreview => '編集中 — 変更後はこうなります';

  @override
  String get duelStoneTitle => '決闘石';

  @override
  String get duelStoneElement => '五行石';

  @override
  String get duelStoneTemperament => '気質石';

  @override
  String duelStoneOwned(String n) {
    return '$n個';
  }

  @override
  String get duelStoneChangeElement => '五行を変える';

  @override
  String get duelStoneChangeTemperament => '気質を変える';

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
    return '入手: 精鋭モンスター(五行石 $elite%、放置中は「採集の手」バフ中のみ) · ボス再討伐(五行石 $bossEl% · 気質石 $bossTm%) · 深淵$every階ごとの初到達(五行石 $abEl · 気質石 $abTm) · 「採集の手」で確率×2 · なければゼリー $jEl·$jTm';
  }

  @override
  String duelStoneElemInfo(String win, String lose, String mult) {
    return '$winに与えるダメージ ×$mult · $loseから受けるダメージ ×$mult';
  }

  @override
  String duelStoneTempCaps(String caps) {
    return '訓練枠の上限 $caps';
  }

  @override
  String get duelStoneCurrent => '現在';

  @override
  String get duelStoneHint => '五行・気質を好きな値に変えます(血統特性はそのまま)。変えた値はペアリングでも継承されます。';

  @override
  String get duelStonePickElement => '変える五行を選んでください';

  @override
  String get duelStonePickTemperament => '変える気質を選んでください';

  @override
  String duelStoneAsk(String from, String to, String stone) {
    return '$from → $to に変えますか？$stoneを1個使います。';
  }

  @override
  String duelStoneBuyTitle(String stone) {
    return '$stone購入';
  }

  @override
  String duelStoneBuyBody(String stone, String n) {
    return '$stoneがありません。ゼリー$n個で1個買いますか？';
  }

  @override
  String get duelStoneBuyAction => '購入';

  @override
  String get duelStoneDone => '変更しました！';

  @override
  String duelStonePop(String stone, String n) {
    return '$stone +$n';
  }

  @override
  String trainPtSummaryLine(String used, String budget) {
    return '訓練ポイント $used / $budget';
  }

  @override
  String get trainGoCenter => '訓練所で振る';

  @override
  String get duelClutchHold => '踏ん張れ！';

  @override
  String get duelClutchWake => '立て！';

  @override
  String get duelClutchTapHint => '画面を連打！';

  @override
  String get duelClutchCrisis => 'ピンチ！';

  @override
  String get duelClutchTutorial => '画面を連打して白い線を超えよう';

  @override
  String get duelClutchTapToStart => 'タップでスタート！';

  @override
  String get duelClutchSuccessMark => '成功';

  @override
  String duelClutchChance(int k, int n) {
    return 'チャンス $k/$n';
  }

  @override
  String get duelClutchSaved => '耐えた！';

  @override
  String get duelClutchWoke => '立ち上がった！';

  @override
  String get duelClutchFailed => '失敗…';

  @override
  String duelClutchLeft(int n) {
    return '反撃 $n';
  }

  @override
  String duelClutchPower(String p) {
    return 'タップ力 ×$p';
  }

  @override
  String trainGritPower(String p) {
    return 'タップ力 ×$p';
  }

  @override
  String guideTrainGritPower(String p) {
    return 'タップ力 +$p';
  }

  @override
  String get guideTrainSlotsTitle => '枠ごとの効果（1ptあたり · 基本上限）';

  @override
  String guideTrainSlotLine(String slot, String effect, String cap) {
    return '$slot — $effect · 上限 $cap';
  }

  @override
  String guideTrainGritEffect(String th, String hp) {
    return 'タップ反撃しきい値 −$th · 起き上がり体力 +$hp';
  }

  @override
  String get guideTrainCostBody =>
      'ポイントを初めて振るときだけ素材（キチン・ミネラル・樹液）と訓練時間がかかります（振るほど少しずつ増えます）。時間はゼリーで短縮でき、訓練中の虫は決闘・大会に出られません。';

  @override
  String guideTrainRespecBody(String base, String per, String max) {
    return '振り直し — 支払い済みのポイントの中で配分だけ変えます。素材はかからない代わりに$base分 + 1ptごとに$per分（最大$max時間）待つ必要があり、その間は出場できません。待ち時間はゼリーで短縮できます。';
  }

  @override
  String guideTrainStoneBody(String el, String tm) {
    return '決闘石 — 五行石は五行を、気質石は気質を好きな値に変えます（血統特性はそのまま、変えた値はペアリングでも継承）。精鋭・ボス・深淵で手に入るほか、ゼリーでも買えます（五行石 $el · 気質石 $tm）。';
  }

  @override
  String get guideDuelPower =>
      '戦闘力は実際の勝率を反映します — 攻撃・体力・防御だけでなく、回避・会心・回復力・押し出す力・体格・技・根性も含まれます。戦闘力が2倍なら約67%で勝ちます。';

  @override
  String get guideGearTitle => '装備 — 磨き・星強化';

  @override
  String guideGearPolishBody(
    String fossil,
    String jelly,
    String mult,
    String floor,
    String floorMax,
  ) {
    return '磨き: オプション1行を振り直します。新しい値は必ず今より高くなります（種類が変わったら以前の値を残すこともできます）。費用は化石(等級1段ごとに$fossil個)かゼリー$jelly個、種類を指定すると×$mult。同じ行を磨くたびに費用が×$floorずつ上がります（$floorMax回目からは同じ）。すでに最大の行は磨けません。';
  }

  @override
  String guideGearStarBody(String need, String hours, String per, String max) {
    return '星強化: 同じ部位の装備を星素材にします(金床の星素材ボタン、自動製錬で除外された装備もたまります)。素材が$need個そろうと強化時間(琥珀で$hours時間、低い等級ほど短い)を経て星が上がります(ゼリーで短縮可)。星1つごとにオプション効果+$per(回避除く)、最大$maxつ星。同じ等級の装備に替えると星とためた素材を引き継ぎ、違う等級に替えるとゼロからです。';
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
    return '工房超越: 工房$level等級(最大)で超越すると、装備中と金床の上の装備がすべて消え、工房は草等級からやり直しです。代わりにすべての等級のオプション最大値が段階ごとに+$pct上がります(最大$max段階)。超越には時間がかかり(ゼリーで即完了)、効果は完了して受け取ったときに付きます。超越するほど工房アップグレードのゴールド・時間が段階ごとに上がります。会心率($crit)・回避($evade)・スキル再使用短縮($cd)には装備全体の合計上限があり、超越しても上がりません。その代わり、より少ない部位で上限に届きます。';
  }

  @override
  String get guideHuntTitle => '狩り・ミッション';

  @override
  String get guideHuntDefenseBody =>
      'モンスターの攻撃は狩場ごとに決まっています。体力・打たれ強さ(防御)・回復力を上げると受けるダメージがそのまま減り、同じ狩場で強くなるほど痛くなくなります。ボスで詰まったら、その狩場で強化して再挑戦しましょう。';

  @override
  String guideMissionRewardBody(String minutes, String times) {
    return 'ミッション報酬は今の狩場で$minutes分狩った分(ゴールド・キチン)なので、どの難易度でもちょうどいい大きさです。製錬ミッションのゼリーは1日$times回まで、その後はゼリーなしで次のミッションへ進みます。';
  }

  @override
  String guideMissionSwapBody(String jelly) {
    return 'ミッションが難しければ、タップしてゼリー$jelly個で次のミッションに変えられます(極限に到達済み、または残りの強化が少なければ強化ミッションは無料)。';
  }

  @override
  String get guideTrainLegacyNote =>
      '以前の部位強化・訓練段階は訓練ポイントに移りました。すべての虫が同じ基準(ポテンシャル・修練・突破)でポイントを得て、それより多く振られていた虫は調整され、無料の振り直しが1回付きます。';

  @override
  String get guideClutchTitle => 'タップ反撃（根性）';

  @override
  String guideClutchBody(
    String sec,
    String th,
    String cost,
    String hp,
    String uses,
    String bonus,
  ) {
    return '決闘で負けそうな瞬間（場外に押し出されるとき · ひっくり返されるとき · 体力が0になるとき）に試合が止まり、ゲージが出ます。$sec秒間画面を連打してスコアがしきい値$th以上なら生き残ります — 踏ん張りは最大体力の$costを失って土俵の内側に戻り、起き上がりは体力$hpで立ち上がります。1戦$uses回（根性${bonus}ptから1回追加）。根性枠に振るほどタップ1回の力が強くなり、しきい値が下がり、起き上がり体力が増えます。相手の虫は自動で反撃します。';
  }

  @override
  String get upgradeBuyMax => '最大';

  @override
  String skillGachaConfirm(String times, String jelly) {
    return 'スキルガチャ$times回 — ゼリーを$jelly個使います。';
  }

  @override
  String skillSweepConfirm(String jelly) {
    return '今日の無料掃討は使い切りました。ゼリー$jelly個で掃討しますか？';
  }

  @override
  String get bugGradeLabel => '等級';

  @override
  String get bugRarityLabel => '希少度';

  @override
  String get bugGradeHelp =>
      'この虫1匹の等級です(一般・上級・レア・英雄・伝説)。同じ種のエッセンスで上げられ、高いほど決闘の能力値とペット効果が大きくなります。';

  @override
  String get bugRarityHelp =>
      '虫ごとに決まる希少度です。同じ種でも一般から伝説まで出ます。珍しいほど孵化・ペアリングに時間がかかりますが、ペット効果・ペットパッシブ・決闘の能力が高く、抽出すると養分・エッセンスも多くもらえます。\n\n希少度は宝石(◆)の色、個体等級は名札で表示します — 名前は同じでも別のものです。';

  @override
  String igSpeciesRarity(String grade) {
    return '希少度 $grade';
  }

  @override
  String get eggPickRarity => '希少度';

  @override
  String get igGradeLabel => '等級';

  @override
  String get igDexMaxGrade => '最高等級';

  @override
  String get igQualityTitle => '能力品質';

  @override
  String igQualityAvg(String pct) {
    return '平均 $pct%';
  }

  @override
  String get igQualityHint => '卵の時から決まっています · 等級を上げると各能力を振り直し、良い方が残ります';

  @override
  String get igStatHp => '体力';

  @override
  String get igStatAtk => '攻撃';

  @override
  String get igStatDef => '防御';

  @override
  String get igStatSpd => '速度';

  @override
  String get igStatSize => 'サイズ';

  @override
  String get igStatCrit => '会心';

  @override
  String get igStatEvade => '回避';

  @override
  String get igStatRecovery => '回復力';

  @override
  String get igStatPush => '押し出し';

  @override
  String get igToEssence => 'エッセンスにする';

  @override
  String get igToEssenceEgg => '卵は孵化させるとエッセンスにできます';

  @override
  String get igToEssencePinned => '装備・孵化・訓練・ロック中の昆虫は変換できません';

  @override
  String igToEssenceConfirm(String n, String name) {
    return '$nameのエッセンスを$n個獲得します。この昆虫はいなくなります。';
  }

  @override
  String get igToEssencePotionWarn => 'ポーションで上げた能力が失われます';

  @override
  String igEssenceGot(String name, String n) {
    return '$nameのエッセンス +$n';
  }

  @override
  String get igGradeUp => '等級アップ';

  @override
  String igGradeUpDesc(String name, String have, String need) {
    return '$nameのエッセンス $have / $need';
  }

  @override
  String get igGradeUpMax => '最高等級です';

  @override
  String get igGradeUpEgg => '卵は孵化させると等級を上げられます';

  @override
  String igPotionUse(String n, String have) {
    return '成長ポーション $n個 (所持 $have)';
  }

  @override
  String igPotionHint(String step) {
    return 'ポーション1個ごとに等級アップ後の全能力 +$step点(100点まで)。ポーションの効果は伝説までそのまま残ります。';
  }

  @override
  String igGradeUpDone(String grade) {
    return '$gradeになりました！';
  }

  @override
  String igGradeUpImproved(String n) {
    return '向上した能力 $n個';
  }

  @override
  String get igNoEssence => 'エッセンスが足りません';

  @override
  String get igGradeFailed => '今はできません — 少し後でもう一度お試しください';

  @override
  String get igVaultTitle => '養分・エッセンスの袋';

  @override
  String get igVaultButton => 'エッセンス';

  @override
  String get igVaultEmpty => 'まだ空です。昆虫を抽出すると養分とエッセンスがここに集まります。';

  @override
  String get igVaultHint => '養分は希少度、エッセンスは等級アップに使います(同じ種のみ)';

  @override
  String igPotionOwned(String n) {
    return '成長ポーション $n個';
  }

  @override
  String get igBulkEssence => 'エッセンスへ';

  @override
  String igBulkDone(String n) {
    return '$n匹をエッセンスにしました';
  }

  @override
  String igBulkSkipped(String eggs, String pinned) {
    return '卵$eggs個・保護中$pinned匹はスキップしました';
  }

  @override
  String get igBulkNone => '変換できる昆虫がいません';

  @override
  String get igPotionShopTitle => '成長ポーション';

  @override
  String igPotionBuy(String n) {
    return '$n個購入';
  }

  @override
  String igPotionBuyConfirm(String n, String jelly) {
    return '成長ポーション$n個 — ゼリーを$jelly個使います。';
  }

  @override
  String igPotionBought(String n) {
    return '成長ポーション +$n';
  }

  @override
  String get igPotionDailyLimit => '今日の購入上限に達しました — 明日また買えます';

  @override
  String gachaPityLeftGrade(int n, String grade) {
    return '$n回以内に等級$grade以上確定';
  }

  @override
  String gachaDescGrade(String grade) {
    return '等級$grade以上確定 · 希少度上級以上 · 色違い確率10倍';
  }

  @override
  String get eggOddsIndividualHead => '個体等級';

  @override
  String get eggOddsSpeciesHead => '希少度（種はすべて同じ確率）';

  @override
  String get igFilterTitle => '受け取る希少度を選ぶ';

  @override
  String igFilterSnack(String grade) {
    return '希少度$grade未満は自動で逃がして素材にします';
  }

  @override
  String get igAutoFilterRarity => '対象の希少度';

  @override
  String igAutoFilterGrade(String grade) {
    return '個体等級$grade以下のみ';
  }

  @override
  String igBulkConfirm(String n) {
    return '$n匹をエッセンスにします。この昆虫たちはいなくなります。';
  }

  @override
  String igBulkConfirmTotal(String n) {
    return '獲得エッセンス $n個';
  }

  @override
  String igBulkPotionWarn(String n) {
    return 'ポーションで育てた昆虫が$n匹含まれます — 上げた能力が失われます';
  }

  @override
  String igBulkDoneGain(String n, String e) {
    return '$n匹をエッセンスにしました · エッセンス +$e';
  }

  @override
  String get igPotionShopDescBase => '等級アップ時に入れると全能力がポーション1個につき+3点上がります。';

  @override
  String igPotionLeftToday(String n) {
    return '今日はあと$n個買えます';
  }

  @override
  String boardFewPartial(int n, int full) {
    return '今週このリーグは$n人 — $full人になると昇格と満額報酬が開放されます';
  }

  @override
  String boardFewNoReward(int n, int min) {
    return '今週このリーグは$n人 — $min人未満だと順位報酬はありません';
  }

  @override
  String boardFewMerge(int n, int min) {
    return '今週このリーグは$n人 — $min人未満だと順位報酬がなく、精算時に下のリーグへ合流します';
  }

  @override
  String get leagueRewardsNone => '今の人数では受け取れる順位報酬がありません';

  @override
  String leagueMyMerge(String league) {
    return '▼ 人数が少ないため精算時に$leagueリーグへ合流';
  }

  @override
  String guideDuelLeague(int min, int up, int down, int reward, int full) {
    return 'リーグでは毎週同じリーグ同士で星を競います(勝てばもらえ、負けても減りません)。その週に決闘した人数が$min人以上なら上位$up%昇格・下位$down%降格、$min人未満なら昇格はありません。順位ゼリーは$reward人以上から人数の半分までが受け取り、$full人に満たないと人数に応じて減ります。$reward人未満のリーグは精算時に下のリーグへ合流し、1週休むと1段階下がります。';
  }

  @override
  String get igEssenceWarnTitle => '大切な虫です — 変えると次が失われます';

  @override
  String get igEssenceWarnVariant => '色違い(とても珍しい色)';

  @override
  String igEssenceWarnLevel(String level) {
    return '修練Lv$level';
  }

  @override
  String igEssenceWarnBreak(String tier) {
    return '突破$tier段階';
  }

  @override
  String get igEssenceWarnEnhance => '部位強化';

  @override
  String igEssenceVariantAgain(String name) {
    return '本当に色違いの$nameをエッセンスに変えますか？\n色違いは取り戻せません。';
  }

  @override
  String igNeedMoreEssence(String n) {
    return 'エッセンスがあと$n個必要です';
  }

  @override
  String igRarityBadge(String grade) {
    return '希少度$grade';
  }

  @override
  String disassembleEssenceHint(String name, String n) {
    return '分解の代わりにエッセンスに変えると$nameのエッセンス$n個 — 同じ種の等級上げに使えます。';
  }

  @override
  String get forgeTranscendNotRunning => '進行中の超越はありません — 受け取り済みです';

  @override
  String get forgeTranscendNotReady => '超越はまだ終わっていません';

  @override
  String get guidePotentialTitleGrade => '個体等級（一般〜伝説）';

  @override
  String guidePotentialBodyGrade(int perGrade) {
    return '等級が高いほど能力値が良く、訓練ポイントが増えます（1段階ごとに${perGrade}pt）。同じ種の虫を抽出してエッセンスを集め、等級上げで1段階ずつ上げます。上げるたびに能力値品質を振り直し、良いほうが残ります。';
  }

  @override
  String guideTrainBodyGrade(String perGrade, String levels, String bt) {
    return '虫ごとに訓練ポイントが貯まります — 個体等級1段階ごとに${perGrade}pt · 修練$levelsレベルごとに1pt · 突破段階ごとに${bt}pt。ポイントを下の枠に選んで振ります。枠ごとに上限があり、上限の合計はポイントよりずっと多いので全部は振れません — 何に振るかが戦略です。枠の上限は気質・得意技・血統特性によって虫ごとに違います。';
  }

  @override
  String get guideTrainLegacyNoteGrade =>
      '以前の部位強化・訓練段階は訓練ポイントに移りました。すべての虫が同じ基準(等級・修練・突破)でポイントを得て、それより多く振られていた虫は調整され、無料の振り直しが1回付きます。';

  @override
  String get eventFlyerRule1Grade =>
      '**育てたまま**戦います — 等級・能力値品質・修練・突破・訓練ポイントがすべて反映(決闘と同じ能力値)';

  @override
  String eventNormalizeBodyGrade(int pct) {
    return '決闘と同じ能力値で戦います — 等級・能力値品質・修練・突破・訓練ポイント・特性がすべて反映されます。場外・ひっくり返しで負けると体力が$pct%減って同じウェーブに再挑戦。体力が尽きたら終了です。';
  }

  @override
  String get bugLockedToastGrade => 'ロックしました — 食べさせる・抽出・分解には使いません';

  @override
  String get trainPtNoPointsGrade => '残りポイントがありません — 修練・突破・等級上げで増えます';

  @override
  String get guildWarBreedHintGrade =>
      'ペアリングの受け取り・孵化・等級アップでポイントを獲得。時間のかかる作業ほどポイントが大きく、ゼリーで即完了しても同じように数えます。';

  @override
  String get whatsNew20Grade => '虫ごとに等級(一般〜伝説)がつきました。同じ種の虫をエッセンスに変えて等級を上げましょう';

  @override
  String get whatsNew20Potion => '成長ポーション: 等級アップ時に入れると全能力がポーション1個につき+3点';

  @override
  String get whatsNew20Pet =>
      'ペット効果も虫の等級に従います — 低い等級のペットは弱くなりました。エッセンスで等級を上げると戻ります';

  @override
  String get whatsNew20Gacha => '卵ガチャ: 10回以内に英雄以上、50回以内に伝説確定';

  @override
  String get whatsNew20Transcend =>
      '工房超越に時間がかかり(ゼリーで即完了)、超越後の工房等級アップは段階ごとに高くなります';

  @override
  String get whatsNew20StarCarry => '同じ等級の装備に替えると星を引き継ぎます';

  @override
  String get whatsNew20Power => '採集箱で虫ごとの決闘戦闘力が見えます';

  @override
  String get whatsNew20League => 'リーグ順位表に今週の人数に合わせた報酬・昇格区間が表示されます';

  @override
  String get whatsNew20Nymph => 'カマキリ・バッタ類・タガメはさなぎにならず、若虫→脱皮で育ちます';

  @override
  String get hiddenStatValue => '??';

  @override
  String get eggStatsHidden => '孵化すると公開されます';

  @override
  String eggSizeHidden(String min, String max) {
    return '??mm（範囲 $min〜$max）';
  }

  @override
  String eggToIncubator(String time) {
    return '孵化器に入れる · $time';
  }

  @override
  String eggIncubatorFullExpand(String n) {
    return '孵化器がいっぱい · ゼリー$nで1枠拡張';
  }

  @override
  String eggIncubatorFullWait(String time) {
    return '孵化器がいっぱい · 次の卵まで $time';
  }

  @override
  String get rarityFilterButton => '受け取る希少度';

  @override
  String get rarityFilterAll => 'すべての虫';

  @override
  String rarityFilterAtLeast(String grade) {
    return '希少度$grade以上';
  }

  @override
  String rarityFilterOnly(String grade) {
    return '$gradeの虫のみ';
  }

  @override
  String get rarityFilterHint =>
      '虫ごとに決まった希少度で絞り込みます。個体の等級とは関係ありません。すでに持っている昆虫には影響しません。';

  @override
  String get storageViewButton => '表示';

  @override
  String get storageViewTitle => '採集箱の表示を絞り込む';

  @override
  String get storageViewHint => '表示だけを絞り込みます。昆虫はそのままです';

  @override
  String get storageViewAll => 'すべて';

  @override
  String get storageViewStage => '段階';

  @override
  String get storageViewStageEgg => '卵';

  @override
  String get storageViewStageAdult => '成虫';

  @override
  String get storageViewStageOther => '幼虫・蛹';

  @override
  String get storageViewGrade => '個体等級';

  @override
  String storageViewGradeAtLeast(String grade) {
    return '$grade以上';
  }

  @override
  String get storageViewSpecies => '種';

  @override
  String get storageViewReset => 'リセット';

  @override
  String storageViewCount(String shown, String total) {
    return '$shown/$total匹';
  }

  @override
  String get storageViewEmpty => '条件に合う昆虫がいません。\n表示の条件を変えてみてください。';

  @override
  String get passiveCardTitle => 'ペットパッシブ';

  @override
  String get passiveCardHint => '虫の等級と希少度で大きくなります。';

  @override
  String get passiveNone => 'パッシブなし';

  @override
  String get passiveReroll => 'パッシブ再抽選';

  @override
  String get passiveRerollDesc =>
      'パッシブの能力値を再抽選します。どの能力か（種類）はそのままです。\n新しい値を選んでも選ばなくてもコストは消費されます。';

  @override
  String passiveRerollCurrent(String value) {
    return '現在の値: $value';
  }

  @override
  String passiveRerollEssence(String n) {
    return 'エッセンス $n';
  }

  @override
  String passiveRerollEssenceHave(String name, String have) {
    return '$nameのエッセンス 所持 $have';
  }

  @override
  String get passiveRerollJellyConfirm =>
      'ゼリーでパッシブの能力値を再抽選しますか？\n現在の値を維持してもゼリーは消費されます。';

  @override
  String get passiveRerollJellyAction => '再抽選';

  @override
  String get passiveRerollPickTitle => '値を選んでください';

  @override
  String get passiveRerollNow => '現在の値';

  @override
  String get passiveRerollNew => '新しい値';

  @override
  String get passiveRerollTakeNew => '新しい値に';

  @override
  String get passiveRerollKeep => '現在の値を維持';

  @override
  String get passiveRerollPaid => 'コストはすでに消費されました。';

  @override
  String get passiveRerollNoEssence => 'エッセンスが足りません';

  @override
  String get passiveRerollEgg => '孵化してから再抽選できます';

  @override
  String get dexPassiveV2 => 'ペットパッシブは個体ごとに違います（個体等級・希少度で大きくなります）';

  @override
  String dexPassiveLegacy(String kind) {
    return 'アップデート前の虫: $kind';
  }

  @override
  String get storageViewPassive => 'パッシブの種類';

  @override
  String get storageViewRole => '決闘の役割';

  @override
  String get duelTeamAuraMaxed => '（最大）';

  @override
  String igGradeUpPassive(String kind, String from, String to) {
    return 'ペットパッシブ $kind $from → $to';
  }

  @override
  String get guidePassiveTitle => 'ペットパッシブ';

  @override
  String guidePassiveBody(String grade, String rarity, String roll) {
    return 'ペットとして装備した虫だけが狩りの能力を1つ上げます（同じ種類を複数装備すると合算）。どの能力か（種類）は虫ごとに違います。\n大きさ = 個体等級（$grade）× 希少度（$rarity）× 生まれつきの強さ（$roll〜100%）。等級を上げると大きくなり、正確な値は孵化後に見えます。';
  }

  @override
  String guidePassiveReroll(String essence, String jelly) {
    return '再抽選: その種のエッセンス$essence個またはゼリー$jelly個で大きさを決め直し、新しい値と今の値から選びます。種類は変わりません。';
  }

  @override
  String get guideAuraTitle => 'チームの役割・指揮';

  @override
  String get guideAuraBody =>
      '種ごとに決闘の役割（攻撃型・防御型・体力型）があります。3匹の決闘に出た虫ごとにチーム全体の役割の能力が上がります（大会にはありません）。';

  @override
  String guideAuraSize(String base, String perPoint, String cap) {
    return '虫1匹 = 個体等級の基本 $base + 訓練「指揮」1ポイントごとに $perPoint。チーム合計は能力ごとに最大 $cap — 1つの役割だけでそろえると上限に届くので、役割を混ぜて組みましょう。';
  }

  @override
  String get whatsNew21Grade =>
      '野生・ペアリングの卵はすべて一般等級です。エッセンスで等級を上げて育てましょう（コストを4・4・5・6に引き下げ）';

  @override
  String get whatsNew21Passive =>
      'ペットパッシブが個体等級・希少度に応じて大きくなります — アップデート前の虫はほとんど下がったため、虫ごとに無料再抽選5回をお渡しします';

  @override
  String get whatsNew21Egg =>
      '卵はペットにできません（装備していた卵は外し、別の虫で埋めます）・卵の能力は孵化時に公開されます';

  @override
  String get whatsNew21Aura =>
      '決闘のチーム役割オーラと訓練「指揮」枠を追加 — すべての虫の振り直しが1回無料（待ち時間なし）';

  @override
  String get whatsNew21Train => '修練のコストが上がりました（高いレベルほど多く）';

  @override
  String get whatsNew21Duel => '打撃の得意技を調整し、種ごとの決闘倍率を合わせ直しました';

  @override
  String get whatsNew21Gear => '装備「スキルクールタイム短縮」オプション・星素材の繰り越し・妖精再抽選の属性石';

  @override
  String get whatsNew21Buff =>
      'バフがアプリを閉じている間も適用されます · 「採集の手」はレア素材(属性石・決闘石・成長ポーション)も2倍 · 無料で発動するときは1分待ちます(ゼリー・無限バフパスは即時)';

  @override
  String get whatsNew21Stats =>
      'ゴールド・経験値・会心ダメージのボーナスが加算から乗算になり強くなります · 装備・妖精の会心ダメージは表示のみ1/10(効果は同じか強い) · ホームの戦闘力にスキル・妖精・図鑑・回避・回復を反映';

  @override
  String get whatsNew21Badge => '大会バッジが金・銀・銅・入賞・参加に分かれます';

  @override
  String passiveRerollFree(String n) {
    return '無料再抽選（残り$n回）';
  }

  @override
  String passiveRerollFreeHint(String n) {
    return '1.0.21より前からいる虫はパッシブの大きさを無料で$n回再抽選できます。';
  }

  @override
  String passiveRerollTitleBug(String name) {
    return '$nameのパッシブ再抽選';
  }

  @override
  String get eggUnequipAutoToast => '装備していた卵を外し、別の虫をペットにしました';

  @override
  String get respecGift1021Toast => '1.0.21記念 — すべての虫の振り直しが1回無料です（待ち時間なし）';

  @override
  String get dexBestRarity => '最高の希少度';

  @override
  String rarityUpBtn(int have, int need) {
    return '希少度を上げる $have/$need';
  }

  @override
  String get rarityUpTitle => '希少度を上げる';

  @override
  String rarityUpConfirm(int n, String grade, String next) {
    return '同じ種・希少度$gradeの虫$n匹を素材にして希少度$nextに上げます。\n素材の虫はいなくなります（育てた虫・等級を上げた虫・ガチャ産・装備中・ロック中の虫は使いません）。';
  }

  @override
  String rarityUpNeed(int need, String grade, int have) {
    return '同じ種・希少度$gradeの虫が$need匹必要です（今$have匹・育てた虫・等級を上げた虫・ガチャ産・装備中・ロック中の虫は素材になりません）';
  }

  @override
  String rarityUpDone(String grade) {
    return '希少度が$gradeに上がりました！';
  }

  @override
  String get rarityUpMax => 'すでに最高の希少度です';

  @override
  String get rarityUpGo => '上げる';

  @override
  String arenaName(String arena) {
    return '$arenaの土俵';
  }

  @override
  String arenaBugUp(String el, String pct) {
    return '$elの虫 +$pct%';
  }

  @override
  String arenaBugDown(String el, String pct) {
    return '$elの虫 −$pct%';
  }

  @override
  String get arenaStatsNote => '（体力・攻撃・防御）';

  @override
  String get arenaPerBoutHint => '1戦目の土俵です — 毎戦変わります';

  @override
  String get igLegacyRoll => '取り逃した能力ロール';

  @override
  String igLegacyRollDesc(int n) {
    return '旧ルールで等級が上がったため能力品質を振れなかった分です — 無料で$n回振れます（良い方だけ残ります）';
  }

  @override
  String get igLegacyRollGo => '振る';

  @override
  String get polishMaxed => 'この行はすでに最大です';

  @override
  String get rarityUpFodderHead => '素材になる虫';

  @override
  String polishJellyConfirm(int jelly) {
    return 'ゼリー$jelly個でこの行を磨きますか？新しい値は必ず今より高くなります。';
  }

  @override
  String get polishApplied => 'オプションが良くなりました！';

  @override
  String get polishChanged => 'その間に装備が変わったため新しい値を反映できませんでした（費用は支払い済みです）';

  @override
  String get igNoPotion => '成長ポーションが足りません';

  @override
  String get igLegacyRollNone => '無料ロールは残っていません';

  @override
  String get passiveRerollNoFree => '無料再抽選を使い切りました';

  @override
  String get passiveRerollPending => '前の再抽選の結果を先に選んでください';

  @override
  String passiveRerollRange(String min, String max) {
    return '種類はそのまま・大きさを$min〜$maxの間で振り直します';
  }

  @override
  String passiveRerollMaxNow(String max) {
    return '今の等級・希少度での最大 $max';
  }

  @override
  String igLegacyRollAllPotions(int n, String total) {
    return '「$n回まとめて」はポーションを合計$total個使います';
  }

  @override
  String get duelOfferExpired => '対戦相手が変わりました — もう一度バトル開始を押してください';

  @override
  String get duelTeamInvalid => '出場する虫を選び直してください（成虫のみ・3匹）';

  @override
  String get trainAlreadyDone => 'すでに終わっています';

  @override
  String get trainMaxAction => '最大';

  @override
  String trainMaxSnack(int n) {
    return '修練 +$nレベル！';
  }

  @override
  String igLegacyRollAll(int n) {
    return '$n回まとめて';
  }

  @override
  String get breedingExpandedSnack => 'ペアリング枠を増やしました';

  @override
  String get maxShort => '最大';

  @override
  String get whatsNew22Rarity =>
      '希少度が虫ごとに決まります — 同じ種でも一般〜伝説が出ます。持っていた虫も希少度とパッシブの種類が新しく決まりました';

  @override
  String get whatsNew22RarityUp =>
      '希少度アップ: 同じ種・同じ希少度の虫3匹で1段階上げます。採集箱では宝石(◆)が希少度、緑の矢印が「上げられる」印で、まとめて自動で上げることもできます';

  @override
  String get whatsNew22Arena =>
      '土俵に五行が付きました — 同じ五行の虫 +10%、土俵が勝つ五行の虫 −10%（決闘は相手を選ぶとき、大会はウェーブごとに決まります）';

  @override
  String get whatsNew22LegacyRoll =>
      'アップデート前から高い等級だった虫は、取り逃した能力ロールを無料で受け取れます（虫の詳細 → 等級）';

  @override
  String get whatsNew22Polish => '装備の磨きは必ず良い値になります（磨くほど費用が上がります）';

  @override
  String get whatsNew22Convenience =>
      '決闘チケットの無料チャージは満タンまで · 訓練配分の＋/－は長押しで連続 · 修練に「最大」ボタン · はみ出す文字と案内文を整理';

  @override
  String get whatsNew22Power =>
      '種ごとの決闘倍率を均等に合わせ直したため、戦闘力の数字がほとんど上がります（勝率の計算はそのまま）';

  @override
  String get igLegacyRollDone => '能力品質が上がりました';

  @override
  String igLegacyPotionHint(String n) {
    return '成長ポーション1個ごとに振った後すべての能力 +$n点（100まで） — 値は下がりません';
  }

  @override
  String get fairyErrBoxMax => '妖精ボックスはすでに最大です';

  @override
  String get fairyErrNestBusy => '巣にはすでに卵があります';

  @override
  String get fairyErrNoEgg => '妖精の卵がありません';

  @override
  String get fairyErrNoStone => 'その属性石がありません';

  @override
  String get fairyErrNestEmpty => '巣は空です';

  @override
  String get fairyErrNotReady => 'まだ孵化していません';

  @override
  String get fairyErrAlreadyReady => 'すでに孵化しました — 受け取ってください';

  @override
  String get fairyErrNoAccel => '加速器がありません';

  @override
  String get fairyErrNoFairy => '妖精が見つかりません — 画面を開き直してください';

  @override
  String get fairyErrCompanion => '同行・お手伝い・おつかい中の妖精は合成・分解できません';

  @override
  String get fairyErrMismatch => '同じ種類・同じ等級の妖精同士でのみ合成できます';

  @override
  String get fairyErrMaxGrade => 'すでに最高等級です';

  @override
  String get fairyErrMaxLevel => 'すでに最高レベルです';

  @override
  String get fairyErrRerollPending => '先に前回の再抽選の結果を選んでください';

  @override
  String get skillErrAlreadyOwned => 'すでに解放したスキルです';

  @override
  String get skillErrNotOwned => '先にスキルを解放してください';

  @override
  String get skillErrMaxLevel => 'すでに最高レベルです';

  @override
  String get skillErrNotReady => 'まだ修練が終わっていません';

  @override
  String get skillErrMaxGrade => '最高等級はこれ以上上げられません';

  @override
  String get skillErrNoFree => '今日の無料ガチャはもう使いました';

  @override
  String get injuryHealNotInjured => 'すでに回復しています';

  @override
  String get injuryHealNetwork => '大会のケガはサーバーに接続中のみ回復できます。しばらくしてからお試しください';

  @override
  String injuryHealAll(Object n) {
    return 'すべて回復・ゼリー$n';
  }

  @override
  String get injuryHealAllLabel => 'すべて回復';

  @override
  String injuryHealAllConfirm(Object count, Object n) {
    return '虫$count匹をゼリー$n個ですべて今すぐ回復しますか？';
  }

  @override
  String injuryHealAllDone(Object count) {
    return '$count匹を回復しました';
  }

  @override
  String fairyLevelUpMax(Object lv) {
    return 'Lv.$lvまで';
  }

  @override
  String fairyLevelUpMaxDone(Object lv) {
    return 'Lv.$lvまで上げました';
  }

  @override
  String gachaDrawMany(Object count, Object n) {
    return '$count回引く・ゼリー$n';
  }

  @override
  String gachaDrawManyTitle(Object count) {
    return '$count回引く';
  }

  @override
  String gachaDrawManyConfirm(String n, String count) {
    return 'ゼリー$n個で卵を$count個まとめて引きますか？\n確率・天井は1回ずつ引くときと同じです。';
  }

  @override
  String gachaStorageNeed(Object count, Object free) {
    return '採集箱の空きが$count枠必要です(今$free枠)';
  }

  @override
  String get rarityAutoTitle => '希少度の自動アップ';

  @override
  String rarityAutoBody(String ups, String fodder) {
    return '同じ種・同じ希少度の虫を集めて希少度を上げます。\nアップ$ups回・素材として消える虫$fodder匹';
  }

  @override
  String get rarityAutoSafe =>
      '育てた・ロックした・装備中・等級を上げた・ガチャ出身の虫は素材にしません。大事な虫から上げます。';

  @override
  String get rarityAutoRun => '自動で上げる';

  @override
  String get rarityAutoShowList => '上げられる虫を見る';

  @override
  String rarityAutoDone(Object ups) {
    return '希少度を$ups回上げました';
  }

  @override
  String get rarityAutoNone => '今、希少度を上げられる虫はいません';

  @override
  String get storageViewRarity => '希少度';

  @override
  String storageViewRarityAtLeast(Object grade) {
    return '◆$grade以上';
  }

  @override
  String get storageViewRarityUp => '希少度アップ可能';

  @override
  String incubatorAutoPlace(Object n) {
    return '良い卵から入れる($n)';
  }

  @override
  String incubatorAutoPlaced(Object n) {
    return '卵を$n個孵化器に入れました';
  }

  @override
  String get whatsNew22Convenience2 =>
      '卵10回ガチャ · 回復室「すべて回復」 · 孵化器「良い卵から入れる」 · 妖精のレベルを一気に上げる · 狩りの強化「根性」を「体力」に改名';

  @override
  String get guideRarityTitle => '昆虫の希少度（一般〜伝説）';

  @override
  String guideRarityBody(String wild, String gacha) {
    return '希少度は種ではなく昆虫ごとに決まります。同じ種でも一般から伝説まであります。希少度は宝石（◆）の色、個体等級は名札で表示されます。\n野生・ペアリング：$wild\n卵ガチャ：$gacha';
  }

  @override
  String guideRarityEffect(String hunt, String duel) {
    return '希少度が高いほど、ペットとして装備したときの狩り貢献が大きくなり（$hunt）、決闘・大会の体力・攻撃・防御が上がります（伝説 $duel）。餌にしたときに得られるエッセンスも多くなり、孵化・ペアリングの時間は長くなります。';
  }

  @override
  String guideRarityUp(String n) {
    return '希少度アップ：同じ種・同じ希少度の昆虫$n匹を素材にすると1段階上がります（伝説まで）。育てた能力値はそのままです。装備中・孵化中・訓練中・ロック中の昆虫、色違い・育成済みの昆虫は素材にしません。';
  }

  @override
  String guidePotionCost(String costs, String max, String bonus) {
    return '等級アップに必要な同種のエッセンス：$costs（一般→上級から順に）。成長ポーションは1回に$max個まで一緒に使え、1個につき新しく振った能力値品質に+$bonus点加わります（100点まで）。';
  }

  @override
  String guidePotionCostFeed(String costs, String max, String bonus) {
    return '等級アップに必要なその種のエッセンス：$costs（一般→上級から順に）。成長ポーションは1回に$max個まで一緒に使え、1個につき新しく振った能力値品質に+$bonus点加わります（100点まで）。';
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
    return '成長ポーションはゼリー$jelly個で1日$daily個まで買えます。無料では精鋭（$elite）、ボス初撃破（$bossFirst個）、ボス再撃破（$bossChance）、その日最初のミッション、深淵$every階ごと（$abyss個）で手に入ります。精鋭・ボスの確率ドロップは1日$cap個までで、「採集の手」が有効なら確率×$multです。';
  }

  @override
  String get guideZoneTitle => '狩場・ボス・難易度・深淵';

  @override
  String guideZoneBody(String zones, String kills, String mins) {
    return '難易度（やさしい・ふつう・むずかしい・極限）ごとに狩場$zonesか所と最終ボスがあります。狩場でモンスターを$kills匹倒すとボス挑戦が開き、ボスを倒すと次の狩場へ進みます。狩場を初めてクリアすると、その狩場の$mins分ぶんのゴールドがもらえます。';
  }

  @override
  String get guideZoneFall =>
      'ボス挑戦に失敗すると、その狩場のゲージが空になります。今行ける一番高い狩場で通常モンスターに倒されると1つ下の狩場に下がります（ボス挑戦は開いたまま）。そのボスを再び倒すと戻れます。狩場1ではゲージが空になるだけです。';

  @override
  String guideZoneTier(String hours, String bonus) {
    return '初めての難易度に入ると、強化・レベル・ゴールド・一般素材が最初からになります（ゼリー・化石・昆虫・装備・スキル・図鑑はそのまま）。一度行った難易度はロードマップから自由に行き来できます。アプリを閉じている間も最大$hours時間ぶんの狩り報酬がたまり、起動中に倒したゴールドには+$bonusが付きます。';
  }

  @override
  String guideAbyssBody(String every, String fossil, String top) {
    return '深淵：極限の最終ボスを倒すと開く終わりのない階層です。階ごとにモンスターが強くなり、ゴールドも増えます。$every階ごとに初めて到達すると化石$fossil個・スキルのかけら・決闘石・成長ポーションがもらえます。毎週月曜午前9時（KST）に1階から再スタートし、週間ランキング上位はゼリーがもらえます（1位$top個）。 その週に登った人が少ないと順位ゼリーも減ります。10階ごとに深淵の祝福カード3枚から1枚を選び、その週の深淵だけで使えます。';
  }

  @override
  String get guideBuffTitle => 'バフ';

  @override
  String guideBuffBody(String dur, String max) {
    return '1回つけるごとに$dur分延び、最大$max時間までたまります。アプリを閉じている間（放置報酬）も終了時刻まで適用されます。';
  }

  @override
  String guideBuffFree(String wait, String cd, String daily, String jelly) {
    return '無料でつける：$wait秒待つとつきます。同じバフは$cd時間後に再び無料でつけられ、無料は1日合計$daily回までです。それ以外はゼリー$jelly個ですぐにつけられます。';
  }

  @override
  String get guideSkillTitle => 'キャラクタースキル';

  @override
  String guideSkillBody(String n, String first, String max) {
    return 'スキルは$n種（一般・レア・英雄・伝説）で、アクティブ・パッシブが同じ枠を使います。枠は最初$firstつで、新しい難易度に初めて行くたびに増え、最大$maxつです。スキルは自動で発動し、自分で押すとタイミングボーナスがあります。狩り専用で、決闘・大会には入りません。';
  }

  @override
  String guideSkillGrow(String unlock, String ratio) {
    return 'そのスキルのかけら（$unlock）で解放し、かけらと時間で修練（レベルアップ）します。同じ等級のかけら$ratio個で1段階上の等級の万能のかけら1個を作る昇級もあります。万能のかけらはその等級のどのスキルにも使えます。';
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
    return 'かけらはボス初撃破（$first個確定）、ボス再撃破（$repeatの確率）、精鋭（$eliteの確率）で出ます。スキルガチャは1日$freeDraw回無料、その後はゼリー$jelly個で1スキルのかけら$shards個、$pity回目は伝説確定です。ボス掃討は倒したことのある最高難易度基準のかけらを確定でくれ、1日$freeSweep回無料です。';
  }

  @override
  String get guideDexTitle => '昆虫図鑑';

  @override
  String guideDexBody(String lv) {
    return '種ごとに発見（入手した）・制覇（修練$lvレベルまで育てた）・色違い（色違い個体を入手した）の3つがあり、すべて埋めると収集完了（👑）です。昆虫を分解したり抽出しても記録は残ります。';
  }

  @override
  String guideDexReward(String atk, String hp, String gold, String bosses) {
    return '図鑑を20種まで埋める間にゴールド・化石がもらえ、20種すべて埋めるとゼリーももらえます。制覇した種ごとに攻撃+$atk・体力+$hp、発見した種ごとにゴールド+$goldが永久に付きます（20種まで）。ボス収集は難易度ごとに別に数えます。集めるほど化石がもらえ、全$bosses体を集めるとゼリーももらえます。';
  }

  @override
  String get guideStorageTitle => '採集箱の管理';

  @override
  String guideStorageBody(String base, String step, String max) {
    return '採集箱は基本$base枠で、ゼリーで$step枠ずつ最大$max枠まで広げられます。いっぱいになると新しい昆虫は入りません（ゴールド・素材はそのまま入ります）。受け取る希少度を決めると、それより低い昆虫は入らず素材に変わります。';
  }

  @override
  String get guideStorageEssence =>
      'いらない昆虫は分解（素材）するかエッセンスに変えます（幼虫以上のみ）。エッセンスはその種の等級アップに使います。大事な昆虫はロックすれば分解・エッセンス・希少度アップの素材になりません。装備中・孵化中・訓練中の昆虫も変えられません。';

  @override
  String get guideFairyTitle => '妖精';

  @override
  String get guideFairyBody =>
      '妖精は狩りを手伝う仲間です。同行の妖精1体の基本・付加能力とスキルが狩りに加わります（スキルは自動で使います）。妖精は狩りだけを助け、決闘・大会・ギルドボスには入りません。';

  @override
  String guideFairyEgg(String hatch, String elite, String gacha, String pity) {
    return '妖精は妖精の卵を妖精の巣（1枠）で孵化させて手に入れます。孵化時間は$hatchで、加速器で短縮できます。卵はボス初撃破で確定、精鋭撃破で$eliteの確率で出ます。妖精の卵ガチャ（ゼリー$gacha）は$pity回以内に伝説が確定です。卵の等級は最初から決まっていて、種類・付加能力は巣に入れたときに決まります。';
  }

  @override
  String guideFairyStone(String stone, String reroll, String cap) {
    return '卵を巣に入れるときに属性石を一緒に入れると、その付加能力が$stoneの確率で出ます。持っている妖精は再抽選（ゼリー$reroll、1日$cap回）で付加能力と品質を振り直せます。品質は下がらず、気に入らなければ今の値を維持できます。';
  }

  @override
  String guideFairyMerge(
    String merge,
    String mergeEpic,
    String level,
    String maxLv,
    String refund,
  ) {
    return '同じ種類・同じ等級の妖精$merge体を合成すると1等級上の妖精1体になります（英雄→伝説のみ$mergeEpic体）。素材がすべて同じ付加能力ならその付加が引き継がれます。レベルは妖精の粉で上げ（レベルごとに能力値+$level）、等級ごとに最大レベル（$maxLv）が違います。レベルを上げた妖精を合成・分解すると使った粉の$refundが戻ります。';
  }

  @override
  String guideFairyBox(String base, String step, String max, String dex) {
    return '妖精ボックスは妖精と卵を合わせて基本$base枠で、ゼリーで$step枠ずつ最大$max枠まで広げられます。いっぱいになると新しい卵は妖精の粉に変わります。いらない妖精や卵は分解して粉に変え、卵の自動分解をオンにすると選んだ等級以下の新しい卵がすぐ粉になります。妖精図鑑（$dex枠）を埋めるほど粉・加速器・化石がもらえます。';
  }

  @override
  String get whatsNew23RedDot =>
      '逃すと損するものに赤い点が付きます — 今日の無料ガチャ・掃討、空いた孵化器・ペアリング枠、終わった修練・工房・突破、受け取れる図鑑・リーグ報酬、決闘チケット';

  @override
  String get whatsNew23Guide =>
      '攻略ガイドに希少度・成長ポーション・狩場と深淵・バフ・スキル・図鑑・採集箱・妖精の説明が加わりました';

  @override
  String get whatsNew23Mail => 'お昼・夕方の報酬の「もう一度受け取る」を後から郵便でも受け取れます';

  @override
  String get whatsNew23Fix =>
      'iPhoneで一部の画面を閉じられなかった問題を直しました（閉じるボタン）。大会が終わった後も殿堂と次回の案内を見られます';

  @override
  String get whatsNew24Art =>
      '虫の絵を実物に合わせて描き直しました — オオクワガタ・ヒラタクワガタ・フタテンクワガタ・ヒメカブト・オオキバウスバカミキリ・ノコギリカミキリ・コカマキリ・ショウリョウバッタ・シカハナムグリ、種ごとに違う幼虫・蛹、スキン4種';

  @override
  String get whatsNew24Polish =>
      '装備の磨きがずっと安くなりました — 化石コスト60%引き下げ、同じ行を磨くたびの値上がり幅も縮小（7回目から据え置き）';

  @override
  String get whatsNew24Haptic => '設定で振動をオフにできます';

  @override
  String get whatsNew25Polish =>
      '装備オプションの値が小数第1位まで表示されます — 磨きで0.1上がったこともすぐ分かります（例：68.3/69）';

  @override
  String get whatsNew25Trait => 'ペアリングする虫を選ぶとき、血統特性（強靭・猛烈など）が名前で表示されます';

  @override
  String get whatsNew25Fix =>
      '王虫選抜大会のバナーが長くなってずれる問題、決闘の無料チャージボタンの大きさ、設定の攻略ガイドの赤い点が切れる問題を直しました';

  @override
  String get whatsNew26Lab =>
      '研究所が登場しました — ゴールドと素材でじっくり研究する29種の研究で、狩り・育成・決闘を強化します';

  @override
  String get whatsNew26Tabs => '下部タブが2ページになりました — ⇄ボタンで装備・スキル・妖精・研究所を切り替えます';

  @override
  String get whatsNew26Pass =>
      '新商品：研究パス（アプリを閉じている間も研究サンプルが集まり、研究時間−15%）とオールインワンパス（パス4種セット）・昆虫学者パスの放置ゴールドが2倍になりました';

  @override
  String get whatsNew26SexSize => 'メスの虫がメスの絵とメスのサイズで表示されます — 決闘の強さはそのままです';

  @override
  String get whatsNew26Account =>
      'アカウント：iPhoneでもGoogleでログインできます・ログアウトするとこの端末は最初から始まります（進行はアカウントに残り、再ログインで戻ります）';

  @override
  String get whatsNew27Arena =>
      '決闘の土俵が毎戦変わります — 1戦目は相手を選ぶときに表示された土俵、2戦目からは前の戦いと違う土俵です';

  @override
  String get whatsNew27Research => '研究が終わると枠に「研究完了」ボタンが出ます — 押して受け取るとレベルが上がります';

  @override
  String get researchSamples => '研究サンプル';

  @override
  String get researchSlotEmpty => '空き';

  @override
  String researchSlotOpensAt(String tier) {
    return '$tierで解放';
  }

  @override
  String get researchSlotBuy => '解放';

  @override
  String get researchSlotBuyTitle => '研究枠の解放';

  @override
  String get researchSlotBuyBody => 'ゼリーで研究枠を1つ追加します（永久）。';

  @override
  String researchSlotsTitle(String n, String max) {
    return '研究枠 $n/$max';
  }

  @override
  String researchSlotItem(String name, String lv) {
    return '$name Lv$lv';
  }

  @override
  String researchTimeCut(String pct) {
    return '研究時間 −$pct%';
  }

  @override
  String researchLevel(String lv, String max) {
    return 'Lv $lv/$max';
  }

  @override
  String get researchMaxed => '最大レベル';

  @override
  String get researchStart => '研究';

  @override
  String get researchReady => '完了！';

  @override
  String get researchRunning => '研究中';

  @override
  String get researchInstantTitle => '研究を即完了';

  @override
  String researchInstantBody(String name, String lv) {
    return '$name Lv$lv の研究を今すぐ完了しますか？';
  }

  @override
  String researchLockedReq(String name, String lv) {
    return '$name Lv$lv が必要';
  }

  @override
  String researchCostMaterials(String n) {
    return '素材 各$n';
  }

  @override
  String get researchHowToGet =>
      '研究サンプルは精鋭・ボスがドロップします。ゴールド・素材のコストは到達した最も高い狩場が基準です。';

  @override
  String get researchUnitPp => '%p';

  @override
  String get researchErrMaxLevel => 'すでに最大レベルです';

  @override
  String get researchErrLocked => '前の研究を先に上げてください';

  @override
  String get researchErrSlotsFull => '研究枠がすべて使用中です';

  @override
  String get researchErrRunning => 'すでに研究中です';

  @override
  String get researchErrNotEnough => '資源が足りません';

  @override
  String get researchErrMaxSlots => 'これ以上枠を解放できません';

  @override
  String get researchErrStale => '価格が変わりました。もう一度お試しください';

  @override
  String get researchErrGeneric => '研究を進められません';

  @override
  String get notifResearchTitle => '研究完了！';

  @override
  String get notifResearchBody => '研究が終わりました。研究所で次の研究を始めましょう。';

  @override
  String get researchPassHint => 'オールインワンパス：閉じていてもサンプルが集まる';

  @override
  String get researchPassHintGo => 'ショップ';

  @override
  String get passExpireTitle => 'パスがもうすぐ終わります';

  @override
  String passExpireBody(String names, String days) {
    return '$names — 残り$days日です。ショップで延長できます';
  }

  @override
  String passExpireToday(String names) {
    return '$names — 今日で終わります。ショップで延長できます';
  }

  @override
  String get passExpireGo => 'ショップへ';

  @override
  String get notifPassTitle => 'パスがもうすぐ終わります';

  @override
  String get notifPassBody => 'ショップで延長すると特典が途切れません';

  @override
  String get notifyResearchDone => '研究完了';

  @override
  String get researchBranchHunt => '狩り';

  @override
  String get researchBranchNurture => '育成';

  @override
  String get researchBranchDuel => '決闘';

  @override
  String get researchBranchGear => '装備';

  @override
  String get researchBranchEconomy => '経済';

  @override
  String get researchFxHuntAtk => '狩り攻撃力';

  @override
  String get researchFxHuntHpDef => '狩り体力・防御';

  @override
  String get researchFxFind => '虫・素材の発見';

  @override
  String get researchFxGold => 'ゴールド獲得';

  @override
  String get researchFxBossDmg => 'ボスダメージ';

  @override
  String get researchFxOffline => '放置報酬';

  @override
  String get researchFxHatchTime => '孵化時間';

  @override
  String get researchFxBreedTime => '産卵時間';

  @override
  String get researchFxTrainTime => '突破・訓練時間';

  @override
  String get researchFxResearchTime => '研究時間';

  @override
  String get researchFxDuelAtk => '決闘攻撃';

  @override
  String get researchFxDuelDef => '決闘防御';

  @override
  String get researchFxDuelHp => '決闘体力';

  @override
  String get researchFxInjuryTime => 'ケガの回復時間';

  @override
  String get researchFxHuntCritDmg => '狩り会心ダメージ';

  @override
  String get researchFxHuntRegen => '狩り体力回復';

  @override
  String get researchFxHuntEvade => '狩り回避';

  @override
  String get researchFxHuntExp => '経験値獲得（放置も）';

  @override
  String get researchFxSkillCooldown => 'スキルクールタイム';

  @override
  String get researchFxForgeTime => '工房アップグレード・超越時間';

  @override
  String get researchFxStarTime => '星強化時間';

  @override
  String get researchFxPolishCost => '磨きコスト';

  @override
  String get researchFxTraitChance => '血統特性の発現確率';

  @override
  String get researchFxPotionChance => '成長ポーションのドロップ率・10レベルごとに1日上限+1';

  @override
  String get researchFxSalvageMat => '分解・放生の素材';

  @override
  String get researchFxExchangeGain => '交換所の受取量';

  @override
  String get researchFxGiftGold => 'ギフト・デイリー報酬のゴールド・素材';

  @override
  String get researchFxDuelCrit => '決闘会心率';

  @override
  String get researchFxDuelGrit => 'タップ反撃が楽に（しきい値）';

  @override
  String get researchFxKillHeal => '撃破回復量';

  @override
  String get researchFxPetShare => '装着ペットの寄与（攻撃・体力）';

  @override
  String abyssSporesGot(String n) {
    return '深淵胞子 +$n';
  }

  @override
  String get researchTabAbyss => '深淵';

  @override
  String get abyssSpores => '深淵胞子';

  @override
  String get abyssLabInfo =>
      '深淵胞子は今週初めて倒した階のボスと、10階ごとの初到達で手に入ります。深淵研究の効果は深淵の中だけです。';

  @override
  String get abyssLabLocked => '極限の最終ボスを倒して深淵を開くと研究できます。';

  @override
  String get abyssLabSlotTitle => '深淵研究枠';

  @override
  String get abyssLabSlotEmpty => '空いています — 下から研究を選んでください';

  @override
  String get abyssLabNoSpores => '深淵胞子が足りません';

  @override
  String get researchFxAbyssShortcut => '新しい週の開始階（先週の最高階比・10階単位）';

  @override
  String get researchFxAbyssFastFloor => '深淵ボス挑戦までの撃破数';

  @override
  String get researchFxMutationTame => '週間変異の不利な効果';

  @override
  String get researchFxCrystalBonus => '深淵結晶の獲得';

  @override
  String get researchFxSporeBonus => '深淵胞子の獲得';

  @override
  String get researchFxAbyssIdleGold => '深淵の放置ゴールド';

  @override
  String get upgradeRecommend => 'おすすめ';

  @override
  String upgradeFxHits(String from, String to) {
    return '撃破 $from発 → $to発';
  }

  @override
  String upgradeFxBoss(String from, String to) {
    return 'ボス 約$from → $to';
  }

  @override
  String upgradeFxBite(String from, String to) {
    return '被弾1発 $from% → $to%';
  }

  @override
  String upgradeFxGold(String from, String to) {
    return 'ゴールド収入 +$from% → +$to%';
  }

  @override
  String upgradeFxXp(String from, String to) {
    return '経験値 +$from% → +$to%';
  }

  @override
  String upgradeFxBugs(String from, String to) {
    return '昆虫発見 +$from% → +$to%';
  }

  @override
  String upgradeFxMats(String from, String to) {
    return '素材 +$from% → +$to%';
  }

  @override
  String upgradeFxSec(String n) {
    return '$n秒';
  }

  @override
  String upgradeFxMin(String n) {
    return '$n分';
  }

  @override
  String upgradeAwakenNext(String level) {
    return '覚醒 Lv.$level';
  }

  @override
  String upgradeAwakenToast(String name, String n) {
    return '覚醒！$name +$nレベル';
  }

  @override
  String upgradeLuckyToast(String n) {
    return '大成功！+$nレベル';
  }

  @override
  String upgradeAwakenInfo(String levels) {
    return '覚醒：Lv.$levels に届くとレベルがおまけで付きます。';
  }

  @override
  String bossLostRecommend(String name) {
    return 'おすすめ強化：$name';
  }

  @override
  String get upgradeCapBreak => '限界突破';

  @override
  String upgradeCapNeed(String have, String need) {
    return '深淵の結晶が足りません（$have/$need）— 深淵10階ごとにもらえます';
  }

  @override
  String upgradeCapOpened(String name, String n) {
    return '$name 上限 +$nレベル！';
  }

  @override
  String abyssCrystalsGot(String n) {
    return '深淵の結晶 +$n';
  }

  @override
  String abyssMutationTitle(String name) {
    return '今週の深淵：$name';
  }

  @override
  String get abyssImprintTitle => '深淵の刻印';

  @override
  String get abyssImprintBody =>
      '深淵10階ごとにもらえる結晶で永久ステータスを上げます。最大まで強化した項目は結晶で限界突破もできます。';

  @override
  String abyssCrystalsHave(String n) {
    return '所持 💠$n';
  }

  @override
  String abyssImprintLevel(String level, String pct) {
    return 'Lv.$level（+$pct%）';
  }

  @override
  String weekendEventBar(String name, String desc, String left) {
    return '🎉 $name · $desc · 残り$left';
  }

  @override
  String weekendHours(String n) {
    return '$n時間';
  }

  @override
  String get achievementsTitle => '実績・称号';

  @override
  String get achievementsBody =>
      '達成した実績をタップすると称号として付けられます。称号は相手のプロフィールに表示されます。';

  @override
  String get achievementsWearing => '装着中';

  @override
  String get sizeRankButton => 'サイズ順位';

  @override
  String sizeRankTitle(String name) {
    return '$name サイズ順位';
  }

  @override
  String get sizeRankEmpty => 'まだ記録がありません。一番大きな個体を捕まえて1位になろう！';

  @override
  String get sizeRankOffline => '順位を読み込めませんでした。接続を確認してください。';

  @override
  String sizeRankMine(String rank, String size) {
    return '自分 $rank位 · ${size}mm';
  }

  @override
  String get practiceNoReward => '練習なので星・報酬・負傷はありません';

  @override
  String get practiceDuel => '練習決闘';

  @override
  String get practiceOffline => '練習決闘はサーバー接続中のみできます。';

  @override
  String get practiceCooldown => '練習決闘は少し待ってから再挑戦できます。';

  @override
  String get practiceFailed => '相手の防衛チームを読み込めませんでした。';

  @override
  String get kotkTitle => '王中王戦';

  @override
  String get kotkRulesTitle => 'ハードモードのルール';

  @override
  String get kotkEntryTitle => 'エントリー';

  @override
  String get leaderboardLoadFail => 'ランキングを読み込めませんでした。しばらくしてからもう一度お試しください。';

  @override
  String kotkMinNote(String n) {
    return '参加$n人以上の週だけゼリー・バッジ・王冠を贈ります（それ未満は素材のみ）。';
  }

  @override
  String get kotkPendingNote => '結果は月曜9時に確定します（標本・報酬を反映）。';

  @override
  String kotkMinResult(String n) {
    return '今週は参加が$n人未満だったため、素材のみ受け取りました。';
  }

  @override
  String get notifKotkTitle => '王中王戦の締切が近づいています';

  @override
  String get notifKotkBody => '今週の王中王戦にまだ参加していません。明日9時に締め切ります。';

  @override
  String get weeklyTitle => '先週の記録';

  @override
  String get weeklySubtitle => '新しい週が始まりました！';

  @override
  String weeklyLevels(String n) {
    return '強化を$nレベル上げました';
  }

  @override
  String weeklyLucky(String n) {
    return '強化大成功 $n回';
  }

  @override
  String weeklyAwaken(String n) {
    return '覚醒 $n回';
  }

  @override
  String weeklyAbyss(String n) {
    return '深淵 最高$n層';
  }

  @override
  String get kotkRewardNone => '報酬なし';

  @override
  String get kotkWithdrawn => '参加を取り消しました';

  @override
  String get kotkSpecimenOpen => '標本ケースを見る';

  @override
  String get kotkHallIn => '殿堂入りしました！';

  @override
  String get kotkPetWarn => '現在ペットとして装着中です — 負けるとペットからも外れます。';

  @override
  String beginnerHatchTag(String left, String min) {
    return '新規特典 残り$left回・最大$min分';
  }

  @override
  String badgeKotk(String round) {
    return '第$round回 王中王';
  }

  @override
  String kotkRound(String n) {
    return '第$n回';
  }

  @override
  String get kotkPreparing => '準備中';

  @override
  String kotkPreparingBody(String m1, String d1, String m2, String d2) {
    return '第1回王中王戦は$m1月$d1日(月)9時からエントリーを受け付け、$m2月$d2日(日)9時に結果が出ます。';
  }

  @override
  String get kotkRewardsTitle => '成績報酬';

  @override
  String kotkRewardJelly(String n) {
    return 'ゼリー$n';
  }

  @override
  String kotkRewardPotion(String n) {
    return '成長ポーション$n';
  }

  @override
  String kotkRewardFossil(String n) {
    return '化石$n';
  }

  @override
  String kotkRewardElement(String n) {
    return '五行石$n';
  }

  @override
  String kotkRewardTemper(String n) {
    return '気質石$n';
  }

  @override
  String get kotkRewardChamp => '優勝した昆虫に黄金の王冠・代表バッジ';

  @override
  String get kotkResultTitle => '王中王戦の結果';

  @override
  String get kotkResultNone => 'トーナメント(上位32匹)に入れませんでした。昆虫はそのままです。';

  @override
  String get kotkResultRetired => '負けた昆虫は標本になり、標本ケースに移りました。';

  @override
  String get kotkResultChamp => '優勝した昆虫に黄金の王冠が付きました！';

  @override
  String get kotkPreparingErr => 'まだ準備中です。第1回から参加できます。';

  @override
  String get kotkChampMark => '王中王';

  @override
  String get kotkRules =>
      '毎週昆虫1匹で参加します。受付は日曜9時までです。\n戦闘力上位32匹がトーナメントを戦います。先に2勝で勝ち上がりです。\n優勝できなかった昆虫は標本になります（準優勝も）。決闘・大会・ペット・ペアリング・食べさせる素材に二度と使えません。\nトーナメントに入れなかった昆虫はそのままです。標本は採集箱の枠を使いません。\n結果は日曜9時に出て、標本と報酬は月曜9時に確定します。\nベスト16以上は殿堂に残ります。\n標本は狩りのとき攻撃と体力を少しずつ足してくれます。';

  @override
  String get kotkOpen => '受付中 · 日曜9時締切';

  @override
  String get kotkClosedNow => '今週の受付は終了しました';

  @override
  String kotkCount(String n, String max) {
    return '参加$n人 · 戦闘力上位$max匹が出場';
  }

  @override
  String kotkMine(String name) {
    return '参加中：$name';
  }

  @override
  String get kotkEnter => '参加する';

  @override
  String get kotkChange => '昆虫を変更';

  @override
  String get kotkWithdraw => '参加取消';

  @override
  String get kotkPickTitle => '参加する昆虫';

  @override
  String get kotkConfirmTitle => '本当に参加しますか？';

  @override
  String kotkConfirmBody(String name) {
    return '参加する昆虫: $name\n優勝できなければ（準優勝も含む）この昆虫は標本になり、決闘・大会・ペット・ペアリング・食べさせる素材に二度と使えません。元に戻せません。\n上位32匹に入れなければそのままです。';
  }

  @override
  String get kotkConfirmGo => '参加';

  @override
  String get kotkEntered => '王中王戦に参加しました！';

  @override
  String get kotkFailed => '参加できませんでした。後でもう一度お試しください。';

  @override
  String get kotkNoAdult => '参加できる成虫がいません。';

  @override
  String get kotkRetiredBug => '標本になった昆虫はもう使えません。';

  @override
  String get kotkThisWeek => '今週の結果';

  @override
  String get kotkLastWeek => '先週の結果';

  @override
  String get kotkBracket => 'トーナメント表';

  @override
  String get kotkBye => '不戦勝';

  @override
  String kotkMyPlace(String place) {
    return '自分の成績：$place';
  }

  @override
  String get kotkPlace1 => '優勝';

  @override
  String get kotkPlace2 => '準優勝';

  @override
  String kotkPlaceN(String n) {
    return 'ベスト$n';
  }

  @override
  String get kotkFinal => '決勝';

  @override
  String get kotkHall => '殿堂（ベスト16以上）';

  @override
  String get kotkHallEmpty => 'まだ展示された標本はありません。';

  @override
  String get kotkOffline => '王中王戦を読み込めませんでした。接続を確認してください。';

  @override
  String kotkResultToast(String place) {
    return '王中王戦の結果：$place';
  }

  @override
  String get specimenBoxTitle => '標本ケース';

  @override
  String get specimenBoxBody =>
      '王中王戦で敗れた虫が標本として眠っています。保管枠は使わず出場もできませんが、標本ごとに狩りの力を少し足してくれます。';

  @override
  String get specimenBoxEmpty => 'まだ標本はありません。';

  @override
  String get firstFreeInstant => '初回無料';

  @override
  String get growHowTitle => '強くなる方法';

  @override
  String growHowBody(String time) {
    return '今の力ではこのボスは倒しにくいです(約$time)。下のことをすると、ずっと早くなります。';
  }

  @override
  String get growHowBuff => 'バフをオン — ゴールド・攻撃が大きく上がる';

  @override
  String get growHowMail => 'メールボックス — ギフト・デイリー報酬を受け取る';

  @override
  String growHowUpgrade(String stat) {
    return 'おすすめ強化: $stat';
  }

  @override
  String get growHowFight => 'それでも挑戦';

  @override
  String get giftArrivedToast => '🎁 サプライズギフトが届きました！3時間以内にメールボックスで受け取ってください';

  @override
  String giftExpiringToast(int min) {
    return '🎁 サプライズギフトがあと$min分で消えます — メールボックスで受け取ってください';
  }

  @override
  String get tourUpgrades =>
      'ここでゴールドを使って能力を強化します。「おすすめ」の行から買うと一番早く強くなります。長押しで連続購入。';

  @override
  String get tourStage => '今いる狩場です。モンスターを100体倒すとボスに挑戦でき、ボスを倒すと次の狩場が開きます。';

  @override
  String get tourMission => 'ミッションです。達成したらタップして報酬を受け取りましょう。';

  @override
  String get tourNext => '次へ';

  @override
  String get tourDone => 'はじめる';

  @override
  String get tourSkip => 'スキップ';

  @override
  String get missionGuideHunt => 'キャラクターが自動でモンスターを倒します。画面をタップするともっと速くなります。';

  @override
  String get missionGuideUpgrade => 'ここの強化ボタンを押すと進みます。「おすすめ」の行から買ってみましょう。';

  @override
  String get missionGuideForge => '金床をタップすると化石1個で装備を1回製錬します。製錬するたびに進みます。';

  @override
  String get missionGuideBoss => 'モンスターを100体倒すと、ここでボスに挑戦できます。';

  @override
  String upgradeFxSurvive(String from, String to) {
    return 'モンスターの攻撃に$from回耐える → $to回';
  }

  @override
  String get tabTourEquipScene =>
      'キャラクターが野生の昆虫を追いかける採集あそび画面です。チャンスが来たらタップして捕まえましょう。';

  @override
  String get tabTourEquipStats => '装備を含めた今の能力値です。装備を変えるとすぐに変わります。';

  @override
  String get tabTourEquipGrid => '装備スロットです。タップすると装備中のアイテムを確認・交換できます。';

  @override
  String get tabTourEquipAnvil =>
      '金床をタップすると化石1個で装備を1つ作ります。作った装備は上に積まれ、タップで装備・売却します。';

  @override
  String get tabTourEquipGrade => '工房ランクを上げると、より良いランクの装備が出ます。ゴールドと時間がかかります。';

  @override
  String get tabTourEquipFilter => 'フィルター — 自動製錬で欲しい能力値・ランクだけ残し、残りは自動で売ります。';

  @override
  String get tabTourEquipRush => '加速 — ゼリーでしばらく製錬が速くなります。';

  @override
  String get tabTourEquipAuto => '自動 — オンにすると化石がある間、自動で製錬します。';

  @override
  String get tabTourStorageDex => '図鑑 — これまでに捕まえた昆虫の種類です。集めると報酬がもらえます。';

  @override
  String get tabTourStorageMats => '持っている素材です。強化・訓練・突破などに使います。';

  @override
  String get tabTourStorageCap =>
      '採集箱の枠です。いっぱいになると新しい昆虫が入りません — 整理するかゼリーで増やしましょう。';

  @override
  String get tabTourStoragePets => '装備中のペットです。昆虫をペットにすると一緒に狩りをして攻撃・体力が上がります。';

  @override
  String get tabTourStorageTools =>
      '整理ツール —「受け取る希少度」で低い昆虫をすぐ素材にし、「自動分解」でまとめて整理します。';

  @override
  String get tabTourStorageGrid =>
      '捕まえた昆虫です。タップするとペット装備、食べさせる（希少度アップ）、抽出（養分・エッセンス）、分解ができます。';

  @override
  String get tabTourStorageBreed =>
      'ペアリング — 同じ種のオス・メスの成虫で卵を得ます。親の属性・気質を受け継ぎます。';

  @override
  String get tabTourStorageHatch => '孵化器 — 卵が自動で入って孵化します。新しく孵化した虫はここで見られます。';

  @override
  String get tabTourBattleTicket => '決闘チケットです。1試合に1枚 — 時間で回復し、1日に数回は無料で補充できます。';

  @override
  String get tabTourBattleSquad => '出陣の3枠です。成虫を入れてチームを組みます — 順番に1・2・3戦目に出ます。';

  @override
  String get tabTourBattleStart => '戦闘開始 — 同じリーグの相手を選んで決闘します。勝つと星がもらえます。';

  @override
  String get tabTourBattleRecovery => '回復室 — 決闘でけがをした昆虫を休ませます（ゼリーですぐ回復）。';

  @override
  String get tabTourBattleTraining =>
      '訓練所 — 育てた分だけ増える訓練ポイントを攻撃・防御・体力などに振り分けます。';

  @override
  String get tabTourBattleBoard => 'リーグ順位表 — 毎週月曜にリセット。上位20%は昇格、下位20%は降格します。';

  @override
  String get tabTourShopTop => 'おすすめ商品です。ゼリーパックは初回購入で2倍もらえます。';

  @override
  String get tabTourShopGacha => '卵ガチャ — ゼリーで昆虫の卵を引きます。野生より高ランクが出やすく、天井もあります。';

  @override
  String get tabTourShopExchange => '交換所 — ゼリーをゴールド・素材に交換します。';

  @override
  String get tabTourSkillGacha => 'スキルガチャ — スキルのかけらを得ます。1日1回無料です。';

  @override
  String get tabTourSkillSweep => '掃討 — 倒したことのあるボスのかけらをすぐ受け取ります。1日3回無料。';

  @override
  String get tabTourSkillGrade => '昇級 — 余ったかけら10個を1つ上の万能のかけら1個に変えます。';

  @override
  String get tabTourSkillShards => '持っているスキルのかけらです。スキルの解放・強化に使います。';

  @override
  String get tabTourSkillSlots => '装備枠です。最初は2枠で、新しい難易度に行くたびに増えます。';

  @override
  String get tabTourSkillList => 'スキル一覧 — タップで解放・強化・装備。装備すると狩り中に自動で使います。';

  @override
  String get tabTourFairyCompanion => '同行中の妖精です。連れている妖精の効果が狩りに付きます。';

  @override
  String get tabTourFairyNest => '巣 — 妖精の卵がここで孵ります。空くと次の卵が自動で入ります。';

  @override
  String get tabTourFairyGacha => '妖精の卵ガチャ — ゼリーで妖精の卵を引きます。';

  @override
  String get tabTourFairyDex => '妖精図鑑 — 集めた妖精の種類と報酬です。';

  @override
  String get tabTourFairyFeed => '食べさせる — 同じ種類の妖精を食べさせてランクを上げます。';

  @override
  String get tabTourFairyRelease => '分解 — いらない妖精を妖精の粉に変えます。粉で妖精のレベルを上げます。';

  @override
  String get tabTourResearchCurrency => '研究に使う素材です。研究サンプルはボス・精鋭を倒すと集まります。';

  @override
  String get tabTourResearchSlots =>
      '研究枠です。空き枠をタップするとおすすめの研究が開きます。終わった研究はすぐ適用され、結果が表示されます。';

  @override
  String get tabTourResearchTabs => '研究分野です — 狩り・育成・決闘・装備・経済。タップで切り替えます。';

  @override
  String get tabTourResearchTree => '研究一覧 — カードをタップして研究を開始・強化します。研究はずっと残ります。';

  @override
  String get tabTourResearchAbyss => '深淵 — 極限クリア後に開く深淵専用の研究です。深淵の胞子で行います。';

  @override
  String get bugUpChip => '上げる';

  @override
  String nutGradeNeed(int need, int have) {
    return '必要なエッセンス $need · 所持 $have';
  }

  @override
  String get nutGradeShort => 'エッセンスが足りません。同じ種の昆虫を抽出すると増えます。';

  @override
  String nutRarityNeed(int need, int have) {
    return '次の希少度まで養分 $need · 袋の養分 $have';
  }

  @override
  String get nutRarityShort => '養分が足りません。同じ種の昆虫を抽出すると増えます。';

  @override
  String nutPutToNext(int n, String name) {
    return '養分 $n を入れる → $name';
  }

  @override
  String nutPutAll(int n) {
    return '養分 $n をすべて入れる';
  }

  @override
  String nutExtractFill(int n, String name) {
    return '同じ種 $n匹を抽出して入れる → $name';
  }

  @override
  String get nutExtractFillHead => '一緒に抽出する昆虫';

  @override
  String nutPutDone(int n) {
    return '養分 $n を入れました';
  }

  @override
  String get extractAction => '抽出';

  @override
  String get extractTitle => '抽出する';

  @override
  String extractBody(String name) {
    return 'この昆虫は消え、その価値が$nameの袋に入ります。あとで同じ種の昆虫に入れられます。';
  }

  @override
  String extractGainNut(int n) {
    return '養分 +$n · 希少度アップに使います';
  }

  @override
  String extractGainEss(int n) {
    return 'エッセンス +$n · 等級アップに使います';
  }

  @override
  String get extractWarnHead => 'この昆虫は育てた昆虫です。抽出すると以下が消えます。';

  @override
  String extractDone(int nut, int ess) {
    return '抽出しました · 養分 +$nut · エッセンス +$ess';
  }

  @override
  String get extractPinned => '装着・孵化・訓練・ロック中の昆虫は抽出できません';

  @override
  String get extractEgg => '卵は孵化してから抽出できます';

  @override
  String get disassembleBody => '分解するとこの昆虫は消え、以下を受け取ります。';

  @override
  String disassembleGainMat(int n) {
    return '素材 $n個(キチン・ミネラル・樹液のどれか)';
  }

  @override
  String disassembleGainJelly(int n) {
    return 'ゼリー +$n';
  }

  @override
  String get disassembleNoEssence => '分解では養分・エッセンスは得られません。同じ種を育てるなら抽出してください。';

  @override
  String bagSummary(int nut, int ess) {
    return '養分 $nut · エッセンス $ess';
  }

  @override
  String extractVariantAgain(String name) {
    return '本当に色違いの$nameを抽出しますか?\n色違いは取り戻せません。';
  }

  @override
  String researchBranchBonus(String cur, int next, String nextPct, int low) {
    return '分野ボーナス +$cur% · 全研究Lv$nextで +$nextPct%(現在の最低Lv$low)';
  }

  @override
  String researchBranchBonusMax(String cur) {
    return '分野ボーナス +$cur% 適用中 · この分野を完成しました';
  }

  @override
  String get researchBranchBonusDuel => '決闘の能力値(攻撃・防御・体力・会心・根性)は分野ボーナスを受けません';

  @override
  String researchSheetBonus(String pct) {
    return '分野ボーナス +$pct% 込み';
  }

  @override
  String researchFxTough(String n) {
    return '耐久力 +$n%';
  }

  @override
  String researchFxNow(String fx) {
    return '今の狩場で: $fx';
  }

  @override
  String get researchDoneTitle => '研究完了!';

  @override
  String researchDoneLevel(String name, int lv) {
    return '$name Lv$lv';
  }

  @override
  String researchBranchStepUp(String branch, int lv, String pct) {
    return '$branch分野の全研究がLv$lvに到達！分野効果 +$pct%';
  }

  @override
  String researchThemeBar(String branch, String pct) {
    return '🔥 今週の研究テーマ: $branch · 研究時間 −$pct%';
  }

  @override
  String researchThemeLine(String branch, String pct) {
    return '今週のテーマ($branch) — 研究時間 −$pct%';
  }

  @override
  String researchInspiredLine(String pct) {
    return '✨ ひらめき — このレベルの研究時間 −$pct%';
  }

  @override
  String researchInspiredDone(int lv, String pct) {
    return '✨ ひらめいた!Lv$lvの研究時間 −$pct%';
  }

  @override
  String get researchFxOnlineGold => 'オンライン狩りのゴールド';

  @override
  String get researchFxInheritChance => '五行・気質の継承';

  @override
  String get researchFxFossilCost => '化石コスト';

  @override
  String get researchFxResearchCost => '研究のゴールド・素材コスト';

  @override
  String get researchFxDuelLeadAtk => '先頭の昆虫の攻撃';

  @override
  String get researchFxDuelAnchorHp => '最後の昆虫の体力';

  @override
  String get researchFxTraitDuelCrit => '血統特性の昆虫の決闘会心';

  @override
  String get researchFxIdleMaterial => '放置中の素材';

  @override
  String get researchDoctrineTitle => '分かれ道の教え';

  @override
  String researchDoctrineHint(String hours) {
    return 'ペアごとに1つだけ。初めて選ぶとすぐ有効、切り替えると今の教えが外れ、$hours時間後に新しい教えが有効になります。';
  }

  @override
  String researchDoctrineLocked(String name, int level) {
    return '$name Lv$levelで解放';
  }

  @override
  String get researchDoctrineOn => '有効';

  @override
  String researchDoctrineWaiting(String time) {
    return '$time後に有効';
  }

  @override
  String get researchDoctrinePick => '選ぶ';

  @override
  String get researchDoctrineSwitchTitle => '教えを切り替える';

  @override
  String researchDoctrineSwitchBody(String name, String hours) {
    return '$nameに切り替えますか?今の教えはすぐ外れ、$hours時間後に$nameが有効になります。その間このペアは効果がありません。';
  }

  @override
  String get researchDoctrineSwitch => '切り替える';

  @override
  String get researchDoctrineInstant => 'すぐ有効にする';

  @override
  String get researchDoctrineFailed => '教えを変更できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get researchResonanceTitle => '共鳴';

  @override
  String researchResonanceNeeds(String a, String b, int level) {
    return '$a・$b どちらもLv$level';
  }

  @override
  String get researchKeystoneTitle => 'キーストーン';

  @override
  String researchKeystoneNeed(int level, int low) {
    return 'この分野の研究をすべてLv$level以上にすると解放(今の最低Lv$low)';
  }

  @override
  String get researchKeystoneOpen => '解放済み';

  @override
  String get researchKeyAutoUpgradeDesc =>
      'オンにすると、ゴールドがたまるたびに強化の「おすすめ」を自動で買います。';

  @override
  String get researchKeyBulkExtractDesc =>
      '抽出画面で同じ種の昆虫をまとめて抽出できます(保護・育成済み・色違い・より高い希少度は除外)。';

  @override
  String get researchKeyDuelPresetsDesc => '決闘の出陣編成を3つまで保存して、ワンタップで呼び出せます。';

  @override
  String get researchKeyAutoStarDesc =>
      'オンにすると、星素材がそろった装備の星強化を自動で始め、終わったら受け取ります。';

  @override
  String get researchKeyAutoDailyDesc =>
      'オンにすると、昼・夜の報酬（「もう一度受け取る」を含む）とスキル無料ガチャ・無料ボス掃討を開放され次第、自動で受け取ります（アプリ起動中のみ）。';

  @override
  String get researchKeystoneOnLabel => 'オン';

  @override
  String get duelPresetTitle => '出陣プリセット';

  @override
  String get duelPresetHint => 'タップで呼び出し・長押しで今の編成を保存';

  @override
  String duelPresetSaved(int n) {
    return 'プリセット$nに保存しました';
  }

  @override
  String duelPresetLoaded(int n) {
    return 'プリセット$nを呼び出しました';
  }

  @override
  String get duelPresetEmpty => '空のプリセットです — 長押しで今の編成を保存';

  @override
  String extractAllSame(int n) {
    return '同じ種$n匹すべて';
  }

  @override
  String get extractAllTitle => '一括抽出';

  @override
  String extractAllBody(String name, int n) {
    return '$nameを$n匹まとめて抽出しますか?保護・育成済み・色違い・この昆虫より希少度が高い昆虫は除外します。';
  }

  @override
  String extractAllDone(int n) {
    return '$n匹を抽出しました';
  }

  @override
  String get researchFxSampleCost => '研究サンプル費用';

  @override
  String get whatsNew29Extract =>
      '抽出 — 昆虫を抽出してその種の養分・エッセンスの袋にため、昆虫の詳細の「上げる」でいつでも希少度・等級を上げられます';

  @override
  String get whatsNew29Lab =>
      '研究所 — 分野の研究をそろえて上げると分野ボーナス・毎週変わる研究テーマ（時間−20%）・ときどきひらめき（時間−50%）';

  @override
  String get whatsNew29Doctrine =>
      '分かれ道の教え — 分野ごとに最初は研究Lv5、残りはLv10で開く10ペアから一つずつ選びます（切り替えは4時間後に有効）・別分野の研究2つがLv20で共鳴';

  @override
  String get whatsNew29Keystone =>
      'キーストーン — 分野の研究をすべてLv15にすると自動強化・一括抽出・出陣プリセット・星強化の自動開始・毎日の無料報酬の自動受け取り';

  @override
  String get whatsNew29Today =>
      '今日のやること — ミッション欄の下のボタンで昼・夜の報酬・ミッション・スキル無料ガチャ・ボス掃討をまとめて受け取れます';

  @override
  String get whatsNew29Abyss => '深淵研究 — ゼリーですぐ完了できます・そのかわり高いレベルほど研究時間が長くなりました';

  @override
  String get bugUpChipMax => '最高';

  @override
  String get rarityUpEgg => '卵は孵化してから希少度を上げられます';

  @override
  String researchDoctrinePickBody(String name, String hours) {
    return '$nameを有効にしますか?あとで反対側に切り替えると$hours時間後に有効になります。';
  }

  @override
  String get todayDailyTwice => 'もう一度受け取る分を含む';

  @override
  String get todayTitle => 'やること';

  @override
  String get todaySub => '毎日受け取るものを一か所にまとめました。バフは自分でオンにします。';

  @override
  String todayOpensAt(String h) {
    return '$h時に開きます';
  }

  @override
  String get todayDone => '完了';

  @override
  String get todayInProgress => '進行中';

  @override
  String get todaySkillDraw => 'スキル無料ガチャ';

  @override
  String get todaySweep => '無料ボス掃討';

  @override
  String get todaySweepNoBoss => 'ボスを一度倒すと開きます';

  @override
  String todayBuffsOff(String n) {
    return 'オフのバフ$n個';
  }

  @override
  String get todayBuffsGo => 'オンにする';

  @override
  String get todayClaimedTitle => 'すべて受け取りました!';

  @override
  String todayShards(String n) {
    return 'スキルのかけら$n個';
  }

  @override
  String get todayNothing => '今受け取れるものはありません';

  @override
  String todayAutoGot(String n) {
    return '毎日の無料報酬$n件を自動で受け取りました';
  }

  @override
  String offlinePassMissed(String gold) {
    return '昆虫学者パスがあればゴールド+$gold多くもらえました · パスを見る';
  }

  @override
  String get shopFreeTitle => '今日の無料ギフト';

  @override
  String get shopFreeTomorrow => '明日また受け取れます';

  @override
  String shopFreeGot(String what) {
    return '$whatを受け取りました！';
  }

  @override
  String get firstGiftTitle => '初回購入ギフト';

  @override
  String firstGiftBody(String what) {
    return 'どの商品でも初めての購入に付いてきます：$what';
  }

  @override
  String firstGiftGot(String what) {
    return '初回購入ギフトも受け取りました：$what';
  }

  @override
  String tierBonusTitle(String pct) {
    return '難易度到達記念！ゼリーパック+$pct%';
  }

  @override
  String tierBonusLeft(String time) {
    return '残り$time';
  }

  @override
  String tierBonusLine(String n) {
    return '難易度到達記念！ゼリー+$n';
  }

  @override
  String get todayShopGo => '受け取る';

  @override
  String tierBonusNote(String hours, String pct) {
    return '難易度到達記念！今から$hours時間、ゼリーパックのゼリーが$pct%増えます。';
  }

  @override
  String get storeNotYet => 'まだ購入できません';

  @override
  String fundBuyNow(String n) {
    return '今買うとすぐにゼリー$n！';
  }

  @override
  String fundNext(String have, String next, String n) {
    return '集めたボス$have体 · $next体でゼリー$n';
  }

  @override
  String fundClaim(String n) {
    return 'ゼリー$nを受け取る';
  }

  @override
  String fundClaimed(String n) {
    return '成長基金のゼリー$n個を受け取りました！';
  }

  @override
  String get fundAllDone => '基金をすべて受け取りました';

  @override
  String piggyNow(String n, String cap) {
    return '貯まったゼリー $n / $cap個 — 購入するとすべて受け取れます';
  }

  @override
  String piggyFull(String n) {
    return 'ゼリー$n個 — 満タンです！購入するとまた貯まり始めます';
  }

  @override
  String piggyLow(String n, String cap, String min) {
    return '貯まったゼリー $n / $cap個 · $min個から購入できます';
  }

  @override
  String seasonTitle(String day, String max) {
    return '出席簿 · $day/$max回出席';
  }

  @override
  String get seasonCheckIn => '出席';

  @override
  String seasonChecked(String day) {
    return '$day回目の出席報酬を受け取りました！';
  }

  @override
  String seasonBacklog(String days, String n) {
    return '今出席パスを買うと、この1周で出席した$days回分のパス報酬（ゼリー$nを含む）をすぐ受け取れます';
  }

  @override
  String get seasonNotOpen => '出席簿が開くと購入できます';

  @override
  String get jellyShortHaveLabel => '現在の所持ゼリー';

  @override
  String get attendanceTitle => '出席簿';

  @override
  String attendanceProgress(String day, String max) {
    return '出席 $day / $max回';
  }

  @override
  String get attendanceFreeCol => '無料報酬';

  @override
  String get attendancePassCol => 'パス報酬';

  @override
  String attendanceDay(String n) {
    return '$n回目';
  }

  @override
  String get attendanceCheckIn => '出席する';

  @override
  String get attendanceDone => '本日は出席済み';

  @override
  String get attendanceShopCan => '今日の出席報酬を受け取りましょう';

  @override
  String get attendanceShopDone => '本日は出席済み · また明日';

  @override
  String get fundDetail => '報酬一覧を見る';

  @override
  String get fundDetailTitle => '成長基金の報酬一覧';

  @override
  String fundDetailNote(String n, String max) {
    return '現在集めたボス$n体。狩場ボスを初めて倒すたびに1体増えます（難易度ごとに別、全$max体）。';
  }

  @override
  String fundRowBoss(String n) {
    return 'ボス$n体';
  }

  @override
  String get fundGot => '受取済み';

  @override
  String get fundReady => '受け取れます';

  @override
  String get fundInstant => '購入後すぐ';

  @override
  String get kotkBracketHint => 'ドラッグで移動、ピンチで拡大・縮小できます';

  @override
  String get kotkBracketWhole => '全体を見る';

  @override
  String get kotkBracketZoom => '拡大して見る';

  @override
  String attendanceRoundNote(String max) {
    return '1日1回出席 · $max回でまた最初から。締め切りがないので休んだ日があっても大丈夫。出席パスは今の1周に適用されます。';
  }

  @override
  String get todayClaimedOne => '受け取りました！';

  @override
  String get attendanceRoundDone => '1周達成！次の出席から新しい1周が始まります。';

  @override
  String get attendanceNewRoundTitle => '新しい1周を始めますか？';

  @override
  String attendanceNewRoundBody(String n) {
    return '新しい1周を始めると、前の1周の出席パス報酬（ゼリー$nを含む）は受け取れなくなります。受け取るには先に出席パスを購入してください。';
  }

  @override
  String get attendanceNewRoundGo => '新しい1周を始める';

  @override
  String attendancePassStrip(String max) {
    return '出席ごとにゼリー＋追加報酬 · 1周（$max回）の間';
  }

  @override
  String jellyShortBonus(String n) {
    return '初回 +$n';
  }

  @override
  String jellyShortTier(String n) {
    return '到達記念 +$n';
  }

  @override
  String get whatsNew29Attendance =>
      '出席簿 — 1日1回の出席で報酬・28回で1周、締め切りがないので休んだ日があっても大丈夫です';

  @override
  String get whatsNew29Shop =>
      'ショップ — 今日の無料ギフト・初回購入ギフト・新しい難易度到達から48時間ゼリーパック+30%・成長基金・ゼリー貯金箱・出席パス';

  @override
  String get whatsNew29Polish =>
      '便利機能 — ゼリーが足りないときその画面ですぐ購入・王中王戦のトーナメント表を枝分かれの図で・アイコンとウィンドウの絵を一新';

  @override
  String get shopSecToday => '今日の特典';

  @override
  String get shopSecPick => 'おすすめ';

  @override
  String get shopSecSpend => 'ゼリーで買う';

  @override
  String get shopSecJelly => 'ゼリー';

  @override
  String get shopSecPass => 'パス';

  @override
  String get shopSecPack => 'パッケージ';

  @override
  String get shopSecLook => '外見';

  @override
  String get skillFreePickBanner => '最初のスキルは無料！一般スキルを1つ選んですぐ解放';

  @override
  String get skillFreePickGo => '無料で解放';

  @override
  String skillFreePickTitle(String name) {
    return '$nameを無料で解放';
  }

  @override
  String get skillFreePickBody => '最初のスキルは一般スキルから1つ無料で解放できます。選べるのは1回だけです。';

  @override
  String get skillChainPop => '連携！';

  @override
  String skillChainFound(String a, String b) {
    return '新しい連携を発見！ $a → $b';
  }

  @override
  String skillGoalLeft(String name, String n) {
    return '目標スキル $name · 新しいボスあと$n体';
  }

  @override
  String skillGoalReady(String name) {
    return '目標スキル $name · かけらが集まりました';
  }

  @override
  String get skillGoalHintTab => 'スキルを押して目標にすると、ボス初撃破でそのスキルのかけらが手に入ります';

  @override
  String get skillGoalHint => 'スキルタブで目標スキルを決めると、ボス初撃破でそのスキルのかけらが手に入ります';

  @override
  String get skillGoalSet => '目標にする';

  @override
  String get skillGoalClear => '目標を外す';

  @override
  String get skillGoalBadge => '目標';

  @override
  String skillGoalSetDone(String name) {
    return 'ボス初撃破で$nameのかけらが手に入ります';
  }

  @override
  String get skillErrGoalGrade => 'この等級は、より高い難易度に行くと目標に選べます';

  @override
  String get skillSetHunt => '狩りセット';

  @override
  String get skillSetBoss => 'ボスセット';

  @override
  String get skillSetBossSame => '今はボス戦でも狩りセットを使います。ここで装備を変えるとボスセットが別に作られます。';

  @override
  String get skillSetBossOwn => 'ボス戦に入るとこのセットに変わります';

  @override
  String get skillSetReset => '狩りと同じに';

  @override
  String get skillOrderHint => '枠を押すと前へ移動します。順番で連携が生まれます。';

  @override
  String get skillChainsButton => '連携';

  @override
  String get skillChainsTitle => 'スキル連携';

  @override
  String get skillChainsBody =>
      '前の枠のスキルを使うと、すぐ後ろの枠のスキルが一度だけ強くなります。自動発動でも有効です。発動した連携はここに記録されます。';

  @override
  String skillChainPower(String v) {
    return '威力 +$v%';
  }

  @override
  String skillChainDuration(String v) {
    return '持続時間 +$v%';
  }

  @override
  String skillChainBlocked(String v, String n) {
    return '防いだ1発ごとに威力 +$v%（最大$n発）';
  }

  @override
  String skillChainMaterial(String v) {
    return 'このスキルで倒したモンスターの素材 ×$v';
  }

  @override
  String skillAbyssWeekly(String names, String x) {
    return '今週の深淵で強いスキル：$names（×$x）';
  }

  @override
  String get skillForkPick => '分かれ道を選ぶ';

  @override
  String skillForkAt(String lv) {
    return 'Lv.$lv 分かれ道';
  }

  @override
  String skillForkLocked(String lv) {
    return 'Lv.$lvで開放';
  }

  @override
  String skillForkWait(String time) {
    return '$time後に有効';
  }

  @override
  String skillForkNote(String h) {
    return '最初の選択はすぐ有効になります。後から変えるのは無料ですが、$h時間後に有効になります。';
  }

  @override
  String skillForkConfirm(String type, String h) {
    return '$typeに変えますか？$h時間はこの分かれ道の効果がありません。';
  }

  @override
  String get skillForkChange => '変える';

  @override
  String skillModPower(String v) {
    return '威力 +$v%';
  }

  @override
  String skillModBossPower(String v) {
    return 'ボスに威力 +$v%';
  }

  @override
  String skillModHuntPower(String v) {
    return '通常・精鋭モンスターに威力 +$v%';
  }

  @override
  String skillModLonger(String v) {
    return '持続時間 +$v%';
  }

  @override
  String skillModShorter(String v) {
    return '持続時間 -$v%';
  }

  @override
  String skillModCooldown(String v) {
    return 'クールタイム -$v%';
  }

  @override
  String skillModTiming(String v) {
    return '自分で押したときのみ・タイミングボーナス ×$v';
  }

  @override
  String skillModReflect(String v) {
    return '反射ダメージ ×$v';
  }

  @override
  String skillModRefund(String v) {
    return 'クールタイム払い戻し ×$v';
  }

  @override
  String skillModGuard(String v) {
    return '復活後$v秒間無敵';
  }

  @override
  String skillModPets(String v) {
    return '昆虫が何匹でも$v匹として計算';
  }

  @override
  String get skillModAutoReflect => '自動発動でも反射';

  @override
  String get skillTimeTitle => 'タイミングボーナス（自分で押した時）';

  @override
  String skillTimeBossHp(String v) {
    return 'ボスのHPが$v%以下の時';
  }

  @override
  String get skillTimeElite => '精鋭モンスターの時';

  @override
  String skillTimeEliteHp(String v) {
    return '精鋭モンスターのHPが$v%以下の時';
  }

  @override
  String skillTimeFresh(String v) {
    return 'モンスター出現から$v秒以内';
  }

  @override
  String skillTimePets(String v) {
    return '昆虫$v匹が全員立っている時';
  }

  @override
  String skillTimeWindow(String v) {
    return '噛まれる直前$v秒以内';
  }

  @override
  String skillTimePower(String v) {
    return '威力 ×$v';
  }

  @override
  String skillTimeDuration(String v) {
    return '持続時間 ×$v';
  }

  @override
  String skillTimeReflect(String v) {
    return 'ダメージを反射し、クールタイムが$v%減少';
  }

  @override
  String get skillElementTitle => '1匹目の昆虫の五行ボーナス';

  @override
  String get skillElementNone => '昆虫を装備すると、1匹目の五行に応じたボーナスが付きます';

  @override
  String skillElementFire(String s) {
    return '$s秒間続くダメージ';
  }

  @override
  String skillElementWater(String v) {
    return '最大HPの$v%回復';
  }

  @override
  String skillElementWood(String v) {
    return '持続時間 +$v%';
  }

  @override
  String skillElementWoodBurst(String v) {
    return '威力 +$v%';
  }

  @override
  String skillElementMetal(String s, String v) {
    return '$s秒間与えるダメージ +$v%';
  }

  @override
  String skillElementEarth(String s, String v) {
    return '$s秒間受けるダメージ -$v%';
  }

  @override
  String get skillTintTitle => '発動エフェクトの色';

  @override
  String get skillTintLocked => '最大レベルになると、余ったかけらで色を変えられます';

  @override
  String skillTintNote(String n) {
    return '1色につきかけら$n個・見た目だけで強さは変わりません';
  }

  @override
  String skillTintConfirm(String name, String n) {
    return '$nameの色をかけら$n個で手に入れますか？';
  }

  @override
  String get skillTintDefault => '基本';

  @override
  String get skillDetailOpen => '詳細';

  @override
  String get guideSkillGoal =>
      'スキル詳細で目標スキルを決めると、ボス初撃破のかけらがすべてそのスキルに入ります。新しい難易度に行くほど高い等級を目標にできます。';

  @override
  String guideSkillFork(String h) {
    return 'スキルがLv.5とLv.10になると、2つの道から1つを選びます。変更は無料ですが、有効になるまで$h時間かかります。';
  }

  @override
  String guideSkillChain(String n) {
    return '枠の順番も大切です。前の枠のスキルを使うと、すぐ後ろのスキルが一度強くなる連携が$n種類隠れています。ボスセットを別に組んでおくと、ボス戦で自動的に切り替わります。';
  }

  @override
  String get guideSkillTiming =>
      'スキルボタンが光っている時に押すとタイミングボーナスが付きます。1匹目の昆虫の五行に応じてアクティブスキルにおまけが付き、深淵では毎週2つのスキルが強くなります。';

  @override
  String get fairyHelper => 'お手伝い妖精';

  @override
  String get fairyIsHelper => 'お手伝い';

  @override
  String fairyHelperHint(String p) {
    return '能力値は加わらず、スキルだけを$p%の威力で一緒に使います。';
  }

  @override
  String fairyHelperLocked(String tier) {
    return '$tierから';
  }

  @override
  String get fairyHelperEmpty => 'お手伝いを選ぶ';

  @override
  String get fairyHelperSet => 'お手伝いにする';

  @override
  String get fairyHelperUnset => 'お手伝いをやめる';

  @override
  String get fairyErrand => 'おつかい';

  @override
  String get fairyErrandSend => 'おつかいに出す';

  @override
  String get fairyErrandGo => '出発';

  @override
  String fairyErrandHint(String n) {
    return '休んでいる妖精$n体を送ると、おみやげを持って帰ります。全員が得意ならもっと持ってきます。';
  }

  @override
  String get fairyErrandBack => '帰ってきたよ！';

  @override
  String get fairyErrandClaim => '受け取る';

  @override
  String fairyErrandGot(String items) {
    return '受け取りました · $items';
  }

  @override
  String fairyErrandPick(String n, String max) {
    return '妖精 $n/$max';
  }

  @override
  String get fairyErrandAuto => 'おまかせ';

  @override
  String get fairyErrandGood => '得意';

  @override
  String fairyErrandNeed(String n) {
    return '休んでいる妖精が$n体必要です';
  }

  @override
  String fairyErrandReward(String items) {
    return 'もらえるもの · $items';
  }

  @override
  String fairyErrandStone(String n) {
    return 'ランダム属性石 ×$n';
  }

  @override
  String fairyErrandAccel(String t, String n) {
    return '$t加速器 ×$n';
  }

  @override
  String fairyErrandDust(String n) {
    return '妖精の粉 ×$n';
  }

  @override
  String get fairyWish => '探す妖精';

  @override
  String get fairyWishNone => '決めない';

  @override
  String fairyWishHint(String p, String q) {
    return '次に巣へ入れる卵から、選んだ妖精が$p%の確率で生まれます（決めない場合$q%）。残りは均等です。';
  }

  @override
  String get fairyNextEgg => '次の卵';

  @override
  String get fairyNextAuto => '早く孵る卵から';

  @override
  String get fairyNextOff => '手で入れる';

  @override
  String get fairyNextNote => '伝説の卵は予約したときだけ自動で入ります。';

  @override
  String get fairyNextClear => '予約を解除';

  @override
  String get fairyNextPut => '予約する';

  @override
  String get fairyNestAuto => '次の卵を続けて孵す';

  @override
  String get fairyNewAuto => '初めての妖精なので、すぐに同行します！';

  @override
  String get fairyNewNow => '今の同行';

  @override
  String fairyBond(String n, String max) {
    return 'きずな $n/$max';
  }

  @override
  String fairyBondNext(String t) {
    return 'あと$t一緒に狩ると次の段階';
  }

  @override
  String get fairyBondFull => 'いちばんの仲良しです';

  @override
  String get fairyBondHint => '強さは変わりません。新しいセリフとしぐさが開き、最後には名前をつけられます。';

  @override
  String get fairyNameGive => '名前をつける';

  @override
  String fairyNameHint(String n) {
    return '最大$n文字 · 空欄なら元の名前';
  }

  @override
  String get fairyCastAuto => 'スキルを自動で使う';

  @override
  String get fairyCastAutoHint => 'オフにすると、狩り画面で妖精をタップしたときだけ使います';

  @override
  String fairyTapBonus(String x, String when) {
    return '狩り中にタップで×$x · $when';
  }

  @override
  String fairyWhenSelfHp(String v) {
    return '自分の体力が$v%以下のとき';
  }

  @override
  String get fairyWhenBig => '精鋭かボスと戦うとき';

  @override
  String get fairyWhenBoost => '連打で速くなっているとき';

  @override
  String get fairyWhenPets => '虫がすべて立っているとき';

  @override
  String get fairyErrLocked => 'まだ開いていません';

  @override
  String get fairyErrErrand => 'おつかい中の妖精です。帰ってきてからできます';

  @override
  String get fairyErrErrandBusy => 'すでにおつかいに出しています';

  @override
  String get fairyErrBadCount => '妖精の数を合わせて選んでください';

  @override
  String get notifFairyNestTitle => '妖精が生まれました！';

  @override
  String get notifFairyNestBody => '巣で新しい妖精が待っています。';

  @override
  String get notifFairyErrandTitle => '妖精たちが帰ってきました！';

  @override
  String get notifFairyErrandBody => 'おつかいのおみやげを受け取りましょう。';

  @override
  String guideFairyFun(String x, String n, String tier, String p, String w) {
    return '狩り画面で妖精をタップすると、たまったスキルをすぐに使い、ちょうどよい瞬間なら威力が×$xになります。一緒に狩るほどきずなが深まり、新しいセリフが開きます。休んでいる妖精$n体はおつかいに出せ、$tierからはお手伝い妖精がスキルを$p%の威力で一緒に使います。探す妖精を決めると$w%の確率で生まれます。';
  }

  @override
  String researchGoalName(String name) {
    return '目標 · $name';
  }

  @override
  String researchGoalNext(String n, String name) {
    return 'あと$nレベル · 次の研究 $name';
  }

  @override
  String researchGoalWait(String n) {
    return 'あと$nレベル · 研究中';
  }

  @override
  String get researchGoalReached => '目標に到達！タップして確認';

  @override
  String get researchGoalSet => '目標にする';

  @override
  String get researchGoalClear => '目標を消す';

  @override
  String get researchSlotPick => 'おすすめを見る';

  @override
  String researchShort(String list) {
    return '足りません：$list';
  }

  @override
  String get researchModeTitle => '研究の進め方';

  @override
  String get researchModeNormal => 'ふつう';

  @override
  String get researchModeRush => '急ぐ';

  @override
  String get researchModeCareful => 'じっくり';

  @override
  String researchModeHint(String t, String s) {
    return '時間 $t · サンプル $s';
  }

  @override
  String researchNextLevel(String n) {
    return '続けてLv$n';
  }

  @override
  String get researchNextRunning => '研究中';

  @override
  String researchDoctrineNew(String branch) {
    return '新しい教理を選べます（$branchの一覧の下）';
  }

  @override
  String get tabTourResearchExtras =>
      '分野を育てると一覧の下でさらに開きます。教理は二つから一つ、共鳴は二つの研究、キーストーンは分野全体を育てると有効になります。';

  @override
  String get guideResearchTitle => '研究所';

  @override
  String get guideResearchBody =>
      '研究は一度上げるとずっと残ります。狩り・育成・決闘・装備・経済の五分野があり、ゴールド・素材・化石・研究サンプルと時間を使います。終わった研究はすぐ適用され、研究所に入ると結果が見られます。';

  @override
  String get guideResearchSamples =>
      '研究サンプルはボスと精鋭が落とします。研究枠は最初1つで、極限と深淵で1つずつ増えます（ゼリーで先に買うこともできます）。';

  @override
  String guideResearchModes(String rt, String rs, String ct, String cs) {
    return '始めるときに進め方を選びます。急ぐは時間$rt・サンプル$rs、じっくりは時間$ct・サンプル$csです。';
  }

  @override
  String guideResearchBonus(String theme, String steps) {
    return '毎週一つの分野がテーマになり、時間が$theme短くなります。分野のすべての研究がLv$stepsに届くたびに効果が大きくなります（決闘能力値を除く）。';
  }

  @override
  String guideResearchDoctrine(String lv, String hours) {
    return '教理は二つのうち一つだけが有効になる分かれ道です。各分野の最初の教理はLv$lvで開きます。選び直しは無料ですが$hours時間かかります。';
  }

  @override
  String guideResearchKeystone(String r, String k) {
    return '共鳴は違う分野の二つの研究がどちらもLv$rになると自動で有効になります。キーストーンは分野のすべての研究がLv$kになると開き、自動強化などの便利な機能が使えます。教理やキーストーンを目標にすると、次にする研究がわかります。';
  }

  @override
  String get gradeUpReady => '等級 ↑';

  @override
  String gradeUpPotionTip(String n) {
    return '薬を$n個入れる';
  }

  @override
  String get titleGotTitle => '新しい称号を獲得！';

  @override
  String titleGotMore(String n) {
    return 'ほかに$n個の称号も獲得しました。プロフィール → 実績で見られます。';
  }

  @override
  String get titleWear => 'すぐ付ける';

  @override
  String titleNearest(String name, String n, String goal) {
    return 'もうすぐ達成 · $name $n/$goal';
  }

  @override
  String wildWishNone(String pct) {
    return '探す昆虫を決めると、野生の卵から$pctの確率で出ます。昆虫をタップして決めてください。';
  }

  @override
  String wildWishOn(String name, String pct) {
    return '探す昆虫 · $name（野生の卵の$pct）';
  }

  @override
  String get wildWishSet => '探す昆虫にする';

  @override
  String get wildWishClear => '探すのをやめる';

  @override
  String get wildWishLater => 'ふつう難易度から野生に出ます';

  @override
  String get breedOrderTitle => '今週の交配注文';

  @override
  String breedOrderWant(String element, String temperament, String name) {
    return '$element · $temperament $name';
  }

  @override
  String get breedOrderHint =>
      '交配で生まれた昆虫を成虫まで育てると報酬がもらえます。昆虫はそのまま残ります。両親の属性・気質が同じなら子も同じになります。';

  @override
  String get breedOrderClaim => '報酬を受け取る';

  @override
  String get breedOrderDone => '今週の注文は完了！月曜9時に新しい注文が届きます。';

  @override
  String get breedOrderGot => '注文の報酬を受け取りました！';

  @override
  String get abyssBlessingTitle => '深淵の祝福';

  @override
  String abyssBlessingBody(int n) {
    return '今週$n階クリアするごとにカードを1枚選べます。今週の深淵だけで有効で、選んだカードは変えられません。';
  }

  @override
  String abyssBlessingFloor(int floor) {
    return '$floor階の祝福';
  }

  @override
  String abyssBlessingPending(int n) {
    return '深淵の祝福を$n枚選べます';
  }

  @override
  String abyssBlessingOwned(int n) {
    return '今週の祝福 $n枚';
  }

  @override
  String specimenBoxBonus(String now, String max, int cap) {
    return '標本の記憶：狩りの攻撃・体力 +$now%（最大 +$max% · 標本$cap匹）';
  }

  @override
  String boardFewAbyss(int n, int full) {
    return '今週の深淵は$n人 — $full人になると順位報酬が全額になります';
  }

  @override
  String boardFewAbyssNone(int n, int min) {
    return '今週の深淵は$n人 — $min人未満だと順位報酬はありません';
  }

  @override
  String get practiceCounted => '練習決闘も今日の決闘として数えました（星・負傷はなし）';

  @override
  String get practiceCountsNow => '今は練習決闘も決闘の箱とお祭りに数えます。順位表の相手をタップしてください。';

  @override
  String get battleNeedBugsHow => '卵が孵化器でかえり、成虫になると決闘に出られます';

  @override
  String get battleGoStorage => '採集箱で見る';

  @override
  String get todayGo => '行く';

  @override
  String get tierBonusOnlyUsed => '初回2倍を受け取り済みのパックに付きます';

  @override
  String get gachaDrawFree => '1回引く・初回無料';

  @override
  String get whatsNew31Guild => 'ギルドがオープン — 作るか加入して、仲間と一緒に育てましょう';

  @override
  String get whatsNew31Mission => 'ギルドミッション — ひとりでは難しいミッションは仲間3人まで手伝えます';

  @override
  String get whatsNew31Boss => 'ギルドボス — 仲間と力を合わせて倒し、ギルドコインを獲得';

  @override
  String get whatsNew31Shop => '出席・ギルドショップ・ギルドバフ・ギルドギフトで毎日少しずつ強くなれます';

  @override
  String get whatsNew31Chat => 'チャット自動翻訳 — ほかの言語のメッセージも自分の言語で読めます';

  @override
  String get whatsNew33Incubator => '孵化器が休んでいるとき、理由を表示してすぐ解決できます';

  @override
  String get whatsNew33Tidy => 'まとめて整理 — 前からいる虫も整理して採集箱を空けられます';

  @override
  String get whatsNew33Chat => 'チャット — ブロックを解除できるようになり、連投するとしばらくチャット禁止になります';

  @override
  String get whatsNew32Abyss => '深淵の素材が大幅アップ — 深い階層ほど多く手に入ります';

  @override
  String get whatsNew32Idle => '放置中に集まる素材も、狩場に合わせて増えます';

  @override
  String get whatsNew32Mission => '極限に到達済みなら、強化ミッションを無料で変更できます';

  @override
  String get whatsNew30Hatch => '自動孵化 — 卵が自動で入って孵化します。新しい虫はまとめて整理できます';

  @override
  String get whatsNew30Bugs => '新しい昆虫10種・今週の昆虫・図鑑セットボーナス・ボスを初めて倒すと卵がもらえます';

  @override
  String get whatsNew30Boss => 'ワールドボス — 毎週みんなで巨大なボスに挑み、宝箱を分け合います';

  @override
  String get whatsNew30Festival => '森のお祭りでどんぐりを集め、1日3回の決闘で決闘の箱を開けます';

  @override
  String get whatsNew30Skill => 'スキル — 目標スキル・タイミングボーナス・連係・分かれ道・ボスセット';

  @override
  String get whatsNew30Fairy => '妖精 — おつかい・きずな・お手伝い・タップで使うスキル';

  @override
  String get whatsNew30Growth => '強化の分かれ道・深淵の祝福・研究方法と目標・終わった研究は自動で適用されます';

  @override
  String get whatsNew30Change =>
      '変更点 — 狩りで落ちる卵が減りました・ギフトと毎日の報酬のゴールドが減り、狩り場は早く進みます・決闘の研究の効果が下がり、リーグは3つになりました';

  @override
  String get guildGift => 'ギフト';

  @override
  String get guildGiftTitle => 'ギルドギフトボックス';

  @override
  String guildGiftNote(int max, int days) {
    return 'ギルドメンバーがショップで有料商品を購入（課金）すると、全員に箱が1つずつ届きます。1日$max個まで、$days日以内に受け取ってください。';
  }

  @override
  String guildGiftFrom(String name) {
    return '$nameさんのギフト';
  }

  @override
  String get guildGiftAnon => 'ギルドメンバーのギフト';

  @override
  String get guildGiftMine => 'あなたが贈ったギフト';

  @override
  String get guildGiftShowName => '名前を見せる';

  @override
  String get guildGiftHideName => '名前を隠す';

  @override
  String get guildGiftEmpty => 'まだギフトはありません';

  @override
  String get guildGiftClaim => 'すべて受け取る';

  @override
  String get guildGiftNothing => '今受け取れるものはありません';

  @override
  String get guildGiftLimit => '今日の分は受け取り済みです';

  @override
  String guildPassNow(int n) {
    return '有効なギルドパス $n枚';
  }

  @override
  String guildPassReady(String list) {
    return '受け取れる分：$list';
  }

  @override
  String guildPassLeft(int d) {
    return 'あなたのギルドパス 残り$d日';
  }

  @override
  String guildPassBuy(String price) {
    return 'ギルドパスを購入 $price';
  }

  @override
  String get guildPassNeedGuild => 'ギルドに入ってから購入できます';
}
