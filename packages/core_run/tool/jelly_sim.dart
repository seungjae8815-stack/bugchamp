// 젤리(프리미엄 재화) 수급 감사 — "하루에 젤리가 몇 개 들어오나"를 JSON 으로 잰다.
//
// 왜 필요한가: 젤리 수도꼭지가 **아홉 군데**(일일보상·깜짝선물·미션·리그/시즌·
// 광고버프·분해·대회 회차보상·도감·사냥터 클리어)로 흩어져 있어, 하나씩 보면 다 적어 보이는데 합치면 IAP 최대
// 패키지(₩5,500 = 300젤리)를 이틀에 하나씩 공짜로 주는 상태가 된다.
// 손으로 더하면 반드시 틀리므로 실제 config 를 읽어 합산한다.
//
// 실행:
//   cd packages\core_run ; dart run tool/jelly_sim.dart
//   dart run tool/jelly_sim.dart --active=4 --ads=0
//
// ⚠️ 근사인 지점:
//  - 유저 행동(광고 시청 횟수·분해 습관)은 아래 상수로 가정한다. 상한을 재는 게
//    목적이라 "열심히 하는 유저"에 가깝게 잡았다.
//  - 리그/시즌은 주간 보상이라 7로 나눠 하루치로 환산한다.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:core_run/core_run.dart';

/// 하루 중 앱을 켜고 노는 시간(깜짝선물·분해가 이 시간에 비례한다).
double _activeHours = 2.0;

/// 광고를 얼마나 보는가(0.0 = 안 봄, 1.0 = 뜨는 대로 다 봄).
double _adRate = 1.0;

/// 처치 1회당 곤충 드롭 확률 × 곤충 감각(bugFind) 평균 배율.
/// balance_sim 의 처치 속도(스테이지 10~100 에서 시간당 약 900마리)와 함께 쓴다.
const _killsPerHour = 900.0;

/// 분해하는 비율 — 채집함이 100칸뿐이라 결국 대부분 분해하게 된다.
const _disassembleRate = 0.9;

/// 드롭 개체의 포텐셜 분포를 **직접 굴려** 얻는다.
///
/// ⚠️ 평균 포텐셜 하나로 계산하면 안 된다. 분해 젤리에 문턱
/// (`disassembleJellyMinPotential`)이 걸린 뒤로는 **분포의 꼬리**(4~5성)만
/// 젤리를 주므로, 평균(≈1.8)을 넣으면 기여가 통째로 0으로 나온다.
/// 롤 식은 `IndividualBug.roll` 호출부와 같아야 한다: `1 + floor(r1*r2*4)`.
double _avgDisassembleJelly(PetConfig pets) {
  final rng = Random(20260815); // 고정 seed — 돌릴 때마다 값이 흔들리면 못 쓴다
  var sum = 0.0;
  const n = 200000;
  for (var i = 0; i < n; i++) {
    final p = (1 + (rng.nextDouble() * rng.nextDouble() * 4).floor()).clamp(
      1,
      5,
    );
    sum += pets.disassembleJelly(p);
  }
  return sum / n;
}

/// 도달 리그(승급·시즌 보상 규모). `--league=` 로 바꾼다.
String _leagueId = 'diamond';

/// 대회 회차에서 이 유저가 드는 순위(0 = 순위권 밖·참가만). `--event-rank=` 로 바꾼다.
/// 기본값은 **젤리를 받는 마지막 순위**(10위) — 그 사람이 받는 양이 곧
/// 넓게 퍼지는 양이다. 11위 이하는 참가 재료만 받아 젤리가 0 이다.
int _eventRank = 10;

/// 결투 시즌 순위(0 = 순위권 밖). `--pvp-rank=` 로 바꾼다. 기본값은 대회와 같은 이유로
/// **젤리를 받는 마지막 순위**(10위) — 그 사람이 받는 양이 곧 넓게 퍼지는 양이다.
/// ⚠️ 한 주에 10명뿐이라 대부분의 유저는 0 이다(`--pvp-rank=0` 으로 본다).
int _pvpRank = 10;

