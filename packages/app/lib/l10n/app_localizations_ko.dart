// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '곤충 키우기';

  @override
  String get navHome => '홈';

  @override
  String get navCollect => '채집';

  @override
  String get navStorage => '채집함';

  @override
  String get navStorageShort => '채집함';

  @override
  String get navBattle => '전투';

  @override
  String get battleTitle => '곤충 결투';

  @override
  String battleTrophies(int n) {
    return '별 $n';
  }

  @override
  String get battleMyTeam => '내 팀 (3)';

  @override
  String get autoBattleRunning => '자동 전투 진행 중';

  @override
  String get battleStart => '전투 시작';

  @override
  String get battleNeedBugs => '성충 곤충이 있어야 결투할 수 있어요';

  @override
  String get battlePickTitle => '곤충 선택 (성충)';

  @override
  String get battleEmptySlot => '빈 칸';

  @override
  String get battleWin => '승리!';

  @override
  String get battleLose => '패배…';

  @override
  String get battleDraw => '무승부';

  @override
  String get battleReward => '보상';

  @override
  String get battleVs => 'VS';

  @override
  String get battleRestrain => '상극!';

  @override
  String get battleFoe => '상대';

  @override
  String get battleLog => '전투 로그';

  @override
  String get battleAgain => '다시 도전';

  @override
  String get battleTeamEmpty => '팀에 곤충을 넣어주세요';

  @override
  String get battleSkip => '건너뛰기';

  @override
  String battleHpPct(String v) {
    return '체력 $v%';
  }

  @override
  String get battleAuto => '자동 전투';

  @override
  String get battleManual => '수동 전투';

  @override
  String get battleManualDesc => '심리전 · 매 수를 직접 선택';

  @override
  String get battleYourMove => '수를 고르세요';

  @override
  String get battleEnergy => '기력';

  @override
  String get battleClashWin => '기선제압!';

  @override
  String get battleClashLose => '허를 찔렸다';

  @override
  String get battleClashEven => '팽팽한 탐색';

  @override
  String get injuryTitle => '회복 중';

  @override
  String get injuryDesc => '회복 전까지 결투에 편성할 수 없어요';

  @override
  String injuryHealJelly(int n) {
    return '젤리 $n로 즉시회복';
  }

  @override
  String get notEnoughJelly => '곤충젤리가 부족해요';

  @override
  String get scoutBoard => '스카우트 보드';

  @override
  String get scoutRefresh => '새로고침';

  @override
  String get scoutRefreshFree => '새로고침 (무료)';

  @override
  String scoutRefreshJelly(int n) {
    return '새로고침 (젤리 $n)';
  }

  @override
  String get scoutRefreshDone => '오늘 새로고침 끝';

  @override
  String get scoutEasy => '약함';

  @override
  String get scoutEven => '대등';

  @override
  String get scoutHard => '강함';

  @override
  String get leagueBronze => '브론즈';

  @override
  String get leagueSilver => '실버';

  @override
  String get leagueGold => '골드';

  @override
  String get leaguePlatinum => '플래티넘';

  @override
  String get leagueDiamond => '다이아';

  @override
  String leagueToNext(int n, String name) {
    return '$name까지 $n🏆';
  }

  @override
  String get leagueMaxRank => '최고 등급';

  @override
  String get leagueClaimReward => '승급 보상 수령';

  @override
  String get leaguePromoTitle => '승급 보상';

  @override
  String get seasonEndTitle => '시즌 종료!';

  @override
  String seasonPeak(String name) {
    return '종료 시 등급: $name';
  }

  @override
  String seasonTrophyReset(int from, int to) {
    return '별 $from → $to';
  }

  @override
  String seasonEndsIn(String time) {
    return '시즌 $time 남음';
  }

  @override
  String get synergyLabel => '상생';

  @override
  String get synergyHint =>
      '곤충 2마리 이상 배치 · 앞 곤충이 뒤 곤충의 기운을 북돋우면 팀이 강해져요 (순서 중요)';

  @override
  String get teamReorderHint => '끌어서 순서 변경';

  @override
  String get leagueSeasonTitle => '리그 · 시즌';

  @override
  String get modeManual => '직접 던지기';

  @override
  String get modeAuto => '빠른 결투';

  @override
  String get opponentWild => '야생';

  @override
  String get opponentPick => '상대 고르기';

  @override
  String get accountTitle => '계정';

  @override
  String get accountAnonymous => '지금은 기기 임시 계정이에요';

  @override
  String accountSignedIn(String email) {
    return '$email 로 로그인됨';
  }

  @override
  String get accountSignIn => '구글로 로그인';

  @override
  String get accountDelete => '계정 삭제';

  @override
  String get accountDeleteTitle => '정말 계정을 삭제할까요?';

  @override
  String accountDeleteBody(String word) {
    return '곤충·재화·결투 기록·짝짓기 기록이 모두 사라지고 되돌릴 수 없어요.\n\n확인을 위해 아래에 «$word» 라고 입력해 주세요.';
  }

  @override
  String get accountDeleteWord => '삭제';

  @override
  String get accountDeleteConfirm => '영구 삭제';

  @override
  String get accountDeleteDone => '계정과 데이터를 삭제했어요';

  @override
  String get accountDeleteFailed => '삭제하지 못했어요. 잠시 후 다시 시도해 주세요';

  @override
  String get accountDeleteOffline => '온라인 연결이 없어 삭제할 수 없어요';

  @override
  String get accountDeleteWarnPurchase => '구매하신 상품은 환불되지 않으며, 복원할 수 없게 됩니다.';

  @override
  String get accountSignOut => '로그아웃';

  @override
  String get accountSignedOut => '로그아웃했어요';

  @override
  String get accountSignOutTitle => '로그아웃할까요?';

  @override
  String get accountSignOutBody =>
      '진행 상황은 계정에 저장돼 있어요. 로그아웃하면 이 기기에서는 처음부터 시작하고, 같은 계정으로 다시 로그인하면 진행이 돌아와요.';

  @override
  String get accountSignOutUploadFailed =>
      '서버에 저장하지 못해 로그아웃을 취소했어요. 잠시 뒤 다시 시도해 주세요';

  @override
  String get accountSignInFailed => '로그인하지 못했어요';

  @override
  String get accountWhy => '로그인하면 폰을 바꿔도 진행 상황을 이어서 할 수 있어요.';

  @override
  String get accountUnavailable => '지금 빌드에서는 로그인을 쓸 수 없어요';

  @override
  String get accountAnonRisk => '로그인하지 않으면 기기를 바꾸거나 앱을 지웠을 때 진행 상황을 되살릴 수 없어요.';

  @override
  String get loginNudge => '게스트 · 로그인';

  @override
  String get accountSyncTitle => '어느 진행 상황을 쓸까요?';

  @override
  String get accountSyncBody => '이 계정에 저장된 진행 상황이 있어요. 어느 쪽을 쓸지 골라주세요.';

  @override
  String get accountKeepDevice => '지금 기기 것';

  @override
  String get accountUseCloud => '저장된 것 불러오기';

  @override
  String get cloudTitle => '클라우드 백업';

  @override
  String get cloudBackup => '백업하기';

  @override
  String get cloudRestore => '복원하기';

  @override
  String get cloudBackupDone => '클라우드에 백업했어요';

  @override
  String get cloudRestoreDone => '백업에서 복원했어요';

  @override
  String get cloudRestoreConfirm => '지금 진행 상황을 백업 내용으로 덮어씁니다. 되돌릴 수 없어요.';

  @override
  String get cloudFailed => '실패했어요. 잠시 후 다시 시도해주세요';

  @override
  String get cloudNoBackup => '아직 백업이 없어요';

  @override
  String cloudLastBackup(String when) {
    return '마지막 백업: $when';
  }

  @override
  String get cloudUnavailable => '온라인 연결이 없어 백업을 쓸 수 없어요';

  @override
  String get cloudAnonWarning =>
      '지금은 기기 임시 계정이라, 앱을 삭제하면 백업도 함께 사라져요. 로그인하면 다른 기기에서도 이어서 할 수 있어요.';

  @override
  String get tabCraft => '제작';

  @override
  String get tabStore => '상점';

  @override
  String get adNotReady => '지금은 광고가 준비되지 않았어요. 잠시 후 다시 시도해 주세요';

  @override
  String get adDismissed => '광고를 끝까지 봐야 보상을 받을 수 있어요';

  @override
  String get adFailed => '광고를 불러오지 못했어요';

  @override
  String get adLoading => '광고 불러오는 중…';

  @override
  String get storeOwned => '보유중';

  @override
  String get storeRestore => '구매 복원';

  @override
  String get storeRestoreDone => '구매 내역을 복원했어요';

  @override
  String storeBought(String name) {
    return '$name 구매 완료!';
  }

  @override
  String get storeFailed => '구매하지 못했어요';

  @override
  String get storeCanceled => '구매를 취소했어요';

  @override
  String get storePending =>
      '결제를 확인하고 있어요. 확인되면 자동으로 지급돼요. 몇 분 뒤에도 안 들어오면 상점에서 \'구매 복원\'을 눌러 주세요';

  @override
  String get storeUnavailable => '이 기기에서는 결제를 쓸 수 없어요';

  @override
  String get storeNotRegistered => '아직 판매 준비 중인 상품이에요';

  @override
  String get storeDevMode => '개발 모드 — 실제 결제가 아니라 바로 지급됩니다';

  @override
  String storePassLeft(int days) {
    return '$days일 남음';
  }

  @override
  String get storePurchased => '구매 완료';

  @override
  String get storeStorageFull =>
      '채집함이 가득 차서 덤으로 주는 알을 받을 수 없어요. 칸을 비운 뒤 구매해 주세요.';

  @override
  String get storeWeeklyDone => '이번 주 완료';

  @override
  String get storeWeeklyNext => '다음 주 월요일 09시에 다시 살 수 있어요';

  @override
  String get biomeForest => '숲';

  @override
  String get biomeVolcano => '용암굴';

  @override
  String get biomeBadlands => '황무지';

  @override
  String get biomeCity => '폐허도시';

  @override
  String get biomeDeep => '심해';

  @override
  String locationAffinity(String element) {
    return '$element 곤충 강화';
  }

  @override
  String get breedingTitle => '짝짓기';

  @override
  String breedingSlotsLabel(int used, int cap) {
    return '$used/$cap';
  }

  @override
  String get breedingNew => '새 짝짓기';

  @override
  String get breedingPickMother => '엄마 곤충 고르기 (♀ 어른)';

  @override
  String get breedingPickFather => '아빠 곤충 고르기 (♂ · 같은 종류)';

  @override
  String get breedingNoFemales => '짝짓기할 엄마(♀ 어른) 곤충이 없어요';

  @override
  String get breedingNoMate => '같은 종류의 아빠(♂ 어른) 곤충이 없어요';

  @override
  String get breedingInProgress => '알 낳는 중';

  @override
  String breedCooldownLeft(Object time) {
    return '$time 후 가능';
  }

  @override
  String get breedingGotEgg => '알이 나왔어요! 부화기에 넣어 키우세요';

  @override
  String get leaderboardLocalNote => '로컬 랭킹 · 온라인 연동 준비 중';

  @override
  String get leaderboardOnlineNote => '온라인 랭킹 · 실시간 반영';

  @override
  String get backendOnline => '온라인';

  @override
  String get backendLocal => '로컬';

  @override
  String get backendServer => '서버연결';

  @override
  String settingsBuildLabel(String label) {
    return '빌드 $label';
  }

  @override
  String get rankKindTrophies => '별';

  @override
  String get leaderboardUnranked => '순위권 밖';

  @override
  String get rankKindLevel => '레벨';

  @override
  String get rankKindStage => '진행도';

  @override
  String leaderboardMyRank(int n) {
    return '내 순위 #$n';
  }

  @override
  String get stanceAttack => '공격';

  @override
  String get stanceDefend => '방어';

  @override
  String get stanceHeal => '회복';

  @override
  String get elementFire => '화';

  @override
  String get elementWater => '수';

  @override
  String get elementWood => '목';

  @override
  String get elementMetal => '금';

  @override
  String get elementEarth => '토';

  @override
  String get homeTitle => '트랩 현황';

  @override
  String get homeMaterialsTitle => '재료';

  @override
  String slotLabel(int index) {
    return '칸 $index';
  }

  @override
  String get slotEmpty => '비어 있음';

  @override
  String get slotInstallCta => '트랩 설치하기';

  @override
  String elapsedLabel(String duration) {
    return '경과 $duration / 최대 8시간';
  }

  @override
  String get collectButton => '수령';

  @override
  String collectResultSnack(int materialCount, int bugCount) {
    return '재료 $materialCount개, 곤충 $bugCount마리 획득!';
  }

  @override
  String get collectNothingSnack => '아직 수령할 게 없어요';

  @override
  String get homeYard => '내 채집터';

  @override
  String get collecting => '채집 중';

  @override
  String get readyLabel => '수령 대기';

  @override
  String get collectAll => '모두 받기';

  @override
  String get comingSoon => '준비 중이에요';

  @override
  String offlineBanner(int materialCount, int bugCount) {
    return '돌아왔어요! 재료 $materialCount · 곤충 $bugCount 대기 중';
  }

  @override
  String chapterTitle(int n) {
    return '$n장';
  }

  @override
  String chapterRemaining(int count) {
    return '다음 챕터까지 곤충 $count마리';
  }

  @override
  String get statusForaging => '채집 중…';

  @override
  String get statusIdle => '트랩을 설치하면 채집을 시작해요';

  @override
  String get navUpgrade => '강화';

  @override
  String get navShop => '상점';

  @override
  String get navEquip => '장비';

  @override
  String get navSkills => '스킬';

  @override
  String get navFairy => '요정';

  @override
  String get navResearch => '연구소';

  @override
  String get navSwitch => '전환';

  @override
  String get upgradeTitle => '능력치 강화';

  @override
  String get retreat => '후퇴!';

  @override
  String offlineReward(String gold, String xp) {
    return '돌아왔어요! 💰$gold · 🔷$xp 획득';
  }

  @override
  String get offlineTitle => '돌아왔어요!';

  @override
  String offlineBugsBlocked(int count) {
    return '채집함이 가득 차서\n새 알을 받지 못했어요';
  }

  @override
  String get fairyRerollPending => '재굴림 결과 고르기';

  @override
  String offlineBugs(int count) {
    return '🥚 곤충 알 $count개를 채집했어요';
  }

  @override
  String offlineElapsed(String time) {
    return '$time 동안 모은 방치 보상이에요';
  }

  @override
  String get offlineGoldLabel => '골드';

  @override
  String get offlineColNoBuffGot => '버프 없이 받음';

  @override
  String get offlineColBuffWould => '버프 있었다면';

  @override
  String get offlineColNoBuffWould => '버프 없었다면';

  @override
  String get offlineColBuffGot => '버프 있어서 받음';

  @override
  String offlineApprox(String value) {
    return '약 $value';
  }

  @override
  String get offlineRowEggs => '곤충 알';

  @override
  String get offlineRowMaterials => '재료';

  @override
  String get offlineRowFairyStone => '속성석';

  @override
  String get offlineRowDuelStone => '결투석';

  @override
  String get offlineRowPotion => '성장물약';

  @override
  String buffWaitTitle(String name) {
    return '$name 활성화 중…';
  }

  @override
  String get buffWaitHint => '끝까지 기다리면 무료로 켜져요.\n화면을 닫거나 앱을 내리면 취소돼요.';

  @override
  String buffWaitJelly(int cost) {
    return '젤리 $cost개로 바로 켜기';
  }

  @override
  String get offlineRareBuffOnly => '버프 켤 때만';

  @override
  String offlineRareNote(int hours) {
    return '속성석·결투석·성장물약은 방치 중 \'채집가의 손길\' 버프가 켜져 있을 때만 나와요 · 하루 = 방치 $hours시간 기준';
  }

  @override
  String offlineRareDaily(String count) {
    return '하루 약 $count개';
  }

  @override
  String get offlineXpLabel => '경험치';

  @override
  String offlineRareLine(String items) {
    return '✨ 정예에게서 $items';
  }

  @override
  String offlineRareFairyStone(int count) {
    return '속성석 $count';
  }

  @override
  String offlineRareDuelStone(int count) {
    return '결투석 $count';
  }

  @override
  String offlineRarePotion(int count) {
    return '성장물약 $count';
  }

  @override
  String get offlineBuffBonusTitle => '버프 덕분에 더 받았어요';

  @override
  String get offlineBuffMissedTitle => '버프가 켜져 있었다면 더 받았을 거예요';

  @override
  String get offlineBuffMissedButton => '버프 켜러 가기';

  @override
  String offlineGainGold(String amount) {
    return '골드 +$amount';
  }

  @override
  String offlineGainXp(String amount) {
    return '경험치 +$amount';
  }

  @override
  String offlineGainMaterials(String count) {
    return '재료 약 +$count';
  }

  @override
  String offlineGainBugs(int count) {
    return '곤충 약 $count마리';
  }

  @override
  String offlineGainBugsRare(int count, int rare) {
    return '곤충 약 $count마리(희귀 이상 약 $rare)';
  }

  @override
  String offlineGainFairyStones(int count) {
    return '속성석 약 +$count';
  }

  @override
  String offlineGainDuelStones(int count) {
    return '결투석 약 +$count';
  }

  @override
  String offlineGainPotions(int count) {
    return '성장물약 약 +$count';
  }

  @override
  String durationHm(int h, int m) {
    return '$h시간 $m분';
  }

  @override
  String durationH(int h) {
    return '$h시간';
  }

  @override
  String durationM(int m) {
    return '$m분';
  }

  @override
  String durationS(int s) {
    return '$s초';
  }

  @override
  String get upAttack => '채집력';

  @override
  String get upAttackSpeed => '손놀림';

  @override
  String get upCrit => '급소 노리기';

  @override
  String get upCritDamage => '강타';

  @override
  String get upBossDamage => '투지';

  @override
  String get upMaxHp => '체력';

  @override
  String get upDefense => '맷집';

  @override
  String get upRegen => '회복력';

  @override
  String get upReward => '판매 수완';

  @override
  String get upXp => '채집 지식';

  @override
  String get upBugFind => '곤충 감각';

  @override
  String get upMaterialFind => '꼼꼼한 손질';

  @override
  String get upEvade => '회피';

  @override
  String get upBoost => '집중력';

  @override
  String get upBugBuff => '도감 통달';

  @override
  String get statAttack => '공격력';

  @override
  String get statAttackSpeed => '공격속도';

  @override
  String get statReward => '골드 보너스';

  @override
  String get notEnoughGold => '골드가 부족해요';

  @override
  String get curGold => '골드';

  @override
  String get rewardGained => '획득 보상';

  @override
  String get bossLabel => '보스';

  @override
  String zoneLabel(int n) {
    return '사냥터 $n';
  }

  @override
  String get zoneFinalLabel => '최종 사냥터';

  @override
  String get bossChallenge => '보스 도전';

  @override
  String bossChallengeLocked(int n) {
    return '보스 도전까지 $n마리';
  }

  @override
  String get bossChallengeFailed => '보스에게 밀려났어요. 더 강해져서 다시 도전하세요';

  @override
  String bossAutoCountdown(int n) {
    return '$n초 뒤 자동 도전';
  }

  @override
  String get bossIntroTitle => '보스가 나타났어요!';

  @override
  String get bossIntroBody => '잡으면 다음 사냥터로 갈 수 있어요.';

  @override
  String get bossIntroAuto =>
      '자동 도전을 켜 둘까요? 게이지가 차면 잠시 뒤 스스로 보스에 도전해요. 설정에서 언제든 바꿀 수 있어요.';

  @override
  String get bossIntroOk => '알겠어요';

  @override
  String get settingsGameplay => '게임';

  @override
  String get settingsAutoBoss => '보스 자동 도전';

  @override
  String get bossFlee => '도망치기';

  @override
  String get bossFleeTitle => '도망칠까요?';

  @override
  String get bossFleeDesc => '사냥터 게이지가 비워져요.\n쓰러졌을 때와 같아요.';

  @override
  String get bossFled => '도망쳤어요 · 게이지가 비워졌어요';

  @override
  String bossChallengeFailedHp(int pct) {
    return '보스에게 밀려났어요 · 보스 체력 $pct% 남음';
  }

  @override
  String bossAutoPaused(int pct) {
    return '보스가 아직 강해요 — 보스 체력 $pct% 남음, 강해진 뒤 눌러 주세요';
  }

  @override
  String get bossAutoPausedShort => '자동 멈춤';

  @override
  String get bossIntroKeepOn => '켜 두기';

  @override
  String get bossIntroTurnOff => '끄기';

  @override
  String get whatsNewTitle => '업데이트 내용';

  @override
  String whatsNewSubtitle(String version) {
    return 'v$version 에서 바뀐 것';
  }

  @override
  String get whatsNewOk => '확인';

  @override
  String get whatsNewAvatar =>
      '프로필 그림 — 홈 왼쪽 위 초상화 → 프로필 카드의 그림을 눌러 21개 중에서 골라요(채팅·랭킹·결투·대회에 보여요)';

  @override
  String get whatsNewDuelPower => '결투 전투력이 모든 능력치를 반영한 실전 전투력으로 바뀌었어요';

  @override
  String get whatsNewPolish => '장비 다듬기 — 옵션 종류를 고르고, 이전 값과 새 값 중 남길 쪽을 골라요';

  @override
  String get whatsNewStar => '별 강화 — 같은 부위 장비를 재료로 별을 올리면 옵션 효과가 커져요 (최대 5성)';

  @override
  String get whatsNewTranscend => '공방 초월 — 공방 최대 등급에서 초월하면 옵션 최대치가 올라요';

  @override
  String get whatsNewHuntDefense => '사냥의 체력·맷집·회복력 강화가 바로 체감돼요 (사냥터 몬스터 수치 변경)';

  @override
  String get whatsNewMissionSwap =>
      '미션 목표는 상한까지 · 보상은 지금 사냥터 10분치 · 젤리 5개로 다른 미션으로 바꿀 수 있어요';

  @override
  String get whatsNewTrainEqual => '훈련 포인트를 모든 곤충이 같은 기준(최대 102점)으로 받아요';

  @override
  String get whatsNewSkillUnlock => '만능 조각으로 스킬 해금 · 번데기 방벽이 레벨마다 길어져요';

  @override
  String zoneKillsLabel(int n, int m) {
    return '처치 $n/$m';
  }

  @override
  String get tapBoostHint => '화면을 탭해 부스트!';

  @override
  String levelBadge(int n) {
    return 'Lv $n';
  }

  @override
  String get collectTitle => '채집 필드';

  @override
  String get collectPickTrap => '트랩 선택';

  @override
  String get collectPickSlot => '칸 선택';

  @override
  String collectInstalledSnack(String trap, String field) {
    return '$field에 $trap 설치 완료';
  }

  @override
  String get locked => '잠김';

  @override
  String get install => '설치';

  @override
  String get storageTitle => '채집함';

  @override
  String get storageEmpty => '아직 수집한 곤충이 없어요.\n채집으로 모아보세요!';

  @override
  String storageCount(int count) {
    return '$count마리';
  }

  @override
  String storageCapacityCount(int used, int cap) {
    return '$used/$cap';
  }

  @override
  String storageCapacityLabel(int used, int cap) {
    return '채집함 $used / $cap칸';
  }

  @override
  String get storageFullBanner => '채집함이 가득 찼어요\n곤충이 들어오지 않아요';

  @override
  String get storageFullSnack => '채집함이 가득 찼어요. 분해하거나 확장해 주세요.';

  @override
  String storageExpand(int n, int jelly) {
    return '+$n칸 · 젤리 $jelly';
  }

  @override
  String get dexTitle => '곤충 도감';

  @override
  String get dexDiscovered => '발견';

  @override
  String get dexConquered => '정복';

  @override
  String get dexVariant => '이색';

  @override
  String get dexComplete => '이 종은 완료했어요';

  @override
  String get dexCompleteShort => '수집완료';

  @override
  String get dexConqueredYes => '완료';

  @override
  String get dexConqueredNo => '아직';

  @override
  String dexConquerNeed(int need, int now) {
    return '$need레벨 필요 (지금 $now)';
  }

  @override
  String get dexMaxSize => '최대 크기';

  @override
  String dexMaxSizeFemale(String mm) {
    return '암컷 최대 ${mm}mm';
  }

  @override
  String get dexMaxPotential => '최고 포텐셜';

  @override
  String get dexNotFound => '아직 만나지 못한 곤충이에요. 채집으로 찾아보세요!';

  @override
  String dexClaim(Object n) {
    return '도감 보상 $n개 받기';
  }

  @override
  String dexClaimedSnack(Object gold, Object jelly) {
    return '도감 보상 획득! 골드 $gold · 젤리 $jelly';
  }

  @override
  String get dexTabBugs => '곤충';

  @override
  String get dexTabBosses => '보스';

  @override
  String get dexBosses => '보스 수집';

  @override
  String get dexBossNotFound => '아직 잡지 못한 보스예요. 이 난이도의 사냥터에서 보스를 쓰러뜨리면 기록돼요.';

  @override
  String get dexBossHint => '난이도마다 따로 모아요. 아래 난이도로 내려가 잡아도 기록돼요.';

  @override
  String dexClaimedFossil(Object fossil) {
    return '화석 $fossil개도 받았어요';
  }

  @override
  String dexBonusSummary(String atk, String hp, String gold) {
    return '지금 도감 보너스 — 공격 +$atk% · 체력 +$hp% · 골드 +$gold%';
  }

  @override
  String get speciesPassiveTitle => '종 고유 능력';

  @override
  String get speciesPassiveHint =>
      '이 곤충을 애완펫으로 장착하면 붙어요. 같은 종류의 패시브를 여러 마리 장착하면 합쳐져요.';

  @override
  String get storageFilterLabel => '받을 등급';

  @override
  String get storageFilterAll => '전부';

  @override
  String storageFilterSnack(Object grade) {
    return '$grade 미만은 자동으로 놓아주고 재료로 바꿔요';
  }

  @override
  String get autoSynthTitle => '자동 합성';

  @override
  String autoSynthHint(Object n) {
    return '같은 종이 $n마리 모이면 자동으로 합성해 포텐셜을 올려요. 장착 중·부화 중인 곤충은 쓰지 않아요.';
  }

  @override
  String get autoSynthNone => '합성할 수 있는 곤충이 없어요';

  @override
  String autoSynthPreview(Object count, Object used) {
    return '$count개체 합성됩니다 ($used마리 사용)';
  }

  @override
  String autoSynthDone(Object count, Object used) {
    return '$count개체 합성했어요 ($used마리 사용)';
  }

  @override
  String get autoSynthRun => '자동 합성';

  @override
  String get eventIntroTitle => '왕충 선발대회란?';

  @override
  String get eventIntroStart => '시작하기';

  @override
  String get eventHelp => '대회 설명 다시 보기';

  @override
  String eventCardTitle(Object n) {
    return '$n웨이브 돌파!\n하나를 고르세요';
  }

  @override
  String get eventCardHint => '고른 강화는 이번 판이 끝날 때까지 남아요';

  @override
  String get cardHeal_s => '응급 처치';

  @override
  String get cardHeal_sDesc => '체력을 30% 회복해요';

  @override
  String get cardHeal_l => '완전 회복';

  @override
  String get cardHeal_lDesc => '체력을 70% 회복해요';

  @override
  String get cardAtk_s => '예리한 턱';

  @override
  String get cardAtk_sDesc => '공격력 +12%';

  @override
  String get cardAtk_l => '맹공';

  @override
  String get cardAtk_lDesc => '공격력 +28%';

  @override
  String get cardDef_s => '단단한 표피';

  @override
  String get cardDef_sDesc => '방어력 +18%';

  @override
  String get cardHp_s => '강인한 체격';

  @override
  String get cardHp_sDesc => '최대 체력 +15%';

  @override
  String get cardRevive => '생명의 이슬';

  @override
  String get cardReviveDesc => '체력이 바닥나도 한 번, 체력 50%로 일어나 같은 웨이브를 다시 싸워요';

  @override
  String get cardSkip => '우회로';

  @override
  String get cardSkipDesc => '다음 웨이브를 싸우지 않고 통과해요';

  @override
  String eventFlyerPeriod(String start, String end) {
    return '$start ~ $end';
  }

  @override
  String get eventPeriodLabel => '대회 기간';

  @override
  String get eventFlyerHeadline => '가장 멀리 간 곤충 조련사를 찾습니다';

  @override
  String get eventFlyerPrize => '1등에게 진짜 곤충을 보내드려요';

  @override
  String get eventFlyerPrizeNote => '국내 배송 · 판매처에서 직접 발송';

  @override
  String get eventFlyerHow => '참가 방법';

  @override
  String get eventFlyerHow1 => '가장 잘 키운 성충 1마리를 골라 출전';

  @override
  String get eventFlyerHow2 => '웨이브를 깰 때마다 강화 카드 1장 선택';

  @override
  String get eventFlyerHow3 => '더 멀리 간 사람이 순위 위로';

  @override
  String get eventFlyerRules => '꼭 알아두세요';

  @override
  String get eventFlyerRule1 =>
      '**키운 그대로** 싸워요 — 포텐셜·수련·돌파·훈련 포인트가 모두 반영돼요(결투와 같은 능력치)';

  @override
  String get eventFlyerRule2 => '적의 오행은 웨이브마다 바뀌어요 — 내 곤충이 약한 색의 웨이브에서 고비가 와요';

  @override
  String get eventFlyerRule3 => '출전하면 곤충이 다쳐서 회복실에서 쉬어야 해요 — 젤리로 바로 회복할 수 있어요';

  @override
  String eventFlyerRule4(int daily, int jelly, int extra) {
    return '참가권은 매일 아침 $daily장씩 채워지고, 젤리 $jelly개로 하루 $extra장까지 더 충전할 수 있어요';
  }

  @override
  String get eventFlyerLogin => '순위에 오르려면 로그인이 필요해요 (게스트는 참여만 가능)';

  @override
  String get eventTitle => '왕충 선발대회';

  @override
  String eventBanner(Object n) {
    return '왕충 선발대회 진행 중 · 참가권 $n장';
  }

  @override
  String get eventClosed => '지금은 열린 대회가 없어요';

  @override
  String get battleNeedServer => '결투는 온라인 연결이 필요해요';

  @override
  String get eventQuitFailed => '그만두지 못했어요 — 연결을 확인하고 다시 눌러 주세요';

  @override
  String get eventBugUnavailable => '고른 곤충으로는 도전할 수 없어요 — 다른 곤충을 골라 주세요';

  @override
  String get injuryHealConfirmTitle => '즉시 회복';

  @override
  String injuryHealConfirm(int n) {
    return '젤리 $n개를 써서 지금 회복할까요?';
  }

  @override
  String get trainingInstantTitle => '훈련 즉시 완료';

  @override
  String get squadTrainingBadge => '훈련 중';

  @override
  String get eventNeedServer => '대회는 온라인 연결이 필요해요';

  @override
  String eventTickets(int n, int max) {
    return '참가권 $n/$max';
  }

  @override
  String get eventBestRecord => '내 최고 기록';

  @override
  String get eventNoRecord => '아직 도전하지 않았어요';

  @override
  String eventWaveRecord(String n) {
    return '$n웨이브';
  }

  @override
  String eventScore(Object n) {
    return '$n점';
  }

  @override
  String eventMyRank(Object n) {
    return '내 순위 #$n';
  }

  @override
  String get eventPickTeam => '출전 곤충 1마리를 고르세요';

  @override
  String get eventPickOrder => '적을 한 마리씩 연속으로 상대해요 · 판마다 던지기 게이지 · 체력이 목숨이에요';

  @override
  String get eventNormalizeTitle => '키운 만큼 강해요';

  @override
  String eventNormalizeBody(int pct) {
    return '결투와 같은 능력치로 싸워요 — 포텐셜·수련·돌파·훈련 포인트·특성이 모두 반영돼요. 장외·뒤집기로 지면 체력이 $pct% 깎이고 같은 웨이브를 다시 싸워요. 체력이 바닥나면 끝이에요.';
  }

  @override
  String eventFatigueLeft(Object time) {
    return '$time 후 출전 가능';
  }

  @override
  String eventRestHours(Object h) {
    return '⏳$h시간';
  }

  @override
  String eventRestMinutes(Object m) {
    return '⏳$m분';
  }

  @override
  String get eventChallenge => '도전 (참가권 1장)';

  @override
  String get eventNoTicket => '참가권이 없어요';

  @override
  String get eventAdTicket => '무료 참가권 받기';

  @override
  String get eventJellyTicket => '참가권 충전';

  @override
  String get eventNoJelly => '젤리가 부족해요';

  @override
  String get eventAdLimit => '오늘 무료 보상을 모두 받았어요';

  @override
  String get eventTicketFull => '참가권이 가득 찼어요';

  @override
  String eventResultTitle(Object n) {
    return '$n웨이브 도달!';
  }

  @override
  String get eventLeadStrong => '유리';

  @override
  String get eventLeadWeak => '불리';

  @override
  String eventTicketBought(int n) {
    return '참가권 $n장을 충전했어요';
  }

  @override
  String eventTicketDaily(int used, int max) {
    return '오늘 $used/$max';
  }

  @override
  String get eventStopWipe => '팀이 전멸해서 여기서 끝났어요.';

  @override
  String get eventStopJudge =>
      '20라운드가 지나 체력 비율 판정에서 밀렸어요. 곤충이 남아 있어도 여기서 끝납니다.';

  @override
  String get eventStopMax => '마지막 웨이브까지 모두 클리어했어요!';

  @override
  String get eventNewBest => '최고 기록 갱신!';

  @override
  String eventKeptBest(Object n) {
    return '최고 기록은 $n웨이브예요';
  }

  @override
  String eventWaveCleared(Object n) {
    return '$n웨이브 돌파!';
  }

  @override
  String get eventFastForward => '빨리감기';

  @override
  String get eventNextWave => '다음 적 속성';

  @override
  String get eventLead => '선봉';

  @override
  String get eventSetLead => '선봉으로';

  @override
  String get eventLeadHint => '곤충을 눌러 다음 선봉을 정해요';

  @override
  String get eventRanking => '순위';

  @override
  String get eventRankEmpty => '아직 순위가 없어요';

  @override
  String get eventAnonWarn => '게스트 계정은 순위에 오르지 않아요. 로그인하면 참여할 수 있어요.';

  @override
  String get eventKoreaOnly =>
      '실물 경품은 국내 거주자에게만 배송돼요. 순위와 게임 내 보상은 누구나 참여할 수 있어요.';

  @override
  String get eventRules => '대회 규칙';

  @override
  String get storageFilterButton => '필터';

  @override
  String get storageFilterTitle => '받을 등급 고르기';

  @override
  String get autoReleaseTitle => '자동 분해';

  @override
  String get autoReleaseHint =>
      '고른 조건에 맞는 곤충을 한 번에 분해해 재료로 바꿔요. 장착 중·부화 중·키운 곤충(수련·돌파·강화)은 건드리지 않아요.';

  @override
  String get autoReleaseNone => '조건에 맞는 곤충이 없어요';

  @override
  String autoReleaseDone(Object count, Object mats) {
    return '$count마리를 분해해 재료 $mats개를 얻었어요';
  }

  @override
  String autoReleaseDoneCount(int count) {
    return '$count마리를 분해했어요';
  }

  @override
  String autoReleasePreview(Object count, Object mats) {
    return '$count마리를 분해해 재료 $mats개를 얻게 됩니다';
  }

  @override
  String get autoReleaseRun => '분해하기';

  @override
  String get autoFilterGrades => '대상 등급';

  @override
  String autoFilterPotential(Object n) {
    return '포텐셜 $n★ 이하만';
  }

  @override
  String get autoFilterEmpty => '등급을 하나 이상 골라주세요';

  @override
  String get autoPreviewTitle => '이번에 사라지는 곤충';

  @override
  String autoPreviewMore(Object n) {
    return '외 $n마리';
  }

  @override
  String autoPreviewLine(String name, int count) {
    return '$name $count마리';
  }

  @override
  String get storageExpandMaxed => '최대 확장';

  @override
  String get storageExpandedSnack => '채집함이 늘었어요!';

  @override
  String bugSize(String mm) {
    return '${mm}mm';
  }

  @override
  String bugPotential(int stars) {
    return '$stars★';
  }

  @override
  String get gradeCommon => '일반';

  @override
  String get gradeUncommon => '고급';

  @override
  String get gradeRare => '희귀';

  @override
  String get gradeEpic => '영웅';

  @override
  String get gradeLegendary => '전설';

  @override
  String get specialtyStrike => '치기';

  @override
  String get specialtyGrip => '집기';

  @override
  String get specialtyToss => '던지기';

  @override
  String get temperamentAggressive => '호전적';

  @override
  String get temperamentCautious => '신중';

  @override
  String get temperamentCunning => '교활';

  @override
  String get temperamentSteadfast => '우직';

  @override
  String get temperamentFickle => '변덕';

  @override
  String get traitFierce => '맹렬';

  @override
  String get traitSturdy => '강인';

  @override
  String get traitVital => '강건';

  @override
  String get traitNoble => '고귀';

  @override
  String get traitTitle => '혈통 특성';

  @override
  String get traitHint => '짝짓기로 태어난 곤충만 가질 수 있어요. 부모가 같은 특성이면 반드시 물려받아요.';

  @override
  String get breedInheritTitle => '물려받는 것';

  @override
  String get breedInheritHint =>
      '부모의 오행·기질·혈통 특성을 물려받아요. 같은 값을 가진 부모끼리 붙이면 확실해져요.';

  @override
  String get sexMale => '수컷';

  @override
  String get sexFemale => '암컷';

  @override
  String get materialChitin => '키틴조각';

  @override
  String get materialMineral => '미네랄';

  @override
  String get materialSap => '수액결정';

  @override
  String get materialJelly => '곤충젤리';

  @override
  String get combatPowerLabel => '전투력';

  @override
  String get chatTitle => '전체 채팅';

  @override
  String get chatPlaceholder => '전체 채팅 — 탭하면 열려요';

  @override
  String get characterTitle => '내 캐릭터';

  @override
  String get statCombatPower => '전투력';

  @override
  String get statCrit => '치명타';

  @override
  String get statMaxHp => '최대 체력';

  @override
  String get statDefense => '방어';

  @override
  String get rankingTitle => '랭킹';

  @override
  String get roadmapTitle => '로드맵';

  @override
  String roadmapStageRange(int start, int end) {
    return 'STAGE $start–$end';
  }

  @override
  String roadmapProgress(int cur, int total) {
    return '$cur / $total';
  }

  @override
  String get roadmapCleared => '클리어';

  @override
  String get roadmapCurrent => '진행 중';

  @override
  String get roadmapLocked => '잠김';

  @override
  String get roadmapFinalBoss => '최종 보스';

  @override
  String get roadmapEnter => '이어하기';

  @override
  String get roadmapReplay => '재도전';

  @override
  String get chapterClearTitle => '사냥터 클리어! 🎉';

  @override
  String chapterClearZoneMsg(int zone, String boss) {
    return '사냥터 $zone 보스 $boss 격파! 다음 사냥터가 열렸어요';
  }

  @override
  String chapterClearMsg(String difficulty, String boss) {
    return '$difficulty 정복! 최종보스 $boss 격파!';
  }

  @override
  String get chapterClearReward => '클리어 보상';

  @override
  String get mailTitle => '편지함';

  @override
  String get mailEmpty => '새 편지가 없어요';

  @override
  String get mailDailyTitle => '일일 보상 (하루 2회)';

  @override
  String get dailyLunch => '점심 보상';

  @override
  String get dailyDinner => '저녁 보상';

  @override
  String get dailyClaim => '받기';

  @override
  String get dailyClaimedToday => '오늘 받음';

  @override
  String get dailyClaimMore => '한 번 더 받기';

  @override
  String get dailyMoreBody => '방금 받은 만큼 한 번 더 받을 수 있어요.';

  @override
  String dailyLockedUntil(int hour) {
    return '$hour시부터';
  }

  @override
  String get dailyRewardSnack => '일일보상을 받았어요!';

  @override
  String get giftSectionTitle => '깜짝 선물 (3시간 내 수령)';

  @override
  String get giftClaim => '받기';

  @override
  String get giftClaimAd => '2배 받기';

  @override
  String giftExpiresIn(String time) {
    return '$time 후 만료';
  }

  @override
  String get giftClaimedSnack => '선물을 받았어요!';

  @override
  String get giftDoubledSnack => '보상 2배 획득!';

  @override
  String giftDoubledMult(String n) {
    return '보상 $n배 획득!';
  }

  @override
  String get giftAdMoreTitle => '오늘의 무료 2배!';

  @override
  String get giftAdMoreBody => '이 선물을 2배로 받을 수 있어요.';

  @override
  String get giftAdMoreYes => '2배로 받기';

  @override
  String get giftAdMoreLater => '그냥 받기';

  @override
  String get notifLunchTitle => '점심 보상이 도착했어요 🍱';

  @override
  String get notifDinnerTitle => '저녁 보상이 도착했어요 🌙';

  @override
  String get notifRewardBody => '지금 접속해서 받아가세요!';

  @override
  String get notifOfflineTitle => '방치 보상이 가득 찼어요 🐛';

  @override
  String notifOfflineBody(String hours) {
    return '$hours시간치가 모두 모였어요. 접속해서 받으세요!';
  }

  @override
  String get giftNone => '아직 도착한 선물이 없어요. 플레이하다 보면 도착해요!';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsSound => '사운드';

  @override
  String get settingsBgm => '배경음';

  @override
  String get settingsSfx => '효과음';

  @override
  String get settingsHaptic => '진동';

  @override
  String get chatNewBadge => 'NEW';

  @override
  String get avatarPickTitle => '프로필 그림';

  @override
  String get avatarPickHint => '고른 그림이 채팅·랭킹·결투·왕충 선발대회에 보여요';

  @override
  String get avatarChanged => '프로필 그림을 바꿨어요';

  @override
  String get settingsNickname => '닉네임';

  @override
  String get settingsNicknameHint => '이름을 입력하세요';

  @override
  String get actionSave => '저장';

  @override
  String get actionCancel => '취소';

  @override
  String get actionNext => '다음';

  @override
  String get actionClose => '닫기';

  @override
  String get exitTitle => '게임 종료';

  @override
  String get exitConfirm => '게임을 종료할까요?';

  @override
  String get exitAction => '종료';

  @override
  String get settingsReset => '게임 데이터 초기화';

  @override
  String get settingsResetConfirm => '모든 진행(곤충·재화·강화·사냥터)이 삭제됩니다. 정말 초기화할까요?';

  @override
  String get settingsResetDone => '초기화되었어요';

  @override
  String get questHunt => '몬스터 사냥';

  @override
  String get buffTitle => '버프';

  @override
  String get buffSheetTitle => '버프 활성화';

  @override
  String get buffSheetOfflineNote => '앱을 꺼 둔 동안(방치 보상)에도 적용돼요';

  @override
  String get buffWatchAd => '무료로 켜기';

  @override
  String buffMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String buffActivatedSnack(String buff, int minutes) {
    return '$buff 활성! ($minutes분)';
  }

  @override
  String get buffGoldRush => '황금 러시';

  @override
  String get buffGoldRushDesc => '골드 획득 ×2';

  @override
  String get buffXpBoost => '성장 가속';

  @override
  String get buffXpBoostDesc => '경험치 ×2';

  @override
  String get buffFrenzy => '광폭화';

  @override
  String get buffFrenzyDesc => '공격력·공격속도 상승';

  @override
  String get buffGatherer => '채집가의 손길';

  @override
  String get buffGathererDesc => '재료 획득 ×2 · 속성석·결투석·성장물약 확률 ×2';

  @override
  String get buffLuckyWind => '행운의 바람';

  @override
  String get buffLuckyWindDesc => '곤충 발견율 ×2';

  @override
  String get enhanceTitle => '부위 강화';

  @override
  String get partHornJaw => '뿔·큰턱';

  @override
  String get partCuticle => '표피';

  @override
  String get partWing => '날개';

  @override
  String get partBuild => '체격';

  @override
  String get enhanceAction => '강화';

  @override
  String get enhanceMaxed => '최대';

  @override
  String enhanceCap(int cur, int max) {
    return '강화 $cur/$max';
  }

  @override
  String enhancePerLevel(String pct) {
    return '+$pct%/Lv';
  }

  @override
  String get equipTitle => '장착 펫';

  @override
  String get equipEmpty => '빈 칸';

  @override
  String get equipAction => '장착';

  @override
  String get unequipAction => '해제';

  @override
  String get equipFull => '장착 칸이 가득 찼어요';

  @override
  String get equippedBadge => '장착중';

  @override
  String petBonus(String atk, String hp) {
    return '펫 보너스 · 공격 +$atk% · 체력 +$hp%';
  }

  @override
  String get stageEgg => '알';

  @override
  String get stageLarva => '유충';

  @override
  String get stagePupa => '번데기';

  @override
  String get stageNymph => '약충';

  @override
  String get stageMolting => '탈피 중';

  @override
  String get stageAdult => '성충';

  @override
  String bugDuelPower(String power) {
    return '결투 전투력 $power';
  }

  @override
  String get evolveTitle => '진화';

  @override
  String evolveNext(String time, String next) {
    return '$next까지 $time';
  }

  @override
  String get evolveReady => '진화 준비 완료';

  @override
  String get evolveMaxed => '최종 진화 (성충)';

  @override
  String get accelerateAction => '촉진';

  @override
  String get synthTitle => '합성 (★강화)';

  @override
  String get synthConfirm => '아래 곤충이 사라집니다';

  @override
  String get synthConfirmTitle => '합성 확인';

  @override
  String get synthDo => '합성';

  @override
  String synthDesc(int have, int need) {
    return '같은 종 $have/$need마리 · 포텐셜 +1';
  }

  @override
  String get synthMaxed => '최대 포텐셜';

  @override
  String get synthSnack => '합성 완료! 포텐셜 +1';

  @override
  String get petEffectTitle => '장착 효과';

  @override
  String petAtkBonus(String v) {
    return '펫 공격력 +$v%';
  }

  @override
  String petHpBonus(String v) {
    return '펫 체력 +$v%';
  }

  @override
  String get trainTitle => '수련';

  @override
  String get trainLevel => '수련 레벨';

  @override
  String get trainAction => '수련';

  @override
  String get trainMaxed => '최대 레벨';

  @override
  String get trainFailed => '지금은 수련할 수 없어요 — 레벨 상한·돌파 중인지 확인해 주세요';

  @override
  String get trainSnack => '수련 완료! 레벨 +1';

  @override
  String trainJelly(int n) {
    return '젤리 $n';
  }

  @override
  String trainJellySnack(int lv) {
    return '즉시 수련! 레벨 +$lv';
  }

  @override
  String get breakthroughTitle => '돌파';

  @override
  String breakthroughTier(int n) {
    return '티어 $n';
  }

  @override
  String get breakthroughReady => '돌파 가능 · 레벨 상한 ↑';

  @override
  String breakthroughProgress(String time) {
    return '돌파 중 · $time';
  }

  @override
  String get breakthroughDone => '돌파 완료! 수령하세요';

  @override
  String get breakthroughMaxed => '최고 티어 달성';

  @override
  String get breakthroughDo => '돌파';

  @override
  String get breakthroughCollect => '수령';

  @override
  String breakthroughInstant(int n) {
    return '즉시 완료 · 젤리 $n';
  }

  @override
  String get breakthroughStartedSnack => '돌파를 시작했어요!';

  @override
  String get breakthroughDoneSnack => '돌파 완료! 레벨 상한이 올랐어요';

  @override
  String get incubatorTitle => '부화기';

  @override
  String incubatorSlots(int cur, int max) {
    return '칸 $cur/$max';
  }

  @override
  String get incubatorPlace => '넣기';

  @override
  String incubatorHatching(String time) {
    return '부화 중 · $time';
  }

  @override
  String get incubatorReady => '부화 완료!';

  @override
  String get incubatorCollect => '수령';

  @override
  String get incubatorFull => '부화기 가득 참';

  @override
  String incubatorExpand(int n) {
    return '칸 확장 · 젤리 $n';
  }

  @override
  String get incubatorPlacedSnack => '부화를 시작했어요!';

  @override
  String get incubatorCollectedSnack => '유충으로 부화했어요!';

  @override
  String get incubatorCollectedNymphSnack => '약충으로 부화했어요!';

  @override
  String get incubatorExpandedSnack => '부화기 칸이 늘었어요!';

  @override
  String get incubatorEmptySlot => '빈 칸';

  @override
  String incubatorWaitingEggs(int n) {
    return '대기 중인 알 $n';
  }

  @override
  String get incubatorNoEggs => '부화할 알이 없어요';

  @override
  String get incubatorIdleFullTidy =>
      '채집함이 가득 차서 알이 들어오지 못해요.\n아래 \'한 번에 정리\'를 누르면 부화기가 다시 움직여요.';

  @override
  String get incubatorIdleFull =>
      '채집함이 가득 차서 알이 들어오지 못해요.\n곤충을 추출·분해하거나 칸을 늘려 주세요.';

  @override
  String incubatorIdleFilter(String f) {
    return '희귀도 필터가 \'$f\'이라 알이 거의 들어오지 않아요.';
  }

  @override
  String get incubatorIdleFilterBtn => '필터 바꾸기';

  @override
  String get incubatorIdleNoEgg => '기다리는 알이 없어요.\n켜 두고 사냥하면 알이 더 빨리 모여요.';

  @override
  String get storageFullIncubatorIdle => '채집함이 가득 찼어요\n알이 못 들어와 부화기가 쉬어요';

  @override
  String get incubatorHint =>
      '알은 칸이 비면 자동으로 들어가고, 다 되면 자동으로 부화해요.\n먼저 보고 싶은 알은 채집함에서 \'먼저 부화하기\'를 누르세요.';

  @override
  String hatchNewView(String n) {
    return '새로 부화한 곤충 $n마리 보기';
  }

  @override
  String hatchTidyBtn(String n) {
    return '한 번에 정리 ($n마리)';
  }

  @override
  String get hatchTidyTitle => '한 번에 정리';

  @override
  String hatchTidyBody(String n) {
    return '같은 종의 가장 귀한 곤충에게 $n마리를 먹여요.\n장착·잠금·방어팀·키운·뽑기·이색·짝짓기로 낳은 곤충은 남겨요.\n짝짓기에 쓸 곤충은 먼저 잠가 두세요.';
  }

  @override
  String hatchTidyDone(String n, String ups) {
    return '$n마리를 정리했어요 · 희귀도가 오른 곤충 $ups마리';
  }

  @override
  String get hatchTidyAuto => '부화하면 자동으로 정리';

  @override
  String get hatchTidyAutoSub => '곤충학자 패스 혜택';

  @override
  String get hatchAutoSwitch => '자동 부화';

  @override
  String get hatchTidyAutoPassBody =>
      '부화한 곤충을 같은 종의 가장 귀한 곤충에게 자동으로 먹여요.\n곤충학자 패스가 있으면 켤 수 있어요.';

  @override
  String get incubatorHintManual => '빈 캡슐을 눌러 알을 넣고, 완료되면 눌러 수령하세요';

  @override
  String get newbieTitle => '신규 7일 미션';

  @override
  String get newbieSub => '하루에 한 칸씩 열려요. 마감이 없으니 천천히 해도 돼요';

  @override
  String newbieDayN(String n) {
    return '$n일째';
  }

  @override
  String get newbieGot => '받음';

  @override
  String get newbieLocked => '아직 열리지 않았어요';

  @override
  String get tierKeepTitle => '그대로 가져가요';

  @override
  String tierKeepBugs(int n) {
    return '곤충 $n마리 (훈련·등급도 그대로)';
  }

  @override
  String tierKeepGear(int n) {
    return '끼고 있는 장비 $n개';
  }

  @override
  String tierKeepDex(int n) {
    return '도감 $n종';
  }

  @override
  String tierKeepSkill(int n) {
    return '열어 둔 스킬 $n개';
  }

  @override
  String tierKeepResearch(int n) {
    return '연구 레벨 합 $n';
  }

  @override
  String get tierKeepRest => '젤리·화석·요정';

  @override
  String get tierResetTitle => '처음부터 다시 올려요';

  @override
  String get tierResetBody =>
      '레벨 · 능력치 강화 · 골드 · 재료(키틴·미네랄·수액) · 사냥터\n\n몬스터는 더 강해지지만 보상도 커져요. 랭킹은 난이도를 먼저 봐서 레벨이 낮아도 위로 올라가요.';

  @override
  String get breedPreviewTitle => '자식 예상';

  @override
  String get breedPreviewTrait => '특성';

  @override
  String breedPreviewNewTrait(String p) {
    return '새 특성 $p';
  }

  @override
  String get breedPreviewShiny => '이색';

  @override
  String get breedPreviewSize => '부모 평균 안팎';

  @override
  String get breedPreviewRarity => '희귀도';

  @override
  String get breedPreviewRandom => '부모와 상관없이 새로 정해져요';

  @override
  String upgradeLockedMore(int n) {
    return '보스를 잡으면 강화 $n종이 더 열려요';
  }

  @override
  String get unlockedNew => '새로 열렸어요!';

  @override
  String tabLocked(int n) {
    return '사냥터 보스를 $n마리 더 잡으면 열려요';
  }

  @override
  String get badgeNew => 'NEW';

  @override
  String get duelChestTitle => '매일 결투 상자';

  @override
  String get duelChestClaim => '받기';

  @override
  String get duelChestGot => '결투 상자를 열었어요!';

  @override
  String get duelChestDone => '오늘 상자는 받았어요. 내일 또 열려요.';

  @override
  String duelChestHint(int n) {
    return '오늘 결투를 $n번 끝내면 열려요. 져도 세요.';
  }

  @override
  String get defenseLogTitle => '방어 기록';

  @override
  String get defenseLogSub => '다른 유저가 내 방어팀에 도전한 최근 20경기예요. 출전 곤충이 그대로 방어팀이에요.';

  @override
  String get defenseLogEmpty => '아직 도전해 온 유저가 없어요.';

  @override
  String get defenseHeld => '방어 성공';

  @override
  String get defenseLost => '방어 실패';

  @override
  String agoMinutes(int n) {
    return '$n분 전';
  }

  @override
  String agoHours(int n) {
    return '$n시간 전';
  }

  @override
  String agoDays(int n) {
    return '$n일 전';
  }

  @override
  String gachaPickupTitle(String name) {
    return '이번 주 곤충 · $name';
  }

  @override
  String gachaPickupSub(String p, String left) {
    return '뽑을 때마다 $p% 확률로 나와요 · $left 뒤 바뀌어요';
  }

  @override
  String get eggOddsRarityHead => '희귀도';

  @override
  String get eggOddsKindHead => '곤충 종류';

  @override
  String eggOddsPickup(String name, String p) {
    return '이번 주 곤충 $name $p%';
  }

  @override
  String eggOddsPickupRest(int n, String p) {
    return '나머지 $n종 각각 $p%';
  }

  @override
  String get eggOddsPickupNote =>
      '이번 주 곤충은 매주 월요일 오전 9시(한국 시간)에 바뀌어요. 희귀도·등급·이색 확률은 그대로예요.';

  @override
  String get dexTabSets => '세트';

  @override
  String get dexSetsHint =>
      '한 세트의 곤충을 모두 정복하면 사냥 보너스를 영구히 받아요. 단계가 오를수록 보너스가 커져요.';

  @override
  String get festivalTitle => '숲 축제';

  @override
  String festivalLeft(int n) {
    return '$n일 남음';
  }

  @override
  String festivalShopOnly(int n) {
    return '할 일은 끝났어요 · 교환은 $n일 남음';
  }

  @override
  String get festivalSub =>
      '할 일을 하고 받은 도토리를 교환소에서 바꿔요. 할 일은 매일 자정(한국 시간)에 새로 시작해요. 남은 도토리는 다음 축제로 넘어가지 않아요.';

  @override
  String get festivalTasks => '축제 할 일';

  @override
  String get festivalShop => '도토리 교환소';

  @override
  String festivalStock(int n) {
    return '$n번 남음';
  }

  @override
  String get festivalSoldOut => '다 바꿨어요';

  @override
  String get festivalGot => '도토리를 받았어요';

  @override
  String festivalBought(String name) {
    return '$name 받았어요';
  }

  @override
  String upgradeFxBossDps(String from, String to) {
    return '보스 초당 피해 $from → $to';
  }

  @override
  String offlineShort(String gold, String xp) {
    return '자리를 비운 동안 골드 +$gold · 경험치 +$xp';
  }

  @override
  String worldBossProgress(String goal, String pct, String damage) {
    return '목표 $goal의 $pct% · 모두의 피해 $damage';
  }

  @override
  String festivalBuyAsk(int n) {
    return '도토리 $n개로 바꿀까요?';
  }

  @override
  String get festivalBuy => '바꾸기';

  @override
  String seasonGoldToast(String gold) {
    return '지난 결투 시즌 보상 · 골드 +$gold';
  }

  @override
  String get festivalNeed => '도토리가 모자라요';

  @override
  String get festivalEggNote => '보스 알은 채집함에 자리가 나면 들어와요';

  @override
  String get tierMoreTitle => '새 난이도에서 좋아져요';

  @override
  String tierMoreRarity(String a, String b) {
    return '주운 알이 전설 희귀도일 확률 $a% → $b%';
  }

  @override
  String tierMoreHatch(String p) {
    return '부화 시간 $p% 단축';
  }

  @override
  String guideRarityTier(String rows) {
    return '난이도가 높을수록 주운 알이 귀하고, 가 본 난이도가 높을수록 부화가 빨라요.\n$rows';
  }

  @override
  String dexSetStage(int n) {
    return '$n단계';
  }

  @override
  String dexSetGoal1(int level) {
    return '정복하기(수련 $level레벨)';
  }

  @override
  String dexSetGoal(String grade, int wins) {
    return '등급 $grade 이상 · 결투 $wins승씩';
  }

  @override
  String dexSetGoalMax(String grade, int wins) {
    return '등급 $grade · 결투 $wins승씩';
  }

  @override
  String dexSetNext(String goal) {
    return '다음 단계: 모두 $goal';
  }

  @override
  String dexSetWins(int now, int need) {
    return '$now/$need승';
  }

  @override
  String get dexSetDone => '끝까지 채웠어요!';

  @override
  String get dexDuelWins => '결투에서 이긴 판';

  @override
  String get dexBig => '대물';

  @override
  String get dexBigStamp => '대물 도장';

  @override
  String dexBigNeed(int pct) {
    return '최대 크기의 $pct% 이상';
  }

  @override
  String get dexNotFoundLater =>
      '아직 만나지 못한 곤충이에요. 보통 난이도에 들어서면 야생에 나타나고, 알 뽑기에서는 지금도 만날 수 있어요.';

  @override
  String get tierNewBugs => '새로운 곤충이 야생에 나타나요';

  @override
  String get worldBossTitle => '월드 보스';

  @override
  String get worldBossOffline => '월드 보스를 불러오지 못했어요. 연결을 확인해 주세요.';

  @override
  String get worldBossRetry => '다시 시도';

  @override
  String get worldBossGot => '상자를 받았어요!';

  @override
  String get worldBossClosed => '이번 주 보스는 끝났어요 · 월요일에 새 보스';

  @override
  String get worldBossBadBug => '지금은 내보낼 수 없는 곤충이 있어요';

  @override
  String worldBossPick(int n) {
    return '내보낼 곤충 (최대 $n마리)';
  }

  @override
  String get worldBossWeakTag => '약점';

  @override
  String worldBossWeak(String element) {
    return '약점 $element';
  }

  @override
  String worldBossLeft(String time) {
    return '$time 남음';
  }

  @override
  String get worldBossTeam => '출전할 곤충';

  @override
  String get worldBossNoAdult => '다 자란 곤충이 있어야 싸울 수 있어요. 부화기에서 곤충을 키워 보세요.';

  @override
  String worldBossAttack(int left, int max) {
    return '공격하기 (오늘 $left/$max)';
  }

  @override
  String worldBossNote(int n) {
    return '공격하면 화석 $n개를 받아요. 곤충은 다치지 않아요.';
  }

  @override
  String get worldBossBoxTitle => '모두 함께 여는 상자';

  @override
  String get worldBossBoxNote =>
      '모두가 넣은 피해가 쌓이면 상자가 열려요. 이번 주에 한 번이라도 공격하면 열린 상자를 모두 받아요.';

  @override
  String get worldBossClaim => '열린 상자 받기';

  @override
  String worldBossRank(int n) {
    return '피해 순위 (참가 $n명)';
  }

  @override
  String get worldBossRankEmpty => '아직 아무도 공격하지 않았어요. 첫 공격을 해 보세요!';

  @override
  String get comebackTitle => '돌아온 걸 환영해요!';

  @override
  String comebackBody(int days) {
    return '$days일 넘게 기다렸어요. 다시 시작할 때 쓸 선물이에요.';
  }

  @override
  String get comebackEggNote => '알은 채집함에 들어와요. 절반의 확률로 알 뽑기와 같은 알이 나와요';

  @override
  String get comebackClaimed => '복귀 선물을 받았어요!';

  @override
  String get newbieClaimed => '신규 미션 보상을 받았어요!';

  @override
  String get hatchCompareFirst => '비교할 같은 종 곤충이 없어요';

  @override
  String hatchCompareRarer(String g) {
    return '가진 것보다 귀해요 (지금 최고 $g)';
  }

  @override
  String hatchCompareLessRare(String g) {
    return '가진 것이 더 귀해요 (최고 $g)';
  }

  @override
  String hatchCompareBetter(String a, String b) {
    return '가진 것보다 좋아요 (평균 $a → $b)';
  }

  @override
  String hatchCompareWorse(String a) {
    return '가진 것이 더 좋거나 같아요 (평균 $a)';
  }

  @override
  String get bossEggGot => '보스 알 1개를 받았어요!';

  @override
  String bossEggWaiting(String n) {
    return '채집함이 가득 차서 보스 알 $n개가 기다려요\n자리가 나면 들어와요';
  }

  @override
  String get hatchOrderLabel => '자동 부화 순서';

  @override
  String get hatchOrderFast => '빠른 순';

  @override
  String get hatchOrderRare => '귀한 순';

  @override
  String get hatchFirstPick => '먼저 부화하기';

  @override
  String get hatchFirstSub => '칸이 비면 이 알부터 넣어요';

  @override
  String get hatchFirstOn => '먼저 부화 예약됨';

  @override
  String get hatchFirstCancel => '눌러서 취소';

  @override
  String incubatorCollectAll(int n) {
    return '모두 수령 ($n)';
  }

  @override
  String incubatorCollectAllDone(int n) {
    return '$n마리를 수령했어요';
  }

  @override
  String get incubatorPick => '부화할 알 선택';

  @override
  String get disassembleTitle => '분해';

  @override
  String disassembleDesc(int n) {
    return '젤리 $n개로 환원';
  }

  @override
  String get disassembleConfirm => '이 곤충은 되찾기 어렵습니다. 정말 분해할까요?';

  @override
  String get disassembleAction => '분해';

  @override
  String get incubatingLabel => '부화 중';

  @override
  String get hatchRevealGreat => '아주 좋은 능력치예요!';

  @override
  String hatchRevealAvg(String avg) {
    return '능력치 평균 $avg';
  }

  @override
  String get hatchRevealOk => '확인';

  @override
  String hatchRevealNext(String n) {
    return '다음 ($n마리 남음)';
  }

  @override
  String get hatchRevealSkipAll => '모두 건너뛰기';

  @override
  String hatchRevealGreatEssenceWarn(String avg) {
    return '능력치가 아주 좋은 곤충이에요(평균 $avg점).\n그래도 정수로 바꿀까요?';
  }

  @override
  String get hatchRevealTitle => '부화했어요!';

  @override
  String get disassembleSnack => '분해 완료';

  @override
  String get disassembleEquipped => '장착 중인 곤충은 분해할 수 없어요';

  @override
  String get disassembleIncubating => '부화 중인 알은 분해할 수 없어요';

  @override
  String get disassembleFailed => '분해할 수 없어요';

  @override
  String get bugDescTitle => '설명';

  @override
  String get onlyAdultTrain => '성충만 수련할 수 있어요';

  @override
  String get craftTitle => '제작';

  @override
  String get craftMake => '제작';

  @override
  String craftPotion(String buff) {
    return '$buff 물약';
  }

  @override
  String get craftAllPotion => '올인원 물약';

  @override
  String craftedSnack(String name) {
    return '$name 제작 완료!';
  }

  @override
  String missionJellyDoneToday(String n) {
    return '오늘 미션 젤리 $n번을 다 받았어요 — 젤리 없이 다음 미션으로 넘어갔어요(내일 다시 받을 수 있어요)';
  }

  @override
  String get missionJellyDoneShort => '오늘 젤리 다 받음 · 내일 다시';

  @override
  String get missionSwapTitle => '미션 바꾸기';

  @override
  String missionSwapBody(String current, String next) {
    return '$current 미션을\n$next 미션으로 바꿀까요?\n\n보상은 없고, 지금까지의 진행도는 사라져요.';
  }

  @override
  String missionSwapImpossible(String next) {
    return '강화 미션이 어려우면\n무료로 $next 미션으로 바꿀 수 있어요.\n\n보상은 없고, 지금까지의 진행도는 사라져요.';
  }

  @override
  String get missionSwapFreeShort => '누르면 무료 교체';

  @override
  String get missionSwapAction => '바꾸기';

  @override
  String get missionSwapFree => '무료로 바꾸기';

  @override
  String get missionSwapped => '미션을 바꿨어요';

  @override
  String get missionSwapFailed => '지금은 미션을 바꿀 수 없어요';

  @override
  String get missionsTitle => '미션';

  @override
  String get missionKillMonsters => '몬스터 사냥';

  @override
  String get missionKillBosses => '보스 처치';

  @override
  String get missionBuyUpgrades => '능력 강화';

  @override
  String get missionForgeItems => '장비 제련';

  @override
  String get missionReachStage => '스테이지 도달';

  @override
  String get missionClaim => '수집';

  @override
  String get missionComplete => '완료! 탭하여 수집';

  @override
  String get missionClaimedSnack => '미션 보상 획득!';

  @override
  String get upAttackDesc => '한 번의 타격으로 주는 피해량이 늘어납니다.';

  @override
  String get upAttackSpeedDesc => '초당 공격 횟수가 늘어 사냥이 빨라집니다.';

  @override
  String get upCritDesc => '치명타가 터질 확률이 올라갑니다.';

  @override
  String get upCritDamageDesc => '치명타가 터질 때 추가 피해 배수가 커집니다.';

  @override
  String get upBossDamageDesc => '보스에게 주는 피해가 추가로 늘어납니다.';

  @override
  String get upMaxHpDesc => '최대 체력이 늘어 더 오래 버팁니다.';

  @override
  String get upDefenseDesc => '적에게서 받는 피해가 줄어듭니다.';

  @override
  String get upRegenDesc => '매초 최대 체력의 일정 비율을 회복합니다. 맞고 버티는 시간이 길어져요.';

  @override
  String get upRewardDesc => '몬스터 처치 시 얻는 골드가 늘어납니다.';

  @override
  String get upXpDesc => '몬스터 처치 시 얻는 경험치가 늘어납니다.';

  @override
  String get upBugFindDesc => '곤충(개체)을 발견할 확률이 올라갑니다.';

  @override
  String get upMaterialFindDesc => '강화 재료 획득량이 늘어납니다.';

  @override
  String get upEvadeDesc => '몬스터의 공격을 확률로 피해 피해를 받지 않습니다. 보스의 공격도 피할 수 있어요.';

  @override
  String get upBoostDesc => '탭 한 번에 부스트가 더 많이 차서, 덜 눌러도 최대 부스트를 오래 유지해요.';

  @override
  String get upBugBuffDesc =>
      '보유한 곤충 수 + 도감에서 발견한 종 수(합쳐 최대 50)만큼 골드 보너스가 커집니다.';

  @override
  String get tagCommonMaterial => '일반 재료';

  @override
  String get tagPremium => '프리미엄 재화';

  @override
  String get materialChitinDesc =>
      '곤충의 단단한 외골격 조각. 고급 능력치 강화의 추가 비용과 훈련 포인트 찍기·돌파에 사용됩니다.';

  @override
  String get materialMineralDesc =>
      '땅에서 캔 단단한 광물. 고급 능력치 강화의 추가 비용과 훈련 포인트 찍기·돌파에 사용됩니다.';

  @override
  String get materialSapDesc =>
      '굳어 결정이 된 나무 수액. 고급 능력치 강화의 추가 비용과 훈련 포인트 찍기·돌파에 사용됩니다.';

  @override
  String get materialJellyDesc => '특별한 재화예요. 알·스킬 뽑기, 칸 늘리기, 기다리는 시간 줄이기에 써요.';

  @override
  String get materialFossil => '화석 조각';

  @override
  String get materialFossilDesc => '곤충이 굳어 남은 조각. 공방에서 망치질 한 번에 하나씩 쓴다.';

  @override
  String get saveBrokenTitle => '세이브를 열지 못했어요';

  @override
  String get saveBrokenUpdate =>
      '이 계정의 저장 자료가 지금 앱보다 최신이에요.\n앱을 최신 버전으로 업데이트하면 그대로 이어집니다.';

  @override
  String get saveBrokenCorrupt =>
      '저장 자료를 읽을 수 없어요.\n원본은 기기에 안전하게 보관했고, 덮어쓰지 않았어요.';

  @override
  String get saveBrokenKeep =>
      '진행을 지키기 위해 게임을 멈췄어요. 이대로 계속하면 저장 자료가 지워질 수 있어요.';

  @override
  String get saveBrokenSupport => '문의하기';

  @override
  String get eventRewardTitle => '대회 결과가 나왔어요';

  @override
  String eventRewardRank(String round, int rank) {
    return '$round 회차 $rank위';
  }

  @override
  String get eventRewardNone => '이번 회차는 순위권에 들지 못했어요. 참가 보상을 받았어요!';

  @override
  String get eventRewardPhysical =>
      '실물 경품 대상이에요! 아래 신청서를 작성해 주세요. 실물 배송은 국내 주소만 가능하고, 해외에 계시면 게임 내 보상만 지급돼요.';

  @override
  String get eventRewardApply => '경품 신청하기';

  @override
  String get eventRewardClaim => '받기';

  @override
  String badgeChampion(int round) {
    return '$round회차 챔피언';
  }

  @override
  String badgeSilver(int round) {
    return '$round회차 2위';
  }

  @override
  String badgeBronze(int round) {
    return '$round회차 3위';
  }

  @override
  String badgeFinalist(int round) {
    return '$round회차 입상';
  }

  @override
  String get nicknameBadChars => '한글·영문·숫자만 쓸 수 있어요 (이모지·자음/모음 하나는 안 돼요)';

  @override
  String get nicknameSameName => '지금 쓰는 이름과 다른 이름을 지어 주세요.';

  @override
  String get eventRewardsTitle => '순위 보상';

  @override
  String get eventRankOne => '1위';

  @override
  String eventRankRange(int a, int b) {
    return '$a~$b위';
  }

  @override
  String get eventRewardRealBug => '진짜 곤충 (국내 배송)';

  @override
  String eventRewardJelly(int n) {
    return '젤리 $n';
  }

  @override
  String get eventRewardParticipationRow => '참가 (1판 이상)';

  @override
  String buffCooldownAsk(String t, int n) {
    return '무료 켜기는 $t 후에 다시 할 수 있어요.\n젤리 $n개로 바로 켤까요?';
  }

  @override
  String buffBtnFreeLeft(String t) {
    return '무료 $t 남음';
  }

  @override
  String buffBtnJelly(int n) {
    return '$n개로 켜기';
  }

  @override
  String buffBtnPassLeft(int n) {
    return '패스 $n일 남음';
  }

  @override
  String get settingsLanguage => '언어';

  @override
  String get languageSystem => '기기 설정';

  @override
  String eventRewardTitleAward(String name) {
    return '칭호 「$name」';
  }

  @override
  String get stanceCycle => '공 › 회 › 방 › 공';

  @override
  String tierClearTitle(String name) {
    return '$name 난이도를 모두 깼어요!';
  }

  @override
  String tierNextTitle(String name) {
    return '$name 난이도로 진입합니다';
  }

  @override
  String get tierNextBody =>
      '사냥터 · 레벨 · 능력치 강화 · 골드 · 재료가 처음으로 돌아갑니다.\n\n곤충 · 장비 · 도감 · 젤리 · 스킬은 그대로 남아요.\n\n랭킹은 난이도를 먼저 봅니다 — 난이도를 올리면 레벨이 낮아도 위로 올라가요.\n\n몬스터가 훨씬 더 강력해집니다.';

  @override
  String get tierNextGo => '진입하기';

  @override
  String get tierStayHere => '조금 더 있기';

  @override
  String get tierAllClear => '모든 난이도를 정복했어요! 최고의 곤충학자예요.';

  @override
  String get tierEasy => '쉬움';

  @override
  String get tierNormal => '보통';

  @override
  String get tierHard => '어려움';

  @override
  String get tierExtreme => '극한';

  @override
  String get netLostTitle => '연결이 끊겼어요';

  @override
  String get netLostBody => '인터넷 연결을 확인해 주세요.\n연결되어야 진행이 저장됩니다.';

  @override
  String get netRetry => '다시 시도';

  @override
  String get sessionTakenTitle => '다른 기기에서 접속 중이에요';

  @override
  String get sessionTakenBody =>
      '다른 기기에서\n같은 계정으로 접속했어요.\n\n이 기기에서 계속하면\n다른 기기의 진행을 불러와요.';

  @override
  String get sessionTakenContinue => '이 기기에서 계속하기';

  @override
  String get sessionTakenFailed => '불러오지 못했어요. 잠시 뒤 다시 시도해 주세요.';

  @override
  String get netToTitle => '타이틀로';

  @override
  String get netStillDown => '아직 연결되지 않았어요';

  @override
  String get materialsHint => '재료 — 능력치 강화·훈련·돌파와 제작에 사용해요 (탭하면 상세)';

  @override
  String get chatHint => '메시지를 입력하세요';

  @override
  String get chatSend => '보내기';

  @override
  String get chatEmpty => '아직 대화가 없어요. 먼저 인사해 보세요!';

  @override
  String get chatUnavailable => '지금은 채팅을 쓸 수 없어요';

  @override
  String get chatSendFailed => '메시지를 보내지 못했어요';

  @override
  String chatTooLong(int max) {
    return '메시지가 너무 길어요 ($max자까지)';
  }

  @override
  String get chatBlockedWord => '사용할 수 없는 표현이 있어요';

  @override
  String get chatTooFast => '조금 천천히 보내주세요';

  @override
  String chatMuted(String time) {
    return '채팅 금지 중이에요 · 남은 시간 $time';
  }

  @override
  String get chatSpamWarning => '도배로 보여요. 계속하면 채팅이 잠시 금지돼요';

  @override
  String get chatBlockedList => '차단한 사용자';

  @override
  String get chatBlockedListEmpty => '차단한 사용자가 없어요';

  @override
  String chatUnblockTitle(String name) {
    return '$name 님 차단을 해제할까요?';
  }

  @override
  String get chatUnblockBody => '이 사용자의 메시지가 다시 보여요.';

  @override
  String get chatReport => '신고';

  @override
  String get chatBlock => '차단';

  @override
  String get chatUnblock => '차단 해제';

  @override
  String get chatDelete => '삭제';

  @override
  String get chatDeleted => '메시지를 삭제했어요';

  @override
  String get chatDeleteTitle => '이 메시지를 삭제할까요?';

  @override
  String get chatDeleteBody => '내가 쓴 이 메시지를 모두에게서 지웁니다. 되돌릴 수 없어요.';

  @override
  String get chatReported => '신고했어요. 검토 후 조치할게요';

  @override
  String chatBlockedUser(String name) {
    return '$name 님을 차단했어요';
  }

  @override
  String chatUnblockedUser(String name) {
    return '$name 님 차단을 해제했어요';
  }

  @override
  String get chatBlockedMessage => '차단한 사용자의 메시지입니다';

  @override
  String get chatReportTitle => '이 메시지를 신고할까요?';

  @override
  String get chatReportBody =>
      '욕설·광고·사기 등 부적절한 내용을 신고할 수 있어요. 반복 신고된 사용자는 이용이 제한됩니다.';

  @override
  String chatBlockTitle(String name) {
    return '$name 님을 차단할까요?';
  }

  @override
  String get chatBlockBody => '이 사용자의 메시지가 더 이상 보이지 않아요. 설정에서 언제든 해제할 수 있어요.';

  @override
  String get chatTranslate => '자동 번역';

  @override
  String get chatTranslated => '번역됨';

  @override
  String get chatShowOriginal => '원문 보기';

  @override
  String get chatShowTranslated => '번역 보기';

  @override
  String get chatRules => '서로 존중하는 대화를 부탁드려요. 욕설·광고·개인정보 공유는 제한됩니다.';

  @override
  String get nicknameBlockedWord => '닉네임에 사용할 수 없는 표현이 있어요';

  @override
  String get nicknameTaken => '이미 사용 중인 닉네임이에요';

  @override
  String get rankPopupTitle => '진행도 랭킹';

  @override
  String get rankSuffix => '위';

  @override
  String get rankFirstCheck => '첫 랭킹 확인이에요. 화이팅!';

  @override
  String get rankUnchanged => '지난번과 순위가 같아요';

  @override
  String rankChangedFromTo(int from, int to) {
    return '$from위 → $to위';
  }

  @override
  String rankTopStreak(int days) {
    return '1위 유지 $days일째 👑';
  }

  @override
  String get nicknameRequiredTitle => '닉네임을 정해주세요';

  @override
  String get nicknameRequiredBody => '다른 채집가들에게 표시될 이름이에요. 처음 한 번만 정하면 됩니다.';

  @override
  String get nicknameSuggestPrefix => '채집가';

  @override
  String get nicknameSuggestedNote => '추천 이름을 넣어 뒀어요. 그대로 써도 되고 바꿔도 돼요.';

  @override
  String get bugDetailMore => '성장·능력치 자세히';

  @override
  String get bugDetailLess => '간단히 보기';

  @override
  String storeFirstBonus(int n) {
    return '첫 구매 2배! 젤리 +$n 더';
  }

  @override
  String jellyShortHave(int n) {
    return '보유 젤리 $n';
  }

  @override
  String get jellyShortFirstBonus => '젤리 팩은 첫 구매 때 2배로 받아요!';

  @override
  String get discoveryNewTitle => '새 곤충 발견!';

  @override
  String get discoveryVariantTitle => '이색 곤충 발견!';

  @override
  String get discoveryVariantNote => '아주 드물게 나오는, 색이 다른 개체예요!';

  @override
  String discoveryDexProgress(int n, int total) {
    return '도감 $n / $total종';
  }

  @override
  String get discoveryOk => '좋아요!';

  @override
  String get trialDuelHint => '다 자란 곤충은 이렇게 싸워요 — 한 판 해 볼까요?';

  @override
  String get trialDuelButton => '결투 체험';

  @override
  String get trialDuelAfter =>
      '방금은 다 자란 곤충으로 해 본 체험이에요. 잡은 곤충을 성충까지 키우면 아래 전투 탭에서 다른 사람과 겨룰 수 있어요.';

  @override
  String rarityAutoFeedBody(String ups, String fodder) {
    return '같은 종 곤충을 먹여 희귀도를 올려요(희귀도가 낮은 곤충일수록 조금 채워요).\n올리기 $ups번 · 재료로 사라지는 곤충 $fodder마리';
  }

  @override
  String guideRarityFeed(String common, String epic, String legend) {
    return '희귀도 올리기: 같은 종 곤충을 먹이면 양분이 차요. 희귀도가 낮은 곤충일수록 조금(일반 $common), 높을수록 많이(영웅 $epic) 채우고, 전설이 되려면 양분이 $legend 필요해요. 이 곤충보다 희귀도가 높은 곤충과 보호·투자한 곤충은 먹이지 않아요. 키운 능력치는 그대로예요.';
  }

  @override
  String rarityWorthBtn(int cur, int next) {
    return '양분 $cur / $next';
  }

  @override
  String get rarityFeedTitle => '곤충 먹이기';

  @override
  String get rarityFeedBody =>
      '같은 종 곤충을 먹이면 양분이 차요. 희귀도가 낮은 곤충일수록 조금, 높을수록 많이 채워요. 양분이 가득 차면 희귀도가 오르고, 등급 올리기에 쓰는 정수도 함께 쌓여요.';

  @override
  String rarityFeedGauge(int cur, int next, String name) {
    return '양분 $cur / $next → $name';
  }

  @override
  String rarityFeedToNext(int n, String to) {
    return '다음 단계까지 $n마리 → $to';
  }

  @override
  String rarityFeedAll(int n, String to) {
    return '전부 먹이기 $n마리 → $to';
  }

  @override
  String get rarityFeedNone => '먹일 수 있는 같은 종 곤충이 없어요';

  @override
  String get rarityNeedOnline => '인터넷에 연결된 상태에서 올릴 수 있어요';

  @override
  String guideFairyFeed(
    String common,
    String epic,
    String mythic,
    String perLevel,
    String caps,
  ) {
    return '같은 종류 요정을 먹이면 양분이 차고, 가득 차면 등급이 올라요. 등급이 낮은 요정일수록 조금(일반 $common), 높을수록 많이(영웅 $epic) 채우고, 신화까지 양분이 $mythic 필요해요. 등급이 올라도 품질은 그대로 이어 가요. 동행·도우미·심부름 중인 요정, 정든 요정, 레벨을 올린 요정과 더 높은 등급 요정은 재료가 되지 않아요. 레벨 1당 능력치 +$perLevel · 등급별 최대 레벨 $caps.';
  }

  @override
  String get fairyFeedBtn => '먹이기';

  @override
  String get fairyFeedTitle => '요정 먹이기';

  @override
  String get fairyFeedBody =>
      '같은 종류 요정을 먹이면 양분이 찹니다. 등급이 낮은 요정일수록 조금, 높을수록 많이 채워요. 양분이 가득 차면 등급이 오르고, 품질은 그대로 이어 가요.';

  @override
  String get fairyFeedNone => '먹일 수 있는 같은 종류 요정이 없어요';

  @override
  String get fairyFeedNote =>
      '동행·도우미·심부름 중이거나 정든 요정, 레벨을 올린 요정, 이 요정보다 등급이 높은 요정은 먹이지 않아요.';

  @override
  String fairyFeedUp(String grade) {
    return '$grade 등급이 되었어요!';
  }

  @override
  String get fairyFeedStored => '양분이 쌓였어요';

  @override
  String get fairyFeedHubHint =>
      '요정을 눌러 [먹이기]로 같은 종류 요정을 먹일 수 있어요. 자동 먹이기는 종류마다 가장 아끼는 요정에 먹여요.';

  @override
  String get fairyAutoFeed => '자동 먹이기';

  @override
  String fairyAutoFeedConfirm(String ups, String used) {
    return '등급 올리기 $ups번 · 재료로 사라지는 요정 $used마리';
  }

  @override
  String fairyAutoFeedDone(String ups) {
    return '등급이 $ups번 올랐어요';
  }

  @override
  String get guideStorageFeed =>
      '필요 없는 곤충은 분해(재료)하거나 추출해요(곤충 상세 아래 버튼). 추출하면 그 종의 양분과 정수가 통에 함께 쌓이고, 양분은 희귀도 올리기에, 정수는 등급 올리기·패시브 재굴림에 쓰여요. 아끼는 곤충은 잠그면 재료로 쓰이지 않아요. 장착·부화 중·훈련 중인 곤충도 재료가 되지 않아요.';

  @override
  String guidePassiveRerollFeed(String essence, String jelly) {
    return '재굴림: 그 종 정수 $essence개 또는 젤리 $jelly개로 크기를 다시 정하고, 새 값과 지금 값 중 골라요. 종류는 바뀌지 않아요.';
  }

  @override
  String rarityFeedGrade(int n) {
    return '정수 +$n';
  }

  @override
  String igGradeUpFunds(String have, String need) {
    return '정수 $have / $need';
  }

  @override
  String igNeedMoreFunds(String n) {
    return '정수 $n 더 필요해요 — 같은 종 곤충을 추출하면 생겨요';
  }

  @override
  String igLegacyEssenceFirst(String n) {
    return '남은 옛 정수 $n개를 먼저 써요';
  }

  @override
  String passiveRerollFundsHave(String have) {
    return '보유 정수 $have';
  }

  @override
  String get rarityFeedNote => '보호·투자한 곤충과 이 곤충보다 희귀도가 높은 곤충은 먹이지 않아요.';

  @override
  String rarityFeedStored(int cur, int next) {
    return '양분이 쌓였어요 ($cur / $next)';
  }

  @override
  String get renameForcedTitle => '닉네임을 변경해 주세요';

  @override
  String get renameForcedBody =>
      '운영자가 닉네임 변경을 요청했어요.\n다른 이용자에게 표시되는 이름이라 규칙에 맞아야 합니다.\n이번 변경은 무료예요.';

  @override
  String get nicknameChangeTitle => '닉네임 변경';

  @override
  String get nicknameChangeBody => '닉네임을 바꾸려면 곤충젤리가 필요해요. 변경할까요?';

  @override
  String get nicknameChangeConfirm => '변경';

  @override
  String get nicknameFallback => '이용자';

  @override
  String get battleServerFailed => '전투 결과를 확인하지 못했어요. 연결을 확인해 주세요';

  @override
  String get updateRequiredTitle => '업데이트가 필요합니다';

  @override
  String get updateRequiredBody => '원활한 플레이를 위해 최신 버전으로 업데이트해 주세요.';

  @override
  String get updateAvailableTitle => '새 버전이 있어요';

  @override
  String get updateAvailableBody => '더 좋아진 버전이 준비됐어요. 지금 업데이트할까요?';

  @override
  String get updateNow => '업데이트';

  @override
  String get updateLater => '나중에';

  @override
  String get maintenanceTitle => '서버 점검 중';

  @override
  String get maintenanceBody => '지금 서버 점검 중이에요. 잠시 후 다시 시도해 주세요.';

  @override
  String get connectionRequiredTitle => '인터넷 연결 필요';

  @override
  String get connectionRequiredBody =>
      '게임을 하려면 인터넷 연결이 필요해요. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get retryButton => '다시 시도';

  @override
  String get accountSignInApple => 'Apple로 로그인';

  @override
  String get termsOfUse => '이용약관';

  @override
  String get privacyPolicy => '개인정보처리방침';

  @override
  String get titleStartGuest => '게스트로 시작하기';

  @override
  String get titleOr => '또는';

  @override
  String get titleLoading => '불러오는 중…';

  @override
  String get guestNudgeTitle => '로그인하고 시작할까요?';

  @override
  String get guestNudgeBody =>
      '로그인하지 않으면 기기를 바꾸거나 앱을 지웠을 때 진행 상황과 순위를 되살릴 수 없어요. 지금까지 모은 곤충과 순위를 지키려면 로그인해 주세요.';

  @override
  String get guestNudgeSignIn => '로그인하기';

  @override
  String get guestNudgeContinue => '게스트로 계속하기';

  @override
  String get guestWarnTitle => '게스트로 플레이 중이에요';

  @override
  String get guestWarnBody =>
      '지금은 기기 임시 계정이라, 앱을 지우거나 기기를 바꾸면 모아둔 곤충과 순위가 사라져요. 로그인해 두면 안전하게 이어서 할 수 있어요.';

  @override
  String get guestWarnPurchaseBody =>
      '구매해 주셔서 감사해요! 지금은 게스트 계정이라 앱을 지우거나 기기를 바꾸면 구매한 상품과 기록을 모두 잃어요. 구글(아이폰은 애플) 계정을 연동해 안전하게 지켜 주세요.';

  @override
  String get titleStoreName => '곤충 키우기';

  @override
  String get titleStoreTagline => '방치형 수집 배틀';

  @override
  String nicknameChangeCostHint(int cost) {
    return '변경 시 젤리 $cost 소모';
  }

  @override
  String incubatorAdSkip(int pct) {
    return '⏩ 무료 $pct% 단축';
  }

  @override
  String get incubatorAdSkipDone => '부화 시간이 줄었어요!';

  @override
  String get nicknameEditAction => '닉네임 변경';

  @override
  String nicknameEditActionCost(int cost) {
    return '젤리 $cost 변경';
  }

  @override
  String get notifHatchTitle => '부화 완료!';

  @override
  String get notifHatchBody => '알이 부화했어요. 채집함에서 확인해 보세요.';

  @override
  String get settingsNotify => '알림';

  @override
  String get notifyOfflineFull => '오프라인 보상 가득참';

  @override
  String get notifyHatchDone => '부화 완료';

  @override
  String get notifyDaily => '일일 보상 시간';

  @override
  String get incubatorInstant => '즉시 부화';

  @override
  String get incubatorAdSkipBtn => '무료로 단축';

  @override
  String get notifyAll => '알림 받기';

  @override
  String get notEnoughMaterials => '재료가 부족해요';

  @override
  String get notifGiftTitle => '깜짝선물 도착!';

  @override
  String get notifGiftBody => '선물이 기다리고 있어요. 사라지기 전에 받아 가세요.';

  @override
  String get notifyGift => '깜짝선물';

  @override
  String get notifyQuietHours => '야간 휴식 (밤 10시~아침 8시)';

  @override
  String get pvpTicketTitle => '결투 티켓';

  @override
  String pvpTicketCount(int tickets, int max) {
    return '$tickets/$max';
  }

  @override
  String pvpTicketNextIn(String time) {
    return '다음 충전 $time';
  }

  @override
  String get pvpTicketSettling => '정산 중이에요\n월요일 09시 새 시즌';

  @override
  String get pvpTicketFullLabel => '가득참';

  @override
  String get pvpTicketNone => '결투하려면 티켓이 필요해요. 아래에서 충전할 수 있어요.';

  @override
  String pvpTicketAdBtn(int amount) {
    return '무료 충전 +$amount장';
  }

  @override
  String pvpTicketAdLeft(int used, int limit) {
    return '오늘 $used/$limit회';
  }

  @override
  String pvpTicketJellyBtn(int cost) {
    return '젤리 $cost 충전';
  }

  @override
  String pvpTicketCharged(int amount) {
    return '티켓 +$amount장';
  }

  @override
  String get pvpTicketFilled => '티켓을 가득 채웠어요';

  @override
  String get pvpTicketAlreadyFull => '티켓이 가득 차 있어요 — 무료 충전 횟수는 쓰지 않았어요';

  @override
  String get pvpTicketChargeFailed => '티켓을 충전하지 못했어요. 잠시 후 다시 시도해 주세요';

  @override
  String get pvpTicketWhy => '티켓은 결투 순위를 \'많이 돌린 순\'이 아니라 \'전력 순\'으로 지켜 줘요.';

  @override
  String adDailyLimit(int limit) {
    return '오늘 무료 보상을 모두 받았어요 (하루 $limit회)';
  }

  @override
  String get noticeTitle => '공지사항';

  @override
  String get noticeEmpty => '아직 공지가 없어요.';

  @override
  String get noticeFailed => '공지를 불러오지 못했어요. 연결을 확인해 주세요.';

  @override
  String get mailNoticeSection => '운영자 우편';

  @override
  String get mailClaim => '받기';

  @override
  String get mailClaimAll => '모두 받기';

  @override
  String get mailReadMore => '전체 보기';

  @override
  String get mailConfirm => '확인';

  @override
  String get gachaTitle => '곤충 알 뽑기';

  @override
  String get gachaDesc => '포텐셜 3★ 이상 보장 (야생은 5★이 안 나와요) · 이색 확률 10배';

  @override
  String gachaPityLeft(int n) {
    return '$n회 안에 전설 확정';
  }

  @override
  String gachaDraw(int n) {
    return '젤리 $n개로 뽑기';
  }

  @override
  String get gachaResultTitle => '알에서 나온 것은…';

  @override
  String get gachaPickTitle => '카드를 고르세요';

  @override
  String get gachaPickHint => '세 장 중 하나. 무엇이 들었는지는 열어야 압니다';

  @override
  String get gachaResultHint => '알은 부화기에 넣어 키워요';

  @override
  String get gachaStorageFull => '채집함이 가득 찼어요';

  @override
  String get gachaOff => '지금은 이용할 수 없어요';

  @override
  String get giftCodeTitle => '선물코드';

  @override
  String get giftCodeHint => '이벤트·공지에서 받은 코드를 입력하세요.';

  @override
  String get giftCodeField => '코드 입력';

  @override
  String get giftCodeSubmit => '사용하기';

  @override
  String get giftCodeChecking => '확인 중…';

  @override
  String get giftCodeOk => '보상을 받았어요!';

  @override
  String get giftCodeBad => '없는 코드예요';

  @override
  String get giftCodeExpired => '기간이 지난 코드예요';

  @override
  String get giftCodeExhausted => '수량이 모두 소진된 코드예요';

  @override
  String get giftCodeUsed => '이미 사용했어요';

  @override
  String get giftCodeFailed => '서버에 연결하지 못했어요. 잠시 후 다시 시도해 주세요';

  @override
  String get reviewAction => '게임 평가하기';

  @override
  String get chatAdminBadge => '운영자';

  @override
  String get autoEquip => '자동장착';

  @override
  String get autoEquipDone => '가장 강한 곤충으로 장착했어요';

  @override
  String get autoEquipAlready => '이미 최고 조합이에요';

  @override
  String get autoTeam => '자동편성';

  @override
  String get autoTeamDone => '가장 강한 팀으로 편성했어요';

  @override
  String get autoTeamAlready => '이미 최고 팀이에요';

  @override
  String teamPowerAura(String power) {
    return '(오라 +$power)';
  }

  @override
  String teamPower(String power) {
    return '팀 전투력 $power';
  }

  @override
  String get slotTool => '채집도구';

  @override
  String get slotHat => '모자';

  @override
  String get slotTop => '상의';

  @override
  String get slotBottom => '하의';

  @override
  String get slotShoes => '신발';

  @override
  String get slotNecklace => '목걸이';

  @override
  String get slotRing => '반지';

  @override
  String get slotBox => '채집함';

  @override
  String get optAttack => '공격력';

  @override
  String get optAttackSpeed => '공격속도';

  @override
  String get optCritChance => '치명타 확률';

  @override
  String get optCritDamage => '치명타 피해';

  @override
  String get optMaxHp => '체력';

  @override
  String get optDefense => '방어';

  @override
  String get optEvade => '회피';

  @override
  String get optGold => '골드 획득';

  @override
  String get optMaterial => '재료 획득';

  @override
  String get optBugFind => '곤충 발견율';

  @override
  String get optBossDamage => '보스 피해';

  @override
  String get optSkillDamage => '스킬 피해';

  @override
  String get optSkillCooldown => '스킬 쿨타임 감소';

  @override
  String get optBoost => '탭 부스트';

  @override
  String get optOffline => '오프라인 효율';

  @override
  String get optPet => '펫 효과';

  @override
  String get charEquipment => '장비';

  @override
  String get charPets => '펫';

  @override
  String get charSkills => '스킬';

  @override
  String get charPower => '전투력';

  @override
  String get charEmptySlot => '비어 있음';

  @override
  String get forgeTitle => '공방';

  @override
  String get forgeHammer => '제련';

  @override
  String get forgeAuto => '자동 제련';

  @override
  String get forgeResultKeep => '교체';

  @override
  String get forgeResultDrop => '판매';

  @override
  String forgeResultSell(String n) {
    return '판매 · $n';
  }

  @override
  String get forgeCurrent => '지금 낀 것';

  @override
  String get forgeNoFossil => '화석 조각이 없어요';

  @override
  String forgeLevel(int lv) {
    return '공방 등급 $lv';
  }

  @override
  String forgeStep(int cur, int max) {
    return '공방 업그레이드 $cur/$max';
  }

  @override
  String get forgeUpgrading => '업그레이드 중';

  @override
  String get forgeReady => '완료!';

  @override
  String get forgeRush => '가속';

  @override
  String get forgeClaim => '완료 받기';

  @override
  String get forgeNext => '다음 등급 확률';

  @override
  String get forgeMaxLevel => '최고 등급';

  @override
  String get forgeAutoTarget => '원하는 옵션';

  @override
  String get forgeStopOnHit => '원하는 게 나오면 멈추기';

  @override
  String get skillLearn => '습득';

  @override
  String skillLevelUp(int lv, int next) {
    return '레벨 $lv → $next';
  }

  @override
  String get skillEquipped => '장착 중';

  @override
  String get skillSlotsFull => '스킬 칸이 가득 찼어요';

  @override
  String get skillAuto => '자동';

  @override
  String get skillTimingBonus => '타이밍 보너스!';

  @override
  String skillReflect(String n) {
    return '반사 $n';
  }

  @override
  String get skillBlocked => '막음';

  @override
  String get evadePop => '회피!';

  @override
  String get skillGacha => '뽑기';

  @override
  String get skillGachaTitle => '스킬 뽑기';

  @override
  String skillGachaFreeLeft(String n) {
    return '오늘 무료 $n회';
  }

  @override
  String skillGachaPityLeft(String grade, String n) {
    return '$n회 안에 $grade 확정';
  }

  @override
  String get skillGachaFree => '무료 뽑기';

  @override
  String skillGachaOne(String n) {
    return '1회 · 젤리 $n';
  }

  @override
  String skillGachaTen(String n) {
    return '10회 · 젤리 $n';
  }

  @override
  String skillTimes(String n) {
    return '×$n';
  }

  @override
  String get skillGachaOdds => '확률 보기';

  @override
  String get skillGachaOddsTitle => '스킬 뽑기 확률';

  @override
  String skillGachaOddsGrade(String grade, String p, String each) {
    return '$grade $p% · 스킬 1종당 $each%';
  }

  @override
  String skillGachaOddsNote(String n, String pity, String grade) {
    return '1회에 한 스킬의 조각 $n개가 나와요. $pity회째 뽑기는 $grade 이상이 확정이고, $grade이 나오면 횟수가 다시 시작돼요.';
  }

  @override
  String skillGachaResult(String name, String n) {
    return '$name 조각 +$n';
  }

  @override
  String get skillSweep => '소탕';

  @override
  String get skillSweepTitle => '보스 소탕';

  @override
  String skillSweepDesc(String tier, String n) {
    return '잡아 본 가장 높은 난이도($tier)의 보스를 다시 잡은 것으로 쳐서 스킬 조각 $n개를 받아요(개수 확정 · 어느 스킬인지는 확률).';
  }

  @override
  String skillSweepToday(String used, String max) {
    return '오늘 $used/$max회 사용';
  }

  @override
  String skillSweepFree(String n) {
    return '무료 소탕 · $n회 남음';
  }

  @override
  String skillSweepPaid(String n) {
    return '소탕 · 젤리 $n';
  }

  @override
  String get skillSweepNoBoss => '사냥터 보스를 한 마리 이상\n잡아야 소탕할 수 있어요';

  @override
  String get skillSweepLocked => '보스 먼저';

  @override
  String get skillGradeUpShort => '조각 승급';

  @override
  String get skillShardsTitle => '내 조각';

  @override
  String get skillWildShort => '만능';

  @override
  String get skillSweepLimit => '오늘 소탕을 모두 썼어요';

  @override
  String get skillSweepOddsTitle => '보스 소탕 확률';

  @override
  String skillSweepOddsNote(String n, String tier) {
    return '1회에 한 스킬의 조각 $n개가 나와요(개수 확정). 등급을 먼저 정하고, 같은 등급 안에서는 모든 스킬이 같은 확률이에요. 잡아 본 가장 높은 난이도($tier) 기준이에요.';
  }

  @override
  String skillShardPop(String n) {
    return '조각 +$n';
  }

  @override
  String get skillMaterials => '스킬 재료';

  @override
  String skillGradeWild(String grade) {
    return '$grade 만능';
  }

  @override
  String get skillGradeUp => '승급';

  @override
  String skillGradeUpTitle(String from, String to) {
    return '$from 조각 → $to 만능 조각';
  }

  @override
  String skillGradeUpDesc(String ratio, String from, String to) {
    return '$from 조각 $ratio개로 $to 만능 조각 1개를 만들어요. 만능 조각은 $to 스킬 아무 데나 쓸 수 있어요. 재료로 쓸 조각을 고르세요.';
  }

  @override
  String skillGradeUpMake(String n) {
    return '$n개 만들기';
  }

  @override
  String skillGradeUpDone(String n, String grade) {
    return '$grade 만능 조각 $n개를 만들었어요';
  }

  @override
  String get skillGradeUpPick => '재료로 쓸 조각을 골라 주세요';

  @override
  String skillGradeUpHint(String grade, String n) {
    return '안 쓰는 조각으로 $grade 만능 조각 $n개를 만들 수 있어요!';
  }

  @override
  String get skillGradeUpHintGo => '승급';

  @override
  String get skillEquip => '장착';

  @override
  String get skillUnequip => '해제';

  @override
  String skillSlotsInfo(String n, String max) {
    return '장착 $n/$max';
  }

  @override
  String get skillNextSlotHint => '새 난이도에 가면 칸이 늘어나요';

  @override
  String skillShardProgressWild(String have, String wild, String need) {
    return '조각 $have+만능 $wild/$need';
  }

  @override
  String get skillUnlock => '해금';

  @override
  String skillUnlockTitle(String name) {
    return '$name 해금';
  }

  @override
  String skillUnlockCostWithAny(String n, String any) {
    return '조각 $n + 만능 $any';
  }

  @override
  String skillUnlocked(String name) {
    return '$name 해금!';
  }

  @override
  String skillShardProgress(String have, String need) {
    return '조각 $have/$need';
  }

  @override
  String get skillLocked => '미해금';

  @override
  String get skillMaxLevel => 'MAX';

  @override
  String get skillTrain => '수련';

  @override
  String skillTrainingNow(String name, String lv, String left) {
    return '$name Lv.$lv 수련 중 · $left';
  }

  @override
  String get skillTrainClaim => '수련 완료';

  @override
  String skillTrainInstant(String n) {
    return '즉시 완료 · 젤리 $n';
  }

  @override
  String get actionInstant => '즉시 완료';

  @override
  String get skillTrainConfirmTitle => '수련 즉시 완료';

  @override
  String skillTrainConfirm(String n) {
    return '젤리 $n개를 써서 지금 완료할까요?';
  }

  @override
  String skillTrainCostShards(String n, String time) {
    return '조각 $n · $time';
  }

  @override
  String skillTrainCostWithAny(String n, String any, String time) {
    return '조각 $n + 만능 $any · $time';
  }

  @override
  String skillTrainTitle(String name) {
    return '$name 수련';
  }

  @override
  String skillLevelUpDone(String name, String lv) {
    return '$name Lv.$lv 달성!';
  }

  @override
  String get skillErrNotEnoughShards => '조각이 부족해요';

  @override
  String get skillErrTrainingBusy => '이미 수련 중인 스킬이 있어요';

  @override
  String get skillActiveSoon => '액티브 스킬은 곧 열려요';

  @override
  String get skillHowToGet => '사냥터 보스(첫 처치 확정)와 정예 몬스터에게서 스킬 조각이 나와요';

  @override
  String skillCooldown(String s) {
    return '쿨타임 $s초';
  }

  @override
  String get skillKindActive => '액티브';

  @override
  String get skillKindPassive => '패시브';

  @override
  String skillShardsGot(String list) {
    return '스킬 조각 획득 · $list';
  }

  @override
  String get skillReviveToast => '탈피! 쓰러지지 않고 다시 일어났어요';

  @override
  String skillFxMaterialFind(String v) {
    return '재료 획득 +$v%';
  }

  @override
  String skillFxBugFind(String v) {
    return '곤충 발견 +$v%';
  }

  @override
  String skillFxBossDamage(String v) {
    return '보스 피해 +$v%';
  }

  @override
  String skillFxPerPetAttack(String v) {
    return '장착 곤충 1마리당 공격 +$v%';
  }

  @override
  String skillFxKillHeal(String v) {
    return '처치 회복 +$v%';
  }

  @override
  String skillFxRevive(String v) {
    return '쓰러지면 체력 $v%로 부활';
  }

  @override
  String skillFxMaterialBurst(String v, String d) {
    return '$d초간 재료 ×$v';
  }

  @override
  String skillFxAttackSpeed(String v, String d) {
    return '$d초간 공격속도 ×$v';
  }

  @override
  String skillFxAreaDamage(String v) {
    return '화면 전체에 $v초 분량 피해';
  }

  @override
  String skillFxPetPower(String v, String d) {
    return '$d초간 곤충 효과 ×$v';
  }

  @override
  String skillFxBurstDamage(String v) {
    return '$v초 분량 피해 일격';
  }

  @override
  String skillFxInvulnerable(String d) {
    return '$d초간 피해 무효';
  }

  @override
  String get charTabStats => '능력치';

  @override
  String get charTabPets => '펫';

  @override
  String get charTabSkills => '스킬';

  @override
  String get forgeGradeButton => '공방 등급';

  @override
  String get statHp => '체력';

  @override
  String get statLevelBonus => '레벨 보너스(공격·체력)';

  @override
  String get statGoldGain => '골드 획득';

  @override
  String get statMaterialGain => '재료 획득';

  @override
  String get statBugFind => '곤충 발견율';

  @override
  String get statEvade => '회피';

  @override
  String get charNoPet => '펫 없음';

  @override
  String get charPetHint => '펫 편성은 채집함에서 해요';

  @override
  String get forgeAutoShort => '자동';

  @override
  String get forgeStackFull => '모루가 가득 찼습니다';

  @override
  String get forgeStackHint => '눌러서 확인';

  @override
  String get sceneCatchTap => '지금 탭!';

  @override
  String get forgeResultNew => '새로 뽑은 것';

  @override
  String get forgeFilter => '필터';

  @override
  String get forgeFilterHint => '체크한 능력치가 하나라도 붙은 것만 모루에 쌓입니다.';

  @override
  String get forgeFilterGrade => '최소 등급';

  @override
  String get forgeFilterGradeHint => '이 등급 미만은 별 재료로 쓰거나 팔아요.';

  @override
  String forgeFilterRangeHint(String tier) {
    return '범위는 $tier 등급 기준 최대치입니다';
  }

  @override
  String get optPerfect => '완벽';

  @override
  String get forgeFilterGradeAll => '전부';

  @override
  String get forgeFilterOption => '능력치';

  @override
  String forgeStrikes(int n) {
    return 'x$n';
  }

  @override
  String get forgeStrikePick => '망치질 개수';

  @override
  String get forgeStrikePickHint => '한 번 두드릴 때 뽑을 개수예요. 손으로 두드려도 같이 적용됩니다.';

  @override
  String forgeStrikeLocked(int n) {
    return '사냥터 $n 필요';
  }

  @override
  String get forgeStrikeAuto => '최대';

  @override
  String get forgeReroll => '옵션 재굴림';

  @override
  String get forgeExpand => '칸 확장';

  @override
  String get forgeExpandMax => '확장 최대';

  @override
  String get forgeRushTitle => '망치질 가속';

  @override
  String forgeRushBody(int cost, int sec) {
    return '젤리 $cost개로 $sec초 동안 망치질이 두 배 빨라져요.\n가속 중에 다시 쓰면 남은 시간에 더해집니다.';
  }

  @override
  String forgeRushLeft(int sec) {
    return '남은 시간 $sec초';
  }

  @override
  String polishKindHint(String mult) {
    return '원하는 종류를 고르면 비용 ×$mult';
  }

  @override
  String get polishTitle => '옵션 다듬기';

  @override
  String get polishNow => '지금';

  @override
  String get polishOld => '이전';

  @override
  String get polishNew => '새 값';

  @override
  String polishStacks(String n, String max, String floor) {
    return '다듬은 횟수 $n번(비용은 $max번째부터 그대로) · 지금 최대의 $floor% · 다음 값은 늘 더 높아요';
  }

  @override
  String get polishRandomKind => '종류도 무작위';

  @override
  String polishHint(String have) {
    return '다듬을 때마다 비용이 올라요 · 화석 $have개 보유';
  }

  @override
  String get polishChooseHint => '새 값이 더 높아요 — 종류가 바뀌었으면 이전 값을 남길 수도 있어요';

  @override
  String get polishKeepOld => '이전 값 유지';

  @override
  String get polishTakeNew => '새 값으로';

  @override
  String get polishNoFossil => '화석이 모자라요';

  @override
  String get polishBadKind => '다른 줄에 있는 종류는 고를 수 없어요';

  @override
  String get polishFailed => '지금은 다듬을 수 없어요';

  @override
  String get starMaxed => '별 강화가 최대예요';

  @override
  String starFeedHint(String have, String need) {
    return '별 재료 $have/$need — 모루에서 같은 부위 장비를 별 재료로 쓰세요(자동 제련에서 걸러진 장비도 쌓여요)';
  }

  @override
  String starUpStart(String n, String time) {
    return '$n성 강화 시작 · $time';
  }

  @override
  String starUpLeft(String n, String left) {
    return '$n성 강화 중 · $left 남음';
  }

  @override
  String starUpFinish(String n) {
    return '$n성 강화 완료';
  }

  @override
  String get starUpInstantTitle => '별 강화 즉시 완료';

  @override
  String starUpInstantBody(String n) {
    return '남은 시간을 젤리로 당겨 $n성을 바로 완성할까요?';
  }

  @override
  String get starReady => '별 재료가 다 모였어요 — 장비 상세에서 별 강화를 시작하세요';

  @override
  String forgeTranscendTitle(String n, String max) {
    return '공방 초월 $n단계 (최대 $max)';
  }

  @override
  String forgeTranscendBody(String pct, String total) {
    return '초월하면 공방이 풀잎 등급부터 다시 시작하지만, 모든 등급의 옵션 최대치가 +$pct% 올라요(이번 단계까지 합계 +$total%).';
  }

  @override
  String get forgeTranscendWarn => '⚠️ 낀 장비와 모루 위 장비가 전부 사라져요(별·다듬은 옵션 포함).';

  @override
  String get forgeTranscendAction => '공방 초월';

  @override
  String get forgeTranscendConfirmTitle => '정말 초월할까요?';

  @override
  String get forgeTranscendConfirmBody =>
      '낀 장비와 모루 위 장비가 전부 사라지고,\n공방이 풀잎 등급부터 다시 시작해요.\n\n되돌릴 수 없어요.';

  @override
  String get forgeTranscendDone => '공방을 초월했어요! 옵션 최대치가 올랐어요';

  @override
  String get forgeTranscendFailed => '지금은 초월할 수 없어요';

  @override
  String forgeTranscendTimeNote(
    String hours,
    String gold,
    String time,
    String floorGold,
    String floorHours,
  ) {
    return '초월에 $hours시간이 걸려요(젤리로 즉시 완료 가능). 초월하면 공방 등급업 골드 ×$gold · 시간 ×$time(단계마다), 낮은 등급도 최소 $floorGold골드 · $floorHours시간부터예요.';
  }

  @override
  String forgeTranscendStarted(String hours) {
    return '초월을 시작했어요! $hours시간 뒤 받으면 옵션 최대치가 올라요';
  }

  @override
  String forgeTranscendInProgress(String n) {
    return '공방 초월 $n단계 진행 중';
  }

  @override
  String forgeTranscendInProgressBody(String total) {
    return '끝나고 받으면 옵션 최대치가 합계 +$total%가 돼요. 그동안에도 제련·등급업은 할 수 있어요.';
  }

  @override
  String get forgeTranscendClaim => '초월 완료 받기';

  @override
  String get forgeTranscendRushTitle => '공방 초월 즉시 완료';

  @override
  String forgeTranscendRushConfirm(int jelly) {
    return '젤리 $jelly개로 초월을 지금 끝낼까요?';
  }

  @override
  String forgeTranscendMaxed(String pct) {
    return '공방 초월 완료 — 옵션 최대치 +$pct%';
  }

  @override
  String get forgeStarLoseTitle => '별이 사라져요';

  @override
  String forgeStarLoseBody(String stars, String exp) {
    return '지금 낀 장비의 별 $stars개와 모은 별 재료 $exp개(강화 중이면 그 시간까지)가 사라지고, 새 장비는 별 0부터 시작해요.\n\n그래도 바꿀까요?';
  }

  @override
  String get forgeStarCarryTitle => '별을 이어받아요';

  @override
  String forgeStarCarryBody(String stars, String exp) {
    return '같은 등급 장비라 지금 낀 장비의 별 ★$stars개와 모은 별 재료 $exp개(강화 중이면 그 시간까지)를 새 장비가 그대로 이어받아요. 다듬은 횟수(다듬기 비용 단계)는 옵션에 붙은 것이라 새 장비 그대로예요.\n\n바꿀까요?';
  }

  @override
  String starBonus(String p) {
    return '효과 +$p%';
  }

  @override
  String starCarry(String n) {
    return '다음 별로 +$n개 이월';
  }

  @override
  String starProgress(String have, String need) {
    return '다음 별 $have/$need';
  }

  @override
  String get forgeResultFeed => '별 재료';

  @override
  String forgeFeedHint(String slot, String have, String need) {
    return '낀 $slot의 별 재료로 쓸 수 있어요 ($have/$need)';
  }

  @override
  String forgeStarUp(String n, String p) {
    return '$n성 달성! 옵션 효과 +$p%';
  }

  @override
  String get forgeRerollHint => '등급·부위는 그대로 · 다듬기 버튼으로 옵션을 더 좋게 다듬어요';

  @override
  String forgeRushOn(int s) {
    return '가속 $s초';
  }

  @override
  String forgeStackCount(int n, int max) {
    return '모루 $n/$max';
  }

  @override
  String get forgeNoJelly => '젤리가 모자라요';

  @override
  String get upgradeMaxed => '최대';

  @override
  String get eliteLabel => '정예';

  @override
  String gateGearHint(String cur, String need) {
    return '장비 ×$cur · 권장 ×$need';
  }

  @override
  String get gateGearWeak => '장비가 약해요 — 제련으로 공격 옵션을 모으세요';

  @override
  String get regionElementTitle => '지역 속성';

  @override
  String get regionElementHint =>
      '이 속성을 克하는 곤충을 끼면 그 곤충의 타격이 세져요. 곤충은 캐릭터와 따로, 자기 속도로 때립니다.';

  @override
  String get forgeStrikeStart => '시작';

  @override
  String get forgeStopOnHitHint => '필터에 맞는 걸 뽑으면 거기서 자동을 멈춰요. 남은 화석을 안 태웁니다.';

  @override
  String get forgeStopOnHitNoFilter => '먼저 필터를 걸어야 멈출 기준이 생겨요';

  @override
  String get forgeStoppedOnHit => '원하는 장비를 찾았습니다';

  @override
  String get forgeStrikeAutoHint => '사냥터를 깰 때마다 자동으로 늘어나요';

  @override
  String get forgeFiltered => '필터에 안 맞아 별 재료로 쓰거나 팔았어요';

  @override
  String get elementWheelTitle => '오행 상성';

  @override
  String elementWheelRestrain(String mult) {
    return '상극 — 빨간 화살표가 가리키는 상대와 부딪히면 피해 $mult배';
  }

  @override
  String get traitNoneBadge => '특성 없음';

  @override
  String get elementWheelHint => '예) 수 → 화: 수 속성 곤충이 화 속성 곤충과 싸우면 더 큰 피해를 줘요.';

  @override
  String get leagueRewardListTitle => '최초 달성 보상 (등급마다 1회)';

  @override
  String get sideMine => '나';

  @override
  String get sideFoe => '상대';

  @override
  String get battleStarting => '결투 시작!';

  @override
  String get sideMineTeam => '나의 팀';

  @override
  String get sideFoeTeam => '상대 팀';

  @override
  String leagueNeedTrophy(int n) {
    return '별 $n';
  }

  @override
  String seasonRewardNow(String league) {
    return '시즌 종료 보상 · 지금 $league';
  }

  @override
  String get seasonRewardHint =>
      '매주 일요일 09시에 마감하고, 그 순간의 리그로 지급돼요. 마감 전에 올려두세요.';

  @override
  String eventOpensOn(String m, String d) {
    return '$m월 $d일에 열려요';
  }

  @override
  String eventOpensInDays(int n) {
    return 'D-$n';
  }

  @override
  String eventOpensInHours(int n) {
    return '$n시간 뒤 시작';
  }

  @override
  String eventOpensInMinutes(int n) {
    return '$n분 뒤 시작';
  }

  @override
  String get eventSeeFlyer => '대회 안내 보기';

  @override
  String eventSoonBanner(String when) {
    return '왕충 선발대회 대기중 · $when';
  }

  @override
  String get eventFlyerPrizeTag => '1등 상품';

  @override
  String adCooldown(int n) {
    return '잠시 후 다시 볼 수 있어요 ($n초)';
  }

  @override
  String get jellyContinueTitle => '젤리 사용';

  @override
  String jellyContinueAsk(int n) {
    return '오늘 무료 횟수를 다 썼어요. 젤리 $n개로 계속할까요?';
  }

  @override
  String get jellyContinueYes => '젤리 사용';

  @override
  String get giftDoubleCapTitle => '오늘의 무료 2배를 이미 받았어요';

  @override
  String get giftDoubleCapBody => '패스가 있으면 모든 선물을 계속 2배로 받고,\n자동으로 수령까지 해드려요.';

  @override
  String get exchangeTitle => '교환소';

  @override
  String exchangeHint(String hours) {
    return '젤리를 지금 내 능력치로 $hours시간 사냥한 만큼으로 바꿔요';
  }

  @override
  String get exchangeToGold => '골드로';

  @override
  String get exchangeToMaterial => '재료로';

  @override
  String exchangeCost(int n) {
    return '젤리 $n';
  }

  @override
  String exchangeGetGold(String amount) {
    return '$amount 골드 받기';
  }

  @override
  String exchangeGetMaterial(String amount) {
    return '재료 3종 각 $amount 받기';
  }

  @override
  String get exchangeDone => '교환했어요!';

  @override
  String get curJelly => '젤리';

  @override
  String get exchangeHoldings => '보유 현황';

  @override
  String get elementGuideBtn => '오행 관계도';

  @override
  String get giftAdMoreFreeLine => '오늘의 무료 2배는 1회!';

  @override
  String get giftAdMorePassLine => '패스가 있으면 언제나 2배로 받아요';

  @override
  String giftDoubleJellyLine(int min, int max) {
    return '오늘 첫 2배 보너스: 곤충젤리 $min~$max개!';
  }

  @override
  String get giftGoPassBtn => '패스 보러 가기';

  @override
  String get eventLegalTitle => '대회 안내 및 규정';

  @override
  String get eventLegalHost =>
      '본 대회는 Bug Champ 운영팀(개발사)이 직접 주최·운영하며, 경품 제공·발송의 책임도 운영팀에 있어요.';

  @override
  String get eventLegalStores =>
      'Apple 과 Google 은 본 대회의 후원자가 아니며, 어떤 방식으로도 관여하지 않아요.';

  @override
  String get eventLegalPrize =>
      '순위는 대회 종료 시점 기록으로 확정되고, 1등에게는 앱 내 공지로 경품 수령 방법을 안내해요(수령을 위해 배송지 연락이 필요할 수 있어요). 경품은 구매 없이 참가만으로 받을 수 있어요.';

  @override
  String get eventLegalFair =>
      '부정 행위(조작된 데이터·비정상 접근)가 확인되면 순위와 경품 대상에서 제외될 수 있어요.';

  @override
  String get giftBuyPassBtn => '패스 구입하기';

  @override
  String get supportTitle => '운영자에게 문의';

  @override
  String get supportHint => '불편한 점이나 버그를 알려주세요. 닉네임·진행 상황은 자동으로 함께 전달돼요.';

  @override
  String get supportSend => '보내기';

  @override
  String get supportSent => '전달했어요. 확인 후 반영할게요!';

  @override
  String get supportFailed => '전송에 실패했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get supportTooFast => '조금 뒤에 다시 보낼 수 있어요.';

  @override
  String get zoneConquered => '점령함';

  @override
  String get zoneHere => '지금 여기';

  @override
  String get zoneLocked => '잠김';

  @override
  String badgeParticipant(int round) {
    return '$round회차 참가';
  }

  @override
  String get eventWaitingTitle => '대회 대기중';

  @override
  String eventNextRound(int no, String date) {
    return '$no회차 대회 · $date 개막';
  }

  @override
  String eventNextTbd(int no) {
    return '$no회차 일정은 추후 공지할게요';
  }

  @override
  String eventBannerTbd(int no) {
    return '$no회차 추후 공지';
  }

  @override
  String eventDateMd(int m, int d) {
    return '$m월 $d일';
  }

  @override
  String get eventHallTitle => '명예의 전당';

  @override
  String eventHallRound(int no, String n) {
    return '$no회차 · 참가 $n명';
  }

  @override
  String get eventHallEmpty => '아직 명예의 전당에 오른 사람이 없어요';

  @override
  String get eventHallTop10 => '4~10위';

  @override
  String get eventHallEntrants => '함께한 참가자';

  @override
  String get eventHallMore => '외 다수';

  @override
  String get eventRewardBadgeLabel => '획득한 뱃지';

  @override
  String tierMoveTitle(String name) {
    return '$name 난이도로 이동';
  }

  @override
  String get tierMoveBody =>
      '강화 · 재화 · 장비는 그대로예요.\n사냥터 클리어 보상은 가 본 가장 높은 난이도에서만 받을 수 있어요.';

  @override
  String get tierMoveGo => '이동';

  @override
  String tierMoved(String name) {
    return '$name 난이도로 이동했어요';
  }

  @override
  String get pvpRankRewardTitle => '결투 시즌 순위 보상';

  @override
  String pvpRankRewardBody(int rank) {
    return '지난 시즌 결투 $rank위를 차지했어요!';
  }

  @override
  String pvpRankN(int n) {
    return '$n위';
  }

  @override
  String pvpRankRewardHint(String list) {
    return '순위 보상(젤리) $list';
  }

  @override
  String get duelThrowButton => '던지기!';

  @override
  String duelGaugeHint(int pct) {
    return '화면 아무 곳이나 누르면 멈춰요 · 초록 칸에 가까울수록 이번 판 공격력이 올라요(최대 +$pct%)';
  }

  @override
  String duelBout(int n) {
    return '$n판';
  }

  @override
  String get duelFinishRingOut => '장외!';

  @override
  String get duelFinishFlip => '뒤집기!';

  @override
  String get duelFinishKnockout => '기절!';

  @override
  String get duelFinishTimeUp => '판정!';

  @override
  String get duelBoutWin => '이겼다!';

  @override
  String get duelBoutLose => '졌다…';

  @override
  String get duelSkip => '건너뛰기';

  @override
  String duelTrophy(String delta) {
    return '별 $delta';
  }

  @override
  String get duelResultOk => '확인';

  @override
  String get duelNeedThree => '결투에는 곤충 3마리가 필요해요';

  @override
  String get duelOrderHint => '1·2·3번이 한 판씩 붙어요 · 이 순서가 내 방어 순서가 돼요';

  @override
  String get abyssName => '심연';

  @override
  String abyssFloorLabel(int n) {
    return '심연 $n층';
  }

  @override
  String get abyssUnlockedTitle => '심연이 열렸어요!';

  @override
  String get abyssUnlockedBody =>
      '극한 너머로 끝없이 이어지는 층이에요. 강화·장비·곤충은 그대로 가져가요.\n매주 월요일 09시에 1층부터 다시 오르고, 일요일 09시 마감 때 가장 깊이 내려간 순위로 젤리를 받아요.';

  @override
  String get abyssEnter => '심연으로';

  @override
  String get abyssLater => '나중에';

  @override
  String get abyssLeave => '심연에서 나가기';

  @override
  String abyssFloorClear(int n) {
    return '$n층 돌파!';
  }

  @override
  String abyssMilestone(int n, int fossil) {
    return '$n층 첫 도달! 화석 +$fossil';
  }

  @override
  String abyssBest(int n) {
    return '역대 최고 $n층';
  }

  @override
  String abyssWeekReset(int n) {
    return '새 주가 시작됐어요 — 심연 $n층부터!';
  }

  @override
  String get abyssRankRewardTitle => '심연 주간 순위 보상';

  @override
  String abyssRankRewardBody(int floor, int rank) {
    return '지난주 심연 $floor층 · $rank위를 차지했어요!';
  }

  @override
  String get boardTitle => '순위표';

  @override
  String get boardTabDuel => '결투 리그';

  @override
  String get boardTabAbyss => '심연';

  @override
  String boardLeagueTitle(String league) {
    return '$league 리그';
  }

  @override
  String get boardAbyssTitle => '심연 주간 순위';

  @override
  String boardSeasonEndsIn(String time) {
    return '새 시즌 시작: $time';
  }

  @override
  String boardTimeLeftDays(int d, int h, int m) {
    return '$d일 $h시간 $m분';
  }

  @override
  String boardTimeLeft(int h, int m) {
    return '$h시간 $m분';
  }

  @override
  String boardZonesHint(int promote, int demote) {
    return '상위 $promote명 승급 · 하위 $demote명 강등';
  }

  @override
  String get boardEmpty => '아직 이번 주 기록이 없어요';

  @override
  String get boardMeNone => '이번 주 결투를 하면 순위에 올라요';

  @override
  String get boardAbyssMeNone => '이번 주 심연 1층을 깨면 순위에 올라요';

  @override
  String boardFloorShort(int n) {
    return '$n층';
  }

  @override
  String boardRewardsTitle(String league) {
    return '$league 리그 순위 보상';
  }

  @override
  String get boardAbyssRewardsTitle => '심연 주간 순위 보상';

  @override
  String get boardOpen => '순위표';

  @override
  String get leagueResultTitle => '리그 결산';

  @override
  String leagueResultUp(String league) {
    return '$league 리그로 승급!';
  }

  @override
  String leagueResultDown(String league) {
    return '$league 리그로 내려갔어요';
  }

  @override
  String leagueResultStay(String league) {
    return '$league 리그 유지';
  }

  @override
  String leagueResultRank(int rank, int total) {
    return '지난주 $total명 중 $rank위';
  }

  @override
  String get leagueResultInactive => '지난주 결투를 쉬어서 한 단계 내려갔어요';

  @override
  String leagueZoneHint(int min, int up, int down) {
    return '매주 일요일 09시 마감 · $min명 이상 리그에서 상위 $up% 승급 · 하위 $down% 강등';
  }

  @override
  String get duelSquadTitle => '출전 곤충';

  @override
  String get recoveryRoom => '회복실';

  @override
  String get trainingCenter => '훈련소';

  @override
  String get trainingSoon => '훈련소는 곧 열려요';

  @override
  String get leagueClaimPromo => '승급 보상 받기';

  @override
  String get battleSeasonClosed => '시즌이 종료되었습니다!';

  @override
  String get recoveryEmpty => '회복 중인 곤충이 없어요';

  @override
  String get opponentPickTitle => '상대 고르기';

  @override
  String opponentPickHint(String power) {
    return '내 팀 전투력 $power · 이기면 별을 받고, 져도 잃지 않아요';
  }

  @override
  String get opponentWinOnly => '승리 시';

  @override
  String boardSeasonClosesIn(String time) {
    return '시즌 마감: $time';
  }

  @override
  String boardMyRankNow(int rank) {
    return '지금 $rank위 — 받을 보상';
  }

  @override
  String profileCombatPower(String power) {
    return '전투력 $power';
  }

  @override
  String get profileNoTeam => '아직 방어팀이 없어요';

  @override
  String duelAutoThrowIn(int n) {
    return '$n초 뒤 자동으로 던져요';
  }

  @override
  String get duelRestrainHit => '상극!';

  @override
  String get duelCritHit => '치명타!';

  @override
  String get duelWeakHit => '약점!';

  @override
  String pvpTicketJellyGive(int amount) {
    return '+$amount장 충전';
  }

  @override
  String get bugInfoAtk => '공격력';

  @override
  String get bugInfoDef => '방어력';

  @override
  String get bugInfoSpd => '속도';

  @override
  String get bugInfoSpecialty => '주특기';

  @override
  String get bugInfoTemperament => '기질';

  @override
  String get bugInfoSize => '크기';

  @override
  String get bugInfoPotential => '포텐셜';

  @override
  String get squadDetailTitle => '출전 곤충';

  @override
  String get squadDeploy => '출전';

  @override
  String get squadInjured => '회복 중인 곤충이 있어요 — 회복실에서 회복하거나 다른 곤충으로 바꿔 주세요';

  @override
  String squadOrder(int n) {
    return '$n번째 출전';
  }

  @override
  String get duelAttackBtn => '공격';

  @override
  String get squadRelease => '해제';

  @override
  String get squadSwap => '교체';

  @override
  String get trainAttack => '공격';

  @override
  String get trainDefense => '방어';

  @override
  String get trainEvade => '회피';

  @override
  String get trainCrit => '치명';

  @override
  String get trainRecovery => '회복력';

  @override
  String get trainingNone => '지금 훈련 중인 곤충이 없어요';

  @override
  String trainingNow(String stat, int level) {
    return '$stat $level단계 훈련 중';
  }

  @override
  String get trainingDone => '훈련 완료!';

  @override
  String get trainingPickBug => '훈련할 곤충';

  @override
  String get trainingCapHint => '최대 단계는 포텐셜·기질·주특기·혈통 특성에 따라 곤충마다 달라요';

  @override
  String trainingLevel(int lv, int cap) {
    return '$lv / $cap단계';
  }

  @override
  String get trainingStart => '훈련';

  @override
  String get trainingMaxed => '최대';

  @override
  String get trainingBusy => '훈련소가 비어야 시작할 수 있어요(한 번에 한 마리)';

  @override
  String get trainingNoMaterials => '재료가 부족해요';

  @override
  String get trainingReset => '훈련 초기화';

  @override
  String trainingResetAsk(String n) {
    return '모든 단계를 0으로 되돌리고, 쓴 재료의 절반(종류마다 $n)을 돌려받아요';
  }

  @override
  String get trainingResetDone => '훈련을 초기화했어요';

  @override
  String get squadTraining => '훈련 중인 곤충은 출전할 수 없어요';

  @override
  String get duelMiss => '빗나감!';

  @override
  String get breedingConfirm => '짝짓기';

  @override
  String breedingTimeInfo(String t) {
    return '산란까지 $t';
  }

  @override
  String get incubatorStartConfirm => '부화 시작';

  @override
  String incubatorTimeInfo(String t) {
    return '부화까지 $t';
  }

  @override
  String get bugInfoSex => '성별';

  @override
  String get bugInfoElement => '오행';

  @override
  String leagueInfoTitle(String league) {
    return '$league 리그';
  }

  @override
  String get leagueInfoRank => '주간 순위 보상 (일요일 09시 마감)';

  @override
  String get leagueInfoSeason => '시즌 종료 보상';

  @override
  String get leagueInfoAll => '리그별 보상';

  @override
  String get leagueInfoCurrent => '현재';

  @override
  String leagueInfoAllHint(int full) {
    return '젤리 = 그 리그 1위 보상($full명 이상일 때) · 골드 = 시즌 종료 보상';
  }

  @override
  String get boardPromoteLine => '▲ 이 위로 승급 구간';

  @override
  String get boardDemoteLine => '▼ 이 아래로 강등 구간';

  @override
  String get squadAutoFilled => '출전 곤충을 자동으로 채웠어요. 확인하고 전투 시작을 다시 눌러 주세요';

  @override
  String get battleSeasonClosedShort => '시즌 종료';

  @override
  String leagueMyNow(int rank, int total) {
    return '지금 $rank위 / $total명';
  }

  @override
  String leagueMyPromote(String league) {
    return '▲ 승급권 — 다음 주 $league 리그';
  }

  @override
  String get leagueMyStay => '유지권 — 다음 주도 이 리그';

  @override
  String leagueMyDemote(String league) {
    return '▼ 강등권 — 다음 주 $league 리그';
  }

  @override
  String get leagueMyIfEnds => '이대로 끝나면 받는 보상';

  @override
  String boardBossPct(int n) {
    return '보스 $n%';
  }

  @override
  String get boardAbyssHint => '층이 같으면 다음 층 보스에게 넣은 최대 피해(보스 %)가 큰 쪽이 위예요';

  @override
  String rankProgressAbyss(String tier, int floor) {
    return '$tier · 심연 $floor층';
  }

  @override
  String duelLaunchBonus(int pct) {
    return '던지기 성공! 이번 판 공격 +$pct%';
  }

  @override
  String eventWaveHeader(int n) {
    return '웨이브 $n';
  }

  @override
  String get eventStopHp => '체력이 바닥나서 여기서 끝났어요.';

  @override
  String get eventDevPreview => '개발자 체험 — 서버 기록·보상·참가권·부상 없음';

  @override
  String get eventDevTry => '대회 체험(개발자)';

  @override
  String get eventEntryLabel => '출전 곤충';

  @override
  String get eventEntryEmpty => '아래에서 가장 잘 키운 곤충을 골라 무대에 올려요';

  @override
  String get eventBuffNow => '지금 받고 있는 강화';

  @override
  String get eventCardMaxed => '최대치';

  @override
  String get eventBuffNone => '받은 강화 없음';

  @override
  String eventBuffRevive(int n) {
    return '부활 $n';
  }

  @override
  String eventFallRetry(int pct) {
    return '체력 -$pct% · 같은 웨이브를 다시 싸워요';
  }

  @override
  String get eventReviveRetry => '부활! 같은 웨이브를 다시 싸워요';

  @override
  String get cardAgile => '날렵함';

  @override
  String get cardAgileDesc => '회피 +8%p — 부딪힘 피해를 통째로 피할 확률';

  @override
  String get cardVital => '급소 노리기';

  @override
  String get cardVitalDesc => '치명타 확률 +10%p';

  @override
  String get cardBreath => '숨 고르기';

  @override
  String get cardBreathDesc => '웨이브를 깰 때마다 체력 10% 더 회복';

  @override
  String get cardHeft => '무게 싣기';

  @override
  String get cardHeftDesc => '몸집 +40% — 무거워져서 장외로 잘 안 밀려요';

  @override
  String get cardBerserk => '광폭화';

  @override
  String get cardBerserkDesc => '공격력 +35% · 대신 방어력 -21%';

  @override
  String get cardIronhide => '철갑';

  @override
  String get cardIronhideDesc => '방어력 +40% · 대신 속도 -16%';

  @override
  String get cardLastStand => '배수진';

  @override
  String get cardLastStandDesc => '체력 50% 미만으로 들어가는 웨이브에서 공격력 +40%';

  @override
  String get eventBuffEvade => '회피';

  @override
  String get eventBuffCrit => '치명';

  @override
  String get eventBuffRecover => '회복';

  @override
  String get eventBuffSize => '몸집';

  @override
  String get eventBuffSpd => '속도';

  @override
  String get eventBuffLastStand => '배수진';

  @override
  String get eventQuit => '그만하기';

  @override
  String get eventQuitTitle => '여기서 그만할까요?';

  @override
  String eventQuitBody(int n, int hp, int injury) {
    return '지금까지 깬 $n웨이브로 기록을 확정해요.\n지금 체력 $hp% — 부상은 최대의 $injury%만 쉬어요.\n(체력이 많이 남을수록 덜 쉬어요)';
  }

  @override
  String get charTabFairy => '요정';

  @override
  String get fairyCompanion => '동행 요정';

  @override
  String get fairyNoCompanion => '동행 요정이 없어요 — 요정함에서 골라 주세요';

  @override
  String fairyBoxTitle(String n, String max) {
    return '요정함 $n/$max';
  }

  @override
  String fairyEggCount(String n) {
    return '알 $n개';
  }

  @override
  String get fairyEmptyBox =>
      '아직 요정이 없어요. 보스를 처음 잡거나 정예를 잡으면 요정 알이 나와요. 알은 둥지에서 깨어나요!';

  @override
  String get fairyNest => '요정 둥지';

  @override
  String get fairyNestEmpty => '둥지가 비었어요 — 알을 넣어 주세요';

  @override
  String get fairyNestNoEgg => '넣을 알이 없어요';

  @override
  String get fairyNestPut => '둥지에 넣기';

  @override
  String get fairyNestCollect => '꺼내기';

  @override
  String get fairyNestReady => '다 깼어요!';

  @override
  String fairyNestLeft(String t) {
    return '$t 남음';
  }

  @override
  String fairyNestKindHint(String n) {
    return '종류는 $n가지 중 무작위예요';
  }

  @override
  String get fairyStone => '속성석';

  @override
  String get fairyStoneNone => '속성석 없이';

  @override
  String fairyStoneHint(String p) {
    return '속성석을 넣으면 그 부가 능력치가 $p% 확률로 나와요';
  }

  @override
  String get fairyAccel => '가속기';

  @override
  String fairyAccelMinutes(String t) {
    return '$t 단축';
  }

  @override
  String get fairyUse => '쓰기';

  @override
  String get fairyBuy => '사기';

  @override
  String fairyOwned(String n) {
    return '보유 $n';
  }

  @override
  String get fairyDex => '요정 도감';

  @override
  String fairyDexGrades(String n, String max) {
    return '등급 $n/$max';
  }

  @override
  String fairyDexSubs(String n, String max) {
    return '부가 능력치 $n/$max';
  }

  @override
  String get fairyGacha => '요정 알 뽑기';

  @override
  String get fairyGachaOne => '1회';

  @override
  String get fairyGachaTen => '10회';

  @override
  String fairyGachaPity(String n) {
    return '$n회 안에 전설 확정';
  }

  @override
  String get fairyGachaOdds => '확률 공개';

  @override
  String get fairyGachaOddsNote =>
      '뽑기는 알의 등급만 정해요. 종류·부가 능력치·개체값은 알을 둥지에 넣을 때 정해져요. 신화는 먹이기로만 얻어요.';

  @override
  String fairyGachaGot(String n) {
    return '알 $n개를 얻었어요';
  }

  @override
  String get fairyDust => '요정 가루';

  @override
  String fairyLevel(String n) {
    return 'Lv.$n';
  }

  @override
  String get fairyLevelUp => '레벨업';

  @override
  String get fairyMaxLevel => '최고 레벨';

  @override
  String fairyQuality(String p) {
    return '품질 $p%';
  }

  @override
  String get fairyStatMain => '기본';

  @override
  String get fairyStatSub => '부가';

  @override
  String get fairySkill => '스킬';

  @override
  String fairyCooldown(String s) {
    return '쿨 $s초';
  }

  @override
  String get fairyGoCompanion => '동행하기';

  @override
  String get fairyIsCompanion => '동행 중';

  @override
  String get fairyMerge => '합성';

  @override
  String fairyMergeEpicNote(String n) {
    return '영웅 → 전설 합성은 $n마리가 필요해요.';
  }

  @override
  String fairyReroll(String left) {
    return '재굴림 · $left회 남음';
  }

  @override
  String get fairyRerollTitle => '요정 재굴림';

  @override
  String get fairyRerollStoneTitle => '속성석 넣기';

  @override
  String get fairyRerollStoneHint => '넣은 속성석의 부가 능력치가 나올 확률이 올라가요(1개 사용).';

  @override
  String get fairyRerollConfirm =>
      '기본·부가 능력치를\n새로 굴려요.\n부가 종류도 바뀔 수 있어요.\n\n개체값은 지금보다 내려가지 않고,\n결과가 마음에 들지 않으면\n지금 값을 지킬 수 있어요.\n\n하루 횟수가 정해져 있어요.';

  @override
  String get fairyRerollPick => '어느 쪽으로 할까요?';

  @override
  String get fairyRerollNow => '지금';

  @override
  String get fairyRerollNew => '새 결과';

  @override
  String get fairyRerollKeep => '지금 값 유지';

  @override
  String get fairyRerollTake => '새 값으로';

  @override
  String get fairyRerollCap => '오늘 재굴림을 모두 썼어요. 내일 다시 할 수 있어요.';

  @override
  String get fairyRerollNetwork => '서버에 연결되어야 할 수 있어요. 잠시 뒤 다시 시도해 주세요.';

  @override
  String fairyMergeHint(String n) {
    return '같은 종류·등급 $n마리 → 같은 종류 한 등급 위 1마리. 기본·부가 능력치는 새 등급에서 새로 정해져요. 재료가 모두 같은 부가면 그 부가가 이어져요.';
  }

  @override
  String fairyMergePick(String n, String max) {
    return '재료 $n/$max';
  }

  @override
  String get fairyMergeNoMat => '같은 종류·등급 요정이 모자라요';

  @override
  String get fairyAutoMerge => '자동 합성';

  @override
  String fairyAutoMergeConfirm(String used, String made) {
    return '$used마리를 합쳐 $made마리가 돼요. 동행 중·레벨 올린 요정은 빠지고, 품질이 낮은 요정부터 써요. 결과 능력치는 새로 정해져요.';
  }

  @override
  String get fairyAutoMergeNone => '자동으로 합칠 요정이 없어요';

  @override
  String get fairyRelease => '분해';

  @override
  String get fairyNestBtn => '둥지';

  @override
  String get fairyGachaBtn => '뽑기';

  @override
  String get fairyDexBtn => '도감';

  @override
  String get fairyMergeBtn => '합성';

  @override
  String get fairyReleaseBtn => '분해';

  @override
  String fairyReleaseConfirm(String n) {
    return '분해하면 요정 가루 $n개를 얻어요.\n되돌릴 수 없어요.';
  }

  @override
  String get fairyNew => '새 요정!';

  @override
  String get fairyErrJelly => '젤리가 모자라요';

  @override
  String get fairyErrDust => '요정 가루가 모자라요';

  @override
  String get fairyErrGeneric => '지금은 할 수 없어요';

  @override
  String get fairyGradeCommon => '일반';

  @override
  String get fairyGradeRare => '희귀';

  @override
  String get fairyGradeEpic => '영웅';

  @override
  String get fairyGradeLegendary => '전설';

  @override
  String get fairyGradeMythic => '신화';

  @override
  String get fairyStatAttack => '공격력';

  @override
  String get fairyStatHp => '체력';

  @override
  String get fairyStatDefense => '받는 피해 감소';

  @override
  String get fairyStatAttackSpeed => '공격속도';

  @override
  String get fairyStatCritDamage => '치명 피해';

  @override
  String get fairyStatBossDamage => '보스 피해';

  @override
  String get fairyStatPetShare => '곤충 피해';

  @override
  String fairySkillBurst(String s) {
    return '$s초 분량의 피해를 한 번에';
  }

  @override
  String fairySkillHeal(String p) {
    return '체력이 60% 아래면 최대 체력 $p% 회복';
  }

  @override
  String fairySkillGuard(String d, String p) {
    return '$d초 동안 받는 피해 −$p%';
  }

  @override
  String fairySkillHaste(String d, String p) {
    return '$d초 동안 공격속도 +$p%';
  }

  @override
  String fairySkillCrits(String s) {
    return '$s초 동안 모든 공격 치명';
  }

  @override
  String fairySkillBossBurst(String s) {
    return '보스에게 $s초 분량의 피해';
  }

  @override
  String fairySkillPet(String d, String p) {
    return '$d초 동안 곤충 피해 +$p%';
  }

  @override
  String fairySkillStand(String p) {
    return '쓰러질 때 한 번 버티고 체력 $p%로 일어남';
  }

  @override
  String fairyEggPop(String grade) {
    return '요정 알 · $grade';
  }

  @override
  String get guildTitle => '길드';

  @override
  String get guildIntro =>
      '길드에 들어가면 길드원과 함께 미션과 길드 보스에 도전하고, 출석·길드 상점·길드 버프를 누릴 수 있어요.';

  @override
  String get guildUnavailable => '길드 정보를 불러오지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get guildRetry => '다시 시도';

  @override
  String get guildSearchHint => '길드 이름 검색';

  @override
  String get guildEmptyList => '조건에 맞는 길드가 없어요. 직접 만들어 보세요!';

  @override
  String get guildCreate => '길드 만들기';

  @override
  String guildNameHint(int min, int max) {
    return '길드 이름 ($min~$max자)';
  }

  @override
  String get guildJoinModeOpen => '공개 — 누구나 바로 가입';

  @override
  String get guildJoinModeApproval => '승인제 — 길드장(허용하면 부길드장도)이 수락';

  @override
  String get guildJoinModeOpenShort => '공개';

  @override
  String get guildJoinModeApprovalShort => '승인제';

  @override
  String get guildJoin => '가입';

  @override
  String get guildRequest => '가입 신청';

  @override
  String get guildCancelRequest => '신청 취소';

  @override
  String get guildFull => '가득 참';

  @override
  String guildMembersCount(int n, int max) {
    return '길드원 $n/$max';
  }

  @override
  String guildAvgPower(String v) {
    return '평균 전투력 $v';
  }

  @override
  String guildCooldown(String time) {
    return '$time 뒤에 다른 길드에 들어갈 수 있어요';
  }

  @override
  String get guildTabMembers => '길드원';

  @override
  String get guildTabChat => '채팅';

  @override
  String guildTabRequests(int n) {
    return '신청 $n';
  }

  @override
  String get guildRoleLeader => '길드장';

  @override
  String get guildRoleDeputy => '부길드장';

  @override
  String get guildRoleMember => '길드원';

  @override
  String get guildLastSeenNow => '최근 접속';

  @override
  String guildLastSeenHours(int n) {
    return '$n시간 전';
  }

  @override
  String guildLastSeenDays(int n) {
    return '$n일 전';
  }

  @override
  String get guildNoticeEmpty => '길드 소개가 없어요';

  @override
  String get guildNoticeHint => '길드를 소개해 주세요';

  @override
  String get guildEditNotice => '소개 수정';

  @override
  String get guildChangeJoinMode => '가입 방식';

  @override
  String get guildSave => '저장';

  @override
  String get guildLeave => '길드 탈퇴';

  @override
  String guildLeaveConfirm(int hours) {
    return '길드를 나가면 $hours시간 동안 다른 길드에 들어갈 수 없어요. 나갈까요?';
  }

  @override
  String get guildLeaveLastConfirm => '마지막 길드원이라 나가면 길드가 사라져요. 나갈까요?';

  @override
  String get guildLeaderLeaveNote => '길드장은 부길드장(없으면 기여도가 높은 길드원)에게 넘어가요.';

  @override
  String get guildKick => '추방';

  @override
  String guildKickConfirm(String name) {
    return '$name 님을 길드에서 내보낼까요?';
  }

  @override
  String get guildMakeDeputy => '부길드장 임명';

  @override
  String get guildRemoveDeputy => '부길드장 해제';

  @override
  String get guildTransfer => '길드장 위임';

  @override
  String guildTransferConfirm(String name) {
    return '$name 님에게 길드장을 넘길까요?';
  }

  @override
  String get guildAccept => '수락';

  @override
  String get guildReject => '거절';

  @override
  String get guildNoRequests => '들어온 가입 신청이 없어요';

  @override
  String get guildCreated => '길드를 만들었어요!';

  @override
  String get guildJoined => '길드에 들어왔어요!';

  @override
  String get guildRequestSent => '가입 신청을 보냈어요';

  @override
  String get guildChatEmpty => '아직 길드 대화가 없어요. 먼저 인사해 보세요!';

  @override
  String get guildErrNameTaken => '이미 있는 이름이에요';

  @override
  String get guildErrNameInvalid => '쓸 수 없는 이름이에요 (길이·문자·금칙어 확인)';

  @override
  String get guildErrCooldown => '아직 다른 길드에 들어갈 수 없어요';

  @override
  String get guildErrFull => '길드 인원이 가득 찼어요';

  @override
  String get guildErrTooManyRequests => '넣어 둔 가입 신청이 너무 많아요. 하나를 취소해 주세요';

  @override
  String get guildErrRequestsFull => '이 길드는 신청이 밀려 있어요. 나중에 다시 신청해 주세요';

  @override
  String get guildErrDeputyFull => '부길드장 자리가 가득 찼어요';

  @override
  String get guildErrNoticeInvalid => '쓸 수 없는 소개예요';

  @override
  String get guildErrGeneric => '처리하지 못했어요. 잠시 후 다시 시도해 주세요';

  @override
  String guildCreateWithCost(int cost) {
    return '길드 만들기 · 젤리 $cost';
  }

  @override
  String guildCreateNeedJelly(int cost) {
    return '젤리 $cost개가 있어야 길드를 만들 수 있어요';
  }

  @override
  String get guildErrJelly => '젤리가 부족해요';

  @override
  String get guildTabMissions => '미션';

  @override
  String get guildMissionForest => '숲 탐사';

  @override
  String get guildMissionCave => '동굴 조사';

  @override
  String get guildMissionSwamp => '늪지 수색';

  @override
  String get guildMissionRuins => '유적 발굴';

  @override
  String get guildMissionCanyon => '협곡 정찰';

  @override
  String get guildMissionMeadow => '초원 채집';

  @override
  String get guildMissionErrNoStarts => '오늘 출발 횟수를 다 썼어요';

  @override
  String get guildMissionErrRunning => '이미 진행 중인 미션이 있어요';

  @override
  String get guildMissionErrClosed => '이미 끝난 미션이에요';

  @override
  String get guildMissionErrHelped => '이미 도운 미션이에요';

  @override
  String get guildMissionErrHelpersFull => '도울 자리가 다 찼어요';

  @override
  String get guildMissionErrOwn => '내 미션은 도울 수 없어요';

  @override
  String get guildMissionErrNothing => '받을 보상이 없어요';

  @override
  String get guildMissionHelped => '도왔어요! 전투력이 보태졌어요';

  @override
  String get guildMissionSoloHint => '혼자서도 충분해요 — 출발하면 바로 성공해요.';

  @override
  String get guildMissionClaimTitle => '미션 보상';

  @override
  String guildMissionCoins(int n) {
    return '길드 코인 +$n';
  }

  @override
  String guildMissionEgg(int n) {
    return '요정 알 $n개!';
  }

  @override
  String guildMissionStartsLeft(int n, int max) {
    return '출발 $n/$max';
  }

  @override
  String guildMissionHelpLeft(int n, int max) {
    return '도움 보상 $n/$max';
  }

  @override
  String guildMissionReset(String time) {
    return '$time 뒤 초기화';
  }

  @override
  String guildMissionClaimable(int n) {
    return '받을 보상 $n건';
  }

  @override
  String get guildMissionClaim => '보상 받기';

  @override
  String get guildMissionActive => '도움 요청';

  @override
  String get guildMissionNoActive => '지금 진행 중인 미션이 없어요';

  @override
  String get guildMissionBoard => '오늘의 게시판';

  @override
  String get guildMissionRecent => '오늘 결과';

  @override
  String get guildMissionMine => '내 미션';

  @override
  String guildMissionOwner(String name) {
    return '$name 님의 미션';
  }

  @override
  String get guildMissionHelp => '도와주기';

  @override
  String get guildMissionHelpedTag => '도움 완료';

  @override
  String guildMissionPowers(String mine, String need) {
    return '내 전투력 $mine / 요구 $need';
  }

  @override
  String guildMissionShort(String left) {
    return '$left 모자라요 — 길드원 도움이 필요해요';
  }

  @override
  String get guildMissionEnough => '혼자서 바로 깰 수 있어요';

  @override
  String guildMissionHelpHint(String left, int min, int max) {
    return '전투력이 $left 모자라요. $min분 동안 길드원 $max명까지 도와줄 수 있어요. $max명이 모이면 바로 끝나고, 아니면 시간이 다 됐을 때 결과가 나와요.';
  }

  @override
  String guildMissionProgress(String total, String need, int n, int max) {
    return '$total / $need · 도움 $n/$max명';
  }

  @override
  String get guildMissionAskHelp => '도움 요청하고 출발';

  @override
  String get guildGiveRank => '등급 부여';

  @override
  String get guildGiveRankHint => '기여도로 번 등급보다 높을 때만 보여요.';

  @override
  String get guildGiveRankNone => '부여하지 않음(기여도대로)';

  @override
  String guildGiveRankDone(String name, String rank) {
    return '$name 님에게 $rank 등급을 줬어요';
  }

  @override
  String guildGiveRankCleared(String name) {
    return '$name 님의 부여 등급을 거뒀어요';
  }

  @override
  String get guildPermRanks => '멤버 등급 부여';

  @override
  String guildHelpChip(int n) {
    return '길드 도움 $n건';
  }

  @override
  String get guildHelpTitle => '길드 도움 요청';

  @override
  String get guildHelpEmpty => '지금은 도울 요청이 없어요';

  @override
  String get guildHelpEnough => '내가 도우면 전투력이 다 차요';

  @override
  String guildHelpReady(int max) {
    return '전투력은 찼어요 — $max명이 모이거나 시간이 다 되면 끝나요';
  }

  @override
  String guildHelpShort(String left) {
    return '$left 모자라요 — 함께 도와주세요';
  }

  @override
  String get guildMissionErrSlotDone => '오늘 다녀온 미션이에요 — 같은 칸은 하루 한 번만 갈 수 있어요';

  @override
  String get guildMissionSlotDone => '다녀옴';

  @override
  String get guildMissionStart => '출발';

  @override
  String get guildMissionSuccess => '성공';

  @override
  String guildMissionPartial(int p) {
    return '달성 $p%';
  }

  @override
  String get guildMissionChatMine => '길드에 도움을 요청했어요';

  @override
  String guildMissionChatAsk(String name) {
    return '$name 님이 미션 도움을 요청했어요!';
  }

  @override
  String guildLevel(int n) {
    return '길드 Lv $n';
  }

  @override
  String guildCoins(int n) {
    return '코인 $n';
  }

  @override
  String get guildDonate => '출석';

  @override
  String get guildDonateDoneShort => '출석 완료';

  @override
  String get guildDonateOk => '출석했어요! 코인과 길드 경험치를 받았어요';

  @override
  String get guildDonateDone => '오늘은 이미 출석했어요';

  @override
  String get guildSkills => '스킬';

  @override
  String get guildShop => '상점';

  @override
  String get guildSkillAttack => '공격력';

  @override
  String get guildSkillHp => '체력';

  @override
  String get guildSkillGold => '골드 획득';

  @override
  String get guildSkillMaterial => '재료 발견';

  @override
  String get guildSkillXp => '경험치';

  @override
  String get guildSkillMission => '미션 보상';

  @override
  String guildSkillHeader(int n) {
    return '남은 스킬 포인트 $n';
  }

  @override
  String get guildSkillNote =>
      '길드원 모두에게 사냥 중 적용돼요(오프라인 골드 포함). 결투·대회에는 적용되지 않고, 길드를 나가면 사라져요. 길드 레벨 +1 = 포인트 1.';

  @override
  String guildSkillValue(String now, String max) {
    return '+$now% (최대 +$max%)';
  }

  @override
  String get guildSkillNoPoints => '남은 스킬 포인트가 없어요';

  @override
  String get guildSkillMax => '이미 최대 단계예요';

  @override
  String get guildSkillForbidden => '길드장만 할 수 있어요';

  @override
  String get guildSkillReset => '초기화';

  @override
  String get guildSkillResetBody => '길드 스킬을 모두 초기화하고 포인트를 돌려받을까요?';

  @override
  String get guildShopNote => '코인은 미션·도움·출석·길드 보스·선물에서 모여요.';

  @override
  String guildShopMaterials(String h) {
    return '재료 묶음 (사냥 $h시간치)';
  }

  @override
  String guildShopFossil(int n) {
    return '화석 $n개';
  }

  @override
  String guildShopFairyDust(int n) {
    return '요정 가루 $n';
  }

  @override
  String guildShopFairyEgg(int n) {
    return '요정 알 $n개';
  }

  @override
  String guildShopSkillShard(String grade, int n) {
    return '$grade 만능 조각 $n개';
  }

  @override
  String guildShopLimitDay(int n, int max) {
    return '오늘 $n/$max';
  }

  @override
  String guildShopLimitWeek(int n, int max) {
    return '이번 주 $n/$max';
  }

  @override
  String guildShopBought(String item) {
    return '구매했어요: $item';
  }

  @override
  String get guildShopSoldOut => '구매 한도에 닿았어요';

  @override
  String get guildShopSoldOutShort => '품절';

  @override
  String get guildShopNoCoins => '코인이 부족해요';

  @override
  String get guildTabBoss => '보스';

  @override
  String guildBossTitle(int n) {
    return '길드 보스 · $n단계';
  }

  @override
  String guildBossAttack(int n) {
    return '공격하기 (오늘 $n회 남음)';
  }

  @override
  String get guildBossNote =>
      '피해는 결투 방어팀 전투력으로 정해져요(요정·스킬·장비는 들어가지 않아요). 체력은 길드 전체가 공유하고 한 주 동안 이어져요.';

  @override
  String get guildBossNoTeam => '다 자란 곤충이 3마리 있어야 보스를 공격할 수 있어요.';

  @override
  String get guildBossNoAttacks => '오늘 공격을 다 썼어요';

  @override
  String guildBossHit(String d) {
    return '피해 $d';
  }

  @override
  String get guildBossKilled => '보스 처치! 다음 단계';

  @override
  String guildBossMine(String d) {
    return '이번 주 내 피해 $d';
  }

  @override
  String guildBossRank(int n) {
    return '이번 주 길드 순위 $n위';
  }

  @override
  String get guildBossRankNone => '아직 순위 밖이에요 — 공격하면 순위에 올라요';

  @override
  String guildBossTopRow(int s, int p) {
    return '$s단계 · $p%';
  }

  @override
  String guildBossLastWeek(int rank, int jelly) {
    return '지난주 $rank위 — 젤리 $jelly개';
  }

  @override
  String guildBossClaimed(int n) {
    return '젤리 $n개를 받았어요!';
  }

  @override
  String get guildTabWar => '길드전';

  @override
  String get guildWarBreed => '육성';

  @override
  String get guildWarForge => '제련';

  @override
  String get guildWarHunt => '사냥';

  @override
  String get guildWarDuel => '결투';

  @override
  String get guildWarTrain => '수련';

  @override
  String get guildWarBoss => '길드 보스';

  @override
  String get guildWarClash => '전투력 대결';

  @override
  String get guildWarBreedHint =>
      '짝짓기 수령·부화·합성으로 점수를 얻어요. 오래 걸리는 일일수록 점수가 크고, 젤리로 당겨도 똑같이 세요.';

  @override
  String guildWarForgeHint(int n) {
    return '장비를 제련하면 점수(풀잎 장비 $n개에 1점). 높은 등급일수록 조금 더 커요. 모아 둔 화석이 힘이 돼요.';
  }

  @override
  String get guildWarHuntHint => '정예와 사냥터 보스를 잡으면 점수.';

  @override
  String get guildWarDuelHint => '결투에서 이기면 점수. 연습 결투는 세지 않아요.';

  @override
  String guildWarDayLeft(String time) {
    return '오늘 점수 마감까지 $time';
  }

  @override
  String guildWarMissionToo(int win, int help) {
    return '길드 미션도 매일 점수 — 성공 $win, 도움 $help';
  }

  @override
  String get guildPermWar => '작전 카드·출전 순서·오늘의 작전';

  @override
  String get guildWarTrainHint =>
      '훈련 포인트 찍기·스킬 수련·돌파로 점수를 얻어요. 오래 걸리는 일일수록 점수가 크고, 젤리로 당겨도 똑같이 세요.';

  @override
  String get guildWarBossHint => '길드 보스를 공격하면 점수.';

  @override
  String get guildWarClashHint =>
      '오늘은 할 일이 없어요! 결투 방어팀끼리 1:1 대결이 자동으로 벌어지고, 이 탭을 열면 결과가 나와요.';

  @override
  String guildWarTier(String tier, int gr) {
    return '$tier 티어 · 등급점 $gr';
  }

  @override
  String get guildWarClosed => '길드전은 아직 열리지 않았어요.';

  @override
  String guildWarOpensOn(String date) {
    return '길드전은 $date 주부터 시작해요.';
  }

  @override
  String guildWarNeedMembers(int n) {
    return '이번 주 길드전에 나가려면 길드원이 $n명 이상이어야 해요.';
  }

  @override
  String guildWarVs(String name) {
    return 'vs $name';
  }

  @override
  String guildWarDayOf(int d, String theme) {
    return '$d일차 · $theme';
  }

  @override
  String guildWarVsWild(String name) {
    return 'vs $name · 야생 길드';
  }

  @override
  String guildWarWildBug(String bug) {
    return '야생 $bug';
  }

  @override
  String guildWarCoins(int n) {
    return '코인 $n';
  }

  @override
  String guildWarMembersToday(int n, int pct) {
    return '오늘 참여 $n명 · 길드 점수 +$pct% (한 명마다 +10%, 최대 +100%)';
  }

  @override
  String guildWarNeedDays(int need, int n) {
    return '6일 중 $need일 이상 점수를 내야 보상을 받아요. 지금까지 $n일 (이번 주가 시작된 뒤에 들어왔다면 다음 주부터)';
  }

  @override
  String get guildWarCards => '작전 카드';

  @override
  String get guildWarCardFocus => '집중';

  @override
  String get guildWarCardDisrupt => '방해';

  @override
  String get guildWarCardStakes => '승부수';

  @override
  String guildWarCardFocusDesc(int pct) {
    return '그날 우리 길드 점수가 $pct% 늘어요.';
  }

  @override
  String get guildWarCardDisruptDesc =>
      '그날 상대가 건 카드를 없애요. 상대가 카드를 걸지 않았다면 아무 일도 없어요.';

  @override
  String guildWarCardStakesDesc(int n) {
    return '그날 승점이 $n점 늘어요. 어느 쪽이든 그날 이긴 길드가 가져가요.';
  }

  @override
  String get guildWarCardRule =>
      '길드장·부길드장이 2~6일차 중 하루를 골라, 그날이 시작되기 전까지 걸어요. 하루에 한 장, 종류마다 일주일에 한 번이에요. 상대에게는 그날이 시작될 때 보여요.';

  @override
  String guildWarCardOn(int d) {
    return '$d일차에 사용';
  }

  @override
  String get guildWarCardFree => '아직 안 걸었어요';

  @override
  String guildWarCardReplaces(String card) {
    return '$card 카드가 빠져요';
  }

  @override
  String get guildWarCardClear => '이 카드 빼기';

  @override
  String get guildWarPlanSaved => '작전을 저장했어요';

  @override
  String get guildWarPlanLate => '이미 시작된 날은 바꿀 수 없어요';

  @override
  String get guildWarLineup => '7일차 출전 순서';

  @override
  String get guildWarLineupHint =>
      '줄을 끌어 순서를 바꿔요. 같은 번호끼리 1:1로 싸우고, 상대 순서는 결과가 나온 뒤에 보여요. 이번 주가 시작된 뒤에 들어온 길드원은 나가지 않아요.';

  @override
  String get guildWarLineupReset => '전투력 순으로';

  @override
  String guildWarDayPoints(int n) {
    return '승점 $n';
  }

  @override
  String get guildWarNote => '오늘의 작전';

  @override
  String get guildWarNoteHint => '길드원에게 오늘 할 일을 알려 주세요. 상대 길드에게는 보이지 않아요.';

  @override
  String get guildWarNoteWrite => '쓰기';

  @override
  String get guildWarNoteEdit => '고치기';

  @override
  String guildWarNoteDay(int d) {
    return '$d일차에 씀';
  }

  @override
  String guildWarMyToday(int n) {
    return '오늘 내 점수 $n';
  }

  @override
  String get guildWarWin => '승리';

  @override
  String get guildWarLose => '패배';

  @override
  String get guildWarDraw => '무승부';

  @override
  String guildWarPoints(int a, int b) {
    return '승점 $a : $b';
  }

  @override
  String guildWarClashResult(int a, int b) {
    return '7일차 대결 $a : $b';
  }

  @override
  String guildWarReward(String result, String items) {
    return '$result 보상 — $items';
  }

  @override
  String guildWarClaimed(String items) {
    return '$items 받았어요!';
  }

  @override
  String duelPickDeployed(int n) {
    return '출전 중 · $n번';
  }

  @override
  String get fairyDexHelp =>
      '요정 도감은 지금까지 얻어 본 요정을 기록하는 곳이에요. 요정 8종마다 두 가지를 모아요.\n• 등급 점 — 그 요정을 그 등급으로 처음 얻으면 그 색의 점이 켜져요.\n• 속성석 — 그 요정을 그 부가 능력치로 처음 얻으면 그 속성석이 밝아져요.\n알을 둥지에서 부화시키거나 먹이기로 등급이 오를 때 기록되고, 요정을 분해해도 기록은 남아요. 칸을 모을수록 아래 보상(요정 가루·가속기·화석)을 받아요. 능력치를 올려 주지는 않아요.';

  @override
  String get fairyDexLegendGrades => '등급 점 (켜짐 = 그 등급으로 얻어 봄)';

  @override
  String get fairyDexLegendSubs => '속성석 (밝음 = 그 부가 능력치로 얻어 봄)';

  @override
  String fairyDexRewards(int n, int max) {
    return '도감 보상 · $n/$max칸 모음';
  }

  @override
  String get fairyDexClaimed => '도감 보상을 받았어요!';

  @override
  String get fairyNestPickEgg => '넣을 알을 먼저 골라 주세요';

  @override
  String get guideTitle => '공략집';

  @override
  String get guideIntro => '같은 종이라도 곤충마다 능력이 달라요. 궁금한 항목을 눌러 용어의 뜻을 확인하세요.';

  @override
  String get guideElementTitle => '오행 상성 (목·화·토·금·수)';

  @override
  String guideElementBody(String mult) {
    return '곤충마다 오행 속성이 하나 있어요. 결투에서 상극 관계인 상대와 부딪히면 피해가 $mult배가 돼요. 빨간 화살표가 이기는 방향이에요. 경기장에도 오행이 있어서, 경기장과 같은 오행 곤충은 체력·공격·방어가 오르고 경기장이 이기는 오행 곤충은 내려가요(결투는 판마다, 대회는 웨이브마다 바뀌어요).';
  }

  @override
  String guideElementLine(String a, String b) {
    return '$a 속성은 $b에 강해요';
  }

  @override
  String get guideSpecialtyTitle => '주특기 (싸우는 방식)';

  @override
  String get guideSpecialtyBody => '종마다 정해진 주특기가 결투에서 싸우는 방식을 정해요.';

  @override
  String get guideSpecialtyStrike => '돌진해서 들이받고 상대를 뒤집어요.';

  @override
  String get guideSpecialtyGrip => '물고 늘어져 상대를 밀어내요.';

  @override
  String get guideSpecialtyToss => '상대를 들어 올려 내던져요.';

  @override
  String get guideTemperamentTitle => '기질 (싸움 성향)';

  @override
  String get guideTemperamentBody =>
      '기질은 결투에서 곤충이 움직이는 성향이고, 훈련소에서 어떤 칸에 포인트를 더 많이 찍을 수 있는지(칸 상한)도 정해요.';

  @override
  String get guideTempAggressive => '돌진이 잦은 공격형이에요.';

  @override
  String get guideTempCautious => '가장자리를 피하고 상대의 돌진을 옆으로 흘려요.';

  @override
  String get guideTempCunning => '옆으로 돌아 들어가 약점을 노려요.';

  @override
  String get guideTempSteadfast => '잘 밀리지 않는 버팀형이에요.';

  @override
  String get guideTempFickle => '여러 전법을 섞어 써요.';

  @override
  String guideTrainCapMods(String mods) {
    return '훈련 칸 상한: $mods';
  }

  @override
  String get guideSizeTitle => '크기 (무게)';

  @override
  String guideSizeBody(String min, String max) {
    return '크기는 종마다 정해진 범위 안에서 정해져요. 클수록 펫 능력치가 ×$min~×$max로 높아지고, 결투에서는 무거워져 잘 밀리지 않고 장외로 덜 떨어져요(결투 능력치는 크기와 상관없어요).';
  }

  @override
  String get guidePotentialTitle => '포텐셜 (1~5성)';

  @override
  String guidePotentialBody(int perStar, int fodder) {
    return '별이 높을수록 훈련 포인트가 많아져요(별 1개당 $perStar점). 같은 종 $fodder마리를 합성하면 별이 하나 올라요.';
  }

  @override
  String get guideTraitTitle => '혈통 특성 (짝짓기 전용)';

  @override
  String get guideTraitBody =>
      '짝짓기로 태어난 곤충만 가질 수 있어요. 야생 곤충에게는 없어요. 펫으로 장착했을 때와 결투 모두에 효과가 있어요.';

  @override
  String guideTraitEffect(String atk, String hp) {
    return '공격 +$atk · 체력 +$hp';
  }

  @override
  String get guideBreedTitle => '짝짓기와 유전';

  @override
  String guideBreedBody(String el, String tm, String tr) {
    return '같은 종 수컷·암컷 성충을 짝지으면 알을 얻어요. 자식은 부모의 오행($el)과 기질($tm)을 높은 확률로, 부모의 특성($tr)을 물려받아요. 부모의 오행·기질·특성이 같으면 자식도 반드시 같아서, 원하는 계통을 대대로 이어 갈 수 있어요.';
  }

  @override
  String get guideVariantTitle => '이색 개체';

  @override
  String guideVariantBody(
    String wild,
    String breed,
    String parent,
    String gacha,
    String pet,
    String duel,
  ) {
    return '아주 드물게 색이 다른 곤충(무지개·알비노)이 나와요. 확률은 야생 $wild · 짝짓기 $breed · 부모가 이색이면 $parent · 알 뽑기 $gacha예요. 펫으로 장착하면 능력치 +$pet, 결투에서는 +$duel이에요.';
  }

  @override
  String get guideLifeTitle => '성장 단계';

  @override
  String get guideLifeBody =>
      '알 → 유충 → 번데기 → 성충 순서로 자라요. 알은 부화기에 자동으로 들어가 유충이 되고, 유충부터는 시간이 지나면 저절로 성충이 돼요. 수련·짝짓기·결투는 성충만 할 수 있어요. 사마귀·메뚜기류·물장군은 번데기 없이 탈피로 자라요(알 → 약충 → 탈피 중 → 성충).';

  @override
  String get guideDuelTitle => '결투';

  @override
  String guideDuelBody(int sec, String weak) {
    return '한 판은 원형 경기장에서 벌이는 $sec초 1:1 몸싸움이에요. 장외·뒤집기·기절로 이기고, 시간이 끝나면 남은 체력 %로 판정해요. 한 경기는 3마리가 이긴 곤충이 계속 나가는 승자 연속전이에요. 옆·뒤를 들이받으면 피해 ×$weak, 치명타와 회피도 있어요.';
  }

  @override
  String get guideTrainTitle => '훈련소';

  @override
  String guideTrainBody(String perStar, String levels, String bt) {
    return '곤충마다 훈련 포인트가 생겨요 — 포텐셜 별 1개당 $perStar점 · 수련 $levels레벨마다 1점 · 돌파 단계마다 $bt점. 포인트를 아래 칸에 골라 찍어요. 칸마다 상한이 있고 상한을 다 합치면 포인트보다 훨씬 많아서 전부 찍을 수는 없어요 — 무엇을 찍을지가 곧 전략이에요. 칸 상한은 기질·주특기·혈통 특성에 따라 곤충마다 달라요.';
  }

  @override
  String bugInfoSizeDetail(String mm, String min, String max, String mult) {
    return '${mm}mm (범위 $min~$max) · 능력치 ×$mult';
  }

  @override
  String get eventHudShort => '왕충\n선발대회';

  @override
  String fairyStoneName(String stat) {
    return '$stat 속성석';
  }

  @override
  String fairyStoneEffect(String stat, String p) {
    return '부화한 요정의 부가 능력치가 $p% 확률로 \'$stat\'(으)로 나와요';
  }

  @override
  String fairyRerollStoneEffect(String stat, String p) {
    return '다시 굴린 부가 능력치가 $p% 확률로 \'$stat\'(으)로 나와요';
  }

  @override
  String get fairyStoneBuyTitle => '속성석 구입';

  @override
  String get fairyStoneBuyAction => '구입';

  @override
  String get fairyEquippedTag => '착용 중';

  @override
  String get fairyMergeEquipped => '동행 중인 요정은 합성할 수 없어요';

  @override
  String get fairyAutoMergeDone => '합성 결과';

  @override
  String get exchangeToDust => '요정 가루로';

  @override
  String get exchangeHintDust => '젤리를 요정 가루로 바꿔요 (젤리 1 = 가루 1)';

  @override
  String exchangeGetDust(String amount) {
    return '요정 가루 $amount 받기';
  }

  @override
  String fairyStatRange(String grade, String lo, String hi) {
    return '($grade 범위 $lo~$hi)';
  }

  @override
  String get fairyStopCompanion => '동행 해제';

  @override
  String get fairyHelpTitle => '도움말';

  @override
  String get fairyHelpGradeHead => '등급별 기본 능력치 범위 (Lv.1)';

  @override
  String fairyHelpGradeLine(String grade, String lo, String hi, String max) {
    return '$grade: $lo ~ $hi · 최대 Lv.$max';
  }

  @override
  String fairyHelpLevel(String p) {
    return '레벨이 1 오를 때마다 능력치가 Lv.1 값의 $p씩 늘어나요.';
  }

  @override
  String get fairyHelpSubHead => '부가 능력치 (요정마다 하나)';

  @override
  String fairyHelpSub(String p) {
    return '부화할 때 아래 중 하나가 붙어요. 크기는 기본 범위의 $p × 능력치별 비중이에요. 속성석을 넣으면 원하는 부가가 나올 확률이 올라가요.';
  }

  @override
  String fairyHelpSubLine(String stat, String grade, String lo, String hi) {
    return '$stat: $grade $lo ~ $hi';
  }

  @override
  String get fairyHelpMergeHead => '합성';

  @override
  String fairyHelpMerge(String n) {
    return '같은 종류·등급 $n마리 → 한 등급 위 1마리. 기본·부가 능력치는 새로 정해져서, 합성할 때마다 더 좋은 요정을 노릴 수 있어요.';
  }

  @override
  String fairyGachaOverflowWarn(String free, String lost) {
    return '요정함 빈칸이 $free칸이라, 알 $lost개는 요정 가루로 바뀌어요.';
  }

  @override
  String fairyOverflowToast(String n, String dust) {
    return '요정함이 가득 차 알 $n개가 요정 가루 $dust개로 바뀌었어요';
  }

  @override
  String fairyOverflowPop(String dust) {
    return '요정함 가득 · 요정 가루 +$dust';
  }

  @override
  String fairyMergeInvestedConfirm(String n, String dust) {
    return '레벨을 올린 요정 $n마리가 재료로 들어가요. 쓴 가루 중 $dust개를 돌려받아요. 합성할까요?';
  }

  @override
  String fairyMergeRefund(String dust) {
    return '요정 가루 $dust개를 돌려받았어요';
  }

  @override
  String get fairyReleaseHint => '분해할 요정·알을 고르세요. 요정 가루로 바뀌어요.\n(되돌릴 수 없어요)';

  @override
  String fairyReleasePicked(String n) {
    return '$n개 선택';
  }

  @override
  String fairyReleaseAllOf(String grade, String n) {
    return '$grade 모두 ($n)';
  }

  @override
  String get fairyReleaseEquipped => '동행·도우미·심부름 중인 요정은 분해할 수 없어요';

  @override
  String fairyReleaseBulkConfirm(String n, String dust) {
    return '$n개를 분해해 요정 가루 $dust개를 받아요.\n되돌릴 수 없어요.';
  }

  @override
  String fairyReleaseValuableNote(String n) {
    return '레벨을 올렸거나 전설 이상인 요정 $n마리가 들어 있어요.';
  }

  @override
  String fairyReleaseDone(String dust) {
    return '요정 가루 +$dust';
  }

  @override
  String get fairyAutoReleaseTitle => '알 자동 분해';

  @override
  String get fairyAutoReleaseOff => '끄기';

  @override
  String fairyAutoReleaseUpTo(String grade) {
    return '$grade 이하';
  }

  @override
  String get fairyAutoReleaseHelp =>
      '새로 얻는 알 중 고른 등급 이하는 요정함에 넣지 않고 바로 요정 가루로 바꿔요. 길드 상점에서 산 알은 그대로 들어와요.';

  @override
  String fairyAutoReleasePop(String dust) {
    return '알 자동 분해 · 요정 가루 +$dust';
  }

  @override
  String fairyAutoReleaseToast(String n, String dust) {
    return '알 $n개를 자동 분해해 요정 가루 $dust개를 받았어요';
  }

  @override
  String exchangeDustLeft(String n) {
    return '오늘 $n 남음';
  }

  @override
  String get exchangeDustCapReached => '오늘 교환 한도에 닿았어요';

  @override
  String get bugLock => '잠금';

  @override
  String get bugLocked => '잠김';

  @override
  String get bugUnlock => '잠금 해제';

  @override
  String get bugLockedToast => '잠갔어요 — 합성·분해 재료로 쓰지 않아요';

  @override
  String get bugUnlockedToast => '잠금을 풀었어요';

  @override
  String get disassembleLocked => '잠긴 곤충은 분해할 수 없어요. 잠금을 먼저 풀어 주세요.';

  @override
  String trainingSumShort(int n) {
    return '훈련 Lv.$n';
  }

  @override
  String get reviewAskTitle => '곤충 키우기, 재미있게 하고 계신가요?';

  @override
  String get reviewAskBody =>
      '잠깐 시간 내서 스토어에 리뷰를 남겨 주시면 혼자 만드는 게임에 큰 힘이 돼요.\n플레이해 주셔서 감사해요!';

  @override
  String get reviewAskLater => '나중에';

  @override
  String get trainingNoneShort => '미훈련';

  @override
  String get guildComingSoonTitle => '준비 중이에요';

  @override
  String get guildComingSoonBody => '길드 미션 · 길드 보스 · 길드 상점 · 주간 길드전을 준비하고 있어요.';

  @override
  String get notifChannelName => '보상 알림';

  @override
  String get notifChannelDesc => '점심·저녁 보상, 오프라인 보상 가득참 알림';

  @override
  String get eggOddsTitle => '곤충 알 뽑기 확률';

  @override
  String get eggOddsGradeHead => '등급 (같은 등급 안의 종은 모두 같은 확률)';

  @override
  String get eggOddsPotentialHead => '포텐셜';

  @override
  String eggOddsVariant(String p) {
    return '이색(무지개·알비노): $p%';
  }

  @override
  String eggOddsPity(String n, String grade) {
    return '$n회째에는 등급 $grade 이상 확정';
  }

  @override
  String get eggOddsNote =>
      '확률은 한 번 뽑을 때 기준이에요. 천장 횟수는 그 등급이 나올 때만 처음부터 다시 세요.';

  @override
  String eggOddsGradeLine(String grade, String p, String each) {
    return '$grade $p% · 종마다 $each%';
  }

  @override
  String get variantRainbow => '무지개';

  @override
  String get variantAlbino => '알비노';

  @override
  String get jellyShortTitle => '젤리가 부족해요';

  @override
  String get jellyShortBody => '상점에서 젤리를 구매하면 바로 이어서 할 수 있어요.';

  @override
  String get jellyShortGoShop => '상점 가기';

  @override
  String pvpRefillLimit(int n) {
    return '젤리 충전은 하루 $n번까지예요';
  }

  @override
  String get pvpTicketRefillTitle => '티켓 충전';

  @override
  String pvpTicketRefillBody(int n, int left) {
    return '젤리로 티켓 $n장을 받아요. (오늘 $left번 남음)';
  }

  @override
  String get starterOfferTitle => '스타터 패키지';

  @override
  String get starterOfferBody => '계정당 한 번만 살 수 있는, 상점에서 가장 알찬 구성이에요!';

  @override
  String get starterOfferGo => '보러 가기';

  @override
  String mailGrantTitle(String name) {
    return '[운영자 지급] $name';
  }

  @override
  String get mailGrantBody => '운영자가 보낸 보상입니다. 받기를 눌러 수령하세요.';

  @override
  String get mailReplyTitle => '[운영자 답변]';

  @override
  String get jellyActExpand => '확장';

  @override
  String get jellyActCharge => '충전';

  @override
  String get jellyActExchange => '교환';

  @override
  String get jellyActReroll => '재굴림';

  @override
  String eventJellyTicketConfirm(int jelly, int n, int used, int max) {
    return '젤리 $jelly개로 참가권 $n장을 충전할까요?\n(오늘 $used/$max회 사용)';
  }

  @override
  String get storageExpandTitle => '채집함 확장';

  @override
  String storageExpandConfirm(int jelly, int n) {
    return '젤리 $jelly개로 채집함을 $n칸 늘릴까요?';
  }

  @override
  String get fairyBoxExpandTitle => '요정함 확장';

  @override
  String fairyBoxExpandConfirm(int jelly, int n) {
    return '젤리 $jelly개로 요정함을 $n칸 늘릴까요?';
  }

  @override
  String get fairyBoxExpanded => '요정함이 늘었어요!';

  @override
  String fairyBoxExpandSlots(int n) {
    return '+$n칸';
  }

  @override
  String get breedingExpandTitle => '짝짓기 칸 확장';

  @override
  String get incubatorExpandTitle => '부화기 확장';

  @override
  String slotExpandConfirm(int jelly) {
    return '젤리 $jelly개로 칸을 1개 늘릴까요?';
  }

  @override
  String get breedingInstantTitle => '짝짓기 즉시 완료';

  @override
  String breedingInstantConfirm(int jelly) {
    return '젤리 $jelly개로 지금 바로 알을 받을까요?';
  }

  @override
  String incubatorInstantConfirm(int jelly) {
    return '젤리 $jelly개로 지금 바로 부화시킬까요?';
  }

  @override
  String get breakthroughInstantTitle => '돌파 즉시 완료';

  @override
  String breakthroughInstantConfirm(int jelly) {
    return '젤리 $jelly개로 돌파를 지금 끝낼까요?';
  }

  @override
  String get evolveAccelTitle => '진화 촉진';

  @override
  String evolveAccelConfirm(int jelly, String next) {
    return '젤리 $jelly개로 지금 바로 다음 단계($next)로 진화시킬까요?';
  }

  @override
  String get forgeExpandTitle => '모루 칸 확장';

  @override
  String forgeExpandConfirm(int jelly, int n) {
    return '젤리 $jelly개로 모루를 $n칸 늘릴까요?';
  }

  @override
  String forgeRerollConfirm(int jelly, String option) {
    return '젤리 $jelly개로 \'$option\' 옵션을 다시 굴릴까요?\n등급·부위는 그대로예요.';
  }

  @override
  String get forgeUpRushTitle => '공방 등급업 즉시 완료';

  @override
  String forgeUpRushConfirm(int jelly, String grade) {
    return '젤리 $jelly개로 $grade 등급업을 지금 끝낼까요?';
  }

  @override
  String exchangeConfirmGold(int jelly, String amount) {
    return '젤리 $jelly개 → 골드 $amount\n교환할까요?';
  }

  @override
  String exchangeConfirmMaterial(int jelly, String amount) {
    return '젤리 $jelly개로 재료 3종을 각 $amount씩 받을까요?';
  }

  @override
  String exchangeConfirmDust(int jelly, String amount) {
    return '젤리 $jelly개 → 요정 가루 $amount\n교환할까요?';
  }

  @override
  String zoneFellBack(String tier, String zone) {
    return '버티지 못하고 $tier · $zone까지 물러났어요. 보스를 다시 잡으면 올라가요';
  }

  @override
  String abyssFellBack(int floor) {
    return '버티지 못하고 심연 $floor층으로 물러났어요. 층 보스를 잡으면 다시 올라가요';
  }

  @override
  String get abyssFellOut => '버티지 못하고 심연에서 밀려났어요. 극한 최종 보스를 다시 잡으면 들어갈 수 있어요';

  @override
  String get zoneReclaim => '다시 잡아야 해요';

  @override
  String get guildNameFallback => '길드';

  @override
  String get guildErrAlreadyInGuild => '이미 길드에 들어가 있어요';

  @override
  String get guildErrNotFound => '길드를 찾을 수 없어요. 사라졌을 수 있어요';

  @override
  String get guildErrNotInGuild => '길드에 들어가 있지 않아요';

  @override
  String get guildErrRequestNotFound => '이미 처리된 가입 신청이에요';

  @override
  String get guildErrForbidden => '그 일을 할 권한이 없어요';

  @override
  String get guildErrStoreUnavailable => '길드 기능을 잠시 쓸 수 없어요. 잠시 후 다시 시도해 주세요';

  @override
  String get guildEmblemPick => '길드 문장';

  @override
  String get guildEmblemChange => '문장 바꾸기';

  @override
  String get guildEmblemChanged => '길드 문장을 바꿨어요';

  @override
  String get guildErrEmblemInvalid => '고를 수 없는 문장이에요';

  @override
  String get guildLeaveCoinsNote =>
      '길드 코인은 보관했다가 다음 길드에 들어가면 돌려드려요. 기여도와 출석 표는 처음부터 다시 시작해요.';

  @override
  String get guildKickCoinsNote =>
      '내보낸 길드원의 기여도는 사라지고 되돌릴 수 없어요. 길드 코인은 그 길드원에게 남아요.';

  @override
  String get guildReport => '길드 신고';

  @override
  String get guildReportBody => '이 길드의 이름이나 소개가 부적절하면 운영자에게 알려 주세요. 확인 후 조치해요.';

  @override
  String get guildReported => '신고했어요. 운영자가 확인할게요';

  @override
  String get guildDeputyCanAccept => '부길드장 가입 수락 허용';

  @override
  String get guildSwitchOn => '켜짐';

  @override
  String get guildSwitchOff => '꺼짐';

  @override
  String get guildRankRookie => '새내기';

  @override
  String get guildRankWorker => '일꾼';

  @override
  String get guildRankElite => '정예';

  @override
  String get guildRankElder => '원로';

  @override
  String guildMyRank(String rank, String points) {
    return '내 등급 $rank · 기여도 $points';
  }

  @override
  String guildRankNext(String rank, String left) {
    return '$rank까지 $left 남음';
  }

  @override
  String get guildRankMax => '최고 등급이에요';

  @override
  String get guildPermsTitle => '직책별 권한';

  @override
  String get guildPermAccept => '가입 신청 수락·거절';

  @override
  String get guildPermKick => '추방';

  @override
  String get guildPermSettings => '소개·가입 방식';

  @override
  String get guildPermSkills => '길드 스킬 찍기·초기화';

  @override
  String get guildPermRoles => '직책 임명·위임';

  @override
  String guildPermDeputyNote(String state) {
    return '부길드장의 가입 수락은 길드장이 허용했을 때만 할 수 있어요(지금: $state).';
  }

  @override
  String get guildPermRanksNote =>
      '멤버 등급은 이 길드에서 번 코인(기여도)으로 자동으로 오르고, 길드장·부길드장이 더 높은 등급을 줄 수도 있어요. 표시만 하고 혜택·권한은 없어요. 길드를 나가면 기여도와 함께 사라져요.';

  @override
  String get guildRecruitingTitle => '모집 중인 길드';

  @override
  String get guildSearchResultTitle => '검색 결과';

  @override
  String get guildRecruitingEmpty => '모집 중인 길드가 없어요 — 직접 만들어 보세요!';

  @override
  String get guildAttendTitle => '출석 표';

  @override
  String guildAttendNote(int cycle) {
    return '출석한 날마다 한 칸씩 채워요(빠진 날이 있어도 이어서). $cycle칸을 다 채우면 1일차부터 다시 — 길드를 옮기면 처음부터예요.';
  }

  @override
  String guildAttendDay(int day) {
    return '$day일차';
  }

  @override
  String guildAttendProgress(int n, int cycle) {
    return '$n / $cycle칸';
  }

  @override
  String guildAttendDaily(int coins, int exp) {
    return '매일: 코인 $coins · 길드 경험치 $exp';
  }

  @override
  String get guildAttendBigNote => '7일차마다 큰 보상(코인 · 화석 · 요정 가루)';

  @override
  String get guildAttendButton => '오늘 출석하기';

  @override
  String get guildAttendDoneToday => '오늘은 출석했어요 — 내일 또 만나요';

  @override
  String guildAttendGot(int day) {
    return '$day일차 출석!';
  }

  @override
  String guildMemberContribution(String n) {
    return '기여도 $n';
  }

  @override
  String guildMemberLevel(int lv) {
    return '캐릭터 Lv $lv';
  }

  @override
  String get guildMemberPets => '장착 곤충';

  @override
  String get guildMemberTeam => '결투 방어팀';

  @override
  String get guildMemberEquip => '장비';

  @override
  String get guildMemberFairy => '동행 요정';

  @override
  String get guildMemberSkills => '장착 스킬';

  @override
  String get guildMemberNone => '없음';

  @override
  String get guildMemberNoSave => '이 길드원의 자세한 정보를 불러올 수 없어요';

  @override
  String get guildMemberFailed => '길드원 정보를 불러오지 못했어요';

  @override
  String get guildMissionOwnerTag => '출발자';

  @override
  String get guildMissionTeamTitle => '함께하는 길드원';

  @override
  String get guildMissionRewardSuccess => '성공 보상';

  @override
  String guildMissionExpShort(int n) {
    return '길드 경험치 $n';
  }

  @override
  String guildMissionEggChance(String pct) {
    return '요정 알 $pct%';
  }

  @override
  String guildMissionFailRule(int pct) {
    return '실패하면 보상 × 달성률 × $pct%만 받아요';
  }

  @override
  String guildMissionHelperRule(int pct, int coins) {
    return '도와준 길드원: 자기 사냥터 기준 재료·화석 $pct% + 코인 $coins';
  }

  @override
  String get chatTabAll => '전체';

  @override
  String get chatTabGuild => '길드';

  @override
  String get trainSlotHp => '체력';

  @override
  String get trainSlotPush => '밀어내기 힘';

  @override
  String get trainSlotMass => '체급';

  @override
  String get trainSlotTech => '주특기 기술';

  @override
  String get trainSlotGrit => '근성';

  @override
  String get trainSlotCommand => '지휘';

  @override
  String trainCommandEffect(String stat, String per, String total) {
    return '1점 팀 전체 $stat $per · 이 곤충 오라 $total';
  }

  @override
  String get trainCommandNoRole => '역할이 없는 종이라 오라가 없어요';

  @override
  String get duelRoleAttack => '공격형';

  @override
  String get duelRoleDefense => '방어형';

  @override
  String get duelRoleHp => '체력형';

  @override
  String duelRoleChip(String role, String pct) {
    return '$role $pct';
  }

  @override
  String duelTeamAura(String list) {
    return '팀 오라: $list';
  }

  @override
  String get duelCommanderBadge => '지휘관';

  @override
  String get duelTeamAuraHelpCommander =>
      '지휘를 찍은 곤충은 각자 자기 역할의 오라를 키워요(세 마리 모두). 깃발은 지휘를 가장 많이 찍은 곤충이에요.';

  @override
  String get duelTeamAuraTitle => '팀 오라';

  @override
  String get duelTeamAuraNone => '팀 오라: 없음';

  @override
  String get duelTeamAuraHelp => '출전한 곤충마다 팀 전체 능력치를 올려 줘요.';

  @override
  String duelTeamAuraHelpCap(String cap) {
    return '능력치마다 최대 +$cap\n훈련소 \'지휘\' 칸을 찍으면 더 커져요.';
  }

  @override
  String duelTeamAuraHelpRole(String stat) {
    return '팀 $stat ↑';
  }

  @override
  String get trainWeight => '무게';

  @override
  String trainPtShort(String n) {
    return '훈련 $n점';
  }

  @override
  String trainPtUsed(String used, String budget) {
    return '포인트 $used / $budget';
  }

  @override
  String trainPtBonus(String n) {
    return '보너스 +$n';
  }

  @override
  String trainPtLeft(String n) {
    return '남은 포인트 $n';
  }

  @override
  String trainPtFree(String n) {
    return '재료를 이미 낸 포인트 $n개 — 누르면 바로 무료로 찍혀요';
  }

  @override
  String get trainPtNext => '다음 1점';

  @override
  String get trainPtHowTitle => '포인트가 늘어나는 조건';

  @override
  String trainPtHowLevel(String lv, String k) {
    return '수련 Lv.$lv 달성 → +1 ($k레벨마다)';
  }

  @override
  String trainPtHowLevelCap(String lv) {
    return '수련 Lv.$lv 달성 → +1 (지금 레벨 상한 — 돌파가 먼저)';
  }

  @override
  String trainPtHowBreak(String n, String pts) {
    return '돌파 $n단 → +$pts';
  }

  @override
  String trainPtHowPotential(String pts) {
    return '포텐셜 1성 오를 때 → +$pts (합성·짝짓기)';
  }

  @override
  String igTrainPtHowGrade(String pts) {
    return '등급이 한 단계 오를 때 → +$pts (등급 올리기)';
  }

  @override
  String get trainPtNoPoints => '남은 포인트가 없어요 — 수련·돌파·포텐셜로 늘어나요';

  @override
  String get trainPtMaxed => '이 칸은 최대예요';

  @override
  String get trainPtRespecBusy => '다시 찍기 대기 중엔 찍을 수 없어요';

  @override
  String trainPtJobNow(String slot, String n) {
    return '$slot +$n 찍는 중';
  }

  @override
  String trainPtEffect(String per, String now) {
    return '1점 $per · 지금 $now';
  }

  @override
  String trainPtPer(String per) {
    return '$per/점';
  }

  @override
  String trainMassPer(String w, String s) {
    return '무게 $w · 속도 $s';
  }

  @override
  String trainPushPer(String p) {
    return '미는 힘 $p';
  }

  @override
  String get trainPresetTitle => '추천 배분';

  @override
  String get trainPresetBalanced => '균형';

  @override
  String get trainPresetTank => '체력방어';

  @override
  String get trainPresetHeavy => '체급형';

  @override
  String get trainPresetHint => '측정에서 강했던 배분이에요 · ★ 이 곤충 주특기에 추천';

  @override
  String trainPresetNext(String slot) {
    return '다음 추천 칸: $slot';
  }

  @override
  String trainPresetFill(String n) {
    return '남은 $n점 추천대로 채우기';
  }

  @override
  String get trainPresetRespec => '이 배분으로 다시 찍기';

  @override
  String get trainPresetFilled => '추천대로 채웠어요';

  @override
  String get trainPresetApplied => '추천 배분을 넣었어요 — 적용을 눌러야 바뀌어요';

  @override
  String get trainPresetNoRoom => '추천 칸이 모두 가득 찼어요';

  @override
  String get guideTrainPushNote =>
      '밀어내기 힘 — 부딪힐 때 상대를 미는 힘이에요. 치기의 뒤집기·밀치기, 집기의 물고 밀기, 던지기의 던지는 힘이 세져요. 체급과 달리 무게(버티는 힘)는 늘지 않아요. 예전 속도 칸에 찍은 점수는 그대로 밀어내기 힘이 됐어요.';

  @override
  String get guideTrainPresetBody =>
      '훈련소의 \'추천 배분\'은 측정에서 강했던 배분이에요(균형 · 체력방어 · 체급형, ★ = 그 곤충 주특기에 추천). 다시 찍기에서 한 번에 넣을 수 있고, 새로 찍을 때는 다음 추천 칸을 알려 줘요.';

  @override
  String trainTechFlip(String v) {
    return '치기: 뒤집기 확률 $v';
  }

  @override
  String trainTechBite(String v) {
    return '집기: 무는 힘 $v';
  }

  @override
  String trainTechCooldown(String v) {
    return '던지기: 쿨타임 $v';
  }

  @override
  String trainGritDesc(String th, String uses, String hp) {
    return '탭 반격 — 위기에 화면을 연타해 버텨요. 문턱 $th(낮을수록 쉬움) · 한 판 $uses번 · 깨우기 체력 $hp';
  }

  @override
  String trainGritBonusUse(String n) {
    return '$n점부터 한 판 1번 더';
  }

  @override
  String get trainBusyNote => '포인트를 찍는 중이거나 다시 찍기 대기 중인 곤충은 결투·대회에 나갈 수 없어요';

  @override
  String get trainRespec => '다시 찍기';

  @override
  String trainRespecHint(String n) {
    return '재료를 낸 포인트 $n개 안에서 배분만 바꿔요 — 재료는 다시 들지 않아요';
  }

  @override
  String trainRespecEditTitle(String n) {
    return '새 배분 — 남은 포인트 $n';
  }

  @override
  String get trainRespecApply => '이대로 바꾸기';

  @override
  String trainRespecAskWait(String time) {
    return '새 배분으로 바꿔요. $time 기다려야 하고, 그동안 이 곤충은 출전할 수 없어요. 재료는 다시 들지 않아요.';
  }

  @override
  String get trainRespecAskFree => '새 배분으로 바꿔요. 첫 번째 다시 찍기라 기다림 없이 무료예요.';

  @override
  String get trainRespecFreeBadge => '첫 1회 무료 · 대기 없음';

  @override
  String trainRespecWaitInfo(String time) {
    return '대기 $time';
  }

  @override
  String trainRespecWaiting(String time) {
    return '다시 찍기 대기 중 · $time';
  }

  @override
  String get trainRespecCancel => '대기 취소';

  @override
  String get trainRespecCancelAsk => '대기를 취소하면 지금 배분이 그대로 남아요';

  @override
  String get trainRespecSame => '바뀐 게 없어요';

  @override
  String get trainRespecDone => '배분을 바꿨어요';

  @override
  String get trainRespecStarted => '다시 찍기를 시작했어요';

  @override
  String get trainRespecInstantTitle => '다시 찍기 즉시 완료';

  @override
  String get trainRespecPending => '새 배분(대기 끝나면 적용)';

  @override
  String get trainDuelSummary => '결투 능력치 (훈련·수련 반영)';

  @override
  String get trainEditPreview => '편집 중 — 바꾸면 이렇게 돼요';

  @override
  String get duelStoneTitle => '결투석';

  @override
  String get duelStoneElement => '오행석';

  @override
  String get duelStoneTemperament => '기질석';

  @override
  String duelStoneOwned(String n) {
    return '$n개';
  }

  @override
  String get duelStoneChangeElement => '오행 바꾸기';

  @override
  String get duelStoneChangeTemperament => '기질 바꾸기';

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
    return '얻는 곳: 정예 몬스터(오행석 $elite%, 방치 중엔 채집가의 손길 버프가 켜졌을 때만) · 보스 다시 잡기(오행석 $bossEl% · 기질석 $bossTm%) · 심연 $every층마다 첫 도달(오행석 $abEl · 기질석 $abTm) · 채집가의 손길 버프면 확률 ×2 · 없으면 젤리 $jEl·$jTm';
  }

  @override
  String duelStoneElemInfo(String win, String lose, String mult) {
    return '$win에게 주는 피해 ×$mult · $lose에게서 받는 피해 ×$mult';
  }

  @override
  String duelStoneTempCaps(String caps) {
    return '훈련 칸 상한 $caps';
  }

  @override
  String get duelStoneCurrent => '지금';

  @override
  String get duelStoneHint =>
      '오행·기질을 원하는 값으로 바꿔요(혈통 특성은 그대로). 바꾼 값은 짝짓기에도 상속돼요.';

  @override
  String get duelStonePickElement => '바꿀 오행을 고르세요';

  @override
  String get duelStonePickTemperament => '바꿀 기질을 고르세요';

  @override
  String duelStoneAsk(String from, String to, String stone) {
    return '$from → $to(으)로 바꿀까요? $stone 1개를 써요.';
  }

  @override
  String duelStoneBuyTitle(String stone) {
    return '$stone 구매';
  }

  @override
  String duelStoneBuyBody(String stone, String n) {
    return '$stone이 없어요. 젤리 $n개로 1개 살까요?';
  }

  @override
  String get duelStoneBuyAction => '구매';

  @override
  String get duelStoneDone => '바꿨어요!';

  @override
  String duelStonePop(String stone, String n) {
    return '$stone +$n';
  }

  @override
  String trainPtSummaryLine(String used, String budget) {
    return '훈련 포인트 $used / $budget';
  }

  @override
  String get trainGoCenter => '훈련소에서 찍기';

  @override
  String get duelClutchHold => '버텨라!';

  @override
  String get duelClutchWake => '일어나!';

  @override
  String get duelClutchTapHint => '화면을 마구 두드려!';

  @override
  String get duelClutchCrisis => '위기!';

  @override
  String get duelClutchTutorial => '화면을 연타해 흰 선을 넘기세요';

  @override
  String get duelClutchTapToStart => '화면을 누르면 시작!';

  @override
  String get duelClutchSuccessMark => '성공';

  @override
  String duelClutchChance(int k, int n) {
    return '기회 $k/$n';
  }

  @override
  String get duelClutchSaved => '버텼다!';

  @override
  String get duelClutchWoke => '일어났다!';

  @override
  String get duelClutchFailed => '실패…';

  @override
  String duelClutchLeft(int n) {
    return '반격 $n';
  }

  @override
  String duelClutchPower(String p) {
    return '탭 힘 ×$p';
  }

  @override
  String trainGritPower(String p) {
    return '탭 힘 ×$p';
  }

  @override
  String guideTrainGritPower(String p) {
    return '탭 힘 +$p';
  }

  @override
  String get guideTrainSlotsTitle => '칸별 효과 (1점당 · 기본 상한)';

  @override
  String guideTrainSlotLine(String slot, String effect, String cap) {
    return '$slot — $effect · 상한 $cap';
  }

  @override
  String guideTrainGritEffect(String th, String hp) {
    return '탭 반격 문턱 −$th · 깨우기 체력 +$hp';
  }

  @override
  String get guideTrainCostBody =>
      '포인트를 처음 찍을 때만 재료(키틴·미네랄·수액)와 훈련 시간이 들어요(찍을수록 조금씩 늘어나요). 시간은 젤리로 당길 수 있고, 훈련 중인 곤충은 결투·대회에 나갈 수 없어요.';

  @override
  String guideTrainRespecBody(String base, String per, String max) {
    return '다시 찍기 — 재료를 낸 포인트 안에서 배분만 바꿔요. 재료는 다시 들지 않는 대신 $base분 + 포인트당 $per분(최대 $max시간)을 기다려야 하고, 그동안 출전할 수 없어요. 대기는 젤리로 당길 수 있어요.';
  }

  @override
  String guideTrainStoneBody(String el, String tm) {
    return '결투석 — 오행석은 오행을, 기질석은 기질을 원하는 값으로 바꿔요(혈통 특성은 그대로, 바꾼 값은 짝짓기에도 상속돼요). 정예·보스·심연에서 얻거나 젤리로 살 수 있어요(오행석 $el · 기질석 $tm).';
  }

  @override
  String get guideDuelPower =>
      '전투력은 실제로 이길 확률을 반영해요 — 공격·체력·방어뿐 아니라 회피·치명·회복력·밀어내기 힘·체급·기술·근성까지 들어가요. 전투력이 2배면 약 67% 이겨요.';

  @override
  String get guideGearTitle => '장비 — 다듬기 · 별 강화';

  @override
  String guideGearPolishBody(
    String fossil,
    String jelly,
    String mult,
    String floor,
    String floorMax,
  ) {
    return '다듬기: 옵션 한 줄을 다시 굴려요. 새 값은 늘 지금보다 높아요(종류가 바뀌면 이전 값을 남길 수도 있어요). 비용은 화석(등급 1칸마다 $fossil개) 또는 젤리 $jelly개, 종류를 지정하면 ×$mult. 같은 줄을 다듬을 때마다 비용이 ×$floor씩 올라요($floorMax번째부터 그대로). 이미 최대인 줄은 다듬을 수 없어요.';
  }

  @override
  String guideGearStarBody(String need, String hours, String per, String max) {
    return '별 강화: 같은 부위 장비를 별 재료로 먹여요(모루의 별 재료 버튼, 자동 제련에서 걸러진 장비도 쌓여요). 재료 $need개가 모이면 강화 시간(호박 기준 $hours시간, 낮은 등급일수록 짧아요)을 거쳐 별이 올라요(젤리로 당길 수 있어요). 별 1개마다 옵션 효과 +$per(회피 제외), 최대 $max성. 같은 등급 장비로 바꾸면 별과 모은 재료를 이어받고, 다른 등급으로 바꾸면 처음부터예요.';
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
    return '공방 초월: 공방 $level등급(최대)에서 초월하면 낀 장비와 모루 위 장비가 전부 사라지고 공방이 풀잎 등급부터 다시 시작해요. 대신 모든 등급의 옵션 최대치가 단계마다 +$pct 올라요(최대 $max단계). 초월에는 시간이 걸리고(젤리로 즉시 완료) 효과는 끝나고 받을 때 붙어요. 초월할수록 공방 등급업 골드·시간이 단계마다 올라요. 치명타 확률($crit)·회피($evade)·스킬 쿨타임 감소($cd)는 장비를 모두 합친 상한이 있고, 이 상한은 초월해도 그대로예요 — 대신 더 적은 부위로 채울 수 있어요.';
  }

  @override
  String get guideHuntTitle => '사냥 · 미션';

  @override
  String get guideHuntDefenseBody =>
      '몬스터의 공격은 사냥터마다 정해져 있어요. 체력·맷집(방어)·회복력을 올리면 받는 피해가 그대로 줄어들고, 같은 사냥터에 머물며 강해질수록 점점 덜 아파요. 보스에서 막히면 그 사냥터에서 더 강화하고 다시 도전하세요.';

  @override
  String guideMissionRewardBody(String minutes, String times) {
    return '미션 보상은 지금 사냥터에서 $minutes분 사냥한 만큼(골드·키틴)이라 어느 난이도에서든 알맞은 크기예요. 제련 미션 젤리는 하루 $times번까지 받고, 그 뒤엔 젤리 없이 다음 미션으로 넘어가요.';
  }

  @override
  String guideMissionSwapBody(String jelly) {
    return '미션이 어려우면 미션을 눌러 젤리 $jelly개로 다음 미션으로 바꿀 수 있어요(극한에 가 봤거나 강화가 얼마 남지 않았으면 강화 미션은 무료).';
  }

  @override
  String get guideTrainLegacyNote =>
      '예전 부위 강화·훈련 단계는 훈련 포인트로 옮겨졌어요. 모든 곤충이 같은 기준(포텐셜·수련·돌파)으로 포인트를 받고, 그보다 많이 찍혀 있던 곤충은 조정되며 무료 다시 찍기 1회가 생겨요.';

  @override
  String get guideClutchTitle => '탭 반격 (근성)';

  @override
  String guideClutchBody(
    String sec,
    String th,
    String cost,
    String hp,
    String uses,
    String bonus,
  ) {
    return '결투에서 질 뻔한 순간(장외로 밀려날 때 · 뒤집힐 때 · 체력이 0이 될 때) 판이 멈추고 게이지가 떠요. $sec초 동안 화면을 연타해 점수가 문턱 $th 이상이면 살아나요 — 버티기는 최대 체력의 $cost를 잃고 경기장 안쪽으로 돌아오고, 깨우기는 체력 $hp로 일어나요. 한 판에 $uses번(근성 $bonus점부터 1번 더). 근성 칸에 찍을수록 탭 한 번의 힘이 세지고, 문턱이 낮아지고, 깨우기 체력이 늘어요. 상대 곤충은 자동으로 반격해요.';
  }

  @override
  String get upgradeBuyMax => '최대';

  @override
  String skillGachaConfirm(String times, String jelly) {
    return '스킬 뽑기 $times회 — 젤리 $jelly개를 써요.';
  }

  @override
  String skillSweepConfirm(String jelly) {
    return '오늘 무료 소탕을 다 썼어요. 젤리 $jelly개로 소탕할까요?';
  }

  @override
  String get bugGradeLabel => '등급';

  @override
  String get bugRarityLabel => '희귀도';

  @override
  String get bugGradeHelp =>
      '이 곤충 한 마리의 등급이에요(일반·고급·희귀·영웅·전설). 같은 종 정수로 올릴 수 있고, 높을수록 결투 능력치와 펫 효과가 커져요.';

  @override
  String get bugRarityHelp =>
      '곤충마다 따로 정해지는 희귀도예요. 같은 종이어도 일반부터 전설까지 나와요. 희귀할수록 부화·짝짓기가 오래 걸리지만, 펫 효과·펫 패시브·결투 능력치가 크고 추출할 때 양분·정수도 더 많이 나와요.\n\n희귀도는 보석(◆) 색으로, 개체 등급은 이름표로 보여요 — 이름은 같아도 다른 것이에요.';

  @override
  String igSpeciesRarity(String grade) {
    return '희귀도 $grade';
  }

  @override
  String get eggPickRarity => '희귀도';

  @override
  String get igGradeLabel => '등급';

  @override
  String get igDexMaxGrade => '최고 등급';

  @override
  String get igQualityTitle => '능력치 품질';

  @override
  String igQualityAvg(String pct) {
    return '평균 $pct%';
  }

  @override
  String get igQualityHint => '알 때부터 정해져 있어요 · 등급을 올리면 칸마다 다시 굴려 더 좋은 쪽이 남아요';

  @override
  String get igStatHp => '체력';

  @override
  String get igStatAtk => '공격';

  @override
  String get igStatDef => '방어';

  @override
  String get igStatSpd => '속도';

  @override
  String get igStatSize => '크기';

  @override
  String get igStatCrit => '치명';

  @override
  String get igStatEvade => '회피';

  @override
  String get igStatRecovery => '회복력';

  @override
  String get igStatPush => '밀어내기';

  @override
  String get igToEssence => '정수로 바꾸기';

  @override
  String get igToEssenceEgg => '알은 부화시켜야 정수로 바꿀 수 있어요';

  @override
  String get igToEssencePinned => '장착·부화·훈련·잠금 중인 곤충은 바꿀 수 없어요';

  @override
  String igToEssenceConfirm(String n, String name) {
    return '$name 정수 $n개를 받아요. 이 곤충은 사라져요.';
  }

  @override
  String get igToEssencePotionWarn => '물약으로 키운 능력치가 사라져요';

  @override
  String igEssenceGot(String name, String n) {
    return '$name 정수 +$n';
  }

  @override
  String get igGradeUp => '등급 올리기';

  @override
  String igGradeUpDesc(String name, String have, String need) {
    return '$name 정수 $have / $need';
  }

  @override
  String get igGradeUpMax => '최고 등급이에요';

  @override
  String get igGradeUpEgg => '알은 부화시켜야 등급을 올릴 수 있어요';

  @override
  String igPotionUse(String n, String have) {
    return '성장물약 $n개 (보유 $have)';
  }

  @override
  String igPotionHint(String step) {
    return '물약 1개마다 등급을 올린 뒤 모든 능력치 +$step점(100점까지). 물약 효과는 전설까지 그대로 남아요.';
  }

  @override
  String igGradeUpDone(String grade) {
    return '$grade 등급이 됐어요!';
  }

  @override
  String igGradeUpImproved(String n) {
    return '좋아진 능력치 $n칸';
  }

  @override
  String get igNoEssence => '정수가 부족해요';

  @override
  String get igGradeFailed => '지금은 할 수 없어요 — 잠시 후 다시 해 주세요';

  @override
  String get igVaultTitle => '양분·정수 통';

  @override
  String get igVaultButton => '양분·정수';

  @override
  String get igVaultEmpty => '아직 비어 있어요. 곤충을 추출하면 양분과 정수가 여기에 모여요.';

  @override
  String get igVaultHint => '양분은 희귀도, 정수는 등급을 올릴 때 써요(같은 종만)';

  @override
  String igPotionOwned(String n) {
    return '성장물약 $n개';
  }

  @override
  String get igBulkEssence => '정수로';

  @override
  String igBulkDone(String n) {
    return '$n마리를 정수로 바꿨어요';
  }

  @override
  String igBulkSkipped(String eggs, String pinned) {
    return '알 $eggs · 보호 $pinned마리는 건너뛰었어요';
  }

  @override
  String get igBulkNone => '정수로 바꿀 곤충이 없어요';

  @override
  String get igPotionShopTitle => '성장물약';

  @override
  String igPotionBuy(String n) {
    return '$n개 사기';
  }

  @override
  String igPotionBuyConfirm(String n, String jelly) {
    return '성장물약 $n개 — 젤리 $jelly개를 써요.';
  }

  @override
  String igPotionBought(String n) {
    return '성장물약 +$n';
  }

  @override
  String get igPotionDailyLimit => '오늘 구매 한도를 다 샀어요 — 내일 다시 살 수 있어요';

  @override
  String gachaPityLeftGrade(int n, String grade) {
    return '$n회 안에 등급 $grade 이상 확정';
  }

  @override
  String gachaDescGrade(String grade) {
    return '등급 $grade 이상 보장 · 희귀도 고급 이상 · 이색 확률 10배';
  }

  @override
  String get eggOddsIndividualHead => '개체 등급';

  @override
  String get eggOddsSpeciesHead => '희귀도 (종은 모두 같은 확률)';

  @override
  String get igFilterTitle => '받을 희귀도 고르기';

  @override
  String igFilterSnack(String grade) {
    return '희귀도 $grade 미만은 자동으로 놓아주고 재료로 바꿔요';
  }

  @override
  String get igAutoFilterRarity => '대상 희귀도';

  @override
  String igAutoFilterGrade(String grade) {
    return '개체 등급 $grade 이하만';
  }

  @override
  String igBulkConfirm(String n) {
    return '$n마리를 정수로 바꿔요. 이 곤충들은 사라져요.';
  }

  @override
  String igBulkConfirmTotal(String n) {
    return '받는 정수 $n개';
  }

  @override
  String igBulkPotionWarn(String n) {
    return '물약으로 키운 곤충 $n마리가 들어 있어요 — 키운 능력치가 사라져요';
  }

  @override
  String igBulkDoneGain(String n, String e) {
    return '$n마리를 정수로 바꿨어요 · 정수 +$e';
  }

  @override
  String get igPotionShopDescBase => '등급을 올릴 때 넣으면 모든 능력치가 물약 1개당 +3점 더 올라요.';

  @override
  String igPotionLeftToday(String n) {
    return '오늘 $n개 더 살 수 있어요';
  }

  @override
  String boardFewPartial(int n, int full) {
    return '이번 주 이 리그는 $n명 — $full명이 되면 승급·전체 보상이 열려요';
  }

  @override
  String boardFewNoReward(int n, int min) {
    return '이번 주 이 리그는 $n명 — $min명 미만이면 순위 보상이 없어요';
  }

  @override
  String boardFewMerge(int n, int min) {
    return '이번 주 이 리그는 $n명 — $min명 미만이면 순위 보상이 없고 결산 때 아래 리그로 합쳐져요';
  }

  @override
  String get leagueRewardsNone => '지금 인원으로는 받을 수 있는 순위 보상이 없어요';

  @override
  String leagueMyMerge(String league) {
    return '▼ 인원이 적어 결산 때 $league 리그로 합류';
  }

  @override
  String guideDuelLeague(int min, int up, int down, int reward, int full) {
    return '리그는 매주 같은 리그끼리 별로 겨뤄요(이기면 받고 져도 잃지 않아요). 그 주 결투한 인원이 $min명 이상이면 상위 $up% 승급 · 하위 $down% 강등이고, $min명 미만이면 승급이 없어요. 순위 젤리는 $reward명 이상일 때부터 인원의 절반까지 받고, $full명이 안 되면 인원만큼 줄어들어요. $reward명 미만인 리그는 결산 때 아래 리그로 합쳐지고, 한 주를 쉬면 한 단계 내려가요.';
  }

  @override
  String get igEssenceWarnTitle => '아끼던 곤충이에요 — 바꾸면 이것들이 사라져요';

  @override
  String get igEssenceWarnVariant => '이색 곤충(아주 드물게 나오는 색)';

  @override
  String igEssenceWarnLevel(String level) {
    return '수련 Lv$level';
  }

  @override
  String igEssenceWarnBreak(String tier) {
    return '돌파 $tier단계';
  }

  @override
  String get igEssenceWarnEnhance => '부위 강화';

  @override
  String igEssenceVariantAgain(String name) {
    return '정말 이색 $name을(를) 정수로 바꿀까요?\n이색은 되찾을 수 없어요.';
  }

  @override
  String igNeedMoreEssence(String n) {
    return '정수 $n개 더 필요해요';
  }

  @override
  String igRarityBadge(String grade) {
    return '희귀도 $grade';
  }

  @override
  String disassembleEssenceHint(String name, String n) {
    return '분해 대신 정수로 바꾸면 $name 정수 $n개 — 같은 종 등급 올리기에 쓸 수 있어요.';
  }

  @override
  String get forgeTranscendNotRunning => '진행 중인 초월이 없어요 — 이미 받았어요';

  @override
  String get forgeTranscendNotReady => '초월이 아직 끝나지 않았어요';

  @override
  String get guidePotentialTitleGrade => '개체 등급 (일반~전설)';

  @override
  String guidePotentialBodyGrade(int perGrade) {
    return '등급이 높을수록 능력치가 좋고 훈련 포인트가 많아져요(한 단계마다 $perGrade점). 같은 종 곤충을 추출해 정수를 모은 뒤 등급 올리기로 한 단계씩 올려요. 올릴 때마다 능력치 품질을 다시 굴려 더 좋은 쪽이 남아요.';
  }

  @override
  String guideTrainBodyGrade(String perGrade, String levels, String bt) {
    return '곤충마다 훈련 포인트가 생겨요 — 개체 등급 한 단계마다 $perGrade점 · 수련 $levels레벨마다 1점 · 돌파 단계마다 $bt점. 포인트를 아래 칸에 골라 찍어요. 칸마다 상한이 있고 상한을 다 합치면 포인트보다 훨씬 많아서 전부 찍을 수는 없어요 — 무엇을 찍을지가 곧 전략이에요. 칸 상한은 기질·주특기·혈통 특성에 따라 곤충마다 달라요.';
  }

  @override
  String get guideTrainLegacyNoteGrade =>
      '예전 부위 강화·훈련 단계는 훈련 포인트로 옮겨졌어요. 모든 곤충이 같은 기준(등급·수련·돌파)으로 포인트를 받고, 그보다 많이 찍혀 있던 곤충은 조정되며 무료 다시 찍기 1회가 생겨요.';

  @override
  String get eventFlyerRule1Grade =>
      '**키운 그대로** 싸워요 — 등급·능력치 품질·수련·돌파·훈련 포인트가 모두 반영돼요(결투와 같은 능력치)';

  @override
  String eventNormalizeBodyGrade(int pct) {
    return '결투와 같은 능력치로 싸워요 — 등급·능력치 품질·수련·돌파·훈련 포인트·특성이 모두 반영돼요. 장외·뒤집기로 지면 체력이 $pct% 깎이고 같은 웨이브를 다시 싸워요. 체력이 바닥나면 끝이에요.';
  }

  @override
  String get bugLockedToastGrade => '잠갔어요 — 먹이기·추출·분해에 쓰지 않아요';

  @override
  String get trainPtNoPointsGrade => '남은 포인트가 없어요 — 수련·돌파·등급 올리기로 늘어나요';

  @override
  String get guildWarBreedHintGrade =>
      '짝짓기 수령·부화·등급 올리기로 점수를 얻어요. 오래 걸리는 일일수록 점수가 크고, 젤리로 당겨도 똑같이 세요.';

  @override
  String get whatsNew20Grade =>
      '곤충마다 등급(일반~전설)이 생겼어요. 같은 종 곤충을 정수로 바꿔 등급을 올려 보세요';

  @override
  String get whatsNew20Potion => '성장물약: 등급을 올릴 때 넣으면 모든 능력치가 물약 1개당 +3점';

  @override
  String get whatsNew20Pet =>
      '펫 효과도 곤충 등급을 따라요 — 낮은 등급 펫은 약해졌어요. 같은 종을 정수로 바꿔 올리면 회복돼요';

  @override
  String get whatsNew20Gacha => '알 뽑기: 10회 안에 영웅 이상, 50회 안에 전설 확정';

  @override
  String get whatsNew20Transcend =>
      '공방 초월에 시간이 걸리고(젤리로 즉시 완료), 초월 뒤 공방 등급업은 단계마다 비싸져요';

  @override
  String get whatsNew20StarCarry => '같은 등급 장비로 바꾸면 별을 그대로 이어받아요';

  @override
  String get whatsNew20Power => '채집함에서 곤충마다 결투 전투력이 보여요';

  @override
  String get whatsNew20League => '리그 순위표에 이번 주 인원에 맞춘 보상·승급 구간이 보여요';

  @override
  String get whatsNew20Nymph => '사마귀·메뚜기류·물장군은 번데기 없이 약충 → 탈피로 자라요';

  @override
  String get hiddenStatValue => '??';

  @override
  String get eggStatsHidden => '부화하면 공개돼요';

  @override
  String eggSizeHidden(String min, String max) {
    return '??mm (범위 $min~$max)';
  }

  @override
  String eggToIncubator(String time) {
    return '부화기에 넣기 · $time';
  }

  @override
  String eggIncubatorFullExpand(String n) {
    return '부화기 가득 참 · 젤리 $n으로 1칸 확장';
  }

  @override
  String eggIncubatorFullWait(String time) {
    return '부화기 가득 참 · 먼저 끝나는 알 $time';
  }

  @override
  String get rarityFilterButton => '받을 희귀도';

  @override
  String get rarityFilterAll => '모든 곤충';

  @override
  String rarityFilterAtLeast(String grade) {
    return '희귀도 $grade 이상';
  }

  @override
  String rarityFilterOnly(String grade) {
    return '$grade 곤충만';
  }

  @override
  String get rarityFilterHint =>
      '곤충마다 정해진 희귀도로 걸러요 — 개체 등급과는 상관없어요. 이미 가진 곤충에는 영향이 없어요.';

  @override
  String get storageViewButton => '보기';

  @override
  String get storageViewTitle => '채집함 보기 설정';

  @override
  String get storageViewHint => '보이는 목록만 거르고 곤충은 그대로예요';

  @override
  String get storageViewAll => '전체';

  @override
  String get storageViewStage => '단계';

  @override
  String get storageViewStageEgg => '알';

  @override
  String get storageViewStageAdult => '성충';

  @override
  String get storageViewStageOther => '유충·번데기';

  @override
  String get storageViewGrade => '개체 등급';

  @override
  String storageViewGradeAtLeast(String grade) {
    return '$grade 이상';
  }

  @override
  String get storageViewSpecies => '종';

  @override
  String get storageViewReset => '초기화';

  @override
  String storageViewCount(String shown, String total) {
    return '$shown/$total마리';
  }

  @override
  String get storageViewEmpty => '조건에 맞는 곤충이 없어요.\n보기 조건을 바꿔 보세요.';

  @override
  String get passiveCardTitle => '펫 패시브';

  @override
  String get passiveCardHint => '개체 등급과 희귀도에 따라 커져요.';

  @override
  String get passiveNone => '패시브 없음';

  @override
  String get passiveReroll => '패시브 재굴림';

  @override
  String get passiveRerollDesc =>
      '패시브 능력치를 재굴림해요. 어떤 능력인지(종류)는 그대로예요.\n새 값을 고르든 안 고르든 비용은 사용돼요.';

  @override
  String passiveRerollCurrent(String value) {
    return '지금 값: $value';
  }

  @override
  String passiveRerollEssence(String n) {
    return '정수 $n';
  }

  @override
  String passiveRerollEssenceHave(String name, String have) {
    return '$name 정수 보유 $have';
  }

  @override
  String get passiveRerollJellyConfirm =>
      '젤리로 패시브 능력치를 재굴림할까요?\n지금 값을 유지해도 젤리는 사용돼요.';

  @override
  String get passiveRerollJellyAction => '재굴림';

  @override
  String get passiveRerollPickTitle => '값을 고르세요';

  @override
  String get passiveRerollNow => '지금 값';

  @override
  String get passiveRerollNew => '새 값';

  @override
  String get passiveRerollTakeNew => '새 값으로';

  @override
  String get passiveRerollKeep => '지금 값 유지';

  @override
  String get passiveRerollPaid => '비용은 이미 사용됐어요.';

  @override
  String get passiveRerollNoEssence => '정수가 부족해요';

  @override
  String get passiveRerollEgg => '부화한 뒤에 재굴림할 수 있어요';

  @override
  String get dexPassiveV2 => '펫 패시브는 곤충마다 달라요 (개체 등급·희귀도에 따라 커져요)';

  @override
  String dexPassiveLegacy(String kind) {
    return '업데이트 전 곤충: $kind';
  }

  @override
  String get storageViewPassive => '패시브 종류';

  @override
  String get storageViewRole => '결투 역할';

  @override
  String get duelTeamAuraMaxed => '(최대)';

  @override
  String igGradeUpPassive(String kind, String from, String to) {
    return '펫 패시브 $kind $from → $to';
  }

  @override
  String get guidePassiveTitle => '펫 패시브';

  @override
  String guidePassiveBody(String grade, String rarity, String roll) {
    return '펫으로 장착한 곤충만 사냥 능력치 하나를 올려 줘요(같은 종류를 여러 마리 끼면 더해져요). 어떤 능력치인지(종류)는 곤충마다 달라요.\n크기 = 개체 등급($grade) × 희귀도($rarity) × 타고난 세기($roll~100%). 등급을 올리면 커지고, 정확한 값은 부화한 뒤에 보여요.';
  }

  @override
  String guidePassiveReroll(String essence, String jelly) {
    return '재굴림: 그 종 정수 $essence개 또는 젤리 $jelly개로 크기를 다시 정하고, 새 값과 지금 값 중 골라요. 종류는 바뀌지 않아요.';
  }

  @override
  String get guideAuraTitle => '팀 역할 · 지휘';

  @override
  String get guideAuraBody =>
      '종마다 결투 역할(공격형·방어형·체력형)이 있어요. 3마리 결투에 나간 곤충마다 팀 전체의 역할 능력치를 올려 줘요(대회에는 없어요).';

  @override
  String guideAuraSize(String base, String perPoint, String cap) {
    return '곤충 1마리 = 개체 등급 기본 $base + 훈련 \'지휘\' 칸 1점당 $perPoint. 팀 합은 능력치마다 최대 $cap — 한 역할로만 모으면 상한에 닿으니 역할을 섞어 짜 보세요.';
  }

  @override
  String get whatsNew21Grade =>
      '야생·짝짓기 알은 모두 일반 등급이에요. 정수로 등급을 올려 키워요(비용 4·4·5·6으로 내림)';

  @override
  String get whatsNew21Passive =>
      '펫 패시브가 개체 등급·희귀도를 따라 커져요 — 업데이트 전 곤충은 대부분 낮아져서 곤충마다 무료 재굴림 5번을 드려요';

  @override
  String get whatsNew21Egg =>
      '알은 펫으로 장착할 수 없어요(장착해 둔 알은 내리고 다른 곤충으로 채워요) · 알 능력치는 부화할 때 공개돼요';

  @override
  String get whatsNew21Aura =>
      '결투 팀 역할 오라와 훈련 \'지휘\' 칸이 생겼어요 — 모든 곤충 훈련 다시 찍기 1회 무료(대기 없음)';

  @override
  String get whatsNew21Train => '수련 비용이 올랐어요(높은 레벨일수록 더 많이)';

  @override
  String get whatsNew21Duel => '치기 주특기를 손보고 종마다 결투 배율을 다시 맞췄어요';

  @override
  String get whatsNew21Gear => '장비 \'스킬 쿨타임 감소\' 옵션 · 별 재료 이월 · 요정 재굴림 속성석';

  @override
  String get whatsNew21Buff =>
      '버프가 앱을 꺼 둔 동안에도 적용돼요 · 채집가의 손길은 희귀 재료(속성석·결투석·성장물약)도 2배 · 무료로 켤 땐 1분 기다려요(젤리·무한 버프 패스는 바로)';

  @override
  String get whatsNew21Stats =>
      '골드·경험치·치명 피해 보너스가 더하기에서 곱하기로 바뀌어 더 세져요 · 장비·요정 치명 피해는 표시만 1/10(효과는 같거나 더 셈) · 홈 전투력에 스킬·요정·도감·회피·회복 반영';

  @override
  String get whatsNew21Badge => '대회 뱃지가 금·은·동·입상·참가로 나뉘어요';

  @override
  String passiveRerollFree(String n) {
    return '무료 재굴림 ($n회 남음)';
  }

  @override
  String passiveRerollFreeHint(String n) {
    return '1.0.21 전부터 있던 곤충은 패시브 크기를 무료로 $n번 재굴림할 수 있어요.';
  }

  @override
  String passiveRerollTitleBug(String name) {
    return '$name 패시브 재굴림';
  }

  @override
  String get eggUnequipAutoToast => '장착해 둔 알을 내리고 다른 곤충을 펫으로 채웠어요';

  @override
  String get respecGift1021Toast =>
      '1.0.21 업데이트 기념 — 모든 곤충의 훈련 다시 찍기가 한 번 무료예요(대기 없음)';

  @override
  String get dexBestRarity => '최고 희귀도';

  @override
  String rarityUpBtn(int have, int need) {
    return '희귀도 올리기 $have/$need';
  }

  @override
  String get rarityUpTitle => '희귀도 올리기';

  @override
  String rarityUpConfirm(int n, String grade, String next) {
    return '같은 종 · 희귀도 $grade 곤충 $n마리를 재료로 써서 희귀도 $next(으)로 올려요.\n재료 곤충은 사라져요(키운 곤충·등급 올린 곤충·뽑기 출신·장착·잠금 곤충은 쓰지 않아요).';
  }

  @override
  String rarityUpNeed(int need, String grade, int have) {
    return '같은 종 · 희귀도 $grade 곤충이 $need마리 필요해요(지금 $have마리 · 키운 곤충·등급 올린 곤충·뽑기 출신·장착·잠금 곤충은 재료가 아니에요)';
  }

  @override
  String rarityUpDone(String grade) {
    return '희귀도가 $grade(으)로 올랐어요!';
  }

  @override
  String get rarityUpMax => '이미 가장 높은 희귀도예요';

  @override
  String get rarityUpGo => '올리기';

  @override
  String arenaName(String arena) {
    return '$arena 경기장';
  }

  @override
  String arenaBugUp(String el, String pct) {
    return '$el 곤충 +$pct%';
  }

  @override
  String arenaBugDown(String el, String pct) {
    return '$el 곤충 −$pct%';
  }

  @override
  String get arenaStatsNote => '(체력·공격·방어)';

  @override
  String get arenaPerBoutHint => '첫 판 경기장이에요 — 판마다 바뀌어요';

  @override
  String get igLegacyRoll => '놓친 능력치 굴리기';

  @override
  String igLegacyRollDesc(int n) {
    return '옛 규칙으로 등급이 올라 능력치 품질을 굴리지 못한 몫이에요 — 무료로 $n번 굴릴 수 있어요(좋은 쪽만 남아요)';
  }

  @override
  String get igLegacyRollGo => '굴리기';

  @override
  String get polishMaxed => '이 줄은 이미 최대예요';

  @override
  String get rarityUpFodderHead => '재료로 쓰일 곤충';

  @override
  String polishJellyConfirm(int jelly) {
    return '젤리 $jelly개로 이 줄을 다듬을까요? 새 값은 늘 지금보다 높아요.';
  }

  @override
  String get polishApplied => '옵션이 더 좋아졌어요!';

  @override
  String get polishChanged => '그 사이 장비가 바뀌어 새 값을 얹지 못했어요(비용은 이미 썼어요)';

  @override
  String get igNoPotion => '성장물약이 모자라요';

  @override
  String get igLegacyRollNone => '남은 무료 굴리기가 없어요';

  @override
  String get passiveRerollNoFree => '무료 재굴림을 다 썼어요';

  @override
  String get passiveRerollPending => '이전 재굴림 결과를 먼저 골라 주세요';

  @override
  String passiveRerollRange(String min, String max) {
    return '종류는 그대로 · 크기 $min~$max 사이에서 다시 굴려요';
  }

  @override
  String passiveRerollMaxNow(String max) {
    return '지금 등급·희귀도에서 최대 $max';
  }

  @override
  String igLegacyRollAllPotions(int n, String total) {
    return '「$n번 모두」는 물약을 모두 $total개 써요';
  }

  @override
  String get duelOfferExpired => '후보가 바뀌었어요 — 전투 시작을 다시 눌러 주세요';

  @override
  String get duelTeamInvalid => '출전 곤충을 다시 골라 주세요(성충만 · 3마리)';

  @override
  String get trainAlreadyDone => '이미 끝났어요';

  @override
  String get trainMaxAction => '최대';

  @override
  String trainMaxSnack(int n) {
    return '수련 +$n레벨!';
  }

  @override
  String igLegacyRollAll(int n) {
    return '$n번 모두';
  }

  @override
  String get breedingExpandedSnack => '짝짓기 칸을 늘렸어요';

  @override
  String get maxShort => '최대';

  @override
  String get whatsNew22Rarity =>
      '희귀도가 곤충마다 정해져요 — 같은 종도 일반~전설이 나와요. 갖고 있던 곤충도 희귀도와 패시브 종류가 새로 정해졌어요';

  @override
  String get whatsNew22RarityUp =>
      '희귀도 올리기: 같은 종 · 같은 희귀도 곤충 3마리로 한 단계 올려요. 채집함에서 보석(◆)이 희귀도, 초록 화살표가 「올릴 수 있음」이고 자동으로 한 번에 올릴 수도 있어요';

  @override
  String get whatsNew22Arena =>
      '경기장에 오행이 생겼어요 — 같은 오행 곤충 +10%, 경기장이 이기는 오행 −10%(결투는 상대를 고를 때, 대회는 웨이브마다 정해져요)';

  @override
  String get whatsNew22LegacyRoll =>
      '업데이트 전부터 높은 등급이던 곤충은 놓친 능력치 굴리기를 무료로 받아요(곤충 상세 → 등급)';

  @override
  String get whatsNew22Polish => '장비 다듬기는 이제 늘 더 좋은 값이 나와요(다듬을수록 비용이 올라요)';

  @override
  String get whatsNew22Convenience =>
      '결투 티켓 무료 충전은 가득 찰 때까지만 · 훈련 배분 ＋/－ 길게 누르기 · 수련 「최대」 버튼 · 넘치던 글씨와 안내 문구 정리';

  @override
  String get whatsNew22Power =>
      '종끼리 결투 배율을 고르게 다시 맞춰 전투력 숫자가 대부분 올라요(이길 확률 계산은 그대로)';

  @override
  String get igLegacyRollDone => '능력치 품질이 올랐어요';

  @override
  String igLegacyPotionHint(String n) {
    return '물약 1개마다 굴린 뒤 모든 능력치 +$n점(100까지) — 굴린 값은 내려가지 않아요';
  }

  @override
  String get fairyErrBoxMax => '요정함은 이미 최대 크기예요';

  @override
  String get fairyErrNestBusy => '둥지에 이미 알이 있어요';

  @override
  String get fairyErrNoEgg => '요정 알이 없어요';

  @override
  String get fairyErrNoStone => '그 속성석이 없어요';

  @override
  String get fairyErrNestEmpty => '둥지가 비어 있어요';

  @override
  String get fairyErrNotReady => '아직 부화하지 않았어요';

  @override
  String get fairyErrAlreadyReady => '이미 부화했어요 — 받기를 눌러 주세요';

  @override
  String get fairyErrNoAccel => '가속기가 없어요';

  @override
  String get fairyErrNoFairy => '요정을 찾을 수 없어요 — 화면을 다시 열어 주세요';

  @override
  String get fairyErrCompanion => '동행·도우미·심부름 중인 요정은 합성·분해할 수 없어요';

  @override
  String get fairyErrMismatch => '같은 종류·같은 등급 요정끼리만 합성할 수 있어요';

  @override
  String get fairyErrMaxGrade => '이미 가장 높은 등급이에요';

  @override
  String get fairyErrMaxLevel => '이미 최고 레벨이에요';

  @override
  String get fairyErrRerollPending => '먼저 지난 재굴림 결과를 골라 주세요';

  @override
  String get skillErrAlreadyOwned => '이미 해금한 스킬이에요';

  @override
  String get skillErrNotOwned => '먼저 스킬을 해금해 주세요';

  @override
  String get skillErrMaxLevel => '이미 최고 레벨이에요';

  @override
  String get skillErrNotReady => '아직 수련이 끝나지 않았어요';

  @override
  String get skillErrMaxGrade => '가장 높은 등급은 더 올릴 수 없어요';

  @override
  String get skillErrNoFree => '오늘 무료 뽑기를 이미 썼어요';

  @override
  String get injuryHealNotInjured => '이미 회복했어요';

  @override
  String get injuryHealNetwork => '대회 부상은 서버에 연결되어야 회복할 수 있어요. 잠시 뒤 다시 시도해 주세요';

  @override
  String injuryHealAll(Object n) {
    return '모두 회복 · 젤리 $n';
  }

  @override
  String get injuryHealAllLabel => '모두 회복';

  @override
  String injuryHealAllConfirm(Object count, Object n) {
    return '곤충 $count마리를 젤리 $n개로 모두 지금 회복할까요?';
  }

  @override
  String injuryHealAllDone(Object count) {
    return '$count마리를 회복했어요';
  }

  @override
  String fairyLevelUpMax(Object lv) {
    return 'Lv.$lv까지';
  }

  @override
  String fairyLevelUpMaxDone(Object lv) {
    return 'Lv.$lv까지 올렸어요';
  }

  @override
  String gachaDrawMany(Object count, Object n) {
    return '$count회 뽑기 · 젤리 $n';
  }

  @override
  String gachaDrawManyTitle(Object count) {
    return '$count회 뽑기';
  }

  @override
  String gachaDrawManyConfirm(String n, String count) {
    return '젤리 $n개로 알 $count개를 한 번에 뽑을까요?\n확률·천장은 한 번씩 뽑을 때와 같아요.';
  }

  @override
  String gachaStorageNeed(Object count, Object free) {
    return '채집함 빈칸이 $count칸 필요해요 (지금 $free칸)';
  }

  @override
  String get rarityAutoTitle => '희귀도 자동 올리기';

  @override
  String rarityAutoBody(String ups, String fodder) {
    return '같은 종·같은 희귀도 곤충을 모아 희귀도를 올려요.\n올리기 $ups번 · 재료로 사라지는 곤충 $fodder마리';
  }

  @override
  String get rarityAutoSafe =>
      '키운·잠근·장착한·등급 올린·뽑기 출신 곤충은 재료로 쓰지 않아요. 아끼는 곤충부터 올려요.';

  @override
  String get rarityAutoRun => '자동으로 올리기';

  @override
  String get rarityAutoShowList => '올릴 수 있는 곤충 보기';

  @override
  String rarityAutoDone(Object ups) {
    return '희귀도를 $ups번 올렸어요';
  }

  @override
  String get rarityAutoNone => '지금 희귀도를 올릴 수 있는 곤충이 없어요';

  @override
  String get storageViewRarity => '희귀도';

  @override
  String storageViewRarityAtLeast(Object grade) {
    return '◆$grade 이상';
  }

  @override
  String get storageViewRarityUp => '희귀도 올릴 수 있음';

  @override
  String incubatorAutoPlace(Object n) {
    return '좋은 알부터 $n개 넣기';
  }

  @override
  String incubatorAutoPlaced(Object n) {
    return '알 $n개를 부화기에 넣었어요';
  }

  @override
  String get whatsNew22Convenience2 =>
      '알 10회 뽑기 · 회복실 「모두 회복」 · 부화기 「좋은 알부터 넣기」 · 요정 레벨 한 번에 올리기 · 사냥 강화 「근성」 이름을 「체력」으로';

  @override
  String get guideRarityTitle => '곤충 희귀도 (일반~전설)';

  @override
  String guideRarityBody(String wild, String gacha) {
    return '희귀도는 종이 아니라 곤충마다 정해져요. 같은 종이라도 일반부터 전설까지 있어요. 희귀도는 보석(◆) 색으로, 개체 등급은 이름표로 보여요.\n야생·짝짓기: $wild\n알 뽑기: $gacha';
  }

  @override
  String guideRarityEffect(String hunt, String duel) {
    return '희귀도가 높을수록 펫으로 장착했을 때 사냥 기여가 커지고($hunt), 결투·대회의 체력·공격·방어가 올라가요(전설 $duel). 재료로 쓰면 정수도 더 많이 나오고, 부화·짝짓기 시간은 길어져요.';
  }

  @override
  String guideRarityUp(String n) {
    return '희귀도 올리기: 같은 종·같은 희귀도 곤충 $n마리를 재료로 쓰면 한 단계 올라가요(전설까지). 키운 능력치는 그대로예요. 장착·부화 중·훈련·잠금 곤충과 이색·키운 곤충은 재료로 쓰지 않아요.';
  }

  @override
  String guidePotionCost(String costs, String max, String bonus) {
    return '등급 올리기에 드는 그 종 정수: $costs(일반→고급부터 차례로). 성장물약을 한 번에 $max개까지 함께 쓰면 새로 굴린 능력치 품질에 1개당 +$bonus점이 더해져요(100점까지).';
  }

  @override
  String guidePotionCostFeed(String costs, String max, String bonus) {
    return '등급 올리기에 드는 그 종 정수: $costs(일반→고급부터 차례로). 성장물약을 한 번에 $max개까지 함께 쓰면 새로 굴린 능력치 품질에 1개당 +$bonus점이 더해져요(100점까지).';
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
    return '성장물약은 젤리 $jelly개로 하루 $daily개까지 살 수 있어요. 무료로는 정예($elite), 보스 첫 처치($bossFirst개), 보스 다시 잡기($bossChance), 그날 첫 미션, 심연 $every층마다($abyss개)에서 얻어요. 정예·보스 확률 드롭은 하루 $cap개까지이고, 채집가의 손길이 켜져 있으면 확률이 ×$mult예요.';
  }

  @override
  String get guideZoneTitle => '사냥터 · 보스 · 난이도 · 심연';

  @override
  String guideZoneBody(String zones, String kills, String mins) {
    return '난이도(쉬움·보통·어려움·극한)마다 사냥터 $zones개와 최종 보스가 있어요. 사냥터에서 몬스터 $kills마리를 잡으면 보스 도전이 열리고, 보스를 잡으면 다음 사냥터로 가요. 사냥터를 처음 깨면 그 사냥터 $mins분치 골드를 받아요.';
  }

  @override
  String get guideZoneFall =>
      '보스 도전에 실패하면 그 사냥터 게이지가 비워져요. 지금 갈 수 있는 가장 높은 사냥터에서 일반 몬스터에게 쓰러지면 한 칸 아래로 물러나요(보스 도전이 열린 채로) — 그 보스를 다시 잡으면 올라가요. 사냥터 1에서는 게이지만 비워져요.';

  @override
  String guideZoneTier(String hours, String bonus) {
    return '처음 가는 난이도에 들어서면 강화·레벨·골드·일반 재료가 처음부터 시작돼요(젤리·화석·곤충·장비·스킬·도감은 그대로). 한 번 가 본 난이도는 로드맵에서 자유롭게 오갈 수 있어요. 앱을 꺼 둔 동안에도 최대 $hours시간까지 사냥 보상이 쌓이고, 켜 두고 직접 잡은 골드에는 +$bonus가 더 붙어요.';
  }

  @override
  String guideAbyssBody(String every, String fossil, String top) {
    return '심연: 극한 최종 보스를 잡으면 열리는 끝없는 층이에요. 층마다 몬스터가 세지고 골드도 늘어요. $every층마다 처음 닿으면 화석 $fossil개·스킬 조각·결투석·성장물약을 받아요. 매주 월요일 오전 9시에 1층부터 다시 시작하고, 주간 순위 상위권은 젤리를 받아요(1위 $top개). 이번 주에 오른 사람이 적으면 순위 젤리도 줄어들어요. 10층마다 심연 축복 카드 3장 중 하나를 골라 그 주 심연에서만 쓸 수 있어요.';
  }

  @override
  String get guideBuffTitle => '버프';

  @override
  String guideBuffBody(String dur, String max) {
    return '한 번 켜면 $dur분씩 늘어나고 최대 $max시간까지 쌓여요. 앱을 꺼 둔 동안(방치 보상)에도 끝나는 시각까지 적용돼요.';
  }

  @override
  String guideBuffFree(String wait, String cd, String daily, String jelly) {
    return '무료로 켜기: $wait초 기다리면 켜져요. 같은 버프는 $cd시간 뒤에 다시 무료로 켤 수 있고, 무료는 하루 모두 합쳐 $daily번까지예요. 그 밖에는 젤리 $jelly개로 바로 켜요.';
  }

  @override
  String get guideSkillTitle => '캐릭터 스킬';

  @override
  String guideSkillBody(String n, String first, String max) {
    return '스킬은 $n가지(일반·희귀·영웅·전설)이고, 액티브·패시브가 같은 칸을 써요. 칸은 처음 $first칸이고, 새 난이도에 처음 갈 때마다 늘어나 최대 $max칸이에요. 스킬은 자동으로 발동하고, 직접 누르면 타이밍 보너스가 있어요. 사냥에만 쓰이고 결투·대회에는 들어가지 않아요.';
  }

  @override
  String guideSkillGrow(String unlock, String ratio) {
    return '그 스킬 조각($unlock개)으로 해금하고, 조각과 시간을 들여 수련(레벨업)해요. 같은 등급 조각 $ratio개로 한 단계 위 등급 만능 조각 1개를 만드는 승급도 있어요. 만능 조각은 그 등급 스킬 어디에나 쓸 수 있어요.';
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
    return '조각은 보스 첫 처치($first개 확정), 보스 다시 잡기($repeat 확률), 정예($elite 확률)에서 나와요. 스킬 뽑기는 하루 $freeDraw번 무료, 그 뒤 젤리 $jelly개로 한 스킬 조각 $shards개이고 $pity번째는 전설 확정이에요. 보스 소탕은 잡아 본 가장 높은 난이도 기준 조각을 확정으로 주고, 하루 $freeSweep번 무료예요.';
  }

  @override
  String get guideDexTitle => '곤충 도감';

  @override
  String guideDexBody(String lv) {
    return '종마다 발견(얻어 봄)·정복(수련 $lv레벨까지 키움)·이색(이색 개체를 얻음) 세 칸이 있고, 셋을 다 채우면 수집완료(👑)예요. 곤충을 분해하거나 추출해도 기록은 남아요.';
  }

  @override
  String guideDexReward(String atk, String hp, String gold, String bosses) {
    return '도감을 20종까지 채우는 동안 골드·화석 보상을 받고, 20종을 다 채우면 젤리도 받아요. 정복한 종마다 공격 +$atk·체력 +$hp, 발견한 종마다 골드 +$gold가 영구로 붙어요(20종까지). 보스 수집은 난이도마다 따로 세요. 모을수록 화석을 받고, $bosses마리를 모두 모으면 젤리도 받아요.';
  }

  @override
  String get guideStorageTitle => '채집함 관리';

  @override
  String guideStorageBody(String base, String step, String max) {
    return '채집함은 기본 $base칸이고 젤리로 $step칸씩 최대 $max칸까지 늘려요. 가득 차면 새 곤충이 들어오지 않아요(골드·재료는 그대로 받아요). 받을 희귀도를 정하면 그보다 낮은 곤충은 들어오지 않고 재료로 바뀌어요.';
  }

  @override
  String get guideStorageEssence =>
      '필요 없는 곤충은 분해(재료)하거나 정수로 바꿔요(애벌레 이상만). 정수는 그 종 등급 올리기에 쓰여요. 아끼는 곤충은 잠그면 분해·정수·희귀도 올리기 재료로 쓰이지 않아요. 장착·부화 중·훈련 중인 곤충도 바꿀 수 없어요.';

  @override
  String get guideFairyTitle => '요정';

  @override
  String get guideFairyBody =>
      '요정은 사냥을 돕는 동반자예요. 동행 요정 한 마리의 기본·부가 능력치와 스킬이 사냥에 더해져요(스킬은 알아서 써요). 요정은 사냥에만 힘을 보태고 결투·대회·길드 보스에는 들어가지 않아요.';

  @override
  String guideFairyEgg(String hatch, String elite, String gacha, String pity) {
    return '요정은 요정 알을 요정 둥지(한 칸)에서 부화시켜 얻어요. 부화 시간은 $hatch이고 가속기로 줄일 수 있어요. 알은 보스를 처음 잡을 때 확정, 정예를 잡을 때 $elite 확률로 나와요. 요정 알 뽑기(젤리 $gacha)는 $pity회 안에 전설이 확정이에요. 알의 등급은 처음부터 정해져 있고, 종류·부가 능력치는 둥지에 넣을 때 정해져요.';
  }

  @override
  String guideFairyStone(String stone, String reroll, String cap) {
    return '알을 둥지에 넣을 때 속성석을 함께 넣으면 그 부가 능력치가 $stone 확률로 나와요. 이미 가진 요정은 재굴림(젤리 $reroll, 하루 $cap번)으로 부가 능력치와 품질을 다시 굴려요. 품질은 내려가지 않고, 마음에 들지 않으면 지금 값을 유지할 수 있어요.';
  }

  @override
  String guideFairyMerge(
    String merge,
    String mergeEpic,
    String level,
    String maxLv,
    String refund,
  ) {
    return '같은 종류·같은 등급 요정 $merge마리를 합성하면 한 등급 위 요정 1마리가 돼요(영웅 → 전설만 $mergeEpic마리). 재료가 모두 같은 부가 능력치면 그 부가가 이어져요. 레벨은 요정 가루로 올리고(레벨마다 능력치 +$level), 등급마다 최고 레벨($maxLv)이 달라요. 레벨을 올린 요정을 합성·분해하면 쓴 가루의 $refund를 돌려받아요.';
  }

  @override
  String guideFairyBox(String base, String step, String max, String dex) {
    return '요정함은 요정과 알을 합쳐 기본 $base칸이고, 젤리로 $step칸씩 최대 $max칸까지 늘려요. 가득 차면 새 알은 요정 가루로 바뀌어요. 필요 없는 요정과 알은 분해해 가루로 바꾸고, 알 자동 분해를 켜면 고른 등급 이하의 새 알이 바로 가루가 돼요. 요정 도감($dex칸)을 채울수록 가루·가속기·화석을 받아요.';
  }

  @override
  String get whatsNew23RedDot =>
      '놓치면 손해인 것에 빨간 점이 떠요 — 오늘 무료 뽑기·소탕, 빈 부화기·짝짓기 칸, 끝난 수련·공방·돌파, 받을 도감·리그 보상, 결투 티켓';

  @override
  String get whatsNew23Guide =>
      '공략집에 희귀도·성장물약·사냥터와 심연·버프·스킬·도감·채집함·요정 설명이 생겼어요';

  @override
  String get whatsNew23Mail => '점심·저녁 보상의 \"한 번 더 받기\"를 나중에 우편에서도 받을 수 있어요';

  @override
  String get whatsNew23Fix =>
      '아이폰에서 일부 창을 닫을 수 없던 문제를 고쳤어요(닫기 버튼). 대회가 끝난 뒤에도 명예의 전당과 다음 회차 안내를 볼 수 있어요';

  @override
  String get whatsNew24Art =>
      '곤충 그림을 실제 생김새에 맞게 다시 그렸어요 — 왕사슴벌레·넓적사슴벌레·두점박이·외뿔장수풍뎅이·장수하늘소·톱하늘소·좀사마귀·방아깨비·장수꽃무지와 종마다 다른 애벌레·번데기, 스킨 4종';

  @override
  String get whatsNew24Polish =>
      '장비 다듬기가 훨씬 싸졌어요 — 화석 비용 60% 인하, 같은 줄을 다듬을 때 오르는 폭도 줄였어요(7번째부터 그대로)';

  @override
  String get whatsNew24Haptic => '설정에서 진동을 끌 수 있어요';

  @override
  String get whatsNew25Polish =>
      '장비 옵션 값이 소수 한 자리까지 보여요 — 다듬기로 0.1 오른 것도 바로 보입니다(예: 68.3/69)';

  @override
  String get whatsNew25Trait => '짝짓기할 곤충을 고를 때 혈통 특성(강인·맹렬 등)이 이름으로 보여요';

  @override
  String get whatsNew25Fix =>
      '왕충 선발대회 배너가 길어져 밀리던 것, 결투 무료 충전 버튼 크기, 설정 공략집 빨간 점이 잘리던 것을 고쳤어요';

  @override
  String get whatsNew26Lab =>
      '연구소가 생겼어요 — 사냥·육성·결투를 키우는 연구 29가지를 골드와 재료로 오래 연구해요';

  @override
  String get whatsNew26Tabs => '하단 탭이 두 쪽이 됐어요 — ⇄ 버튼으로 장비·스킬·요정·연구소를 오가요';

  @override
  String get whatsNew26Pass =>
      '새 상품: 연구 패스(앱을 꺼 둔 사이에도 연구 샘플이 모이고 연구 시간 −15%)와 올인원 패스(패스 4종 묶음) · 곤충학자 패스의 방치 골드가 2배가 됐어요';

  @override
  String get whatsNew26SexSize => '암컷 곤충이 암컷 그림과 암컷 크기로 보여요 — 결투 힘은 그대로예요';

  @override
  String get whatsNew26Account =>
      '계정: 아이폰에서도 구글로 로그인할 수 있어요 · 로그아웃하면 이 기기는 처음부터 시작해요(진행은 계정에 남아 다시 로그인하면 돌아와요)';

  @override
  String get whatsNew27Arena =>
      '결투 경기장이 판마다 바뀌어요 — 첫 판은 상대를 고를 때 보여 준 경기장, 다음 판부터는 앞 판과 다른 경기장이에요';

  @override
  String get whatsNew27Research =>
      '연구가 끝나면 칸에 \'연구 완료\' 버튼이 떠요 — 눌러서 받아야 레벨이 올라요';

  @override
  String get researchSamples => '연구 샘플';

  @override
  String get researchSlotEmpty => '비어 있음';

  @override
  String researchSlotOpensAt(String tier) {
    return '$tier에서 열림';
  }

  @override
  String get researchSlotBuy => '칸 열기';

  @override
  String get researchSlotBuyTitle => '연구 칸 열기';

  @override
  String get researchSlotBuyBody => '젤리로 연구 칸을 하나 더 엽니다(영구).';

  @override
  String researchSlotsTitle(String n, String max) {
    return '연구 칸 $n/$max';
  }

  @override
  String researchSlotItem(String name, String lv) {
    return '$name Lv$lv';
  }

  @override
  String researchTimeCut(String pct) {
    return '연구 시간 −$pct%';
  }

  @override
  String researchLevel(String lv, String max) {
    return 'Lv $lv/$max';
  }

  @override
  String get researchMaxed => '최고 레벨';

  @override
  String get researchStart => '연구';

  @override
  String get researchReady => '완료!';

  @override
  String get researchRunning => '연구 중';

  @override
  String get researchInstantTitle => '연구 즉시 완료';

  @override
  String researchInstantBody(String name, String lv) {
    return '$name Lv$lv 연구를 지금 끝낼까요?';
  }

  @override
  String researchLockedReq(String name, String lv) {
    return '$name Lv$lv 필요';
  }

  @override
  String researchCostMaterials(String n) {
    return '재료 각 $n';
  }

  @override
  String get researchHowToGet =>
      '연구 샘플은 정예·보스가 떨어뜨려요. 골드·재료 비용은 가 본 가장 높은 사냥터 기준이에요.';

  @override
  String get researchUnitPp => '%p';

  @override
  String get researchErrMaxLevel => '이미 최고 레벨이에요';

  @override
  String get researchErrLocked => '앞 연구를 먼저 올려야 해요';

  @override
  String get researchErrSlotsFull => '연구 칸이 모두 차 있어요';

  @override
  String get researchErrRunning => '이미 연구 중이에요';

  @override
  String get researchErrNotEnough => '재화가 부족해요';

  @override
  String get researchErrMaxSlots => '칸을 더 열 수 없어요';

  @override
  String get researchErrStale => '값이 바뀌었어요. 다시 시도해 주세요';

  @override
  String get researchErrGeneric => '연구를 진행할 수 없어요';

  @override
  String get notifResearchTitle => '연구 완료!';

  @override
  String get notifResearchBody => '연구가 끝났어요. 연구소에서 다음 연구를 시작해 보세요.';

  @override
  String get researchPassHint => '올인원 패스: 앱을 꺼도 샘플이 모여요';

  @override
  String get researchPassHintGo => '상점';

  @override
  String get passExpireTitle => '패스가 곧 끝나요';

  @override
  String passExpireBody(String names, String days) {
    return '$names — $days일 남았어요. 상점에서 연장할 수 있어요';
  }

  @override
  String passExpireToday(String names) {
    return '$names — 오늘 끝나요. 상점에서 연장할 수 있어요';
  }

  @override
  String get passExpireGo => '상점으로';

  @override
  String get notifPassTitle => '패스가 곧 끝나요';

  @override
  String get notifPassBody => '상점에서 연장하면 혜택이 끊기지 않아요';

  @override
  String get notifyResearchDone => '연구 완료';

  @override
  String get researchBranchHunt => '사냥';

  @override
  String get researchBranchNurture => '육성';

  @override
  String get researchBranchDuel => '결투';

  @override
  String get researchBranchGear => '장비';

  @override
  String get researchBranchEconomy => '경제';

  @override
  String get researchFxHuntAtk => '사냥 공격력';

  @override
  String get researchFxHuntHpDef => '사냥 체력·방어';

  @override
  String get researchFxFind => '곤충·재료 찾기';

  @override
  String get researchFxGold => '골드 획득';

  @override
  String get researchFxBossDmg => '보스 피해';

  @override
  String get researchFxOffline => '방치 보상';

  @override
  String get researchFxHatchTime => '부화 시간';

  @override
  String get researchFxBreedTime => '산란 시간';

  @override
  String get researchFxTrainTime => '돌파·훈련 시간';

  @override
  String get researchFxResearchTime => '연구 시간';

  @override
  String get researchFxDuelAtk => '결투 공격';

  @override
  String get researchFxDuelDef => '결투 방어';

  @override
  String get researchFxDuelHp => '결투 체력';

  @override
  String get researchFxInjuryTime => '부상 회복 시간';

  @override
  String get researchFxHuntCritDmg => '사냥 치명 피해';

  @override
  String get researchFxHuntRegen => '사냥 체력 회복';

  @override
  String get researchFxHuntEvade => '사냥 회피';

  @override
  String get researchFxHuntExp => '경험치 획득(방치 포함)';

  @override
  String get researchFxSkillCooldown => '스킬 쿨타임';

  @override
  String get researchFxForgeTime => '공방 등급업·초월 시간';

  @override
  String get researchFxStarTime => '별 강화 시간';

  @override
  String get researchFxPolishCost => '다듬기 비용';

  @override
  String get researchFxTraitChance => '혈통 특성 열림 확률';

  @override
  String get researchFxPotionChance => '성장물약 드롭 확률 · 10레벨마다 하루 한도 +1';

  @override
  String get researchFxSalvageMat => '분해·방생 재료';

  @override
  String get researchFxExchangeGain => '교환소 받는 양';

  @override
  String get researchFxGiftGold => '선물·일일보상 골드·재료';

  @override
  String get researchFxDuelCrit => '결투 치명 확률';

  @override
  String get researchFxDuelGrit => '탭 반격이 쉬워짐(문턱)';

  @override
  String get researchFxKillHeal => '처치 회복량';

  @override
  String get researchFxPetShare => '장착 펫 기여(공격·체력)';

  @override
  String abyssSporesGot(String n) {
    return '심연 포자 +$n';
  }

  @override
  String get researchTabAbyss => '심연';

  @override
  String get abyssSpores => '심연 포자';

  @override
  String get abyssLabInfo =>
      '심연 포자는 이번 주에 처음 깬 층의 보스와, 10층마다 처음 닿을 때 나와요. 심연 연구의 효과는 심연 안에서만 붙어요.';

  @override
  String get abyssLabLocked => '극한 최종 보스를 잡아 심연을 열면 연구할 수 있어요.';

  @override
  String get abyssLabSlotTitle => '심연 연구 칸';

  @override
  String get abyssLabSlotEmpty => '비어 있어요 — 아래에서 연구를 고르세요';

  @override
  String get abyssLabNoSpores => '심연 포자가 모자라요';

  @override
  String get researchFxAbyssShortcut => '새 주 시작 층(지난주 최고 층 대비, 10층 단위)';

  @override
  String get researchFxAbyssFastFloor => '심연 보스 도전까지 처치 수';

  @override
  String get researchFxMutationTame => '주간 변이의 불리한 효과';

  @override
  String get researchFxCrystalBonus => '심연 결정 획득';

  @override
  String get researchFxSporeBonus => '심연 포자 획득';

  @override
  String get researchFxAbyssIdleGold => '심연 방치 골드';

  @override
  String get upgradeRecommend => '추천';

  @override
  String upgradeFxHits(String from, String to) {
    return '몬스터 처치 $from대 → $to대';
  }

  @override
  String upgradeFxBoss(String from, String to) {
    return '보스 약 $from → $to';
  }

  @override
  String upgradeFxBite(String from, String to) {
    return '한 대 맞으면 $from% → $to%';
  }

  @override
  String upgradeFxGold(String from, String to) {
    return '골드 수입 +$from% → +$to%';
  }

  @override
  String upgradeFxXp(String from, String to) {
    return '경험치 +$from% → +$to%';
  }

  @override
  String upgradeFxBugs(String from, String to) {
    return '곤충 발견 +$from% → +$to%';
  }

  @override
  String upgradeFxMats(String from, String to) {
    return '재료 +$from% → +$to%';
  }

  @override
  String upgradeFxSec(String n) {
    return '$n초';
  }

  @override
  String upgradeFxMin(String n) {
    return '$n분';
  }

  @override
  String upgradeAwakenNext(String level) {
    return '각성 Lv.$level';
  }

  @override
  String upgradeAwakenToast(String name, String n) {
    return '각성! $name +$n레벨 덤';
  }

  @override
  String upgradeLuckyToast(String n) {
    return '대성공! +$n레벨 덤';
  }

  @override
  String upgradeAwakenInfo(String levels) {
    return '각성: Lv.$levels에 닿으면 레벨이 덤으로 붙어요.';
  }

  @override
  String bossLostRecommend(String name) {
    return '추천 강화: $name';
  }

  @override
  String get upgradeCapBreak => '한계 돌파';

  @override
  String upgradeCapNeed(String have, String need) {
    return '심연 결정이 모자라요 ($have/$need) — 심연 10층마다 받아요';
  }

  @override
  String upgradeCapOpened(String name, String n) {
    return '$name 상한 +$n레벨!';
  }

  @override
  String abyssCrystalsGot(String n) {
    return '심연 결정 +$n';
  }

  @override
  String abyssMutationTitle(String name) {
    return '이번 주 심연: $name';
  }

  @override
  String get abyssImprintTitle => '심연 각인';

  @override
  String get abyssImprintBody =>
      '심연 10층마다 받는 결정으로 영구 능력치를 올려요. 강화를 끝까지 찍은 줄은 결정으로 한계 돌파도 할 수 있어요.';

  @override
  String abyssCrystalsHave(String n) {
    return '보유 💠$n';
  }

  @override
  String abyssImprintLevel(String level, String pct) {
    return 'Lv.$level (+$pct%)';
  }

  @override
  String weekendEventBar(String name, String desc, String left) {
    return '🎉 $name · $desc · $left 남음';
  }

  @override
  String weekendHours(String n) {
    return '$n시간';
  }

  @override
  String get achievementsTitle => '업적 · 칭호';

  @override
  String get achievementsBody => '달성한 업적을 누르면 칭호로 달아요. 칭호는 상대 프로필에 보여요.';

  @override
  String get achievementsWearing => '다는 중';

  @override
  String get sizeRankButton => '크기 순위';

  @override
  String sizeRankTitle(String name) {
    return '$name 크기 순위';
  }

  @override
  String get sizeRankEmpty => '아직 기록이 없어요. 가장 큰 개체를 잡아 1위에 올라 보세요!';

  @override
  String get sizeRankOffline => '순위를 불러오지 못했어요. 연결을 확인해 주세요.';

  @override
  String sizeRankMine(String rank, String size) {
    return '내 순위 $rank위 · ${size}mm';
  }

  @override
  String get practiceNoReward => '연습이라 별·보상·부상이 없어요';

  @override
  String get practiceDuel => '연습 결투';

  @override
  String get practiceOffline => '연습 결투는 서버에 연결돼 있을 때만 할 수 있어요.';

  @override
  String get practiceCooldown => '연습 결투는 잠시 뒤에 다시 할 수 있어요.';

  @override
  String get practiceFailed => '상대의 방어팀을 불러오지 못했어요.';

  @override
  String get kotkTitle => '왕중왕전';

  @override
  String get kotkRulesTitle => '하드모드 규칙';

  @override
  String get kotkEntryTitle => '내 참가 곤충';

  @override
  String get leaderboardLoadFail => '순위를 불러오지 못했어요. 잠시 뒤 다시 시도해 주세요.';

  @override
  String kotkMinNote(String n) {
    return '참가 $n명 이상인 주에만 젤리·뱃지·왕관을 줘요(그보다 적으면 재료만).';
  }

  @override
  String get kotkPendingNote => '결과는 월요일 09시에 확정돼요(표본·보상 반영).';

  @override
  String kotkMinResult(String n) {
    return '이번 주는 참가가 $n명보다 적어 재료만 받았어요.';
  }

  @override
  String get notifKotkTitle => '왕중왕전 마감 임박';

  @override
  String get notifKotkBody => '이번 주 왕중왕전에 아직 참가하지 않았어요. 내일 09시에 마감돼요.';

  @override
  String get weeklyTitle => '지난주 기록';

  @override
  String get weeklySubtitle => '새 주가 시작됐어요!';

  @override
  String weeklyLevels(String n) {
    return '강화 $n레벨 올렸어요';
  }

  @override
  String weeklyLucky(String n) {
    return '강화 대성공 $n번';
  }

  @override
  String weeklyAwaken(String n) {
    return '각성 $n번';
  }

  @override
  String weeklyAbyss(String n) {
    return '심연 최고 $n층';
  }

  @override
  String get kotkRewardNone => '보상 없음';

  @override
  String get kotkWithdrawn => '참가를 취소했어요';

  @override
  String get kotkSpecimenOpen => '표본함 보기';

  @override
  String get kotkHallIn => '명예의 전당에 올랐어요!';

  @override
  String get kotkPetWarn => '지금 펫으로 장착 중이에요 — 지면 펫에서도 빠져요.';

  @override
  String beginnerHatchTag(String left, String min) {
    return '신규 혜택 $left번 남음 · 최대 $min분';
  }

  @override
  String badgeKotk(String round) {
    return '제$round회 왕중왕';
  }

  @override
  String kotkRound(String n) {
    return '제$n회';
  }

  @override
  String get kotkPreparing => '준비 중';

  @override
  String kotkPreparingBody(String m1, String d1, String m2, String d2) {
    return '제1회 왕중왕전은 $m1월 $d1일(월) 09시부터 참가를 받고, $m2월 $d2일(일) 09시에 결과가 나와요.';
  }

  @override
  String get kotkRewardsTitle => '성적 보상';

  @override
  String kotkRewardJelly(String n) {
    return '젤리 $n';
  }

  @override
  String kotkRewardPotion(String n) {
    return '성장물약 $n';
  }

  @override
  String kotkRewardFossil(String n) {
    return '화석 $n';
  }

  @override
  String kotkRewardElement(String n) {
    return '오행석 $n';
  }

  @override
  String kotkRewardTemper(String n) {
    return '기질석 $n';
  }

  @override
  String get kotkRewardChamp => '우승 곤충에 황금 왕관 · 대표 뱃지';

  @override
  String get kotkResultTitle => '왕중왕전 결과';

  @override
  String get kotkResultNone => '대진(상위 32마리)에 오르지 못했어요. 곤충은 그대로예요.';

  @override
  String get kotkResultRetired => '진 곤충은 표본이 되어 표본함으로 갔어요.';

  @override
  String get kotkResultChamp => '우승 곤충에 황금 왕관이 붙었어요!';

  @override
  String get kotkPreparingErr => '아직 준비 중이에요. 첫 회차부터 참가할 수 있어요.';

  @override
  String get kotkChampMark => '왕중왕';

  @override
  String get kotkRules =>
      '한 주에 곤충 1마리로 참가해요. 접수는 일요일 09시까지예요.\n전투력 상위 32마리가 토너먼트를 치러요. 2판을 먼저 이기면 올라가요.\n우승하지 못한 곤충은 표본이 돼요(준우승도). 결투·대회·펫·짝짓기·먹이에 다시 쓸 수 없어요.\n대진에 못 오른 곤충은 그대로예요. 표본은 채집함 칸을 차지하지 않아요.\n결과는 일요일 09시에 나오고, 표본과 보상은 월요일 09시에 확정돼요.\n16강 이상은 명예의 전당에 남아요.\n표본은 사냥할 때 공격과 체력을 조금씩 보태요.';

  @override
  String get kotkOpen => '접수 중 · 일요일 09시 마감';

  @override
  String get kotkClosedNow => '이번 주 접수가 끝났어요';

  @override
  String kotkCount(String n, String max) {
    return '참가 $n명 · 전투력 상위 $max마리가 대진에 올라요';
  }

  @override
  String kotkMine(String name) {
    return '내 참가: $name';
  }

  @override
  String get kotkEnter => '참가하기';

  @override
  String get kotkChange => '곤충 바꾸기';

  @override
  String get kotkWithdraw => '참가 취소';

  @override
  String get kotkPickTitle => '참가할 곤충';

  @override
  String get kotkConfirmTitle => '정말 참가할까요?';

  @override
  String kotkConfirmBody(String name) {
    return '참가 곤충: $name\n우승하지 못하면(준우승 포함) 이 곤충은 표본이 되어 결투·대회·펫·짝짓기·먹이에 다시 쓸 수 없어요. 되돌릴 수 없어요.\n대진(상위 32마리)에 못 오르면 그대로예요.';
  }

  @override
  String get kotkConfirmGo => '참가';

  @override
  String get kotkEntered => '왕중왕전에 참가했어요!';

  @override
  String get kotkFailed => '참가하지 못했어요. 잠시 뒤 다시 해 주세요.';

  @override
  String get kotkNoAdult => '참가할 수 있는 성충이 없어요.';

  @override
  String get kotkRetiredBug => '표본이 된 곤충은 다시 쓸 수 없어요.';

  @override
  String get kotkThisWeek => '이번 주 결과';

  @override
  String get kotkLastWeek => '지난주 결과';

  @override
  String get kotkBracket => '대진표 보기';

  @override
  String get kotkBye => '부전승';

  @override
  String kotkMyPlace(String place) {
    return '내 성적: $place';
  }

  @override
  String get kotkPlace1 => '우승';

  @override
  String get kotkPlace2 => '준우승';

  @override
  String kotkPlaceN(String n) {
    return '$n강';
  }

  @override
  String get kotkFinal => '결승';

  @override
  String get kotkHall => '명예의 전당 (16강 이상)';

  @override
  String get kotkHallEmpty => '아직 전시된 표본이 없어요.';

  @override
  String get kotkOffline => '왕중왕전을 불러오지 못했어요. 연결을 확인해 주세요.';

  @override
  String kotkResultToast(String place) {
    return '왕중왕전 결과: $place';
  }

  @override
  String get specimenBoxTitle => '표본함';

  @override
  String get specimenBoxBody =>
      '왕중왕전에서 진 곤충이 표본으로 잠들어 있어요. 채집함 칸을 차지하지 않고 출전도 못 하지만, 표본마다 사냥할 때 조금씩 힘을 보태요.';

  @override
  String get specimenBoxEmpty => '아직 표본이 없어요.';

  @override
  String get firstFreeInstant => '첫 1회 무료';

  @override
  String get growHowTitle => '강해지는 법';

  @override
  String growHowBody(String time) {
    return '지금 힘으로는 이 보스를 잡기 어려워요(약 $time). 아래를 챙기면 훨씬 빨라져요.';
  }

  @override
  String get growHowBuff => '버프 켜기 — 골드·공격이 크게 올라요';

  @override
  String get growHowMail => '편지함 — 선물·일일 보상 받기';

  @override
  String growHowUpgrade(String stat) {
    return '추천 강화: $stat';
  }

  @override
  String get growHowFight => '그래도 도전';

  @override
  String get giftArrivedToast => '🎁 깜짝 선물이 도착했어요! 3시간 안에 편지함에서 받으세요';

  @override
  String giftExpiringToast(int min) {
    return '🎁 깜짝 선물이 $min분 뒤에 사라져요 — 편지함에서 받으세요';
  }

  @override
  String get tourUpgrades =>
      '여기서 골드로 능력을 강화해요. \"추천\"이 붙은 줄부터 사면 가장 빨리 강해져요. 꾹 누르면 연속으로 사요.';

  @override
  String get tourStage =>
      '지금 있는 사냥터예요. 몬스터 100마리를 잡으면 보스에 도전할 수 있고, 보스를 잡으면 다음 사냥터가 열려요.';

  @override
  String get tourMission => '미션이에요. 다 채우면 눌러서 보상을 받아요.';

  @override
  String get tourNext => '다음';

  @override
  String get tourDone => '시작하기';

  @override
  String get tourSkip => '건너뛰기';

  @override
  String get missionGuideHunt => '가만히 두면 캐릭터가 몬스터를 잡아요. 화면을 톡톡 누르면 더 빨라요.';

  @override
  String get missionGuideUpgrade => '여기 강화 버튼을 누르면 채워져요. \"추천\"이 붙은 줄부터 사 보세요.';

  @override
  String get missionGuideForge => '모루를 누르면 화석 1개로 장비를 한 번 제련해요. 제련할 때마다 채워져요.';

  @override
  String get missionGuideBoss => '몬스터 100마리를 잡으면 여기서 보스에 도전할 수 있어요.';

  @override
  String upgradeFxSurvive(String from, String to) {
    return '몬스터에게 $from대 버텨요 → $to대';
  }

  @override
  String get tabTourEquipScene =>
      '캐릭터가 야생 곤충을 쫓아다니는 채집 놀이 화면이에요. 기회가 오면 눌러서 잡을 수 있어요.';

  @override
  String get tabTourEquipStats => '장비까지 더한 지금 능력치예요. 장비를 바꾸면 여기 숫자가 바로 바뀌어요.';

  @override
  String get tabTourEquipGrid => '장비 칸이에요. 칸을 누르면 지금 낀 장비와 능력치를 보고 바꿀 수 있어요.';

  @override
  String get tabTourEquipAnvil =>
      '모루를 누르면 화석 1개로 장비를 하나 만들어요. 만든 장비는 위에 쌓이고, 눌러서 끼거나 팔아요.';

  @override
  String get tabTourEquipGrade => '공방 등급을 올리면 더 좋은 등급의 장비가 나와요. 골드와 시간이 들어요.';

  @override
  String get tabTourEquipFilter => '필터 — 자동 제련 때 원하는 능력치·등급만 남기고 나머지는 저절로 팔아요.';

  @override
  String get tabTourEquipRush => '가속 — 젤리로 잠시 동안 제련이 빨라져요.';

  @override
  String get tabTourEquipAuto => '자동 — 켜 두면 화석이 있는 동안 저절로 제련해요.';

  @override
  String get tabTourStorageDex => '도감 — 지금까지 잡은 곤충 종류예요. 종류를 모으면 보상을 받아요.';

  @override
  String get tabTourStorageMats => '가진 재료예요. 강화·훈련·돌파 같은 곳에 써요.';

  @override
  String get tabTourStorageCap =>
      '채집함 칸이에요. 가득 차면 새 곤충이 들어오지 않아요 — 정리하거나 젤리로 늘려요.';

  @override
  String get tabTourStoragePets =>
      '장착한 펫이에요. 곤충을 펫으로 끼우면 사냥을 함께 하며 공격·체력을 올려 줘요.';

  @override
  String get tabTourStorageTools =>
      '정리 도구 — \"받을 희귀도\"로 낮은 곤충은 재료로 바로 바꾸고, \"자동 분해\"로 한 번에 정리해요.';

  @override
  String get tabTourStorageGrid =>
      '잡은 곤충이에요. 누르면 펫 장착, 먹이기(희귀도 올리기), 추출(양분·정수 모으기), 분해를 할 수 있어요.';

  @override
  String get tabTourStorageBreed =>
      '짝짓기 — 같은 종 수컷·암컷 성충으로 알을 얻어요. 부모의 속성·기질을 물려받아요.';

  @override
  String get tabTourStorageHatch =>
      '부화기 — 알이 자동으로 들어가 부화해요. 새로 부화한 곤충은 여기서 봐요.';

  @override
  String get tabTourBattleTicket =>
      '결투 티켓이에요. 결투 한 판에 1장 — 시간이 지나면 차고, 하루 몇 번은 무료로 충전해요.';

  @override
  String get tabTourBattleSquad =>
      '출전 곤충 3칸이에요. 성충을 넣어 팀을 짜요 — 순서대로 1·2·3판에 나가요.';

  @override
  String get tabTourBattleStart => '전투 시작 — 같은 리그에서 상대를 골라 결투해요. 이기면 별을 얻어요.';

  @override
  String get tabTourBattleRecovery => '회복실 — 결투에서 다친 곤충을 쉬게 해요(젤리로 바로 회복).';

  @override
  String get tabTourBattleTraining =>
      '훈련소 — 키운 만큼 생기는 훈련 포인트를 공격·방어·체력 등에 골라 찍어요.';

  @override
  String get tabTourBattleBoard =>
      '리그 순위표 — 매주 월요일에 새로 시작해요. 위쪽 20%는 올라가고 아래쪽 20%는 내려가요.';

  @override
  String get tabTourShopTop => '추천 상품이에요. 처음 사는 젤리 묶음은 2배로 받아요.';

  @override
  String get tabTourShopGacha =>
      '알 뽑기 — 젤리로 곤충 알을 뽑아요. 높은 등급이 잘 나오고, 여러 번 뽑으면 천장이 있어요.';

  @override
  String get tabTourShopExchange => '교환소 — 젤리를 골드·재료로 바꿔요.';

  @override
  String get tabTourSkillGacha => '스킬 뽑기 — 스킬 조각을 얻어요. 하루 한 번은 무료예요.';

  @override
  String get tabTourSkillSweep => '소탕 — 잡아 본 보스의 조각을 바로 받아요. 하루 3번 무료.';

  @override
  String get tabTourSkillGrade => '승급 — 남는 조각 10개를 한 등급 위 만능 조각 1개로 바꿔요.';

  @override
  String get tabTourSkillShards => '가진 스킬 조각이에요. 스킬을 열고 키우는 데 써요.';

  @override
  String get tabTourSkillSlots => '장착 칸이에요. 처음엔 2칸이고, 새 난이도에 갈 때마다 늘어나요.';

  @override
  String get tabTourSkillList =>
      '스킬 목록 — 눌러서 열고, 키우고, 장착해요. 장착하면 사냥 중에 저절로 써요.';

  @override
  String get tabTourFairyCompanion => '동행 요정이에요. 데리고 다니는 요정의 효과가 사냥에 붙어요.';

  @override
  String get tabTourFairyNest => '둥지 — 요정 알이 여기서 깨요. 둥지가 비면 다음 알이 스스로 들어가요.';

  @override
  String get tabTourFairyGacha => '요정 알 뽑기 — 젤리로 요정 알을 뽑아요.';

  @override
  String get tabTourFairyDex => '요정 도감 — 모은 요정 종류와 보상이에요.';

  @override
  String get tabTourFairyFeed => '먹이기 — 같은 종류 요정을 먹여 등급을 올려요.';

  @override
  String get tabTourFairyRelease =>
      '분해 — 필요 없는 요정을 요정 가루로 바꿔요. 가루로 요정 레벨을 올려요.';

  @override
  String get tabTourResearchCurrency => '연구에 드는 재료예요. 연구 샘플은 보스·정예를 잡으면 모여요.';

  @override
  String get tabTourResearchSlots =>
      '연구 칸이에요. 빈 칸을 누르면 추천 연구가 열려요. 끝난 연구는 바로 적용되고 결과를 보여 드려요.';

  @override
  String get tabTourResearchTabs => '연구 분야예요 — 사냥·육성·결투·장비·경제. 눌러서 분야를 바꿔요.';

  @override
  String get tabTourResearchTree =>
      '연구 목록 — 카드를 눌러 연구를 시작하거나 레벨을 올려요. 연구는 영구히 남아요.';

  @override
  String get tabTourResearchAbyss => '심연 — 극한을 깨면 열리는 심연 전용 연구예요. 심연 포자로 해요.';

  @override
  String get bugUpChip => '올리기';

  @override
  String nutGradeNeed(int need, int have) {
    return '필요한 정수 $need · 가진 정수 $have';
  }

  @override
  String get nutGradeShort => '정수가 모자라요. 같은 종 곤충을 추출하면 정수가 생겨요.';

  @override
  String nutRarityNeed(int need, int have) {
    return '다음 희귀도까지 양분 $need · 통에 있는 양분 $have';
  }

  @override
  String get nutRarityShort => '양분이 모자라요. 같은 종 곤충을 추출하면 양분이 생겨요.';

  @override
  String nutPutToNext(int n, String name) {
    return '양분 $n 넣기 → $name';
  }

  @override
  String nutPutAll(int n) {
    return '가진 양분 $n 모두 넣기';
  }

  @override
  String nutExtractFill(int n, String name) {
    return '같은 종 $n마리 추출해 넣기 → $name';
  }

  @override
  String get nutExtractFillHead => '함께 추출할 곤충';

  @override
  String nutPutDone(int n) {
    return '양분 $n개를 넣었어요';
  }

  @override
  String get extractAction => '추출';

  @override
  String get extractTitle => '추출하기';

  @override
  String extractBody(String name) {
    return '이 곤충은 사라지고, 그 가치가 $name 통에 들어가요. 나중에 같은 종 곤충에게 넣을 수 있어요.';
  }

  @override
  String extractGainNut(int n) {
    return '양분 +$n · 희귀도 올리기에 써요';
  }

  @override
  String extractGainEss(int n) {
    return '정수 +$n · 등급 올리기에 써요';
  }

  @override
  String get extractWarnHead => '이 곤충은 키운 곤충이에요. 추출하면 아래가 사라져요.';

  @override
  String extractDone(int nut, int ess) {
    return '추출했어요 · 양분 +$nut · 정수 +$ess';
  }

  @override
  String get extractPinned => '장착·부화·훈련·잠금 중인 곤충은 추출할 수 없어요';

  @override
  String get extractEgg => '알은 부화한 뒤에 추출할 수 있어요';

  @override
  String get disassembleBody => '분해하면 이 곤충은 사라지고 아래를 받아요.';

  @override
  String disassembleGainMat(int n) {
    return '재료 $n개 (키틴·미네랄·수액 중 하나)';
  }

  @override
  String disassembleGainJelly(int n) {
    return '젤리 +$n';
  }

  @override
  String get disassembleNoEssence => '분해하면 양분·정수는 생기지 않아요. 같은 종을 키우려면 추출하세요.';

  @override
  String bagSummary(int nut, int ess) {
    return '양분 $nut · 정수 $ess';
  }

  @override
  String extractVariantAgain(String name) {
    return '정말 이색 $name을(를) 추출할까요?\n이색은 되찾을 수 없어요.';
  }

  @override
  String researchBranchBonus(String cur, int next, String nextPct, int low) {
    return '분야 보너스 +$cur% · 모든 연구 Lv$next → +$nextPct% (지금 최저 Lv$low)';
  }

  @override
  String researchBranchBonusMax(String cur) {
    return '분야 보너스 +$cur% 적용 중 · 이 분야를 모두 완성했어요';
  }

  @override
  String get researchBranchBonusDuel =>
      '결투 능력치(공격·방어·체력·치명·근성)는 분야 보너스를 받지 않아요';

  @override
  String researchSheetBonus(String pct) {
    return '분야 보너스 +$pct% 포함';
  }

  @override
  String researchFxTough(String n) {
    return '버티는 힘 +$n%';
  }

  @override
  String researchFxNow(String fx) {
    return '지금 사냥터에서: $fx';
  }

  @override
  String get researchDoneTitle => '연구 완료!';

  @override
  String researchDoneLevel(String name, int lv) {
    return '$name Lv$lv';
  }

  @override
  String researchBranchStepUp(String branch, int lv, String pct) {
    return '$branch 분야의 모든 연구가 Lv$lv에 닿았어요! 분야 효과 +$pct%';
  }

  @override
  String researchThemeBar(String branch, String pct) {
    return '🔥 이번 주 연구 주제: $branch · 연구 시간 −$pct%';
  }

  @override
  String researchThemeLine(String branch, String pct) {
    return '이번 주 주제($branch) — 연구 시간 −$pct%';
  }

  @override
  String researchInspiredLine(String pct) {
    return '✨ 영감 — 이번 레벨 연구 시간 −$pct%';
  }

  @override
  String researchInspiredDone(int lv, String pct) {
    return '✨ 영감이 떠올랐어요! Lv$lv 연구 시간 −$pct%';
  }

  @override
  String get researchFxOnlineGold => '켜 둔 사냥 골드';

  @override
  String get researchFxInheritChance => '오행·기질 물려받기';

  @override
  String get researchFxFossilCost => '화석 비용';

  @override
  String get researchFxResearchCost => '연구 골드·재료 비용';

  @override
  String get researchFxDuelLeadAtk => '첫 출전 곤충 공격';

  @override
  String get researchFxDuelAnchorHp => '마지막 출전 곤충 체력';

  @override
  String get researchFxTraitDuelCrit => '혈통 특성 곤충 결투 치명';

  @override
  String get researchFxIdleMaterial => '방치 중 재료';

  @override
  String get researchDoctrineTitle => '갈림길 교리';

  @override
  String researchDoctrineHint(String hours) {
    return '짝마다 하나만 켤 수 있어요. 처음 고르면 바로 켜지고, 바꾸면 지금 교리가 꺼지고 $hours시간 뒤에 새 교리가 켜져요.';
  }

  @override
  String researchDoctrineLocked(String name, int level) {
    return '$name Lv$level에 열려요';
  }

  @override
  String get researchDoctrineOn => '켜짐';

  @override
  String researchDoctrineWaiting(String time) {
    return '$time 뒤 켜짐';
  }

  @override
  String get researchDoctrinePick => '고르기';

  @override
  String get researchDoctrineSwitchTitle => '교리 바꾸기';

  @override
  String researchDoctrineSwitchBody(String name, String hours) {
    return '$name(으)로 바꿀까요? 지금 교리는 바로 꺼지고 $hours시간 뒤에 $name이(가) 켜져요. 그동안 이 짝은 효과가 없어요.';
  }

  @override
  String get researchDoctrineSwitch => '바꾸기';

  @override
  String get researchDoctrineInstant => '바로 켜기';

  @override
  String get researchDoctrineFailed => '교리를 바꾸지 못했어요. 인터넷 연결을 확인하고 다시 해 주세요.';

  @override
  String get researchResonanceTitle => '공명';

  @override
  String researchResonanceNeeds(String a, String b, int level) {
    return '$a · $b 모두 Lv$level';
  }

  @override
  String get researchKeystoneTitle => '키스톤';

  @override
  String researchKeystoneNeed(int level, int low) {
    return '이 분야 연구를 모두 Lv$level 이상으로 올리면 열려요 (지금 가장 낮은 연구 Lv$low)';
  }

  @override
  String get researchKeystoneOpen => '열림';

  @override
  String get researchKeyAutoUpgradeDesc =>
      '켜 두면 골드가 모일 때마다 강화 패널의 추천 줄을 알아서 사요.';

  @override
  String get researchKeyBulkExtractDesc =>
      '추출 창에서 같은 종 곤충을 한 번에 추출할 수 있어요(보호·키운·이색·더 높은 희귀도는 빼요).';

  @override
  String get researchKeyDuelPresetsDesc => '결투 출전 편성을 3벌까지 저장해 두고 한 번에 불러와요.';

  @override
  String get researchKeyAutoStarDesc =>
      '켜 두면 별 재료가 다 모인 장비의 별 강화를 알아서 시작하고, 끝나면 받아요.';

  @override
  String get researchKeyAutoDailyDesc =>
      '켜 두면 점심·저녁 보상(한 번 더 받기까지)과 스킬 무료 뽑기·무료 보스 소탕을 열리는 대로 알아서 받아요(앱이 켜져 있을 때).';

  @override
  String get researchKeystoneOnLabel => '켜기';

  @override
  String get duelPresetTitle => '출전 프리셋';

  @override
  String get duelPresetHint => '누르면 불러오고, 길게 누르면 지금 편성을 저장해요';

  @override
  String duelPresetSaved(int n) {
    return '프리셋 $n에 저장했어요';
  }

  @override
  String duelPresetLoaded(int n) {
    return '$n번 프리셋을 불러왔어요';
  }

  @override
  String get duelPresetEmpty => '빈 프리셋이에요 — 길게 눌러 지금 편성을 저장하세요';

  @override
  String extractAllSame(int n) {
    return '같은 종 $n마리 모두';
  }

  @override
  String get extractAllTitle => '일괄 추출';

  @override
  String extractAllBody(String name, int n) {
    return '$name $n마리를 한 번에 추출할까요? 보호·키운·이색 곤충과 이 곤충보다 희귀도가 높은 곤충은 빼요.';
  }

  @override
  String extractAllDone(int n) {
    return '$n마리를 추출했어요';
  }

  @override
  String get researchFxSampleCost => '연구 샘플 비용';

  @override
  String get whatsNew29Extract =>
      '추출 — 곤충을 추출해 그 종의 양분 통·정수 통에 모아 두고, 곤충 상세의 \'올리기\'로 원할 때 희귀도·등급을 올려요';

  @override
  String get whatsNew29Lab =>
      '연구소 — 한 가지 연구를 고르게 올리면 가지 보너스 · 매주 바뀌는 연구 주제(시간 −20%) · 가끔 떠오르는 영감(시간 −50%)';

  @override
  String get whatsNew29Doctrine =>
      '갈림길 교리 — 분야마다 첫 짝은 연구 Lv5, 나머지는 Lv10에 열리는 10짝에서 하나씩 골라요(바꾸면 4시간 뒤 켜짐) · 다른 가지 두 연구가 Lv20 이면 공명';

  @override
  String get whatsNew29Keystone =>
      '키스톤 — 한 분야 연구를 모두 Lv15 로 올리면 자동 강화·일괄 추출·출전 프리셋·별 강화 자동 시작·매일 무료 자동 받기';

  @override
  String get whatsNew29Today =>
      '오늘 할 일 — 미션 칸 아래 버튼에서 점심·저녁 보상·미션·스킬 무료 뽑기·보스 소탕을 한 번에 받아요';

  @override
  String get whatsNew29Abyss =>
      '심연 연구 — 젤리로 바로 끝낼 수 있어요 · 대신 높은 레벨일수록 연구 시간이 더 길어졌어요';

  @override
  String get bugUpChipMax => '최고';

  @override
  String get rarityUpEgg => '알은 부화한 뒤에 희귀도를 올릴 수 있어요';

  @override
  String researchDoctrinePickBody(String name, String hours) {
    return '$name을(를) 켤까요? 나중에 다른 쪽으로 바꾸면 $hours시간 뒤에 켜져요.';
  }

  @override
  String get todayDailyTwice => '한 번 더 받기 포함';

  @override
  String get todayTitle => '오늘 할 일';

  @override
  String get todaySub => '매일 받는 것을 한곳에 모았어요. 버프는 직접 켜요.';

  @override
  String todayOpensAt(String h) {
    return '$h시에 열려요';
  }

  @override
  String get todayDone => '완료';

  @override
  String get todayInProgress => '진행 중';

  @override
  String get todaySkillDraw => '스킬 무료 뽑기';

  @override
  String get todaySweep => '무료 보스 소탕';

  @override
  String get todaySweepNoBoss => '보스를 한 번 잡으면 열려요';

  @override
  String todayBuffsOff(String n) {
    return '꺼진 버프 $n개';
  }

  @override
  String get todayBuffsGo => '켜러 가기';

  @override
  String get todayClaimedTitle => '모두 받았어요!';

  @override
  String todayShards(String n) {
    return '스킬 조각 $n개';
  }

  @override
  String get todayNothing => '지금 받을 것이 없어요';

  @override
  String todayAutoGot(String n) {
    return '매일 무료 $n개를 알아서 받았어요';
  }

  @override
  String offlinePassMissed(String gold) {
    return '곤충학자 패스였다면 골드 +$gold 더 받았어요 · 패스 보기';
  }

  @override
  String get shopFreeTitle => '오늘의 무료 선물';

  @override
  String get shopFreeTomorrow => '내일 다시 받을 수 있어요';

  @override
  String shopFreeGot(String what) {
    return '$what 받았어요!';
  }

  @override
  String get firstGiftTitle => '첫 결제 선물';

  @override
  String firstGiftBody(String what) {
    return '어떤 상품이든 처음 사면 함께 드려요: $what';
  }

  @override
  String firstGiftGot(String what) {
    return '첫 결제 선물도 함께 받았어요: $what';
  }

  @override
  String tierBonusTitle(String pct) {
    return '난이도 진입 기념! 젤리 팩 +$pct%';
  }

  @override
  String tierBonusLeft(String time) {
    return '남은 시간 $time';
  }

  @override
  String tierBonusLine(String n) {
    return '난이도 진입 기념! 젤리 +$n 더';
  }

  @override
  String get todayShopGo => '받으러 가기';

  @override
  String tierBonusNote(String hours, String pct) {
    return '난이도 진입 기념! 지금부터 $hours시간 동안 젤리 팩을 사면 젤리를 $pct% 더 받아요.';
  }

  @override
  String get storeNotYet => '아직 살 수 없어요';

  @override
  String fundBuyNow(String n) {
    return '지금 사면 바로 젤리 $n!';
  }

  @override
  String fundNext(String have, String next, String n) {
    return '모은 보스 $have마리 · $next마리에 젤리 $n';
  }

  @override
  String fundClaim(String n) {
    return '젤리 $n 받기';
  }

  @override
  String fundClaimed(String n) {
    return '성장 기금 젤리 $n개를 받았어요!';
  }

  @override
  String get fundAllDone => '기금을 모두 받았어요';

  @override
  String piggyNow(String n, String cap) {
    return '지금 쌓인 젤리 $n / $cap개 — 사면 모두 받아요';
  }

  @override
  String piggyFull(String n) {
    return '젤리 $n개 — 가득 찼어요! 지금 사야 다시 쌓여요';
  }

  @override
  String piggyLow(String n, String cap, String min) {
    return '지금 쌓인 젤리 $n / $cap개 · $min개부터 살 수 있어요';
  }

  @override
  String seasonTitle(String day, String max) {
    return '출석부 · $day/$max번 출석';
  }

  @override
  String get seasonCheckIn => '출석';

  @override
  String seasonChecked(String day) {
    return '$day번째 출석 보상을 받았어요!';
  }

  @override
  String seasonBacklog(String days, String n) {
    return '지금 출석 패스를 사면 이번 바퀴에 출석한 $days번 치 패스 보상(젤리 $n 포함)을 바로 받아요';
  }

  @override
  String get seasonNotOpen => '출석부가 열리면 살 수 있어요';

  @override
  String get jellyShortHaveLabel => '현재 보유 젤리';

  @override
  String get attendanceTitle => '출석부';

  @override
  String attendanceProgress(String day, String max) {
    return '출석 $day / $max번';
  }

  @override
  String get attendanceFreeCol => '무료 보상';

  @override
  String get attendancePassCol => '출석 패스 보상';

  @override
  String attendanceDay(String n) {
    return '$n번째';
  }

  @override
  String get attendanceCheckIn => '출석하기';

  @override
  String get attendanceDone => '오늘 출석 완료';

  @override
  String get attendanceShopCan => '오늘 출석하고 보상을 받으세요';

  @override
  String get attendanceShopDone => '오늘 출석 완료 · 내일 또 만나요';

  @override
  String get fundDetail => '보상 표 보기';

  @override
  String get fundDetailTitle => '성장 기금 보상 표';

  @override
  String fundDetailNote(String n, String max) {
    return '지금 모은 보스 $n마리. 사냥터 보스를 처음 잡을 때마다 한 마리씩 늘어요(난이도마다 따로, 모두 $max마리).';
  }

  @override
  String fundRowBoss(String n) {
    return '보스 $n마리';
  }

  @override
  String get fundGot => '받음';

  @override
  String get fundReady => '받을 수 있어요';

  @override
  String get fundInstant => '사면 바로';

  @override
  String get kotkBracketHint => '밀어서 옮기고, 두 손가락으로 크게·작게 볼 수 있어요';

  @override
  String get kotkBracketWhole => '전체 보기';

  @override
  String get kotkBracketZoom => '크게 보기';

  @override
  String attendanceRoundNote(String max) {
    return '하루 한 번 출석 · $max번을 채우면 처음부터 다시 돌아요. 마감이 없어서 빠진 날이 있어도 괜찮아요. 출석 패스는 지금 도는 한 바퀴에 적용돼요.';
  }

  @override
  String get todayClaimedOne => '받았어요!';

  @override
  String get attendanceRoundDone => '한 바퀴 완주! 다음 출석부터 새 바퀴가 시작돼요.';

  @override
  String get attendanceNewRoundTitle => '새 바퀴를 시작할까요?';

  @override
  String attendanceNewRoundBody(String n) {
    return '새 바퀴를 시작하면 지난 바퀴의 출석 패스 보상(젤리 $n 포함)은 더 받을 수 없어요. 받으려면 먼저 출석 패스를 사 주세요.';
  }

  @override
  String get attendanceNewRoundGo => '새 바퀴 시작';

  @override
  String attendancePassStrip(String max) {
    return '출석마다 젤리 + 추가 보상 · 한 바퀴($max번) 동안';
  }

  @override
  String jellyShortBonus(String n) {
    return '첫 구매 +$n';
  }

  @override
  String jellyShortTier(String n) {
    return '진입 기념 +$n';
  }

  @override
  String get whatsNew29Attendance =>
      '출석부 — 하루 한 번 출석하면 보상 · 28번이 한 바퀴이고 마감이 없어서 빠진 날이 있어도 괜찮아요';

  @override
  String get whatsNew29Shop =>
      '상점 — 오늘의 무료 선물 · 첫 결제 선물 · 새 난이도 진입 기념 48시간 젤리 팩 +30% · 성장 기금·젤리 저금통·출석 패스';

  @override
  String get whatsNew29Polish =>
      '편의 — 젤리가 모자랄 때 그 창에서 바로 구매 · 왕중왕전 대진표를 가지 모양 그림으로 · 아이콘과 창 그림 새 단장';

  @override
  String get shopSecToday => '오늘의 혜택';

  @override
  String get shopSecPick => '추천';

  @override
  String get shopSecSpend => '젤리로 사기';

  @override
  String get shopSecJelly => '젤리';

  @override
  String get shopSecPass => '패스';

  @override
  String get shopSecPack => '패키지';

  @override
  String get shopSecLook => '외형';

  @override
  String get skillFreePickBanner => '첫 스킬 무료! 일반 스킬 하나를 골라 바로 열어 보세요';

  @override
  String get skillFreePickGo => '무료로 열기';

  @override
  String skillFreePickTitle(String name) {
    return '$name 무료로 열기';
  }

  @override
  String get skillFreePickBody =>
      '첫 스킬은 일반 스킬 중 하나를 무료로 열 수 있어요. 한 번만 고를 수 있어요.';

  @override
  String get skillChainPop => '연계!';

  @override
  String skillChainFound(String a, String b) {
    return '새 연계를 찾았어요! $a → $b';
  }

  @override
  String skillGoalLeft(String name, String n) {
    return '목표 스킬 $name · 새 보스 $n마리만 더';
  }

  @override
  String skillGoalReady(String name) {
    return '목표 스킬 $name · 조각이 다 모였어요';
  }

  @override
  String get skillGoalHintTab => '스킬을 눌러 목표로 정하면, 보스를 처음 잡을 때 그 스킬 조각이 들어와요';

  @override
  String get skillGoalHint => '스킬 탭에서 목표 스킬을 정하면, 보스를 처음 잡을 때 그 스킬 조각이 들어와요';

  @override
  String get skillGoalSet => '목표로 정하기';

  @override
  String get skillGoalClear => '목표 풀기';

  @override
  String get skillGoalBadge => '목표';

  @override
  String skillGoalSetDone(String name) {
    return '이제 보스를 처음 잡으면 $name 조각이 들어와요';
  }

  @override
  String get skillErrGoalGrade => '이 등급은 더 높은 난이도에 가면 목표로 고를 수 있어요';

  @override
  String get skillSetHunt => '사냥 세트';

  @override
  String get skillSetBoss => '보스 세트';

  @override
  String get skillSetBossSame =>
      '지금은 보스전에서도 사냥 세트를 써요. 여기서 장착을 바꾸면 보스 세트가 따로 생겨요.';

  @override
  String get skillSetBossOwn => '보스전에 들어가면 이 세트로 바뀌어요';

  @override
  String get skillSetReset => '사냥 세트와 같게';

  @override
  String get skillOrderHint => '칸을 누르면 앞으로 옮겨요. 순서에 따라 연계가 생겨요.';

  @override
  String get skillChainsButton => '연계';

  @override
  String get skillChainsTitle => '스킬 연계';

  @override
  String get skillChainsBody =>
      '앞 칸 스킬을 쓴 다음 바로 뒤 칸 스킬이 한 번 강해져요. 자동 발동에서도 돼요. 터뜨린 연계는 여기에 적혀요.';

  @override
  String skillChainPower(String v) {
    return '위력 +$v%';
  }

  @override
  String skillChainDuration(String v) {
    return '지속 시간 +$v%';
  }

  @override
  String skillChainBlocked(String v, String n) {
    return '막은 한 대마다 위력 +$v% (최대 $n대)';
  }

  @override
  String skillChainMaterial(String v) {
    return '이 스킬로 잡은 몬스터의 재료 ×$v';
  }

  @override
  String skillAbyssWeekly(String names, String x) {
    return '이번 주 심연에서 강한 스킬: $names (×$x)';
  }

  @override
  String get skillForkPick => '갈림길 고르기';

  @override
  String skillForkAt(String lv) {
    return 'Lv.$lv 갈림길';
  }

  @override
  String skillForkLocked(String lv) {
    return 'Lv.$lv에 열려요';
  }

  @override
  String skillForkWait(String time) {
    return '$time 뒤에 켜져요';
  }

  @override
  String skillForkNote(String h) {
    return '처음 고르면 바로 켜지고, 나중에 바꾸면 무료지만 $h시간 뒤에 켜져요.';
  }

  @override
  String skillForkConfirm(String type, String h) {
    return '$type으로 바꿀까요? $h시간 동안 이 갈림길 효과가 없어요.';
  }

  @override
  String get skillForkChange => '바꾸기';

  @override
  String skillModPower(String v) {
    return '위력 +$v%';
  }

  @override
  String skillModBossPower(String v) {
    return '보스에게 위력 +$v%';
  }

  @override
  String skillModHuntPower(String v) {
    return '일반·정예 몬스터에게 위력 +$v%';
  }

  @override
  String skillModLonger(String v) {
    return '지속 시간 +$v%';
  }

  @override
  String skillModShorter(String v) {
    return '지속 시간 -$v%';
  }

  @override
  String skillModCooldown(String v) {
    return '쿨타임 -$v%';
  }

  @override
  String skillModTiming(String v) {
    return '직접 누를 때만 · 타이밍 보너스 ×$v';
  }

  @override
  String skillModReflect(String v) {
    return '반사 피해 ×$v';
  }

  @override
  String skillModRefund(String v) {
    return '쿨타임 환급 ×$v';
  }

  @override
  String skillModGuard(String v) {
    return '부활 뒤 $v초 동안 무적';
  }

  @override
  String skillModPets(String v) {
    return '곤충이 몇 마리든 $v마리로 계산';
  }

  @override
  String get skillModAutoReflect => '자동으로 써도 반사';

  @override
  String get skillTimeTitle => '타이밍 보너스 (직접 누를 때)';

  @override
  String skillTimeBossHp(String v) {
    return '보스 체력이 $v% 이하일 때';
  }

  @override
  String get skillTimeElite => '정예 몬스터일 때';

  @override
  String skillTimeEliteHp(String v) {
    return '정예 몬스터 체력이 $v% 이하일 때';
  }

  @override
  String skillTimeFresh(String v) {
    return '몬스터가 나온 뒤 $v초 안';
  }

  @override
  String skillTimePets(String v) {
    return '곤충 $v마리가 모두 서 있을 때';
  }

  @override
  String skillTimeWindow(String v) {
    return '몬스터가 물기 직전 $v초 안';
  }

  @override
  String skillTimePower(String v) {
    return '위력 ×$v';
  }

  @override
  String skillTimeDuration(String v) {
    return '지속 시간 ×$v';
  }

  @override
  String skillTimeReflect(String v) {
    return '피해를 되돌려 주고 쿨타임이 $v% 줄어요';
  }

  @override
  String get skillElementTitle => '첫 번째 곤충의 오행 덤';

  @override
  String get skillElementNone => '곤충을 장착하면 첫 번째 곤충의 오행에 따라 덤이 붙어요';

  @override
  String skillElementFire(String s) {
    return '$s초 동안 이어지는 피해';
  }

  @override
  String skillElementWater(String v) {
    return '최대 체력의 $v% 회복';
  }

  @override
  String skillElementWood(String v) {
    return '지속 시간 +$v%';
  }

  @override
  String skillElementWoodBurst(String v) {
    return '위력 +$v%';
  }

  @override
  String skillElementMetal(String s, String v) {
    return '$s초 동안 주는 피해 +$v%';
  }

  @override
  String skillElementEarth(String s, String v) {
    return '$s초 동안 받는 피해 -$v%';
  }

  @override
  String get skillTintTitle => '발동 효과 색';

  @override
  String get skillTintLocked => '최대 레벨이 되면 남는 조각으로 색을 바꿀 수 있어요';

  @override
  String skillTintNote(String n) {
    return '한 색에 조각 $n개 · 보이는 것만 바뀌고 힘은 그대로예요';
  }

  @override
  String skillTintConfirm(String name, String n) {
    return '$name 색을 조각 $n개로 살까요?';
  }

  @override
  String get skillTintDefault => '기본';

  @override
  String get skillDetailOpen => '자세히';

  @override
  String get guideSkillGoal =>
      '스킬 상세 창에서 목표 스킬을 정하면 보스를 처음 잡을 때 나오는 조각이 모두 그 스킬로 들어와요. 새 난이도에 갈수록 더 높은 등급을 목표로 고를 수 있어요.';

  @override
  String guideSkillFork(String h) {
    return '스킬이 Lv.5와 Lv.10이 되면 갈림길에서 둘 중 하나를 골라요. 바꾸는 건 무료지만 $h시간 뒤에 켜져요.';
  }

  @override
  String guideSkillChain(String n) {
    return '칸 순서도 중요해요. 앞 칸 스킬을 쓰면 바로 뒤 칸 스킬이 한 번 강해지는 연계가 $n가지 숨어 있어요. 보스 세트를 따로 짜 두면 보스전에 들어갈 때 저절로 바뀌어요.';
  }

  @override
  String get guideSkillTiming =>
      '스킬 버튼이 반짝일 때 직접 누르면 타이밍 보너스가 붙어요. 첫 번째 곤충의 오행에 따라 액티브 스킬에 덤이 붙고, 심연에서는 매주 스킬 두 개가 더 강해져요.';

  @override
  String get fairyHelper => '도우미 요정';

  @override
  String get fairyIsHelper => '도우미';

  @override
  String fairyHelperHint(String p) {
    return '능력치는 더하지 않고, 스킬만 $p% 위력으로 함께 써요.';
  }

  @override
  String fairyHelperLocked(String tier) {
    return '$tier 난이도부터';
  }

  @override
  String get fairyHelperEmpty => '도우미 정하기';

  @override
  String get fairyHelperSet => '도우미로 두기';

  @override
  String get fairyHelperUnset => '도우미 그만두기';

  @override
  String get fairyErrand => '심부름';

  @override
  String get fairyErrandSend => '심부름 보내기';

  @override
  String get fairyErrandGo => '보내기';

  @override
  String fairyErrandHint(String n) {
    return '쉬는 요정 $n마리를 보내면 선물을 가지고 돌아와요. 모두 잘하는 요정이면 더 많이 가져와요.';
  }

  @override
  String get fairyErrandBack => '돌아왔어요!';

  @override
  String get fairyErrandClaim => '받기';

  @override
  String fairyErrandGot(String items) {
    return '받았어요 · $items';
  }

  @override
  String fairyErrandPick(String n, String max) {
    return '요정 $n/$max';
  }

  @override
  String get fairyErrandAuto => '알아서 고르기';

  @override
  String get fairyErrandGood => '잘해요';

  @override
  String fairyErrandNeed(String n) {
    return '쉬는 요정이 $n마리 있어야 해요';
  }

  @override
  String fairyErrandReward(String items) {
    return '받을 것 · $items';
  }

  @override
  String fairyErrandStone(String n) {
    return '무작위 속성석 ×$n';
  }

  @override
  String fairyErrandAccel(String t, String n) {
    return '$t 가속기 ×$n';
  }

  @override
  String fairyErrandDust(String n) {
    return '요정 가루 ×$n';
  }

  @override
  String get fairyWish => '찾는 요정';

  @override
  String get fairyWishNone => '정하지 않음';

  @override
  String fairyWishHint(String p, String q) {
    return '다음에 둥지에 넣는 알부터 고른 요정이 $p% 확률로 나와요(정하지 않으면 $q%). 나머지 요정은 고르게 나와요.';
  }

  @override
  String get fairyNextEgg => '다음 알';

  @override
  String get fairyNextAuto => '빨리 깨는 알부터';

  @override
  String get fairyNextOff => '손으로 넣기';

  @override
  String get fairyNextNote => '전설 알은 예약했을 때만 스스로 들어가요.';

  @override
  String get fairyNextClear => '예약 풀기';

  @override
  String get fairyNextPut => '예약하기';

  @override
  String get fairyNestAuto => '다음 알 이어서 깨기';

  @override
  String get fairyNewAuto => '첫 요정이라 바로 함께 다녀요!';

  @override
  String get fairyNewNow => '지금 동행';

  @override
  String fairyBond(String n, String max) {
    return '유대 $n/$max';
  }

  @override
  String fairyBondNext(String t) {
    return '$t 더 함께 사냥하면 다음 단계';
  }

  @override
  String get fairyBondFull => '가장 친한 사이예요';

  @override
  String get fairyBondHint =>
      '힘은 오르지 않아요. 새 대사와 몸짓이 열리고, 끝까지 가면 이름을 지어 줄 수 있어요.';

  @override
  String get fairyNameGive => '이름 지어 주기';

  @override
  String fairyNameHint(String n) {
    return '최대 $n자 · 비우면 원래 이름';
  }

  @override
  String get fairyCastAuto => '스킬 알아서 쓰기';

  @override
  String get fairyCastAutoHint => '끄면 사냥 화면에서 요정을 눌러야 써요';

  @override
  String fairyTapBonus(String x, String when) {
    return '사냥 중 눌러 주면 ×$x · $when';
  }

  @override
  String fairyWhenSelfHp(String v) {
    return '내 체력이 $v% 이하일 때';
  }

  @override
  String get fairyWhenBig => '정예나 보스와 싸울 때';

  @override
  String get fairyWhenBoost => '화면을 두드려 빨라졌을 때';

  @override
  String get fairyWhenPets => '곤충이 모두 서 있을 때';

  @override
  String get fairyErrLocked => '아직 열리지 않았어요';

  @override
  String get fairyErrErrand => '심부름 간 요정이에요 — 돌아온 뒤에 할 수 있어요';

  @override
  String get fairyErrErrandBusy => '이미 심부름을 보냈어요';

  @override
  String get fairyErrBadCount => '요정 수를 맞춰 골라 주세요';

  @override
  String get notifFairyNestTitle => '요정이 깨어났어요!';

  @override
  String get notifFairyNestBody => '둥지에서 새 요정이 기다리고 있어요.';

  @override
  String get notifFairyErrandTitle => '요정들이 돌아왔어요!';

  @override
  String get notifFairyErrandBody => '심부름에서 가져온 선물을 받아 주세요.';

  @override
  String guideFairyFun(String x, String n, String tier, String p, String w) {
    return '사냥 화면에서 요정을 누르면 찬 스킬을 바로 쓰고, 순간이 맞으면 위력이 ×$x가 돼요. 함께 사냥할수록 유대가 쌓여 새 대사가 열려요. 쉬는 요정 $n마리는 심부름을 보낼 수 있고, $tier 난이도부터는 도우미 요정이 스킬을 $p% 위력으로 함께 써요. 찾는 요정을 정하면 그 요정이 $w% 확률로 나와요.';
  }

  @override
  String researchGoalName(String name) {
    return '목표 · $name';
  }

  @override
  String researchGoalNext(String n, String name) {
    return '앞으로 $n레벨 · 다음 연구 $name';
  }

  @override
  String researchGoalWait(String n) {
    return '앞으로 $n레벨 · 연구 중';
  }

  @override
  String get researchGoalReached => '목표에 닿았어요! 눌러서 보러 가요';

  @override
  String get researchGoalSet => '목표로 정하기';

  @override
  String get researchGoalClear => '목표 지우기';

  @override
  String get researchSlotPick => '추천 연구 보기';

  @override
  String researchShort(String list) {
    return '부족해요: $list';
  }

  @override
  String get researchModeTitle => '연구 방법';

  @override
  String get researchModeNormal => '보통';

  @override
  String get researchModeRush => '서두르기';

  @override
  String get researchModeCareful => '꼼꼼히';

  @override
  String researchModeHint(String t, String s) {
    return '시간 $t · 샘플 $s';
  }

  @override
  String researchNextLevel(String n) {
    return 'Lv$n 이어서';
  }

  @override
  String get researchNextRunning => '연구 중';

  @override
  String researchDoctrineNew(String branch) {
    return '새 교리를 고를 수 있어요 — $branch 목록 아래';
  }

  @override
  String get tabTourResearchExtras =>
      '한 분야를 키우면 목록 아래에서 더 열려요. 교리는 둘 중 하나를 고르고, 공명은 두 연구를 함께 키우면, 키스톤은 분야 전체를 키우면 켜져요.';

  @override
  String get guideResearchTitle => '연구소';

  @override
  String get guideResearchBody =>
      '연구는 한 번 올리면 영구히 남아요. 사냥·육성·결투·장비·경제 다섯 분야가 있고, 골드·재료·화석·연구 샘플과 시간이 들어요. 끝난 연구는 바로 적용되고, 연구소에 들어오면 결과를 보여 드려요.';

  @override
  String get guideResearchSamples =>
      '연구 샘플은 보스와 정예가 떨어뜨려요. 연구 칸은 처음에 1칸이고 극한과 심연에서 1칸씩 더 열려요(젤리로 미리 살 수도 있어요).';

  @override
  String guideResearchModes(String rt, String rs, String ct, String cs) {
    return '시작할 때 연구 방법을 골라요. 서두르기는 시간 $rt · 샘플 $rs, 꼼꼼히는 시간 $ct · 샘플 $cs예요.';
  }

  @override
  String guideResearchBonus(String theme, String steps) {
    return '매주 한 분야가 연구 주제가 되어 시간이 $theme 줄어요. 한 분야의 모든 연구가 Lv$steps에 닿을 때마다 그 분야 효과가 커져요(결투 능력치는 빼고).';
  }

  @override
  String guideResearchDoctrine(String lv, String hours) {
    return '교리는 둘 중 하나만 켜지는 갈림길이에요. 분야마다 첫 교리는 Lv$lv에 열려요. 다시 고르기는 무료지만 $hours시간 기다려요.';
  }

  @override
  String guideResearchKeystone(String r, String k) {
    return '공명은 서로 다른 분야의 두 연구를 모두 Lv$r까지 올리면 저절로 켜져요. 키스톤은 한 분야의 모든 연구가 Lv$k이면 열리고, 자동 강화 같은 편한 기능을 줘요. 교리와 키스톤은 목표로 정해 두면 다음에 할 연구를 알려 줘요.';
  }

  @override
  String get gradeUpReady => '등급 ↑';

  @override
  String gradeUpPotionTip(String n) {
    return '물약 $n개 넣기';
  }

  @override
  String get titleGotTitle => '새 칭호를 얻었어요!';

  @override
  String titleGotMore(String n) {
    return '다른 칭호 $n개도 얻었어요 — 내 프로필 → 업적에서 볼 수 있어요.';
  }

  @override
  String get titleWear => '바로 달기';

  @override
  String titleNearest(String name, String n, String goal) {
    return '곧 달성 · $name $n/$goal';
  }

  @override
  String wildWishNone(String pct) {
    return '찾는 곤충을 정하면 야생 알에서 $pct 확률로 나와요. 곤충을 눌러 정하세요.';
  }

  @override
  String wildWishOn(String name, String pct) {
    return '찾는 곤충 · $name (야생 알의 $pct)';
  }

  @override
  String get wildWishSet => '찾는 곤충으로 정하기';

  @override
  String get wildWishClear => '그만 찾기';

  @override
  String get wildWishLater => '보통 난이도부터 야생에 나와요';

  @override
  String get breedOrderTitle => '이번 주 짝짓기 주문';

  @override
  String breedOrderWant(String element, String temperament, String name) {
    return '$element · $temperament $name';
  }

  @override
  String get breedOrderHint =>
      '짝짓기로 낳아 성충까지 키우면 보상을 받아요. 곤충은 그대로 남아요. 부모 둘의 속성·기질이 같으면 자식도 똑같아요.';

  @override
  String get breedOrderClaim => '보상 받기';

  @override
  String get breedOrderDone => '이번 주 주문 완료! 월요일 9시에 새 주문이 와요.';

  @override
  String get breedOrderGot => '주문 보상을 받았어요!';

  @override
  String get abyssBlessingTitle => '심연 축복';

  @override
  String abyssBlessingBody(int n) {
    return '이번 주에 $n층을 깰 때마다 카드 한 장을 골라요. 이번 주 심연에서만 켜지고, 고른 카드는 바꿀 수 없어요.';
  }

  @override
  String abyssBlessingFloor(int floor) {
    return '$floor층 축복';
  }

  @override
  String abyssBlessingPending(int n) {
    return '심연 축복 $n장을 고를 수 있어요';
  }

  @override
  String abyssBlessingOwned(int n) {
    return '이번 주 축복 $n장';
  }

  @override
  String specimenBoxBonus(String now, String max, int cap) {
    return '표본의 기억: 사냥 공격·체력 +$now% (최대 +$max% · 표본 $cap마리)';
  }

  @override
  String boardFewAbyss(int n, int full) {
    return '이번 주 심연은 $n명 — $full명이 되면 순위 보상이 전부 나와요';
  }

  @override
  String boardFewAbyssNone(int n, int min) {
    return '이번 주 심연은 $n명 — $min명 미만이면 순위 보상이 없어요';
  }

  @override
  String get practiceCounted => '연습 결투도 오늘 결투로 셌어요 (별·부상은 없어요)';

  @override
  String get practiceCountsNow => '지금은 연습 결투도 결투 상자와 축제에 세요. 순위표에서 상대를 눌러 보세요.';

  @override
  String get battleNeedBugsHow => '알이 부화기에서 깨어 성충이 되면 결투에 나갈 수 있어요';

  @override
  String get battleGoStorage => '채집함에서 보기';

  @override
  String get todayGo => '가기';

  @override
  String get tierBonusOnlyUsed => '첫 구매 2배를 이미 받은 팩에 붙어요';

  @override
  String get gachaDrawFree => '1번 뽑기 · 첫 1회 무료';

  @override
  String get whatsNew31Guild => '길드가 열렸어요 — 길드를 만들거나 들어가 함께 키워요';

  @override
  String get whatsNew31Mission => '길드 미션 — 혼자 어려운 미션은 길드원 3명까지 도와줄 수 있어요';

  @override
  String get whatsNew31Boss => '길드 보스 — 길드원과 힘을 모아 쓰러뜨리고 길드 코인을 받아요';

  @override
  String get whatsNew31Shop => '출석·길드 상점·길드 버프·길드 선물로 매일 조금씩 더 강해져요';

  @override
  String get whatsNew31Chat => '채팅 자동 번역 — 다른 언어로 쓴 글도 내 언어로 보여요';

  @override
  String get whatsNew33Incubator => '부화기가 쉬고 있으면 이유를 알려 주고 바로 해결할 수 있어요';

  @override
  String get whatsNew33Tidy => '한 번에 정리 — 전부터 쌓인 곤충까지 정리해 채집함을 비워요';

  @override
  String get whatsNew33Chat => '채팅 — 차단한 사용자를 다시 풀 수 있고, 도배하면 잠시 채팅이 금지돼요';

  @override
  String get whatsNew32Abyss => '심연 재료가 크게 늘었어요 — 깊은 층일수록 더 많이 나와요';

  @override
  String get whatsNew32Idle => '꺼 둔 동안 모이는 재료도 사냥터를 따라 늘어나요';

  @override
  String get whatsNew32Mission => '극한에 가 봤다면 강화 미션을 무료로 바꿀 수 있어요';

  @override
  String get whatsNew30Hatch => '자동 부화 — 알이 저절로 들어가 부화해요. 새로 부화한 곤충은 한 번에 정리해요';

  @override
  String get whatsNew30Bugs =>
      '새 곤충 10종 · 이번 주 곤충 · 도감 세트 보너스 · 처음 잡은 보스가 알을 줘요';

  @override
  String get whatsNew30Boss => '월드 보스 — 매주 모두 함께 거대 보스를 공격하고 상자를 나눠 받아요';

  @override
  String get whatsNew30Festival => '숲 축제에서 도토리를 모으고, 하루 결투 3번으로 결투 상자를 열어요';

  @override
  String get whatsNew30Skill => '스킬 — 목표 스킬 · 타이밍 보너스 · 연계 · 갈림길 · 보스 세트';

  @override
  String get whatsNew30Fairy => '요정 — 심부름 · 유대 · 도우미 · 눌러서 쓰는 요정 스킬';

  @override
  String get whatsNew30Growth => '강화 갈림길 · 심연 축복 · 연구 방법과 목표 · 끝난 연구는 저절로 적용돼요';

  @override
  String get whatsNew30Change =>
      '바뀐 점 — 사냥에서 떨어지는 알이 줄었어요 · 선물과 하루 보상의 골드가 줄고 사냥터가 빨라졌어요 · 결투 연구 효과가 낮아지고 리그가 3개가 됐어요';

  @override
  String get guildGift => '선물';

  @override
  String get guildGiftTitle => '길드 선물함';

  @override
  String guildGiftNote(int max, int days) {
    return '길드원이 상점에서 유료 상품을 결제하면 모두에게 상자가 하나씩 와요. 하루 $max개까지, $days일 안에 받아 주세요.';
  }

  @override
  String guildGiftFrom(String name) {
    return '$name 님의 선물';
  }

  @override
  String get guildGiftAnon => '길드원의 선물';

  @override
  String get guildGiftMine => '내가 보낸 선물';

  @override
  String get guildGiftShowName => '이름 알리기';

  @override
  String get guildGiftHideName => '이름 숨기기';

  @override
  String get guildGiftEmpty => '아직 온 선물이 없어요';

  @override
  String get guildGiftClaim => '모두 받기';

  @override
  String get guildGiftNothing => '지금 받을 것이 없어요';

  @override
  String get guildGiftLimit => '오늘 몫은 다 받았어요';

  @override
  String guildPassNow(int n) {
    return '켜진 길드 패스 $n장';
  }

  @override
  String guildPassReady(String list) {
    return '받을 몫: $list';
  }

  @override
  String guildPassLeft(int d) {
    return '내 길드 패스 $d일 남음';
  }

  @override
  String guildPassBuy(String price) {
    return '길드 패스 사기 $price';
  }

  @override
  String get guildPassNeedGuild => '길드에 들어간 뒤에 살 수 있어요';
}