/// 심연 주간 순위(0 = 순위권 밖 · 심연을 안 여는 유저 포함). `--abyss-rank=` 로 바꾼다.
/// 극한을 깬 유저만 해당한다 — 90일 표의 끝(극한 최종 보스) 이후의 수입이다.
int _abyssRank = 10;

/// 왕중왕전 주간 성적(1 우승 · 2 준우승 · 4 4강 · 8 · 16, 0 = 상위 4 밖). `--kotk-place=`. 젤리는 상위 4명뿐(2026-11-12).
int _kotkPlace = 0;

/// 길드 보스 주간 순위(같은 티어 길드끼리, 0 = 순위 밖·길드 없음). `--guild-boss-rank=`.
/// 기본값은 다른 순위와 같은 이유로 **젤리를 받는 마지막 순위**(10위).
int _guildBossRank = 10;

/// 길드전 결과(`win` · `lose` · `none`)와 티어. `--guild-war=` · `--guild-tier=`.
/// 기본 = 브론즈 승리(가장 흔한 "받는" 경우). 패배는 절반.
String _guildWar = 'win';
String _guildTier = 'bronze';

/// 미션 순환 티어(보상이 `rewardGrowth^claims` 로 자라므로 진행도에 따라 커진다).
/// `--mission-tier=` 로 바꾼다.
int _missionClaims = 20;

void main(List<String> args) {
  for (final a in args) {
    final m = RegExp(r'^--([a-z-]+)=(.+)$').firstMatch(a);
    if (m == null) continue;
    switch (m.group(1)) {
      case 'active':
        _activeHours = double.parse(m.group(2)!);
      case 'ads':
        _adRate = double.parse(m.group(2)!);
      case 'league':
        _leagueId = m.group(2)!;
      case 'event-rank':
        _eventRank = int.parse(m.group(2)!);
      case 'pvp-rank':
        _pvpRank = int.parse(m.group(2)!);
      case 'abyss-rank':
        _abyssRank = int.parse(m.group(2)!);
      case 'kotk-place':
        _kotkPlace = int.parse(m.group(2)!);
      case 'guild-boss-rank':
        _guildBossRank = int.parse(m.group(2)!);
      case 'guild-war':
        _guildWar = m.group(2)!;
      case 'guild-tier':
        _guildTier = m.group(2)!;
      case 'mission-tier':
        _missionClaims = int.parse(m.group(2)!);
    }
  }

  Map<String, dynamic> load(String name) =>
      jsonDecode(File('../app/assets/data/$name').readAsStringSync())
          as Map<String, dynamic>;

  final daily = DailyConfig.fromJson(load('daily.json'));
  final gifts = GiftConfig.fromJson(load('gifts.json'));
  final missions = MissionConfig.fromJson(load('missions.json'));
  final battle = BattleConfig.fromJson(load('battle.json'));
  final pets = PetConfig.fromJson(load('pets.json'));
  final buffs = BuffConfig.fromJson(load('buffs.json'));
  final iap = IapConfig.fromJson(load('iap.json'));
  final research = ResearchConfig.fromJson(load('research.json'));
  final event = EventConfig.fromJson(load('event.json'));
  final dex = DexConfig.fromJson(load('dex.json'));
  final roadmap = RoadmapConfig.fromJson(load('roadmap.json'));
  final run = RunConfig.fromJson(load('run_config.json'));
  final guild = GuildConfig.fromJson(load('guild.json'));

  final rows = <({String name, double perDay, String note})>[];

  // ── 1. 일일보상 — 고정. 하루 한 번씩.
  final dailyJelly = daily.rewards.fold<int>(0, (a, r) => a + r.jelly);
  rows.add((
    name: '일일보상',
    perDay: dailyJelly.toDouble(),
    note: '${daily.rewards.length}회 고정',
  ));

  // ── 2. 깜짝선물 — 접속 중 평균 간격마다 1개, 가중 평균 젤리.
  final totalWeight = gifts.tiers.fold<double>(0, (a, t) => a + t.weight);
  final avgGiftJelly = totalWeight <= 0
      ? 0.0
      : gifts.tiers.fold<double>(0, (a, t) => a + t.weight * t.jelly) /
            totalWeight;
  final avgIntervalSec = (gifts.intervalMinSec + gifts.intervalMaxSec) / 2;
  final giftsPerDay = _activeHours * 3600 / avgIntervalSec;
  // 무료 2배는 하루 [freeDoubleDaily] 회뿐이다(2026-08-20 — 1회).
  // 예전처럼 전량 ×2 로 세면 무과금 수입이 두 배 가까이 과대계상된다.
  // 무제한 2배는 패스 몫이라 아래 "패스 보유자" 줄에서 따로 본다.
  final freeDoubles = gifts.freeDoubleDaily.toDouble().clamp(0, giftsPerDay);
  // ⚠️ 배수를 **설정에서 읽는다.** 예전엔 "+1개분"으로 2배를 암묵적으로 넣어
  // 뒀는데, 2026-09-18 에 골드·재료 배수가 2~4 랜덤이 되면서 젤리만 따로
  // 고정됐다(`adMultiplierJelly`). 암묵적으로 두면 그 값을 올렸을 때 이 표가
  // **조용히 틀린다** — 젤리 수도꼭지는 조용히 틀리는 게 가장 나쁘다(§2.6).
  final jellyMult = gifts.adMultiplierJelly.clamp(1, 1 << 10);
  // 그날 첫 2배에만 붙는 젤리(2026-09-28, `doubleJellyFor`). 패스 보유자도 하루 1회라
  // 무과금과 같은 몫이다 — 선물을 하루 한 개라도 받으면 붙는다.
  final firstDoubleJelly = gifts.doubleJellyMax <= 0 || giftsPerDay < 1
      ? 0.0
      : (gifts.doubleJellyMin.clamp(1, 1 << 10) + gifts.doubleJellyMax) / 2;
  rows.add((
    name: '깜짝선물',
    perDay:
        (giftsPerDay + freeDoubles * (jellyMult - 1)) * avgGiftJelly +
        firstDoubleJelly,
    note:
        '${giftsPerDay.toStringAsFixed(1)}개/일 × 평균 '
        '${avgGiftJelly.toStringAsFixed(2)} + 무료 $jellyMult배 '
        '${freeDoubles.toStringAsFixed(0)}회'
        ' + 첫 2배 젤리 ${gifts.doubleJellyMin}~${gifts.doubleJellyMax}'
        '(평균 ${firstDoubleJelly.toStringAsFixed(1)})',
  ));

  // ── 3. 미션 — 젤리 보상 미션의 현재 티어값 × 하루 받는 횟수.
  //      2026-10-10: 목표 상한(사냥 1,000마리)으로 한 바퀴가 온라인 사냥 약 45분이 돼 활동 2시간이면 2바퀴를 넘는다 →
  //      하루 한도(`jellyPerDay`)까지 받는다고 잡는다(한도가 없는 미션은 예전처럼 1회전/일).
  var missionJelly = 0.0;
  final perDayNotes = <String>[];
  for (final d in missions.missions) {
    if (d.reward != 'jelly') continue;
    final times = d.jellyPerDay > 0 ? d.jellyPerDay : 1;
    missionJelly += d.rewardAt(_missionClaims) * times;
    perDayNotes.add(
      '${d.id} ${d.jellyPerDay > 0 ? '하루 한도 $times번' : '1회전/일 가정'}',
    );
  }
  rows.add((
    name: '미션',
    perDay: missionJelly,
    note: '$_missionClaims티어 · ${perDayNotes.join(', ')}',
  ));

  // ── 4. 리그 승급 + 시즌 종료 — 주간이라 7로 나눈다.
  // 승급 보상은 **한 번씩만** 받는다(도달 리그까지 누적). 시즌 종료는 매주.
  var promo = 0;
  var reached = false;
  for (final lg in battle.leagues) {
    promo += lg.rewardJelly;
    if (lg.id == _leagueId) {
      reached = true;
      break;
    }
  }
  if (!reached) {
    stderr.writeln('알 수 없는 리그: $_leagueId');
    exit(2);
  }
  final seasonEnd =
      (battle.leagues.firstWhere((l) => l.id == _leagueId).rewardJelly *
              battle.seasonRewardMult)
          .round();
  // ⚠️ 승급 보상은 **계정당 한 번**이다(`claimedLeagues` 는 시즌 리셋에서
  // 초기화되지 않는다). 하루치로 나눠 상시 수입에 넣으면 과대계상된다 —
  // 반복되는 건 시즌 종료 보상뿐이다.
  rows.add((
    name: '시즌 종료',
    perDay: seasonEnd / 7,
    note: '$_leagueId $seasonEnd젤리 (주간 → ÷7) · 승급 $promo 는 1회성이라 제외',
  ));

  // ── 4b. 결투 시즌 **순위** 보상(2026-09-28) — 주간, 10위까지만.
  // 리그 등급 보상에서 젤리를 뺀 대신 여기로 옮겼다. 등급은 도달한 사람 전원이
  // 매주 받지만 순위는 한 주에 10명뿐이다.
  // 리그마다 차등(2026-09-29) — `--league=` 리그의 표로 준다.
  final pvpRankJelly = battle.seasonRankJelly(_pvpRank, league: _leagueId);
  rows.add((
    name: '결투 순위',
    perDay: pvpRankJelly / 7,
    note: _pvpRank <= 0 ? '순위권 밖 — 0' : '$_pvpRank위 $pvpRankJelly젤리 (주간 → ÷7)',
  ));

  // ── 4c. 심연 주간 순위(2026-09-28) — 극한 이후, 10위까지만. 층 보상에는 젤리가 없다(무한 통로).
  final abyssJelly = run.abyss.rankJelly(_abyssRank);
  rows.add((
    name: '심연 순위',
    perDay: abyssJelly / 7,
    note: _abyssRank <= 0
        ? '순위권 밖(또는 극한 전) — 0'
        : '$_abyssRank위 $abyssJelly젤리 (주간 → ÷7, 극한 이후)',
  ));

  // ── 4c2. 왕중왕전 주간 성적(2026-11-12) — 젤리는 상위 4명(우승 50 · 준우승 30 · 4강 10). 지면 곤충이 표본으로 소모된다.
  final kotkJelly = _kotkPlace <= 0
      ? 0
      : (battle.kotk.rewardFor(_kotkPlace)?.jelly ?? 0);
  rows.add((
    name: '왕중왕전',
    perDay: kotkJelly / 7,
    note: _kotkPlace <= 0
        ? '상위 4 밖 — 0 (재료만)'
        : '$_kotkPlace등 $kotkJelly젤리 (주간 → ÷7)',
  ));

  // ── 4d. 길드 보스 주간 순위(1.0.15) — 같은 티어 10위까지, 그 주에 공격한 길드원 한 명당.
  // 보스 공격·처치·미션·출석·상점에는 젤리가 없다(무한 통로).
  final gBossJelly = guild.boss.rankJelly(_guildBossRank);
  rows.add((
    name: '길드 보스 순위',
    perDay: gBossJelly / 7,
    note: _guildBossRank <= 0
        ? '순위 밖(또는 길드 없음) — 0'
        : '$_guildBossRank위 $gBossJelly젤리 (주간 → ÷7)',
  ));

  // ── 4e. 길드전(1.0.15) — 주 1회, 티어별 · 승리 100% / 패배 50%(사장님 확정).
  final gTier = guild.war.tierById(_guildTier) ?? guild.war.tierOf(0);
  final gWarJelly = switch (_guildWar) {
    'win' => gTier.jelly,
    'lose' => (gTier.jelly * guild.war.loseShare).round(),
    _ => 0,
  };
  rows.add((
    name: '길드전',
    perDay: gWarJelly / 7,
    note: _guildWar == 'none'
        ? '참가 안 함 — 0'
        : '${gTier.id} $_guildWar $gWarJelly젤리 (주간 → ÷7)',
  ));

  // ── 5. 광고 버프 — 버프 1회당 젤리 1개(코드 상수). 누적 상한까지 볼 수 있다.
  final buffAdsPerDay = buffs.durationSeconds <= 0
      ? 0.0
      : buffs.maxSeconds / buffs.durationSeconds;
  rows.add((
    name: '광고 버프',
    perDay: buffAdsPerDay * _adRate * buffs.adJelly,
    note:
        '${buffAdsPerDay.toStringAsFixed(0)}회/일(누적상한) × '
        '${buffs.adJelly}젤리 × 시청률 $_adRate',
  ));

  // ── 6. 분해 — **곤충은 무한히 나온다.** 여기가 가장 큰 수도꼭지가 되기 쉽다.
  final bugsPerDay = _activeHours * _killsPerHour * 0.03;
  final perBug = _avgDisassembleJelly(pets);
  rows.add((
    name: '분해',
    perDay: bugsPerDay * _disassembleRate * perBug,
    note:
        '${bugsPerDay.toStringAsFixed(0)}마리/일 × 분해율 $_disassembleRate '
        '× ${perBug.toStringAsFixed(2)}젤리(포텐셜 분포 실측, '
        '문턱 ${pets.disassembleJellyMinPotential}성)',
  ));

  // ── 7. 대회(왕충 선발대회) 회차 보상 — **순위에 따라 사람마다 다르다.**
  //
  // ⚠️ 하나의 숫자로 말하면 안 된다. 상위 3위와 100위의 차이가 6배다.
  // `--event-rank=` 로 재고, 기본값은 "젤리를 받는 마지막 순위"(10위)다 —
  // 그 사람이 받는 양이 곧 **넓게 퍼지는 양**이기 때문이다.
  // ⚠️ 11위 이하는 젤리가 0 이다(참가 보상은 재료뿐 — §2.6).
  final eventTier = event.tierForRank(_eventRank);
  final roundDays = event.startsAt != null && event.endsAt != null
      ? event.endsAt!.difference(event.startsAt!).inHours / 24
      : event.roundDays.toDouble();
  final eventJelly = (eventTier?.jelly ?? 0) / (roundDays <= 0 ? 1 : roundDays);
  rows.add((
    name: '대회 보상',
    perDay: eventJelly,
    note: _eventRank <= 0
        ? '참가만(젤리 없음 — 참가는 회차마다 반복되는 통로다)'
        : '$_eventRank위 ${eventTier?.jelly ?? 0}젤리 '
              '(${roundDays.toStringAsFixed(0)}일 회차 → ÷${roundDays.toStringAsFixed(0)})',
  ));

  // ── 8. 도감 마일스톤(발견·정복·보스 수집) — **유한**하다(종 20·보스 44 가 끝).
  // 무한 통로는 아니지만 총량이 크면 초반 수입을 부풀리므로 90일 환산으로 같이 본다.
  final dexJelly = [
    ...dex.discoverMilestones,
    ...dex.conquerMilestones,
    ...dex.bossMilestones,
    ...dex.variantMilestones,
  ].fold<int>(0, (a, m) => a + m.jelly);
  const dexDays = 90; // 극한 최종 보스까지의 설계 기간(CLAUDE.md §2.4)
  rows.add((
    name: '도감(일회성)',
    perDay: dexJelly / dexDays,
    note: '발견·정복·보스·이색 마일스톤 합 $dexJelly젤리 — 계정당 1회, 90일 환산(÷$dexDays)',
  ));

  // ── 8-2. 신규 7일 미션(2026-12-26) — 계정당 1회. 90일로 나눠 함께 본다.
  final newbieJelly = missions.newbie.days.fold<int>(
    0,
    (a, d) => a + d.grant.jelly,
  );
  rows.add((
    name: '신규 7일(일회성)',
    perDay: newbieJelly / dexDays,
    note: '합 $newbieJelly젤리 — 새 계정만 1회, 90일 환산(÷$dexDays)',
  ));

  // ── 9. 사냥터 첫 클리어(roadmap.json → rewardJelly) — **유한**하지만 **난이도마다 따로** 받는다.
  //
  // 기록 키가 난이도별(`chapterClearKey` → `w3@2`)이라 같은 사냥터를 난이도 수만큼 받는다.
  // 2026-09-28 까지 이 장부에서 빠져 있었다 — 넣고 재 보니 단일 출처로 가장 컸다.
  // 도감과 같은 90일 환산(설계 기간 안에 네 난이도를 다 깬다는 가정).
  final chapterJelly = roadmap.chapters.fold<int>(
    0,
    (a, c) => a + c.rewardJelly,
  );
  final tierCount = run.zoneTiers.length;
  rows.add((
    name: '사냥터 클리어',
    perDay: chapterJelly * tierCount / dexDays,
    note:
        '사냥터 ${roadmap.chapters.length}개 합 $chapterJelly젤리 × 난이도 $tierCount'
        ' = ${chapterJelly * tierCount} — 계정당 1회, 90일 환산(÷$dexDays)',
  ));

  final total = rows.fold<double>(0, (a, r) => a + r.perDay);

  stdout.writeln('── 가정 ──');
  stdout.writeln(
    '  활동 ${_activeHours}h/일 · 광고 시청률 $_adRate · 리그 $_leagueId · 대회 $_eventRank위'
    ' · 결투 $_pvpRank위 · 심연 $_abyssRank위 · 왕중왕전 $_kotkPlace등'
    ' · 길드 보스 $_guildBossRank위 · 길드전 $_guildTier $_guildWar',
  );
  stdout.writeln('');
  stdout.writeln('── 젤리 수급(하루) ──');
  stdout.writeln('  ${'출처'.padRight(10)} | ${'젤리/일'.padLeft(8)} | 비중 | 근거');
  rows.sort((a, b) => b.perDay.compareTo(a.perDay));
  for (final r in rows) {
    final pct = total <= 0 ? 0.0 : r.perDay / total * 100;
    stdout.writeln(
      '  ${r.name.padRight(10)} | ${r.perDay.toStringAsFixed(1).padLeft(8)} |'
      ' ${pct.toStringAsFixed(0).padLeft(3)}% | ${r.note}',
    );
  }
  stdout.writeln(
    '  ${'합계'.padRight(10)} | ${total.toStringAsFixed(1).padLeft(8)} |',
  );
  stdout.writeln('');

  // ── IAP 대비 — 공짜로 주는 젤리가 최대 패키지 몇 개어치인가.
  stdout.writeln('  ※ 승급 보상 $promo젤리는 **계정당 1회**라 위 합계에 없다(첫 도달 시 일시금).');
  stdout.writeln('');

  // ── 패스 보유자 — **여기가 오래 비어 있었다.**
  //
  // 시뮬이 무과금만 재고 있어서, 패스가 매일 주는 젤리가 어느 장부에도
  // 안 잡혔다. §2.6 이 "손으로 더하면 반드시 틀린다"고 경고한 자리에 도구
  // 자체가 빠져 있던 셈이다(2026-08-18 발견).
  final passJelly = iap.passDailyJelly.toDouble();
  final passTotal = total + passJelly;
  stdout.writeln('── 패스 보유자 ──');
  stdout.writeln(
    '  무과금 ${total.toStringAsFixed(1)} + 패스 일일 ${passJelly.toStringAsFixed(0)}'
    ' = ${passTotal.toStringAsFixed(1)} 젤리/일',
  );
  final passProd = iap.products.where((p) => p.type == IapType.pass);
  for (final p in passProd) {
    final per = iap.passDurationDays * iap.passDailyJelly;
    if (per <= 0) continue;
    stdout.writeln(
      '  ${p.id}: ₩${p.priceKrw} / ${iap.passDurationDays}일 = $per젤리'
      ' → ₩${(p.priceKrw / per).toStringAsFixed(1)}/젤리',
    );
  }
  stdout.writeln('');

  stdout.writeln('── IAP 대비(이게 핵심 지표) ──');
  // 젤리 팩의 **단가**가 패스보다 비싸면 아무도 팩을 안 산다 — 매출 상한이
  // 패스 가격에 묶인다. 그래서 단가를 나란히 찍는다.
  double? cheapestPack;
  for (final p in iap.products) {
    final j = p.grant.jelly;
    if (j <= 0) continue;
    final unit = p.priceKrw / j;
    if (p.type == IapType.jelly) {
      cheapestPack = (cheapestPack == null || unit < cheapestPack)
          ? unit
          : cheapestPack;
    }
    final days = total <= 0 ? double.infinity : j / total;
    stdout.writeln(
      '  ${p.id.padRight(16)} ₩${p.priceKrw.toString().padLeft(6)} = '
      '${j.toString().padLeft(5)}젤리 → ₩${unit.toStringAsFixed(1)}/젤리'
      ' · 공짜로 모으는 데 ${days.toStringAsFixed(1)}일',
    );
  }
  final passUnit = iap.passDurationDays * iap.passDailyJelly > 0
      ? (passProd.isEmpty
            ? null
            : passProd.first.priceKrw /
                  (iap.passDurationDays * iap.passDailyJelly))
      : null;
  if (cheapestPack != null && passUnit != null) {
    final verdict = passUnit < cheapestPack
        ? '⚠️ 패스가 더 싸다 → 젤리 팩이 안 팔린다(매출 상한이 패스에 묶임)'
        : 'OK — 팩이 패스보다 싸거나 비슷하다';
    stdout.writeln('');
    stdout.writeln(
      '  최저가 팩 ₩${cheapestPack.toStringAsFixed(1)}/젤리 vs '
      '패스 ₩${passUnit.toStringAsFixed(1)}/젤리 → $verdict',
    );
  }
  // 올인원 패스: 네 패스를 묶은 상품. 젤리는 곤충학자 패스의 일일 젤리뿐이라
  // 젤리당 가격을 팩 사다리와 직접 견준다(나머지 패스 가치는 젤리가 아니라 덤).
  final all = iap.byId('all_pass');
  if (all != null && cheapestPack != null) {
    final per = iap.passDurationDays * iap.passDailyJelly;
    if (per > 0) {
      final unit = all.priceKrw / per;
      stdout.writeln(
        '  all_pass: ₩${all.priceKrw} / $per젤리 → ₩${unit.toStringAsFixed(1)}/젤리'
        ' vs 최저가 팩 ₩${cheapestPack.toStringAsFixed(1)}/젤리 → '
        '${unit < cheapestPack ? '⚠️ 팩보다 싸다' : 'OK — 팩보다 비싸다(젤리 외 3패스 덤)'}',
      );
    }
  }
  stdout.writeln('');

  // ── 소비처 — 하루 수입이 주요 소비처를 몇 개나 덮는가.
  stdout.writeln('── 하루 수입으로 살 수 있는 것 ──');
  void sink(String name, int cost) {
    if (cost <= 0) return;
    stdout.writeln(
      '  ${name.padRight(20)} ${cost.toString().padLeft(4)}젤리 → '
      '하루에 ${(total / cost).toStringAsFixed(1)}개',
    );
  }

  sink('부화기 확장 1회', pets.incubatorExpandJelly);
  sink('짝짓기 슬롯 확장 1회', pets.breedingExpandJelly);
  sink('채집함 +10칸', pets.storageExpandJelly);
  sink('결투 티켓 만땅', battle.ticketRefillJelly);
  // 연구 칸(영구 소비처 — 무과금도 하루 수입으로 닿는다). 연구 즉시완료는 시간만
  // 파는 소모성이라 무과금 기준 0(수입 장부에 연구 지급처가 젤리를 주지 않는다).
  for (var i = 0; i < research.slotJelly.length; i++) {
    sink('연구 칸 ${i + 2}번째', research.slotJelly[i]);
  }
  stdout.writeln('');

  // ── 영구 소비처 = **한 번 사면 끝나는 것**들의 총합.
  //
  // 소모성(즉시완료·티켓 리필·물약)은 끝이 없어서 "며칠이면 다 산다"를 말할 수
  // 없다. 무과금 유저가 **편의 기능을 전부 열기까지** 걸리는 시간이 이 지표다.
  //
  // 채집함 시작 칸 수(50)는 core_save 의 `kDefaultStorageCapacity` 다.
  // core_run 은 core_save 를 모르므로(의존 방향이 반대) 여기서는 값을 적는다.
  const startStorage = 50;
  final incubatorBuys = pets.incubatorSlotsMax - pets.incubatorSlotsInitial;
  final breedingBuys = pets.breedingSlotsMax - pets.breedingSlotsInitial;
  final storageBuys =
      ((pets.storageSlotsMax - startStorage) / pets.storageExpandAmount).ceil();
  // ⚠️ **정액으로 곱하면 안 된다.** 확장은 살수록 비싸진다(expandCostGrowth).
  // 정액으로 세던 시절엔 총액을 1530 으로 보고했는데 실제는 7003 이었다 —
  // 도구가 실제보다 4.6배 싸게 보고하고 있었다(2026-08-18).
  var incubatorCost = 0;
  for (var c = pets.incubatorSlotsInitial; c < pets.incubatorSlotsMax; c++) {
    incubatorCost += pets.incubatorExpandCost(c);
  }
  var breedingCost = 0;
  for (var c = pets.breedingSlotsInitial; c < pets.breedingSlotsMax; c++) {
    breedingCost += pets.breedingExpandCost(c);
  }
  var storageCost = 0;
  for (
    var cap = startStorage;
    cap < pets.storageSlotsMax;
    cap += pets.storageExpandAmount
  ) {
    storageCost += pets.storageExpandCost(cap);
  }
  final permanent = incubatorCost + breedingCost + storageCost;

  stdout.writeln('── 영구 소비처(한 번 사면 끝) ──');
  stdout.writeln(
    '  부화기 슬롯 ${pets.incubatorSlotsInitial}→${pets.incubatorSlotsMax}'
    ' : $incubatorBuys회 = $incubatorCost젤리',
  );
  stdout.writeln(
    '  짝짓기 슬롯 ${pets.breedingSlotsInitial}→${pets.breedingSlotsMax}'
    ' : $breedingBuys회 = $breedingCost젤리',
  );
  stdout.writeln(
    '  채집함 $startStorage→${pets.storageSlotsMax}칸'
    ' : $storageBuys회 = $storageCost젤리 (살수록 비싸짐)',
  );
  stdout.writeln(
    '  합계 $permanent젤리 → 무과금으로 '
    '${total <= 0 ? '∞' : (permanent / total).toStringAsFixed(1)}일',
  );
  stdout.writeln('');
  stdout.writeln('  ※ 소모성(즉시완료·티켓 리필·진화촉진·물약)은 끝이 없어서 여기 안 넣는다.');
}
