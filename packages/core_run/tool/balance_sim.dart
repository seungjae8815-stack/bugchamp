// 밸런스 시뮬레이터 — "마지막 보스까지 며칠 걸리나"를 실제 수식으로 잰다.
//
// 진행 곡선을 손으로 추정하면 항상 틀린다(HP 는 지수, 골드도 지수, 업그레이드
// 비용도 지수라 세 곡선의 교차점이 직관과 다르다). 그래서 `run_math.dart` 의
// **실제 함수**를 그대로 호출해 하루 단위로 굴린다.
//
// 실행:
//   cd packages\core_run ; dart run tool/balance_sim.dart
//   dart run tool/balance_sim.dart --habitats=20 --stages=15 --hp-growth=1.20
//   dart run tool/balance_sim.dart --tiers=4 --loadout=molting,pupa_guard,sap_drink,tenacity,swarm
//   dart run tool/balance_sim.dart --tiers=4 --skill=molting.base=0.3 --skill=pupa_guard.duration=4
//   dart run tool/balance_sim.dart --tiers=4 --no-fairy          # 요정을 뺀 90일 표와 비교
//   dart run tool/balance_sim.dart --tiers=4 --fairy-kind=voltea --fairy-sub=critDamage
//   dart run tool/balance_sim.dart --tiers=4 --abyss-weeks=12 --train-pet=0.25   # 훈련소 펫 보너스를 얹어 심연 도달 층 비교
//   dart run tool/balance_sim.dart --tiers=4 --no-fairy --active-hours=3 --income --endgame-days=150   # 연구소 표(research_table)의 입력
//
// ⚠️ 근사인 지점(결과를 읽을 때 감안할 것):
//  - 플레이어 구매 전략 = "지금 살 수 있는 것 중 가장 싼 업그레이드"를 반복.
//    실제 유저는 더 잘/못 살 수 있어 ±20% 정도는 흔들린다.
//  - 버프는 buffs.json 무료 규칙의 하루 가동률(무과금 기본) — `--buff-pass`·`--idle-pass` 로 결제 유저.
//    dart run tool/balance_sim.dart --tiers=4 --buff-pass --idle-pass   # 두 패스 다
//    dart run tool/balance_sim.dart --tiers=4 --idle-pass --pass-idle-gold=1.6 --pass-offline-hours=24   # 패스 손잡이 탐색
//  - 활동 플레이는 efficiency 1.0, 오프라인은 run_config 의 offlineEfficiency.

import 'dart:convert';
import 'dart:math' as math;
import 'dart:io';

import 'package:core_models/core_models.dart'
    show Fairy, FairyGrade, ItemOptionKind, MaterialKind;
import 'package:core_run/core_run.dart';

import 'power_ceiling.dart';
import 'research_table.dart' show FitBasis, scheduleResearch;

/// 하루 중 실제로 앱을 켜고 노는 시간. `--active-hours=3` 으로 바꾼다(연구소 표 — 하루 3시간 켜 둔 유저).
double _activeHoursPerDay = 2.0;

/// `--research` : 연구소(research.json)를 무과금 3시간 유저의 일정(`research_table.dart` `scheduleResearch` —
/// json `fitBasis` 의 칸 곡선)대로 찍는다. 사냥 분야 6종(공격·체력방어·찾기·골드·보스·방치) 효과를 날짜별 레벨로
/// 입히고, 레벨을 **시작한 날** 비용(골드·재료 "사냥 N분치" × 그날 자리의 사냥 60분치 ÷ 60)을 강화 골드·재료에서 뺀다.
/// `--research=full` 은 첫날부터 다 찍은 효과(비용 없음 — 상한 확인용).
/// ⚠️ 근사: 일정은 연구가 없는 3시간 유저의 도착일로 짠 것이라 연구로 느려져도 칸이 늘어나는 날은 그대로 ·
/// 화석·연구 표본은 빼지 않는다 · 골드가 모자라도 연구는 일정대로 시작한다(빚 — 강화를 그만큼 못 산다).
String? _researchMode;

/// `--doctrine=bossFocus,activeHunt` — 켤 갈림길 교리 id(2026-11-16). 짝이 열리는 날부터 효과(`--research` 와 함께).
List<String> _doctrineIds = const [];

/// 하루에 오프라인 보상으로 회수하는 시간(상한 8h — kMaxOfflineAccrual).
double _offlineHoursPerDay = 8.0;

// ── 맨몸이 아닌 "실제 유저"를 재기 위한 보정 ─────────────────────────
//
// 예전 이 도구는 펫·버프·보상을 전부 빼고 "맨몸 = 가장 느린 경로"를 쟀다.
// 그런데 **아무도 맨몸으로 남지 않는다** — 시간이 지나면 펫이 자라고, 버프를
// 켜고, 일일보상·선물·미션·결투 보상이 매일 쌓인다. 그걸 빼고 맞춘 수치는
// 실제보다 항상 느슨하다(실제로 "6대로 맞췄는데 1대"가 그렇게 나왔다).
//
// 아래 값들은 **평균적인 유저**의 가정이다. 상한(전부 최대)으로 잡으면 대다수가
// 너무 어려워지고, 0으로 잡으면 지금처럼 빗나간다.

// ── 버프 가동률(2026-10-25 — buffs.json 무료 규칙에서 계산) ─────────────
//
// 예전엔 `_buffGoldMult 1.5`·`_buffDpsMult 1.4` 를 **활동·방치 모두에 늘** 곱했다(광고 시절
// "하루 6시간 누적"이 되던 가정). 지금 무료 버프는 버프마다 30분 · 같은 버프 재사용 4시간 ·
// 하루 12회라 그만큼 켜져 있을 수 없다 — 그 가정이 무과금 진행을 실제보다 빠르게 쟀다.
//
// 무과금 가정(성실한 유저): 하루 활동 [_activeHoursPerDay] 를 깨어 있는 16시간에 고르게
// [_buffSessions] 번(기본 3 — 아침·점심·저녁)으로 나눠 켜고, 접속할 때마다 쿨이 돈 버프를
// **모두** 켠다. 하루 무료 횟수(freeDaily)가 모자라면 골드 → 광폭화 → 경험치 → 채집꾼 →
// 행운 순으로 쓴다. 한 번 켜면 min(지속, 접속 길이)만큼 활동 구간을 덮고, 접속을 닫은 뒤
// 남은 시간(지속 − 접속 길이)은 방치 구간을 덮는다(1.0.21 "버프는 방치 중에도" —
// 방치 시작 때 남아 있던 만큼만). 무료 대기 60초는 뺀다(하루 몇 분).
// 가동률 = 켠 횟수 × 덮은 시간 ÷ 그 구간 길이(1 에서 자름). 배율 = 1 + (버프 배율 − 1) × 가동률
// (기대값 — 예전 상수와 같은 근사). 무한 버프 패스(`--buff-pass`)는 5종 모두 가동률 1.
// 반영하는 효과: 골드 · 공격 · 공속 · 경험치 · 재료 찾기(활동 중만). 곤충 찾기(펫 곡선이 가정)·희귀 드롭은 시뮬 밖.

/// `--buff-pass` — 무한 버프 패스(iap.json `buff_pass`): 5종 버프 24시간 상시 + 깜짝선물 항상 2배.
bool _buffPass = false;

/// `--idle-pass` — 곤충학자 패스(iap.json `idle_pass`): 방치 상한 `passOfflineCapHours` ·
/// 방치 골드 × `passIdleGoldMult` · 깜짝선물 항상 2배. 매일 젤리 20 은 진행 시뮬 밖.
/// ⚠️ 하루 방치 회수 시간을 상한까지(16시간) 다 쓴다고 본다 — 하루 한 번 길게 비우는 유저의 상한.
bool _idlePass = false;

/// `--buff-sessions=N` — 무과금이 하루 활동을 몇 번에 나눠 접속하나(버프를 켜는 기회).
int _buffSessions = 3;

/// 곤충학자 패스 수치 — iap.json 에서 읽는다(`--pass-offline-hours=`·`--pass-idle-gold=` 로 탐색 덮어쓰기).
double _passOfflineCapHours = 16;
double _passIdleGoldMult = 1.3;
double? _passOfflineOverride, _passIdleGoldOverride;

/// 버프 설정(buffs.json) — main 이 읽는다.
BuffConfig? _buffCfg;

/// 버프마다 (활동 구간 가동률, 방치 구간 가동률). [_computeBuffUptime] 이 채운다.
Map<BuffKind, ({double on, double off})> _buffUptime = const {};

/// 버프 켜는 우선순위(무료 횟수가 모자랄 때).
const _buffPriority = [
  BuffKind.goldRush,
  BuffKind.frenzy,
  BuffKind.xpBoost,
  BuffKind.gatherer,
  BuffKind.luckyWind,
];

void _computeBuffUptime() {
  final c = _buffCfg;
  if (c == null) return;
  if (_buffPass) {
    _buffUptime = {for (final k in BuffKind.values) k: (on: 1.0, off: 1.0)};
    return;
  }
  final dur = c.durationSeconds / 3600;
  final cd = c.freeCooldownSeconds / 3600;
  const waking = 16.0;
  final sessions = math.max(1, _buffSessions);
  // 접속이 깨어 있는 시간에 고르게 흩어져 있다고 보고, 쿨(4시간)이 돌아야 같은 버프를 다시 켠다.
  final perBuffMax = cd <= 0
      ? sessions
      : math.min(sessions, 1 + (waking / cd).floor());
  final len = _activeHoursPerDay / sessions;
  var budget = c.freeDaily;
  final out = <BuffKind, ({double on, double off})>{};
  for (final k in _buffPriority) {
    if (c.spec(k) == null) continue;
    final n = math.min(perBuffMax, budget);
    budget -= n;
    final on = _activeHoursPerDay <= 0
        ? 0.0
        : math.min(1.0, n * math.min(dur, len) / _activeHoursPerDay);
    final off = _offlineHoursPerDay <= 0
        ? 0.0
        : math.min(1.0, n * math.max(0.0, dur - len) / _offlineHoursPerDay);
    out[k] = (on: on * _engage, off: off * _engage);
  }
  _buffUptime = out;
}

/// 지금 구간(활동/방치)의 버프 기대 배율 — [field] 로 고른 효과를 버프마다 곱한다.
double _buffMult(bool online, double Function(BuffSpec) field) {
  final c = _buffCfg;
  if (c == null) return 1.0;
  var m = 1.0;
  for (final e in _buffUptime.entries) {
    final spec = c.spec(e.key);
    if (spec == null) continue;
    final u = online ? e.value.on : e.value.off;
    m *= 1 + (field(spec) - 1) * u;
  }
  return m;
}

/// 깜짝선물이 항상 2배인가(두 패스 모두).
bool get _giftAlwaysDouble => _buffPass || _idlePass;

// ── ★ 적응형 체력 **기준 밖** 전력 (2026-08-30 추가) ──────────────────
//
// 이 도구가 오래 틀린 지점이다. 실제 앱의 사슬은 두 갈래다:
//
//   _petStats = 업그레이드 + 캐릭터레벨 + 곤충수 + 펫   ← 몬스터가 맞추는 **기준**
//   _stats    = _petStats + 장비 + 종패시브 + 도감 + 버프 ← 실제 **전투력**
//
// 몬스터 체력은 앞쪽만 보고 자란다(§7). 뒤에 붙는 것은 전부 **순수 이득**이라,
// 그 시스템이 늘어날수록 게임이 조용히 쉬워진다. 1.0.4 엔 버프뿐이었는데
// 1.0.5 에 장비·공방, 1.0.6 에 종 패시브·도감이 붙었다.
//
// ⚠️ 예전 이 도구는 **양쪽에 같은 값**을 넘겼다(`playerAttack: hit` 에 버프
// 포함). 그러면 시뮬 안에서는 버프가 스스로 상쇄돼 "빠듯하다"고 나온다 —
// 실제로는 그만큼 쉬워지는데도. 그래서 체감과 계속 어긋났다.

/// 종 고유 패시브 — 펫 3마리 장착분. 능력치가 갈리므로 공격 기여는 일부다.
/// `--passive-attack=x` 로 바꿔 볼 수 있다(2026-10-14 패시브 v2 — 등급과 함께 커지는 개체 패시브의 영향 측정).
var _passiveAttackMult = 1.08;

/// `--gear-skill-cd=x` — 장비 옵션 스킬 쿨타임 감소(0~0.3, 2026-10-14). 스킬 쿨타임에 (1 − x)를 곱한다.
var _gearSkillCd = 0.0;

/// `--equip-scale=k` — 공방 모델이 뽑은 장비 옵션 값을 k 배로 본다(장비를 더/덜
/// 갖춘 유저). 장비 자체는 이제 공방 규칙으로 계산한다(`_Player._forgeDays`).
double _gearScale = 1.0;

/// 장비 v2(2026-10-10) — `--gear-polish=q` 다듬기·고르기로 빌드 줄 굴림이 최소 q(등급 범위 대비),
/// `--gear-stars=n` 환생 별 n 개(효과 배율 `ItemConfig.starMult`, 회피 제외). 끝까지 투자한 유저의 상한을 잰다
/// (첫날부터 적용 = 가장 빠른 경우). 목표: q 0.9 · 5성 ≈ 57일(사장님 확정, docs/design_equipment_v2.md).
double _gearPolish = 0;

/// `--print-threat-refit` — 도착 맷집 기준 위협 표를 출력한다([_printThreatRefit]).
bool _printThreat = false;
int _gearStars = 0;

/// `--engage=0.5` — **얼마나 챙기는 유저인가**(2026-12-23 사장님: 표의 기준 = "모든 콘텐츠를 절반쯤 챙긴 유저").
/// 1 = 예전 평균 유저(버프를 접속마다 다 켜고 · 선물·일일보상을 다 받고 · 방치 8시간을 다 회수하고 · 펫·도감·스킬·요정을
/// 가정 곡선대로 키운다). E 면 버프 가동률·탭 부스트 덤·선물·일일보상·그 밖 정액·방치 회수 시간이 E 배,
/// 펫·도감·스킬·요정 곡선은 **E 배 느리게**(같은 날 E 배만큼만 진행). 장비는 공방 모델이 수입·시간을 따라가서 따로 깎지 않는다.
double _engage = 1.0;

/// 탭 부스트 — **활동 시간에만** 걸리는 평균 배율.
///
/// ⚠️ `boostSpeedFactor = 1.0` 이라 데미지와 공속에 **둘 다** 실린다
/// 데미지와 공격속도 **양쪽**에 실린다 — 공속 쪽 비중은 `boostSpeedFactor`(0.4).
/// 이것도 적응형 기준 **밖**이다(§7: "탭 부스트도 여기 들어오면 안 된다").
///
/// 상한은 2026-09-01 에 x5 → **x2** 로 내렸다. x5 는 실질 DPS x13 이라
/// 탭할 때와 안 할 때의 차이가 너무 컸다 — 방치 게임인데 손으로 두드리는 게
/// 정답이 된다. x2 면 실질 DPS x2.8 이다.
/// 상한을 계속 유지하려면 쉼 없이 두드려야 하므로, 보스전에서만 올리는
/// **평균**을 잡는다(기본 1.6 — 새 상한 2.0 아래라 이 값은 그대로 유효하다).
/// `--boost=1.0` 으로 끄면 "탭을 전혀 안 하는 유저"가 된다.
double _tapBoostAvg = 1.6;

/// 난이도 회차(0=쉬움). `--tier=` 로 바꾼다.
///
/// 회차가 오르면 몬스터도 보상도 함께 오른다(`tierHpMult`/`tierRewardMult`).
/// **둘이 같은 폭이면 진행 일수는 크게 안 변해야 한다** — 그게 설계 의도다.
/// 이 도구는 그게 실제로 성립하는지 재는 데 쓴다.
int _tier = 0;

/// `--tiers=N` — 회차 N 개를 **연속으로**(이월하며) 돌린다.
int _tierRuns = 1;

// 전투 밖 수입(선물·일일보상·미션·결투)은 2026-10-08 부터 정액이 아니다 —
// [_Player._offBattleIncomeDay] 가 선물·일일보상을 "이 유저의 사냥 N분치"로 계산하고
// 나머지(미션·결투)만 [_otherBonusGold] 정액으로 둔다. 옛 정액은 골드 100,000/일 ·
// 재료 480/일(종류당)이었다(재료는 검증에만 넣고 표 맞추기에는 빠져 있었다).

/// `--mat-cost-growth=` 로 모든 업그레이드의 재료비 증가율을 덮어쓴다(탐색용).
double? _matCostGrowth;
bool _matLogOn = false;

/// `--idle-mats=0.5` — 방치 처치 재료 비율(`idleMaterialShare`)을 바꿔 본다.
double? _idleMatsOverride;

/// `--mat-base-mult=` 로 재료 기본비용을 일괄 배수한다(탐색용).
double _matBaseMult = 1.0;

/// 오행 **상극이 걸린 곤충 수**(0~3). `--pet-restrain=N`.
///
/// 곤충은 캐릭터와 따로 때리고, 지역 속성을 克하는 곤충의 타격만 배율을 받는다.
/// 배율 자체(`petRestrainMult`)는 CLI 가 아니라 **run_config.json 에서 읽는다** —
/// CLI 로도 받게 하면 JSON 과 시뮬이 갈려 "시뮬은 통과했는데 게임은 다르다"가 된다.
int _petRestrainCount = 0;

/// `--endgame-days=N` — 극한 최종 보스 뒤로 더 노는 일수.
int _endgameDays = 0;

/// 극한 최종 보스를 잡은 뒤 첫날(심연 열림, 연구 3번째 칸 — 2026-10-25). `--endgame-days` 때만 정해진다.
double? _abyssDay;

/// `--abyss-weeks=N` — 극한을 깬 뒤 심연을 N 주 오른다(주마다 1층부터, docs/design_abyss.md).
/// 한 주의 도달 층 = min(전력의 벽, 시간의 벽). 주 사이에는 성장이 이어진다.
int _abyssWeeks = 0;

/// `--no-cap-break` — 심연 결정·강화 상한 돌파 없이(전후 비교용).
/// `--no-forks` · `--no-blessings` — 강화 갈림길 · 심연 축복 없이(2026-12-28 비교용).
bool _noForks = false;
bool _noBlessings = false;
bool _noCapBreak = false;

/// `--train-pet=X` — 훈련소가 펫 기여에 얹는 몫(곤충 3마리 평균, 예: 0.25 = +25%).
/// 게임은 펫 기여 × (1 + 훈련 단계 합 × `training.petScale`)이다(core_save `trainPetMult`).
/// 90일 표는 훈련을 모른다(가정 곡선 밖) — 심연 상위권이 몇 층 더 가는지 보려고 둔다(2026-09-30).
/// 기본 0 = 훈련 없음(표를 뽑은 조건).
double _trainPet = 0;

/// 유저가 보스전을 붙잡고 있을 수 있는 최대 시간(초). 이보다 오래 걸리면 안 누른다고 본다.
const _bossPatienceSeconds = 240.0;

/// 업그레이드 구매를 다시 판단하는 간격(초). 짧을수록 정확하고 느리다.
const _sliceSeconds = 600.0;

/// 며칠까지 굴려보고 포기할지.
const _maxDays = 3650;

/// 보고서 표본 스테이지. 사냥터 모드면 main 이 사냥터 시작점으로 바꿔 놓는다.
List<int> _samples = const [10, 50, 100, 200, 400, 550, 700, 850, 1000];
List<int> _samplesEcon = const [10, 30, 50, 100, 200, 400, 700];

/// 깜짝선물 설정 — 2026-09-18 부터 선물 골드가 **사냥터 분치**라 시뮬도 읽어야
/// 한다(정액만 세면 후반 수입을 과소평가해 표가 실제보다 느리게 나온다).
GiftConfig? _gifts;

/// 일일보상(점심·저녁) 설정 — 2026-10-08 부터 **사냥 N분치**(정액과 큰 쪽) + "한 번 더 받기" 1배.
DailyConfig? _daily;

/// 선물·일일보상 **밖**의 전투 밖 정액(미션·결투 보상 등).
/// 옛 `_dailyBonusGold`(100,000) = 일일보상 13,000 + 선물 약 32,000 + 이것. 선물·일일보상은 이제
/// 따로 계산하므로([_Player._offBattleIncome]) 나머지만 정액으로 남긴다.
const _otherBonusGold = 55000.0;

/// `--gift-minutes=5,10,20` — 선물 티어별 huntMinutes 를 덮어쓴다(탐색용, JSON 은 그대로).
List<double>? _giftMinutesOverride;

/// `--daily-minutes=30,60` — 일일보상 슬롯별 huntMinutes 를 덮어쓴다(탐색용).
List<double>? _dailyMinutesOverride;

/// `--income` — 날짜별 전투 밖 수입(선물·일일보상) 비중 표를 찍는다.
bool _printIncome = false;

/// `--gift-interval-mult=2` — 선물 간격(intervalMin/MaxSec)을 k 배로 본다(탐색용, JSON 은 그대로).
double _giftIntervalMult = 1.0;

/// `--run-config=경로` — run_config.json 대신 읽을 파일(fit 결과 표를 저장소 JSON 을 안 고치고 검증할 때).
String _runConfigPath = '../app/assets/data/run_config.json';

void main(List<String> args) {
  final opts = _parseArgs(args);
  final base =
      jsonDecode(File(_runConfigPath).readAsStringSync())
          as Map<String, dynamic>;

  // CLI 로 덮어쓸 값들 — JSON 을 고치기 전에 후보를 빠르게 재보기 위함.
  for (final e in opts.overrides.entries) {
    if (e.key == '__up') {
      for (final u in e.value as List<List<String>>) {
        for (final spec in base['upgrades'] as List) {
          if (spec['kind'] == u[0]) {
            spec[u[1]] = num.tryParse(u[2]) ?? u[2];
          }
        }
      }
      continue;
    }
    base[e.key] = e.value;
  }
  // --mult=1.15 : 공격 계열 스탯을 곱연산 성장으로 바꿔본다(진행 벽 해소 실험).
  if (opts.mult != null) {
    const multiplicative = {'attack', 'maxHp', 'defense'};
    for (final u in (base['upgrades'] as List).cast<Map<String, dynamic>>()) {
      if (multiplicative.contains(u['kind'])) u['valueGrowth'] = opts.mult;
    }
  }
  var config = RunConfig.fromJson(base);
  try {
    _gifts = GiftConfig.fromJson(
      jsonDecode(File('../app/assets/data/gifts.json').readAsStringSync())
          as Map<String, dynamic>,
    );
  } catch (_) {
    _gifts = null; // 없으면 예전처럼 정액만 쓴다
  }
  try {
    _daily = DailyConfig.fromJson(
      jsonDecode(File('../app/assets/data/daily.json').readAsStringSync())
          as Map<String, dynamic>,
    );
  } catch (_) {
    _daily = null;
  }
  _buffCfg = BuffConfig.fromJson(
    jsonDecode(File('../app/assets/data/buffs.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final iap = IapConfig.fromJson(
    jsonDecode(File('../app/assets/data/iap.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  _passOfflineCapHours =
      _passOfflineOverride ?? iap.passOfflineCapHours.toDouble();
  _passIdleGoldMult = _passIdleGoldOverride ?? iap.passIdleGoldMult;
  // 하루는 24시간 — 방치 회수는 (24 − 활동)을 넘지 못한다(상한 24시간 탐색 때).
  if (_idlePass) {
    _offlineHoursPerDay = math.min(
      _passOfflineCapHours,
      24 - _activeHoursPerDay,
    );
  }
  _offlineHoursPerDay *= _engage;
  _tapBoostAvg = 1 + (_tapBoostAvg - 1) * _engage;
  _computeBuffUptime();
  if (opts.fitZones != null) {
    // ── 사냥터 표 맞추기 ──
    // 사냥터 k 의 몬스터는 "사냥터 k-1 에서 의도한 일수만큼 키운 전력"으로
    // fitHits 대에 죽고, 한 대가 최대 체력의 fitBite 만큼이 되게 잡는다.
    // 골드는 사냥터마다 fitGoldStep 배. 그 표를 넣고 일반 시뮬로 검증한다.
    final days = opts.fitZones!;
    final hp = <double>[], th = <double>[], gd = <double>[], bh = <double>[];
    final fit = _Player(config, const [])..fitting = true;
    void apply() {
      base['zoneHp'] = hp;
      base['zoneThreat'] = th;
      base['zoneGold'] = gd;
      base['zoneBossHp'] = bh;
      config = RunConfig.fromJson(base);
      fit.config = config;
    }

    for (var k = 1; k <= config.zonesPerTier; k++) {
      // ── 사냥터 하나를 맞추는 순서 ──
      // ⚠️ **일반 몬스터는 도착했을 때의 전력**에, **보스는 머물고 난 뒤의
      // 전력**에 맞춘다. 2026-09-14 에 둘 다 "머문 뒤"로 맞췄다가 게임이
      // 시작부터 막혔다 — 사냥터 1 의 첫 몬스터가 신규 유저에게 381대,
      // 한 대가 체력의 346% 였다. 도착하면 잡을 수는 있어야 골드가 돌고,
      // 골드가 돌아야 강화를 사서 보스를 넘는다. **벽은 보스 하나뿐이다.**
      final entry = fit.stats;
      hp.add((baselineHitPower(entry) * opts.fitHits).roundToDouble());
      // 위협도 **도착 시점 맷집** 기준 — 한 대가 그때 체력의 fitBite 다.
      // 머무는 동안 체력·방어를 올리면 그만큼 가벼워진다(성장 실감).
      final entryTough = entry.maxHp * (100 + entry.defense) / 100;
      th.add(
        (opts.fitBite * entryTough / config.enemyAtkInterval * 100).round() /
            100,
      );
      bh.add(
        (baselineHitPower(entry, boss: true) * opts.fitHits * 4)
            .roundToDouble(),
      );
      gd.add(
        k == 1
            ? config.goldBase
            : (gd.last * opts.fitGoldStep * 100).round() / 100,
      );
      apply();
      fit.stage = config.zoneStartStage(k);
      fit.playDays(days[(k - 1).clamp(0, days.length - 1)]);

      // 보스만 "머문 뒤 전력"으로 확정 — 도착 직후엔 못 잡고, 의도한 만큼
      // 키우면 딱 넘어가는 관문이 된다.
      final st = fit.stats;
      final bossHit = baselineHitPower(st, boss: true);
      bh[k - 1] = (bossHit * opts.fitHits * 4).roundToDouble();
      apply();
      double biteOf(CharacterStats x) =>
          th[k - 1] *
          config.enemyAtkInterval *
          100 /
          (100 + x.defense) /
          x.maxHp *
          100;
      stdout.writeln(
        '  fit 사냥터 $k: 체력 ${hp[k - 1].toStringAsFixed(0)} '
        '(도착 ${opts.fitHits.toStringAsFixed(0)}대 → 떠날 때 '
        '${(hp[k - 1] / baselineHitPower(st)).toStringAsFixed(1)}대) '
        '· 보스 ${bh[k - 1].toStringAsFixed(0)} '
        '(도착 ${(bh[k - 1] / baselineHitPower(entry, boss: true)).toStringAsFixed(0)}대 '
        '→ 떠날 때 ${(bh[k - 1] / bossHit).toStringAsFixed(0)}대) '
        '· 한 대 ${biteOf(entry).toStringAsFixed(0)}% → '
        '${biteOf(st).toStringAsFixed(0)}% · 골드 ${gd[k - 1]}',
      );
    }
    stdout.writeln('');
    stdout.writeln('── run_config.json 에 넣을 표 ──');
    stdout.writeln(' "zoneHp": ${jsonEncode(hp)},');
    stdout.writeln(' "zoneBossHp": ${jsonEncode(bh)},');
    stdout.writeln(' "zoneThreat": ${jsonEncode(th)},');
    stdout.writeln(' "zoneGold": ${jsonEncode(gd)},');
    stdout.writeln('');
    // 아래 일반 시뮬은 맞춘 표로 돈다.
  }
  if (opts.fitTiers) {
    config = _fitTiers(base, config, opts);
    // 맞춘 표로 네 난이도를 이어서 검증한다.
    _tierRuns = _targets.tierDays.length;
    _tier = 0;
  }
  // 캠페인 끝: 월드 구조면 --worlds(기본 10)개 월드, 아니면 지역×스테이지.
  // 사냥터 구조(2026-09-14): 사냥터 k = 스테이지 (k-1)×worldSize+1. 마지막
  // 사냥터(최종 보스)에 닿는 것이 캠페인 끝이다. 표본도 사냥터 시작점으로.
  final finalStage = config.zoneMode
      ? config.zoneStartStage(config.zonesPerTier)
      : config.worldSize > 0
      ? config.worldSize * opts.worlds
      : config.stagesPerRegion * config.regions.length;
  if (config.zoneMode) {
    _samples = [
      for (var z = 1; z <= config.zonesPerTier; z++) config.zoneStartStage(z),
    ];
    _samplesEcon = _samples;
  }

  stdout.writeln('── 설정 ──');
  stdout.writeln('  habitatsPerStage : ${config.habitatsPerStage}');
  stdout.writeln('  최종 스테이지     : $finalStage');
  if (config.worldSize > 0) {
    stdout.writeln(
      '  월드            : ${config.worldSize}스테이지 × ${opts.worlds}'
      ' · HP벽 ×${config.worldHpMult} · 골드 ×${config.worldGoldMult}'
      ' · 월드보스 ×${config.worldBossHpMult}',
    );
  }
  stdout.writeln(
    '  오행 상극        : 곤충 $_petRestrainCount/3 마리'
    ' · 타격 ×${config.petRestrainMult}',
  );
  stdout.writeln('  hpGrowth         : ${config.hpGrowth}');
  stdout.writeln('  goldGrowth       : ${config.goldGrowth}');
  stdout.writeln('  offlineEfficiency: ${config.offlineEfficiency}');
  stdout.writeln(
    '  플레이어 모델     : 활동 ${_activeHoursPerDay}h/일'
    ' + 오프라인 ${_offlineHoursPerDay}h/일',
  );
  stdout.writeln(
    '  결제             : ${_buffPass ? '무한 버프 패스' : '무과금 버프(접속 $_buffSessions번)'}'
    '${_idlePass ? ' + 곤충학자 패스(방치 ${_passOfflineCapHours}h · 방치 골드 ×$_passIdleGoldMult)' : ''}',
  );
  stdout.writeln(
    '  버프 가동률(활동/방치): ${[for (final e in _buffUptime.entries) '${e.key.name} ${(e.value.on * 100).round()}/${(e.value.off * 100).round()}%'].join(' · ')}',
  );
  stdout.writeln(
    '  버프 기대 배율(활동/방치): 골드 ×${_buffMult(true, (x) => x.gold).toStringAsFixed(2)}/${_buffMult(false, (x) => x.gold).toStringAsFixed(2)}'
    ' · 초당 피해 ×${(_buffMult(true, (x) => x.attack) * _buffMult(true, (x) => x.attackSpeed)).toStringAsFixed(2)}/${(_buffMult(false, (x) => x.attack) * _buffMult(false, (x) => x.attackSpeed)).toStringAsFixed(2)}'
    ' (예전 상수: 골드 ×1.50 · 공격 ×1.40 늘)',
  );
  stdout.writeln('');
  stdout.writeln('── 현실적 최고치(tool/balance_targets.json → ceiling) ──');
  stdout.writeln(
    '  ${describeCeiling(config, _ceilingData, _targets.ceiling)}',
  );
  stdout.writeln('');

  // 마일스톤: 월드 구조면 월드 경계, 아니면 지역 경계.
  final marks = config.zoneMode
      ? [
          for (var z = 1; z <= config.zonesPerTier; z++)
            config.zoneStartStage(z),
        ]
      : config.worldSize > 0
      ? [for (var i = 1; i <= opts.worlds; i++) i * config.worldSize]
      : [
          for (var i = 1; i <= config.regions.length; i++)
            i * config.stagesPerRegion,
        ];
  // ── 회차 이월 모드(`--tiers=N`) ──────────────────────────────────
  //
  // 회차를 **연속으로** 돌린다. `--tier=` 는 그 회차를 **맨몸으로** 재는 것이라
  // (업그레이드·재화가 0) 실제 경험과 다르다 — 실제로는 1000 을 깬 전력을
  // 그대로 들고 다음 회차 1스테이지로 간다(docs/design_difficulty_loop.md).
  // 그래서 2회차부터는 초반이 훨씬 빠르다. 캠페인 전체 일수를 알려면 이월을
  // 모델링해야 한다.
  if (_tierRuns > 1) {
    final sim = _Player(config, marks);
    var day = 0;
    var total = 0;
    stdout.writeln('── 회차 이월(업그레이드·재화를 그대로 들고 간다) ──');
    var earnedBefore = 0.0;
    var goldBefore = 0.0;
    for (var t = 0; t < _tierRuns; t++) {
      _tier = t;
      // ⚠️ **프레스티지다.** 성장 축(강화·레벨·경험치)을 처음으로 되돌리고
      // 자산(재화)만 남긴다. 전력을 그대로 들고 가면 2회차부터 이틀이면
      // 끝난다 — 적응형 체력은 "그 스테이지의 기본 체력"을 기준으로 잡아서,
      // 스테이지 1 은 배율을 아무리 곱해도 한 방이 되기 때문이다(실측).
      sim.stage = 1; // careerStage 는 그대로 — 장비·도감·펫은 남는다
      sim._entryPending = true;
      if (t > 0) {
        // 게임의 enterNextTier 와 같다(2026-09-14): 강화·레벨·경험치에 더해
        // **골드·일반 재료**도 처음으로. 남기면 넘어간 즉시 강화를 되사서
        // 회차가 통째로 건너뛰어진다. 공방 레벨·장비·펫·도감은 남는다.
        sim.levels.clear();
        sim.level = 1;
        sim.xp = 0;
        // 연구 빚(`--research` — 일정대로 시작한 연구 비용)은 회차를 넘어도 남긴다.
        sim.gold = math.min(0.0, sim.gold);
        sim.materials.removeWhere((_, v) => v >= 0);
      }
      final from = day;
      earnedBefore = sim.earnedMaterials.values.fold<double>(
        0,
        (a, b) => a + b,
      );
      goldBefore = sim._goldEarned;
      if (sim._entryPending) {
        sim.logEntry();
        sim._entryPending = false;
      }
      while (day < _maxDays && sim.stage <= finalStage) {
        day++;
        sim.playDay();
      }
      total = day;
      // 재료: 이 회차에 **번 양**과 캐릭터 강화를 사고 **남은 양**.
      // 곤충 부위 강화·돌파는 이 남는 재료에서 나간다 — 시뮬은 곤충 축을
      // 가정 곡선(petFillByDay)으로 넣으므로, 그 곡선이 실제로 닿는지는
      // 이 두 숫자로만 확인할 수 있다(2026-09-25 사장님 질문).
      final earnedNow = sim.earnedMaterials.values.fold<double>(
        0,
        (a, b) => a + b,
      );
      final leftNow = sim.materials.values.fold<double>(0, (a, b) => a + b);
      stdout.writeln(
        '  회차 $t : ${(day - from).toString().padLeft(4)}일'
        ' (누적 $day일) · 마지막 CP ${_short(combatPower(sim.stats))}'
        ' · 골드 번 ${_short(sim._goldEarned - goldBefore)}'
        ' · 재료 번 ${_short(earnedNow - earnedBefore)}'
        ' · 쓴 ${_short(earnedNow - earnedBefore - leftNow)}'
        ' · 남은 ${_short(leftNow)}',
      );
      earnedBefore = earnedNow;
      goldBefore = sim._goldEarned;
      if (day >= _maxDays) {
        stdout.writeln('  ⚠️ $_maxDays일 상한에 걸렸다 — 더 걸린다는 뜻이다.');
        break;
      }
    }
    // `--endgame-days=N` : 극한을 깬 뒤 최종 사냥터에서 N 일 더 논다 — 공방처럼
    // 90일 계획 밖의 **후반 목표**가 언제 닿는지 본다.
    if (_endgameDays > 0) {
      stdout.writeln('  ── 극한 이후(최종 사냥터에서 계속) ──');
      _abyssDay = sim.incomeLog.isEmpty ? 0 : sim.incomeLog.last.day + 1;
      var lastForge = sim.forgeLevel;
      for (var d = 1; d <= _endgameDays; d++) {
        sim.stage = config.zoneStartStage(config.zonesPerTier);
        sim.fitting = true; // 보스를 다시 넘지 않는다
        sim.playDay();
        if (sim.forgeLevel != lastForge) {
          lastForge = sim.forgeLevel;
          stdout.writeln(
            '  +$d일 : 공방 ${sim.forgeLevel}(화면 ${sim.forgeLevel + 1}등급)'
            ' · 장비 등급 ${sim.gearTier}',
          );
        }
      }
      stdout.writeln(
        '  +$_endgameDays일 끝: 공방 ${sim.forgeLevel}(화면 ${sim.forgeLevel + 1}등급)',
      );
    }
    // `--abyss-weeks=N` : 극한을 깬 뒤 심연(주간 1층부터)을 N 주 오른다.
    //
    // ⚠️ 근사: 한 주 동안의 성장은 **극한 최종 사냥터에서 논 것**으로 잰다(심연 골드는 층마다
    // ×goldGrowth 라 실제로는 조금 더 빨리 큰다 — 도달 층은 **하한**이다).
    if (_abyssWeeks > 0) {
      final cfg = config.abyss;
      stdout.writeln('  ── 심연(주마다 1층부터 · 전력의 벽 vs 시간의 벽) ──');
      stdout.writeln(
        '  배율: 체력 ×${cfg.hpGrowth} · 위협 ×${cfg.threatGrowth} · 골드 ×${cfg.goldGrowth} /층',
      );
      stdout.writeln('   주 | 전력의 벽 | 시간의 벽 | 도달 | 도달까지 활동 | 그 층 한 층 | CP');
      final finalStage = config.zoneStartStage(config.zonesPerTier);
      for (var w = 1; w <= _abyssWeeks; w++) {
        for (var d = 0; d < 7; d++) {
          sim.stage = finalStage;
          sim.fitting = true;
          sim.playDay();
        }
        sim.stage = finalStage;
        final wall = sim.abyssWall();
        final time = sim.abyssFloorsByTime(7);
        final reach = math.min(wall, time.floors);
        final toReach = sim.abyssHoursTo(reach);
        final one = sim.abyssHoursTo(reach + 1) - toReach;
        // 심연 결정(2026-11-10) — 이번 주 깬 층의 10층 배수마다 → 상한 돌파(`--no-cap-break` 면 끔).
        if (!_noCapBreak) {
          sim.abyssCrystals += cfg.crystalsBetween(1, reach + 1);
          sim.buyCapSteps();
          sim.buyImprints();
        }
        stdout.writeln(
          '  ${w.toString().padLeft(3)} | ${wall.toString().padLeft(8)} | '
          '${time.floors.toString().padLeft(8)} | ${reach.toString().padLeft(4)} | '
          '${toReach.toStringAsFixed(1).padLeft(7)}시간 | '
          '${(one * 60).toStringAsFixed(0).padLeft(5)}분 | '
          '${_short(combatPower(sim.stats))}',
        );
      }
    }
    stdout.writeln('');
    stdout.writeln('  ★ 전 회차 합계: $total일');
    if (_researchMode != null) {
      stdout.writeln(
        '  연구(${_researchMode == 'full' ? '첫날부터 다 찍음 · 비용 없음' : '무과금 일정 · 비용 차감'}): '
        '공격 +${(sim._research.of(ResearchEffect.huntAtk) * 100).toStringAsFixed(1)}% · '
        '골드 +${(sim._research.of(ResearchEffect.gold) * 100).toStringAsFixed(1)}% · '
        '방치 +${(sim._research.of(ResearchEffect.offline) * 100).toStringAsFixed(1)}% (끝 시점) · '
        '쓴 골드 ${_short(sim.researchGoldSpent)} · 재료(종류당) ${_short(sim.researchMatSpent)}',
      );
    }
    // 회피(옛 이동속도 칸, 2026-10-09) — 강화가 회차마다 초기화되므로 회차 안에서 0 → 상한으로 자란다.
    stdout.writeln(
      '  회피(활동 중 평균): ${[for (final e in sim.evadeLog.entries)
        if (e.value.sec > 0) '회차${e.key} ${(e.value.evade / e.value.sec * 100).toStringAsFixed(1)}%'].join(' · ')} · 상한 ${(config.evadeMax * 100).toStringAsFixed(0)}%',
    );
    _printBossLog(sim);
    _printEntryLog(sim);
    if (_printThreat) _printThreatRefit(sim, config);
    if (_printIncome) _printIncomeLog(sim);
    _printSkillBossLog(sim);
    _printFairyBossLog(sim);
    return;
  }

  final sim = _Player(config, marks);
  var day = 0;

  while (day < _maxDays && sim.stage <= finalStage) {
    day++;
    sim.playDay();
    if (day <= 5 || day % 25 == 0) {
      stdout.writeln(
        'day ${day.toString().padLeft(4)} · 스테이지 ${sim.stage}'
        ' · 골드 ${_short(sim.gold)} · CP ${_short(combatPower(sim.stats))}',
      );
    }
  }

  stdout.writeln('');
  stdout.writeln('── 스테이지당 소요 시간 ──');
  stdout.writeln('  (방치 게임이 원하는 모양 = 이 값이 대체로 일정)');
  var prev = 0.0;
  var prevStage = 0;
  for (final m in _samplePoints(finalStage)) {
    final d = sim.reached[m];
    if (d == null) {
      stdout.writeln('  스테이지 ${m.toString().padLeft(4)} : 미도달');
      continue;
    }
    final perStage = (d - prev) / (m - prevStage);
    stdout.writeln(
      '  스테이지 ${m.toString().padLeft(4)} : 누적 ${_days(d).padLeft(9)}'
      ' · 이 구간 스테이지당 ${_perStage(perStage)}',
    );
    prev = d;
    prevStage = m;
  }

  stdout.writeln('');
  stdout.writeln('── 타격감(일반 몬스터를 몇 대에 잡나) ──');
  stdout.writeln('  1대 = 스치기만 해도 죽는다(성장할 이유가 안 느껴짐)');
  for (final m in _samplePoints(finalStage)) {
    final h = sim.hitsToKill[m];
    stdout.writeln(
      '  스테이지 ${m.toString().padLeft(4)} : ${h == null ? '미도달' : '$h 대'}',
    );
  }

  // 월드 관문 앞뒤 — "벽이 지점에 있나, 구간에 퍼져 있나"를 본다.
  if (config.worldSize > 0) {
    stdout.writeln('');
    stdout.writeln('── 월드 관문 앞뒤 타격 수 ──');
    stdout.writeln('  (관문에서 확 뛰고 그 뒤로 완만해야 "뚫는 맛"이 난다)');
    for (var w = 1; w < opts.worlds && w <= 5; w++) {
      final last = w * config.worldSize; // x-100 (월드 보스)
      final next = last + 1; // 다음 월드 첫 칸
      final a = sim.hitsToKill[last - 1];
      final b = sim.hitsToKill[next];
      if (a == null || b == null) continue;
      stdout.writeln(
        '  월드 $w 끝(${last - 1}) $a 대  →  월드 ${w + 1} 시작($next) $b 대'
        '  (x${(b / a).toStringAsFixed(1)})',
      );
    }
  }

  stdout.writeln('');
  // ── 재료 수지 ──
  //
  // 재료가 남아돈다는 건 **골드가 병목**이라는 뜻이다. 업그레이드 골드값은
  // 레벨당 1.15~1.30 으로 폭증하는데 재료값은 1.09~1.11 이라 격차가 벌어진다.
  // ── 재료 수지 ──
  //
  // 재료가 남아돈다는 건 **골드가 병목**이라는 뜻이다. 업그레이드 골드값은
  // 레벨당 1.15~1.30 으로 폭증하는데 재료값은 1.09~1.11 이라 격차가 벌어진다.
  stdout.writeln('── 재료 수지(키틴 기준) ──');
  stdout.writeln('  스테이지 |     번 것 |    남은 것 | 미사용 | 남은골드');
  for (final m in _samplesEcon) {
    final v = sim.matAt[m];
    if (v == null) continue;
    final pct = v.earned <= 0 ? 0.0 : v.mat / v.earned * 100;
    stdout.writeln(
      '  ${m.toString().padLeft(7)}  | ${_num(v.earned).padLeft(9)} |'
      ' ${_num(v.mat).padLeft(10)} | ${pct.toStringAsFixed(0).padLeft(5)}% |'
      ' ${_num(v.gold).padLeft(8)}',
    );
  }
  stdout.writeln('');

  stdout.writeln('── 골드 수입(공방 같은 새 소비처의 규모 기준) ──');
  stdout.writeln('  날짜 |     누적 골드 |    그날 하루 수입');
  var prevCum = 0.0;
  for (final d in const [1, 3, 5, 8, 12, 16, 20, 25, 30, 35]) {
    final cum = sim.goldEarnedByDay[d];
    if (cum == null) continue;
    final perDay = cum - prevCum;
    prevCum = cum;
    stdout.writeln(
      '  ${d.toString().padLeft(4)} | ${_num(cum).padLeft(13)} |'
      ' ${_num(perDay).padLeft(17)}',
    );
  }
  stdout.writeln('');

  stdout.writeln('── 처치 속도(화석 조각이 시간당 얼마나 들어오나) ──');
  stdout.writeln('  스테이지 |  타격 |    공속 | 마리당 |  처치/시간 | 고정 드롭 시');
  for (final m in _samples) {
    final sec = sim.secPerKill[m];
    final h = sim.hitsToKill[m];
    if (sec == null || h == null) continue;
    final perHour = 3600 / sec;
    final spd = h / (sec - 0.6);
    stdout.writeln(
      '  ${m.toString().padLeft(7)}  | ${h.toString().padLeft(4)}대 |'
      ' x${spd.toStringAsFixed(1).padLeft(5)} | ${sec.toStringAsFixed(1).padLeft(5)}초 |'
      ' ${perHour.toStringAsFixed(0).padLeft(9)} |'
      ' ${(perHour * 0.2).toStringAsFixed(0).padLeft(6)}개',
    );
  }
  stdout.writeln('');

  stdout.writeln('── 보스전 생존(위협이 실제로 위협인가) ──');
  stdout.writeln('  스테이지 | 잡는 시간 | 버티는 시간 | 판정');
  for (final m in _samples) {
    final v = sim.survivalAt[m];
    if (v == null) continue;
    final verdict = v.live.isInfinite
        ? '위협 없음'
        : (v.live > v.kill * 2
              ? '여유'
              : (v.live > v.kill ? '빠듯 — 좋다' : '못 잡음(벽)'));
    stdout.writeln(
      '  ${m.toString().padLeft(7)} | ${v.kill.toStringAsFixed(1).padLeft(8)}초 |'
      ' ${(v.live.isInfinite ? "무한" : "${v.live.toStringAsFixed(0)}초").padLeft(10)} |'
      ' $verdict',
    );
  }
  stdout.writeln('');

  stdout.writeln('── 서식지 수지(한 스테이지에서 피가 닳나) ──');
  stdout.writeln('  맞은 양 · 회복한 양 모두 **최대 체력 대비 %**.');
  stdout.writeln('  회복이 크면 위협도를 올려도 안 닳아 체력·방어·회복 투자가 죽는다.');
  stdout.writeln('  스테이지 |   맞은 양 |   회복한 양 |   수지 | 판정');
  for (final m in _samples) {
    final v = sim.habitatBudget[m];
    if (v == null) continue;
    final net = v.heal - v.dmg;
    // 판정 기준은 **수지**(최대 체력 몇 개분이 남거나 모자라나)다.
    //   0 근처  = 한 스테이지를 지나도 체력이 안 줄어든다 → 방어·회복이 죽는다
    //   -0.2~-1.2 = 스테이지 하나에 체력 0.2~1.2개분이 빈다. 순항에선 버티고
    //               벽(관문 직후)에서는 죽는다 — 이게 목표다
    //   -1.5 미만 = 순항 구간에서도 반복해 죽어 진행이 막힌다
    final verdict = v.dmg <= 0
        ? '위협 없음'
        : (net > -0.05 ? '안 닳음 ← 문제' : (net >= -1.2 ? '빠듯 — 좋다' : '너무 닳음 ← 벽'));
    stdout.writeln(
      '  ${m.toString().padLeft(7)} |'
      ' ${(v.dmg * 100).toStringAsFixed(0).padLeft(7)}% |'
      ' ${(v.heal * 100).toStringAsFixed(0).padLeft(9)}% |'
      ' ${(net * 100).toStringAsFixed(0).padLeft(5)}% | $verdict',
    );
  }
  stdout.writeln('');

  stdout.writeln('── 체력 궤적(죽을 듯 말 듯인가) ──');
  stdout.writeln('  한 대 = 일반 몬스터 한 대(최대 체력 대비). 최저 = 스테이지 중 가장 낮았던 체력.');
  stdout.writeln('  목표: 순항에서 최저 20~50% 를 오가고 죽지는 않는다. 벽에서는 죽는다.');
  stdout.writeln('  스테이지 |  한 대 |  최저 |  끝 | 판정');
  // 관문(100·200·400·1000)은 벽이라 죽는 게 맞다 — 순항 구간을 따로 본다.
  for (final m in _samples) {
    final v = sim.hpTrajectory[m];
    if (v == null) continue;
    final verdict =
        (v.dead
            ? '죽음 ← 벽'
            : (v.low > 0.6
                  ? '밋밋함 ← 문제'
                  : (v.low >= 0.15 ? '아슬아슬 — 좋다' : '간신히'))) +
        (v.revived > 0 ? ' (탈피 ${v.revived}회)' : '');
    stdout.writeln(
      '  ${m.toString().padLeft(7)} |'
      ' ${(v.hit * 100).toStringAsFixed(0).padLeft(5)}% |'
      ' ${(v.low * 100).toStringAsFixed(0).padLeft(4)}% |'
      ' ${(v.end * 100).toStringAsFixed(0).padLeft(3)}% | $verdict',
    );
  }
  stdout.writeln('');

  stdout.writeln('── 업그레이드가 막힌 이유(구간별) ──');
  stdout.writeln('  재료가 100% 면 재료만 모으는 게임, 0% 면 재료가 장식이다.');
  for (final m in _samplesEcon) {
    final b = sim.blockedAt[m];
    if (b == null) continue;
    final tot = b.gold + b.mat;
    final pct = tot == 0 ? 0.0 : b.mat / tot * 100;
    stdout.writeln(
      '  스테이지 ${m.toString().padLeft(4)} : 재료 때문 '
      '${pct.toStringAsFixed(0).padLeft(3)}%  (골드 ${b.gold} · 재료 ${b.mat})',
    );
  }
  stdout.writeln('');

  _printBossLog(sim);

  stdout.writeln('── 결과 ──');
  for (final m in marks) {
    final d = sim.reached[m];
    final label = config.zoneMode
        ? '사냥터 ${config.zoneOf(m).toString().padLeft(2)} 도달'
        : '스테이지 ${m.toString().padLeft(3)} 클리어';
    stdout.writeln('  $label: ${d == null ? "미도달" : _days(d)}');
  }
  if (sim.stage > finalStage) {
    stdout.writeln(
      '  ★ 최종 보스(스테이지 $finalStage): '
      '${_days(sim.reached[finalStage] ?? sim.elapsedDays)}',
    );
  } else {
    stdout.writeln('  ★ $_maxDays일 안에 미도달 (스테이지 ${sim.stage}에서 정체)');
  }

  // 끝났을 때 각 업그레이드가 어디까지 올랐나 — 상한(`maxLevel`)을 정할 때
  // 이 값이 기준선이다. 자연스럽게 닿는 레벨보다 낮게 두면 벽이 된다.
  stdout.writeln('');
  stdout.writeln('── 종료 시 업그레이드 레벨 (상한 있으면 /상한) ──');
  for (final kind in config.upgrades.keys) {
    final spec = config.upgrade(kind);
    final lv = sim.levels[kind] ?? 0;
    final cap = spec.maxLevel;
    stdout.writeln(
      '  ${kind.key.padRight(14)} ${lv.toString().padLeft(4)}'
      '${cap == null ? '' : ' / $cap${lv >= cap ? '  ← 상한' : ''}'}',
    );
  }
}

/// 밸런스 목표·최고치 정의(tool/balance_targets.json) — 게임 수치가 아니라 판정 기준.
final _targets = BalanceTargets.load();
final _ceilingData = CeilingData.load();

/// 캐릭터 스킬 설정(없으면 스킬을 뺀 예전 시뮬).
/// `--skill=id.필드=값` 덮어쓰기(예 `--skill=molting.base=0.3`) — JSON 을 고치기 전에
/// 스킬 수치를 쓸어보기 위한 것. [_skillConfig] 를 처음 읽기 **전에** 채워야 한다.
final List<(String, String, num)> _skillOverrides = [];

/// `--skill-level=N` — 날짜 곡선 대신 모든 스킬을 N 레벨로(스킬끼리 견주기).
int? _skillLevel;

/// `--forks=0|1` — 모든 갈림길에서 첫째(0)·둘째(1)를 고른 유저. 없으면 첫째.
int _forkPick = 0;

final SkillTuning _skillTune = SkillTuning(
  forks: {
    for (final d in _skillConfig?.skills ?? const <SkillDef>[])
      for (final lv in d.forks.keys) d.forkKey(lv): _forkPick,
  },
);

final SkillConfig? _skillConfig = () {
  final f = File('../app/assets/data/skills.json');
  if (!f.existsSync()) return null;
  final raw = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  for (final (id, field, v) in _skillOverrides) {
    final list = raw['skills'] as List;
    final def = list.cast<Map<String, dynamic>>().where((e) => e['id'] == id);
    if (def.isEmpty) {
      stderr.writeln('알 수 없는 스킬: $id');
      continue;
    }
    def.first[field] = v;
  }
  return SkillConfig.fromJson(raw);
}();

/// 요정 설정(없으면 요정을 뺀 예전 시뮬). docs/design_fairy.md.
final FairyConfig? _fairyConfig = () {
  final f = File('../app/assets/data/fairies.json');
  if (!f.existsSync()) return null;
  final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  for (final e in _fairySet.entries) {
    final [id, key] = e.key.split('.');
    for (final k in j['kinds'] as List) {
      if ((k as Map)['id'] != id) continue;
      key == 'skill'
          ? (k['skill'] as Map)['base'] = e.value
          : (k['stats'] as Map)[key] = e.value;
    }
  }
  return FairyConfig.fromJson(j);
}();

/// `--no-fairy` — 요정을 빼고 잰다(요정이 90일 표를 얼마나 당기는지 비교).
bool _noFairy = false;

/// 길드 설정(1.0.15). 없으면 길드 버프 없이 잰다.
final GuildConfig? _guildConfig = () {
  final f = File('../app/assets/data/guild.json');
  if (!f.existsSync()) return null;
  return GuildConfig.fromJson(
    jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
  );
}();

/// `--guild` — 길드 버프를 넣고 잰다. **기본은 뺀다**: 90일 표는 길드에 안 든 유저 기준이다
/// (2026-10-01 — 길드 포함으로 표를 맞추면 비길드 유저가 112일로 느려져, 길드가 필수가 된다).
/// 길드 버프는 그 위에 얹히는 **가속**이다(활동적 길드 기준 91 → 82일).
bool _noGuild = true;

/// 시뮬 동행 요정의 종류·부가(`--fairy-kind=` · `--fairy-sub=`). 등급·레벨·개체값은
/// fairy_sim 실측 곡선(accumulation.fairyByDay)을 따른다 — 종류는 무작위라 대표 하나로 잰다.
/// 기본 = 공격형(이그니스 + 보스 피해) — 90일 표에 가장 크게 작용하는 쪽(보수적 = 빠르게 잰다).
String _fairyKind = 'ignis';
String _fairySub = 'bossDamage';

/// 도우미 요정 종류(`--fairy-helper=<id>|off`, 2026-12-28).
String _fairyHelper = 'ignis';

/// 기본 능력치·스킬 비중 쓸어보기(`--fairy-set=ignis.attack=1.3` · `--fairy-set=ignis.skill=0.8`).
final Map<String, double> _fairySet = {};

/// 시뮬 유저가 끼는 스킬 순서(balance_targets.json → skillLoadout).
/// `--loadout=molting,pupa_guard,sap_drink` 로 바꿔 끼워 잴 수 있다(방어형 로드아웃 비교).
List<String> _skillLoadout = [
  for (final v in (_targets.raw['skillLoadout'] as List? ?? const []))
    v as String,
];

/// ── 난이도 4개 표 맞추기(`--fit-tiers`) ──
///
/// 난이도 t 마다:
///  1. 일정: tierDays[t] 일을 사냥터 11개에 **뒤로 갈수록 조금씩 길게** 나눈다.
///  2. 골드 규모(사냥터 1 의 처치당 골드)를 **이분 탐색**한다 — 그 난이도가 끝날 때
///     **강화 채움**이 finalBossPowerPct[t] 에 닿게. 채움 평균으로 맞추면 이월되는
///     장비·펫·도감이 넘쳐 강화를 거의 안 사도 목표를 넘는다(2026-09-15 첫 시도:
///     보통부터 골드 0 · 강화 26%). 강화는 회차마다 초기화되는 유일한 축이라
///     "이번 회차에서 키웠다"의 잣대가 된다. 채움 평균은 결과로 보고한다.
///  3. 사냥터마다 기존 fit 규칙: 일반 몬스터·위협은 **도착 전력**, 보스는 **머문 뒤 전력**.
///  4. 강화·레벨·골드·재료를 초기화하고 다음 난이도로(장비·펫·도감·공방은 이월).
RunConfig _fitTiers(Map<String, dynamic> base, RunConfig config, _Opts opts) {
  // `--fit-days=` 가 있으면 표를 뽑을 때만 그 일정을 쓴다. 이어서 돌리면 회차
  // 사이 이월 때문에 일정이 어긋나므로, 목표 일수가 나오게 한 번 보정할 때 쓴다.
  final days = opts.fitDays ?? _targets.tierDays;
  final goals = _targets.finalBossPowerPct;
  final adapt = [
    for (final v in (_targets.raw['tierThreatAdaptMult'] as List? ?? const []))
      (v as num).toDouble(),
  ];
  final tables = <Map<String, dynamic>>[];
  var player = _Player(config, const [])..fitting = true;

  RunConfig withTables(List<Map<String, dynamic>> t) {
    base['zoneTiers'] = t;
    return RunConfig.fromJson(base);
  }

  for (var t = 0; t < days.length; t++) {
    _tier = t;
    if (t > 0) {
      player
        ..stage = 1
        ..levels.clear()
        ..level = 1
        ..xp = 0
        ..gold = 0
        ..materials.clear();
    }
    final n = config.zonesPerTier;
    final weights = [for (var k = 0; k < n; k++) 1 + 0.1 * k];
    final wSum = weights.fold(0.0, (a, v) => a + v);
    final zoneDays = [for (final w in weights) days[t] * w / wSum];
    // `--fit-keep-gold`(2026-10-10): 골드 표는 지금 값 그대로 — 체력·위협·보스만 다시 뽑는다.
    // 새 표 골드가 낮게 나오면 기존 유저 눈에 보상이 깎여 보인다(쉬움 C안과 같은 원칙).
    final keepGold = opts.fitKeepGold && t < config.zoneTiers.length
        ? config.zoneTiers[t].gold
        : null;

    ({double fill, Map<String, dynamic> table, _Player end}) run(double g1) {
      final p = player.copy();
      final hp = <double>[], th = <double>[], gd = <double>[], bh = <double>[];
      Map<String, dynamic> table() => {
        'hp': hp,
        'bossHp': bh,
        'threat': th,
        'gold': gd,
        if (t < adapt.length) 'threatAdaptMult': adapt[t],
      };
      for (var k = 1; k <= n; k++) {
        final entry = p.stats;
        // 난이도의 **첫 사냥터**는 강화가 막 초기화된 직후라 가장 약하다 —
        // 여기서 죽으면 회차를 넘긴 벌을 받는 셈이다. 몬스터를 절반 대수로,
        // 한 대를 조금 작게(2026-09-15 시뮬: 첫 사냥터만 죽었다).
        final first = k == 1;
        final hitsK = first ? opts.fitHits * 0.5 : opts.fitHits;
        final biteK = first ? opts.fitBite * 0.6 : opts.fitBite;
        hp.add((baselineHitPower(entry) * hitsK).roundToDouble());
        final tough = entry.maxHp * (100 + entry.defense) / 100;
        th.add((biteK * tough / config.enemyAtkInterval * 100).round() / 100);
        gd.add(
          keepGold != null && k - 1 < keepGold.length
              ? keepGold[k - 1]
              : (g1 * math.pow(opts.fitGoldStep, k - 1) * 100).roundToDouble() /
                    100,
        );
        bh.add(
          (baselineHitPower(entry, boss: true) * opts.fitHits * 4)
              .roundToDouble(),
        );
        p.config = withTables([...tables, table()]);
        p._ceilPetsCache = null;
        p.stage = config.zoneStartStage(k);
        final firstBoss = opts.fitFirstBoss;
        if (t == 0 && k == 1 && firstBoss != null) {
          // 첫 보스를 잡을 수 있게 되는 때까지만(최대 zoneDays) 머문다 — 6분 단위.
          var stayed = 0.0;
          while (stayed < zoneDays[0]) {
            p.playDays(0.005);
            stayed += 0.005;
            if (stayed >= 0.01 && p.bossHpAtLimit(1.0) >= firstBoss) break;
          }
        } else {
          p.playDays(zoneDays[k - 1]);
        }
        // 보스 = **머문 뒤 전력으로 버틸 수 있는 시간 안에 겨우 잡히는** 체력.
        // 위협이 적응형이라 버티는 시간은 전력과 무관하게 거의 일정하다 —
        // 그래서 체력을 그 시간에 맞추면 전력이 조금만 모자라도 못 잡는
        // **확실한 관문**이 된다(타격 수로 잡으면 20초 만에 뚫려 일정이 무너졌다).
        bh[k - 1] = p.bossHpAtLimit(opts.fitBossMargin).roundToDouble();
        if (t == 0 && k == 1 && opts.fitFirstBoss != null) {
          bh[0] = opts.fitFirstBoss!;
        }
        p.gold += p.zoneClearGold(k); // 보스를 깨면 받는 클리어 보상
      }
      return (fill: p._upgradeFill, table: table(), end: p);
    }

    // 로그 공간 이분 탐색. 골드를 아무리 줘도 못 닿거나(강화·장비가 꽉 차도
    // 펫·도감 곡선이 모자람) 아무리 줄여도 넘으면 끝값을 쓰고 알린다.
    var lo = math.log(1e-3), hi = math.log(1e9);
    var best = run(keepGold != null ? keepGold.first : math.exp(hi));
    if (keepGold != null) {
      // 골드 유지 — 탐색하지 않는다(사냥터마다 지금 표 값을 아래에서 덮어쓴다).
    } else if (best.fill < goals[t]) {
      stdout.writeln(
        '  ⚠️ 난이도 $t: 골드를 최대로 줘도 강화 채움 '
        '${(best.fill * 100).toStringAsFixed(1)}% < 목표 '
        '${(goals[t] * 100).toStringAsFixed(0)}% — 펫·도감 곡선이나 목표를 봐야 한다',
      );
    } else {
      for (var i = 0; i < 18; i++) {
        final mid = (lo + hi) / 2;
        final r = run(math.exp(mid));
        if (r.fill < goals[t]) {
          lo = mid;
        } else {
          hi = mid;
          best = r;
        }
      }
    }
    tables.add(best.table);
    player = best.end;
    final g = best.table['gold'] as List<double>;
    stdout.writeln(
      '  fit 난이도 $t: ${days[t].toStringAsFixed(0)}일 · 채움 '
      '${(best.fill * 100).toStringAsFixed(1)}%(강화) · 평균 '
      '${(player.fillAverage * 100).toStringAsFixed(1)}% (목표 '
      '${(goals[t] * 100).toStringAsFixed(0)}%) · 골드 ${_short(g.first)}→'
      '${_short(g.last)} · 공방 ${player.forgeLevel} · 장비등급 ${player.gearTier}'
      ' · 채움 ${player._fillByAxis.values.map((v) => (v * 100).toStringAsFixed(0)).join('·')}',
    );
  }

  stdout.writeln('');
  stdout.writeln('── run_config.json 에 넣을 표(zoneTiers) ──');
  stdout.writeln(' "zoneTiers": ${jsonEncode(tables)},');
  stdout.writeln('');
  return withTables(tables);
}

/// 스킬 한 칸이 보스 관문을 몇 % 넓히나(난이도별 최종 보스 시점).
void _printSkillBossLog(_Player sim) {
  final cfg = _skillConfig;
  if (cfg == null || sim.skillBossLog.isEmpty) return;
  stdout.writeln('── 스킬 한 칸의 보스 관문 기여(그 스킬만 꼈을 때 잡는 보스 체력 +%) ──');
  stdout.writeln('  액티브는 보스전 시작 때 준비됨 · 타이밍 보너스(직접 누를 때)는 빠진다');
  final head = sim.skillBossLog
      .map((e) => '${e.tier}(Lv${e.lv})'.padLeft(9))
      .join(' ');
  stdout.writeln('  ${'스킬'.padRight(14)} 등급     $head');
  for (final def in cfg.skills) {
    final cells = sim.skillBossLog
        .map(
          (e) => '${((e.share[def.id] ?? 0) * 100).toStringAsFixed(0)}%'
              .padLeft(9),
        )
        .join(' ');
    stdout.writeln(
      '  ${def.id.padRight(14)} ${def.grade.key.padRight(9)}$cells',
    );
  }
  stdout.writeln('');
}

/// 동행 요정 한 마리가 보스 관문을 몇 % 넓히나(난이도별 최종 보스 시점) — 스킬 한 칸 표와 나란히 본다.
void _printFairyBossLog(_Player sim) {
  if (sim.fairyBossLog.isEmpty) return;
  stdout.writeln(
    '── 동행 요정의 보스 관문 기여($_fairyKind + 부가 $_fairySub · fairy_sim 곡선) ──',
  );
  for (final e in sim.fairyBossLog) {
    stdout.writeln(
      '  난이도 ${e.tier} 최종 보스: ${e.grade} Lv${e.lv} → '
      '+${(e.share * 100).toStringAsFixed(0)}%',
    );
  }
  stdout.writeln('');
}

/// 전투 밖 수입(선물·일일보상)의 비중 — 난이도마다 1·3·7일차와 끝날.
///   선물·일일 % = 그날 총 골드(처치 + 전투 밖) 중 비중
///   선물 1개 = 실제 온라인 몇 분치(버프·접속 보너스 포함 처치 골드 기준, 2배 받기 전)
///   온라인 1시간 중 선물 = 활동 시간당 선물 골드 ÷ (활동 처치 골드 + 선물 골드)
void _printIncomeLog(_Player sim) {
  if (sim.incomeLog.isEmpty) return;
  stdout.writeln('── 전투 밖 수입(선물·일일보상 = 사냥 N분치) ──');
  stdout.writeln(
    '  난이도·사냥터 | 누적일 | 난이도 내 일 | 총 골드/일 | 선물 % | 일일 % | 선물 1개=온라인 | 온라인 1h 중 선물 | 처치 % | 서버상한 여유(골드·재료)',
  );
  final byTier = <int, List<int>>{};
  for (var i = 0; i < sim.incomeLog.length; i++) {
    byTier.putIfAbsent(sim.incomeLog[i].tier, () => []).add(i);
  }
  for (final e in byTier.entries) {
    final idx = e.value;
    final picks = <int>{
      for (final d in const [1, 3, 7])
        if (d <= idx.length) idx[d - 1],
      idx.last,
    }.toList()..sort();
    for (final i in picks) {
      final r = sim.incomeLog[i];
      final total =
          r.online +
          r.offline +
          r.giftGold +
          r.dailyGold +
          _otherBonusGold * _engage;
      final perMin = r.online / (_activeHoursPerDay * 60);
      final giftPerHour = r.giftGold / _activeHoursPerDay;
      final onlineHour = r.online / _activeHoursPerDay;
      stdout.writeln(
        '  ${r.tier}·${r.zone.toString().padLeft(2)}         |'
        ' ${(r.day + 1).toStringAsFixed(0).padLeft(6)} |'
        ' ${(i - idx.first + 1).toString().padLeft(11)} |'
        ' ${_short(total).padLeft(10)} |'
        ' ${(r.giftGold / total * 100).toStringAsFixed(1).padLeft(5)}% |'
        ' ${(r.dailyGold / total * 100).toStringAsFixed(1).padLeft(5)}% |'
        ' ${(perMin > 0 ? r.giftEach / perMin : 0).toStringAsFixed(2).padLeft(10)}분 |'
        ' ${(giftPerHour / (onlineHour + giftPerHour) * 100).toStringAsFixed(1).padLeft(6)}% |'
        ' ${((r.online + r.offline) / total * 100).toStringAsFixed(1).padLeft(5)}% |'
        ' x${r.capGold.toStringAsFixed(1)} · x${r.capMats.toStringAsFixed(1)}',
      );
    }
  }
  var minG = double.infinity, minM = double.infinity;
  for (final r in sim.incomeLog) {
    minG = math.min(minG, r.capGold);
    minM = math.min(minM, r.capMats);
  }
  stdout.writeln(
    '  서버 상한 여유 최저(전 기간, 지금 자리 기준): 골드 x${minG.toStringAsFixed(1)} · 재료 x${minM.toStringAsFixed(1)}',
  );
  stdout.writeln('');
  _printResearchIncome(sim);
}

/// 하루 **활동(앱 켜 둔) 시간** 수입 — 연구소 표(`tool/research_table.dart --income=`)가 읽는다.
/// 사람용 요약 몇 줄 + 날짜마다 `@research-income {json}` 한 줄.
///   onlineGold = 활동 중 처치 골드(버프·접속 보너스 포함 실제 수입) · onlineMats = 활동 중 재료(종류당)
///   hourGold/hourMats = 그 자리 사냥 60분치(`huntMinutesReward` — 연구 비용 "N분치"의 단위)
///   elites = 활동 처치 × eliteChance · bossKills = 그날 잡은 사냥터 보스 · fossil = 활동 중 화석
void _printResearchIncome(_Player sim) {
  final fossilPerDay =
      _ceilingData.forge.fossilPerSecond * 3600 * _activeHoursPerDay;
  stdout.writeln('── 연구소 입력: 하루 활동 ${_activeHoursPerDay}h 수입 ──');
  stdout.writeln(
    '  난이도·사냥터 | 누적일 | 활동 골드 | 사냥 60분치 골드 | 활동 재료(종류당) | 처치 | 정예 | 보스 | 화석',
  );
  for (var i = 0; i < sim.incomeLog.length; i++) {
    final r = sim.incomeLog[i];
    if (i % 10 != 0 && i != sim.incomeLog.length - 1) continue;
    stdout.writeln(
      '  ${r.tier}·${r.zone.toString().padLeft(2)}         |'
      ' ${(r.day + 1).toStringAsFixed(0).padLeft(6)} |'
      ' ${_short(r.online).padLeft(9)} |'
      ' ${_short(r.hourGold).padLeft(16)} |'
      ' ${_short(r.onlineMats).padLeft(17)} |'
      ' ${r.onlineKills.toStringAsFixed(0).padLeft(5)} |'
      ' ${(r.onlineKills * sim.config.eliteChance).toStringAsFixed(0).padLeft(4)} |'
      ' ${r.bossKills.toStringAsFixed(0).padLeft(4)} |'
      ' ${fossilPerDay.toStringAsFixed(0)}',
    );
  }
  stdout.writeln('');
  for (final r in sim.incomeLog) {
    stdout.writeln(
      '@research-income ${jsonEncode({'day': r.day, 'tier': r.tier, 'zone': r.zone, 'activeHours': _activeHoursPerDay, 'onlineGold': r.online, 'onlineMats': r.onlineMats, 'hourGold': r.hourGold, 'hourMats': r.hourMats, 'offBattleGold': r.offBattleGold, 'offBattleMats': r.offBattleMats, 'toUpgrades': r.toUpgrades, 'kills': r.onlineKills, 'elites': r.onlineKills * sim.config.eliteChance, 'bossKills': r.bossKills, 'fossil': fossilPerDay, 'abyss': _abyssDay != null && r.day >= _abyssDay!})}',
    );
  }
  stdout.writeln('');
}

/// 사냥터 도착 직후 — 일반 몬스터 20마리를 버티나. 벽은 보스뿐이어야 한다.
void _printEntryLog(_Player sim) {
  if (sim.entryLog.isEmpty) return;
  stdout.writeln('── 사냥터 도착 직후(일반 몬스터 20마리) ──');
  stdout.writeln('  목표: 몇 대 4~12 · 한 대 8~20% · 최저 15% 이상 · 죽지 않는다');
  stdout.writeln('  회차·사냥터 |  몇 대 | 한 대 |  최저 | 판정');
  for (final e in sim.entryLog) {
    final verdict =
        (e.dead
            ? '죽음 ← 문제'
            : (e.low < 0.15 ? '간신히' : (e.low > 0.7 ? '밋밋함' : '좋다'))) +
        (e.revived > 0 ? ' (탈피 ${e.revived}회)' : '');
    stdout.writeln(
      '  ${e.tier}·${e.zone.toString().padLeft(2)}       |'
      ' ${e.hits.toStringAsFixed(1).padLeft(6)} |'
      ' ${(e.bite * 100).toStringAsFixed(0).padLeft(3)}% |'
      ' ${(e.low * 100).toStringAsFixed(0).padLeft(4)}% | $verdict',
    );
  }
  stdout.writeln('');
}

/// `--print-threat-refit` — 도착 맷집 기준 위협 표(한 대 = 목표)를 run_config 의 zoneTiers 모양으로.
/// 기록이 없는 사냥터는 지금 값을 둔다. 적응형을 끈 채(`--set=threatAdaptTargetPct=0`) 몇 번 되풀이해 굳힌다.
void _printThreatRefit(_Player sim, RunConfig config) {
  final out = <List<double>>[];
  for (var t = 0; t < config.zoneTiers.length; t++) {
    final cur = config.zoneTiers[t].threat;
    final row = [...cur];
    for (final e in sim.entryLog) {
      if (e.tier == t && e.zone >= 1 && e.zone <= row.length) {
        row[e.zone - 1] = (e.refThreat * 100).roundToDouble() / 100;
      }
    }
    out.add(row);
  }
  stdout.writeln('threatRefit: ${jsonEncode(out)}');
}

/// 보스를 깬 날과 그때 전력이 최고치의 몇 %였나. 최종 보스 줄에 목표를 붙인다.
void _printBossLog(_Player sim) {
  if (sim.bossLog.isEmpty) return;
  final days = _targets.tierDays;
  final goal = _targets.finalBossPowerPct;
  stdout.writeln('');
  stdout.writeln('── 보스 격파(최고치 대비 전투력) ──');
  stdout.writeln(
    '  회차·사냥터 | 날짜(누적) | 전투력 % | 채움 평균 | 채움(강화·펫·장비·도감) | 곱 기준 축별',
  );
  for (final b in sim.bossLog) {
    final isFinal = b.zone == sim.config.zonesPerTier;
    final axis = b.axis.entries
        .map((e) => (e.value * 100).toStringAsFixed(0))
        .join('·');
    final target = isFinal && b.tier < goal.length
        ? '  ← 목표 ${(goal[b.tier] * 100).toStringAsFixed(0)}% · '
              '${days[b.tier].toStringAsFixed(0)}일'
        : '';
    stdout.writeln(
      '  ${b.tier}·${b.zone.toString().padLeft(2)}${isFinal ? '★' : ' '}     |'
      ' ${b.day.toStringAsFixed(1).padLeft(10)} |'
      ' ${(b.pct * 100).toStringAsFixed(1).padLeft(9)}% |'
      ' ${(b.fill.values.fold(0.0, (a, v) => a + math.min(1.0, v)) / b.fill.length * 100).toStringAsFixed(0).padLeft(7)}% |'
      ' ${b.fill.values.map((v) => (v * 100).toStringAsFixed(0)).join('·').padRight(22)} |'
      ' 공방 ${b.forge.toString().padLeft(2)}·장비등급 ${b.gearTier} | $axis$target',
    );
  }
  stdout.writeln('');
}

/// 하루 = 활동 + 오프라인 시간. 소수 일수를 사람이 읽는 표기로.
/// 큰 수를 읽기 쉽게(1234567 → 1.2M).
String _num(double v) {
  if (v >= 1e9) return '${(v / 1e9).toStringAsFixed(1)}B';
  if (v >= 1e6) return '${(v / 1e6).toStringAsFixed(1)}M';
  if (v >= 1e3) return '${(v / 1e3).toStringAsFixed(1)}K';
  return v.toStringAsFixed(0);
}

String _days(double d) {
  if (d < 1) return '${(d * 24).toStringAsFixed(1)}시간';
  return '${d.toStringAsFixed(1)}일';
}

/// 스테이지 1개당 소요(일 단위 → 분/시간/일).
String _perStage(double d) {
  final min = d * 24 * 60;
  if (min < 1) return '${(min * 60).toStringAsFixed(0)}초';
  if (min < 90) return '${min.toStringAsFixed(1)}분';
  if (min < 60 * 48) return '${(min / 60).toStringAsFixed(1)}시간';
  return '${(min / 60 / 24).toStringAsFixed(1)}일';
}

/// 곡선 모양을 보기 위한 표본 스테이지들(로그 간격 + 균등 간격 혼합).
List<int> _samplePoints(int finalStage) {
  final out = <int>{};
  for (final f in [0.01, 0.05, 0.1, 0.2, 0.4, 0.6, 0.8, 1.0]) {
    final v = (finalStage * f).round();
    if (v > 0) out.add(v);
  }
  final list = out.toList()..sort();
  return list;
}

/// 업그레이드를 사 가며 스테이지를 미는 가상 플레이어.
class _Player {
  _Player(this.config, this.marks);

  /// 사냥터 표를 맞추는 동안 사냥터마다 새 표를 넣으므로 바꿀 수 있어야 한다.
  RunConfig config;

  /// 표를 맞추는 중 — 보스를 잡을 수 있어도 자동으로 안 넘어간다(일정대로 머문다).
  bool fitting = false;

  /// [days] 일만큼(소수 가능) 논다. 활동·오프라인 비율은 [playDay] 와 같다.
  void playDays(double days) {
    var left = days;
    while (left > 0) {
      final d = left < 1 ? left : 1.0;
      left -= d;
      // ⚠️ 표 맞추기(`--fit-tiers`·`--fit-zones`)도 검증([playDay])과 **같은** 전투 밖 수입을 넣는다.
      // 예전엔 여기만 정액 10만/일(재료 0)이라 fit 과 검증이 어긋났다(2026-10-08).
      // 선물은 접속 중에 나온다 — 활동 구간 **한가운데** 능력치로 잰다([playDay] 와 같다).
      _online = true;
      _run(_activeHoursPerDay * 3600 * d / 2, 1.0);
      _addOffBattleIncome(d);
      _run(_activeHoursPerDay * 3600 * d / 2, 1.0);
      _online = false;
      _run(_offlineHoursPerDay * 3600 * d, _offlineEff);
      _forgeDays(d);
    }
  }

  /// 도달 시각을 기록할 스테이지들.
  final List<int> marks;

  /// 스테이지 → 도달 시점(소수 일수).
  final Map<int, double> reached = {};

  /// 스테이지 → 그 시점에 **일반 몬스터를 몇 대 때려야 죽었는지**.
  ///
  /// 방치 게임의 '타격감'은 이 값이 결정한다. 1이면 스치기만 해도 죽어서
  /// 성장할 이유가 안 느껴지고, 너무 크면 진행이 답답하다.
  final Map<int, int> hitsToKill = {};

  /// 스테이지별 생존 지표 — (보스 잡는 시간, 버티는 시간).
  final Map<int, ({double kill, double live})> survivalAt = {};

  /// 스테이지별 **서식지 수지** — 한 스테이지를 지나는 동안 맞은 양과 회복한 양
  /// (최대 체력 대비 비율). 보스가 아니라 **일반 몬스터 구간**을 잰다.
  ///
  /// 여기가 균형의 핵심이다: 회복이 피격보다 크면 위협도를 아무리 올려도
  /// 체력이 안 닳아 체력·방어·회복 업그레이드가 통째로 죽는다. 반대로 너무
  /// 크면 순항 구간에서도 계속 죽는다. 목표는 **순항에선 안 죽고 벽에서는
  /// 죽는다** — 즉 피격이 회복보다 조금 크다.
  final Map<int, ({double dmg, double heal})> habitatBudget = {};

  /// 스테이지별 **체력 궤적** — 한 스테이지를 마리 단위로 따라가며
  /// (맞고 → 잡고 회복) 체력이 어디까지 내려갔다가 어디서 끝나는지.
  /// 수지(합계)는 같아도 궤적은 다르다: 천천히 미끄러지는 것과
  /// 30~60% 를 오르내리는 것은 같은 수지에서 전혀 다른 게임이다.
  ///   hit   = 일반 몬스터 한 대(최대 체력 대비)
  ///   low   = 스테이지 중 가장 낮았던 체력
  ///   end   = 보스까지 끝낸 뒤 체력
  ///   dead  = 도중에 0 에 닿았나
  final Map<int, ({double hit, double low, double end, bool dead, int revived})>
  hpTrajectory = {};

  /// 날짜별 누적 골드 획득 — 공방 같은 새 소비처의 규모를 정할 때 쓴다.
  final Map<int, double> goldEarnedByDay = {};
  double _goldEarned = 0;

  /// 그 스테이지에서 **한 마리를 잡는 데 걸리는 초**(공속·걷기 포함).
  /// 화석 조각처럼 "처치당 지급"하는 재화가 시간당 얼마나 들어오는지의 기준.
  final Map<int, double> secPerKill = {};

  /// 지금까지 흘린 시뮬레이션 시간(일). 하루 = 활동 + 오프라인.
  double elapsedDays = 0;

  int stage = 1;

  /// 지금이 활동(접속) 구간인지 — 접속 보너스 적용 여부.
  bool _online = false;

  /// 직전 슬라이스의 스테이지 — 그 사이 구간을 클리어로 기록한다.
  int prevStage = 1;
  double gold = 0;
  int level = 1;

  /// **여태 가장 멀리 간 스테이지**(회차를 넘어가도 안 줄어든다).
  ///
  /// ⚠️ 장비·도감·펫은 프레스티지에서 **남는 자산**이다. 그런데 이 모델은
  /// 그것들을 `stage` 에 비례해 붙이고 있어서, 회차가 스테이지를 1 로
  /// 되돌리면 **장비를 잃은 것처럼** 계산됐다(2026-08-30). 남는 것은 남는
  /// 진행도를 기준으로 세야 한다.
  int careerStage = 1;
  int xp = 0;
  final Map<UpgradeKind, int> levels = {};

  /// 심연 결정으로 연 강화 상한 돌파 단계(2026-11-10) — 게임의 `upgradeSpecOf` 와 같은 규칙.
  final Map<UpgradeKind, int> capSteps = {};
  int abyssCrystals = 0;

  /// 심연 각인 레벨(2026-11-10) — 남은 결정으로 가장 싼 것부터.
  final Map<String, int> imprint = {};

  void buyImprints() {
    final cfg = config.abyss;
    if (!cfg.imprintOn) return;
    while (true) {
      String? best;
      int? bestCost;
      for (final k in cfg.imprint.keys) {
        final c = cfg.imprintCost(imprint[k] ?? 0);
        if (c <= abyssCrystals && (bestCost == null || c < bestCost)) {
          best = k;
          bestCost = c;
        }
      }
      if (best == null) return;
      abyssCrystals -= bestCost!;
      imprint[best] = (imprint[best] ?? 0) + 1;
    }
  }

  UpgradeSpec _spec(UpgradeKind k) {
    final st = capSteps[k] ?? 0;
    return st <= 0 || !config.abyss.capBreakable(k)
        ? config.upgrade(k)
        : config.upgrade(k).withCapBonus(st * config.abyss.capStep);
  }

  /// 결정으로 상한 돌파를 산다 — 상한에 닿은 줄부터, 싼 단계부터.
  void buyCapSteps() {
    while (true) {
      UpgradeKind? best;
      int? bestCost;
      for (final k in config.upgrades.keys) {
        if (!config.abyss.capBreakable(k)) continue;
        if (_spec(k).canBuyAt(levels[k] ?? 0)) continue;
        final c = config.abyss.capStepCost(capSteps[k] ?? 0);
        if (c == null || c > abyssCrystals) continue;
        if (bestCost == null || c < bestCost) {
          best = k;
          bestCost = c;
        }
      }
      if (best == null) return;
      abyssCrystals -= bestCost!;
      capSteps[best] = (capSteps[best] ?? 0) + 1;
    }
  }

  final Map<MaterialKind, double> materials = {};

  /// 지금까지 **번** 재료 누계(남은 양과 비교해 미사용 비율을 본다).
  final Map<MaterialKind, double> earnedMaterials = {};

  /// 업그레이드를 못 산 이유 집계 — **체감**은 재고가 아니라 "뭐가 막았나"다.
  /// 재고 스냅샷은 방금 지른 직후냐 아니냐로 크게 튀어 지표로 못 쓴다.
  final Map<int, ({int gold, int mat})> blockedAt = {};
  int _blockGold = 0;
  int _blockMat = 0;

  /// 스테이지 체크포인트에서의 (남은 재료, 남은 골드) — 어디서 남아도는지 본다.
  final Map<int, ({double mat, double gold, double earned})> matAt = {};

  /// 보스를 깬 기록 — (회차, 사냥터, 날짜, 최고치 대비 %, 축별 %, 강화 채움).
  final List<
    ({
      int tier,
      int zone,
      double day,
      double pct,
      Map<String, double> axis,
      double upgradeFill,
      Map<String, double> fill,
      int forge,
      int gearTier,
    })
  >
  bossLog = [];

  /// 항목별 **채움률**(0~1) — 곱하지 않고 각 항목이 최고치까지 얼마나 왔나.
  ///   강화 = 레벨 합 / maxLevel 합
  ///   펫   = (펫 공격 배율 - 1) / (최고치 배율 - 1)
  ///   장비 = 장비만 뗀 전투력 이득 / 최고치 장비의 이득 (넘으면 100% 초과)
  ///   도감 = 정복 종 / 전 종
  Map<String, double> get _fillByAxis {
    final top = ceilingParts(
      config,
      _ceilingData,
      _targets.ceiling,
      level: level,
    );
    final me = powerParts;
    double gearGain(Map<ItemOptionKind, double> gear) {
      final base = (
        upgrades: top.upgrades,
        level: top.level,
        petAttackMult: top.petAttackMult,
        petHpMult: top.petHpMult,
        gear: const <ItemOptionKind, double>{},
        dexConquered: top.dexConquered,
      );
      final withGear = (
        upgrades: top.upgrades,
        level: top.level,
        petAttackMult: top.petAttackMult,
        petHpMult: top.petHpMult,
        gear: gear,
        dexConquered: top.dexConquered,
      );
      return combatPower(composeStats(config, _ceilingData, withGear)) /
              combatPower(composeStats(config, _ceilingData, base)) -
          1;
    }

    final topGear = gearGain(top.gear);
    return {
      '강화': _upgradeFill,
      '펫': _petFill,
      '장비': topGear <= 0 ? 0 : gearGain(me.gear) / topGear,
      '도감': me.dexConquered / _ceilingData.speciesCount,
    };
  }

  /// 강화 레벨 합 / maxLevel 합 — "강화를 얼마나 채웠나"(참고용).
  double get _upgradeFill {
    var have = 0, cap = 0;
    for (final e in config.upgrades.entries) {
      final m = upgradeRefLevel(_ceilingSpec, e.key, e.value.maxLevel);
      if (m == null) continue;
      cap += m;
      have += math.min(m, levels[e.key] ?? 0);
    }
    return cap == 0 ? 0 : have / cap;
  }

  /// 최고치와 **같은 조립**으로 넣을 이 유저의 재료(power_ceiling.dart).
  /// 버프·탭 부스트·종 패시브는 뺀다 — 최고치에도 없다.
  PowerParts get powerParts => (
    upgrades: Map.of(levels),
    level: level,
    petAttackMult: petAttackMult,
    petHpMult:
        1 +
        (_ceilPets.petHpMult - 1) * _petFill * researchPetShareMult(_research),
    gear: gear,
    dexConquered: dexConquered,
  );

  // ── 펫·도감: 날짜별 가정 곡선(balance_targets.json → accumulation) ──
  // ⚠️ 가정이다 — 브리딩 타이머·훈련 골드·돌파로 실제로 닿는지 따로 검증한다.
  PowerParts get _ceilPets => _ceilPetsCache ??= ceilingParts(
    config,
    _ceilingData,
    _targets.ceiling,
    level: 1,
  );
  PowerParts? _ceilPetsCache;

  double get _petFill =>
      _targets.curveAt('petFillByDay', elapsedDays * _engage);

  /// 펫 공격 배율 — 최고치 배율까지 채움만큼.
  double get petAttackMult =>
      1 +
      (_ceilPets.petAttackMult - 1) *
          _petFill *
          (1 + _trainPet) *
          researchPetShareMult(_research);

  int get dexConquered =>
      (_ceilingData.speciesCount *
              _targets.curveAt('dexFillByDay', elapsedDays * _engage))
          .round();

  // ── 장비: 공방 규칙으로 계산 ──
  //
  // 처치 골드의 일부로 공방을 올리고(골드 + 타이머), 그 레벨의 등급 확률로
  // 하루 화석만큼 뽑아 부위마다 **가장 좋은 것**을 낀다. 옵션 값은 같은 등급을
  // N 번 뽑았을 때의 최고 백분위(N/(N+1))로 본다.
  int forgeLevel = 0;
  double forgeFund = 0;

  /// 진행 중인 공방 등급업이 끝나는 날(없으면 null).
  double? forgeUpUntil;

  /// 부위 하나당 등급별 "쓸 만한 장비" 누적 개수.
  final List<double> gearDraws = List.filled(_ceilingData.items.tierCount, 0.0);

  /// 지금 끼고 있는 장비의 옵션 합(%).
  Map<ItemOptionKind, double> gear = const {};

  /// 가장 좋은 장비 등급(-1 = 없음).
  int gearTier = -1;

  void _forgeDays(double days) {
    final forge = _ceilingData.forge;
    final items = _ceilingData.items;
    final end = elapsedDays;
    var t = end - days;
    while (forgeLevel < forge.maxLevel) {
      final until = forgeUpUntil;
      if (until != null) {
        if (until > end) break;
        t = math.max(t, until);
        forgeLevel++;
        forgeUpUntil = null;
        continue;
      }
      final cost = forge.levelUpGold(forgeLevel).toDouble();
      if (forgeFund < cost) break;
      forgeFund -= cost;
      forgeUpUntil =
          t +
          forge.levelUpDuration(forgeLevel, research: _research).inSeconds /
              86400;
    }

    final acc = _targets.accumulation;
    final fossils =
        (forge.fossilPerSecond * 3600 * _activeHoursPerDay +
            forge.fossilPerSecond *
                forge.fossilOfflineRatio *
                3600 *
                _offlineHoursPerDay) *
        days;
    final w = forge.tierWeights(forgeLevel, items.tierCount);
    final perSlot =
        fossils /
        items.slots.length *
        (acc['forgeUsefulOptionChance'] as num).toDouble();
    for (var i = 0; i < w.length; i++) {
      gearDraws[i] += perSlot * w[i];
    }
    var top = -1;
    for (var i = 0; i < gearDraws.length; i++) {
      if (gearDraws[i] >= 1) top = i;
    }
    gearTier = top;
    if (top < 0) {
      gear = const {};
      return;
    }
    final n = gearDraws[top];
    final roll = math.max(
      math.pow(n / (n + 1), items.optionCurve).toDouble(),
      _gearPolish,
    );
    final build =
        (_targets.ceiling['gear'] as Map<String, dynamic>)['build']
            as Map<String, dynamic>;
    final out = <ItemOptionKind, double>{};
    for (final e in build.entries) {
      final kind = ItemOptionKind.fromKey(e.key);
      final r = items.optionPool.firstWhere((x) => x.kind == kind);
      out[kind] =
          (r.min + (r.maxAt(top) - r.min) * roll) *
          (e.value as num).toDouble() *
          _gearScale *
          items.starMult(_gearStars, kind) *
          r.effectScale; // 저장 눈금 → 효과(%) — 앱 `equipmentBonus` 와 같은 단위
    }
    gear = out;
  }

  /// 전체 피해 중 곤충 몫(앱 `splitAttack` 의 petShare = 합/(1+합)).
  double get _petShare =>
      petAttackMult <= 1 ? 0.0 : (petAttackMult - 1) / petAttackMult;

  /// 오행 상극 — **§7 기준 밖**. 곤충 지분 중 상극이 걸린 몫만큼만 늘어난다.
  /// ⚠️ `baselineStats` 에는 절대 넣지 마라(시뮬 안에서 스스로 상쇄된다).
  double get _restrainMult {
    final restrained = _petShare * (_petRestrainCount.clamp(0, 3) / 3.0);
    return 1 + restrained * (config.petRestrainMult - 1);
  }

  /// **적응형 기준**(앱의 `_petStats`) — 강화 + 레벨 + 펫 공격.
  ///
  /// 체력은 **캐릭터 몫**만 둔다. 앱에서 곤충 체력은 팀 체력을 늘리지만 그만큼
  /// 캐릭터 몫(`playerHpMult`)이 줄어 캐릭터 체력은 그대로다 — 한 대는
  /// 캐릭터가 받는다.
  CharacterStats get baselineStats {
    final s = _baseStats;
    return CharacterStats(
      attack: s.attack * petAttackMult,
      attackSpeed: s.attackSpeed,
      rewardMultiplier: s.rewardMultiplier,
      critChance: s.critChance,
      critDamage: s.critDamage,
      bossDamage: s.bossDamage,
      maxHp: s.maxHp,
      defense: s.defense,
      hpRegen: s.hpRegen,
      xpMultiplier: s.xpMultiplier,
      bugFind: s.bugFind,
      materialFind: s.materialFind,
      evade: s.evade,
      boostBonus: s.boostBonus,
    );
  }

  /// 실제로 몬스터를 때리는 능력치(앱의 `_stats`) — 앱과 같은 순서:
  /// 기준 → 장비 → (종 패시브) → 도감 → 버프·탭 → 치명확률 상한.
  CharacterStats get stats => _statsWith(activeAvg: true);

  /// 액티브를 **뺀** 전투 능력치 — 보스전은 액티브를 따로 얹는다([_bossDamageIn]).
  CharacterStats get _statsNoActives => _statsWith(activeAvg: false);

  CharacterStats _statsWith({required bool activeAvg, bool hunt = false}) {
    final b = baselineStats;
    // [hunt] = 사냥 능력치(앱 `huntStatsOf`) — 버프·탭 부스트·오행 상극을 뺀다.
    final tap = hunt ? 1.0 : _tapBoostAvg;
    var s = CharacterStats(
      attack:
          b.attack *
          _passiveAttackMult *
          (hunt ? 1.0 : _restrainMult * _buffMult(_online, (x) => x.attack)) *
          tap,
      // 부스트는 공속에도 실린다 — 얼마나 실리는지는 `boostSpeedFactor` 다.
      // 버프(광폭화 공속)는 지금 구간(활동/방치)의 가동률로 — [_buffMult].
      attackSpeed:
          b.attackSpeed *
          (1 + (tap - 1) * config.boostSpeedFactor) *
          (hunt ? 1.0 : _buffMult(_online, (x) => x.attackSpeed)),
      rewardMultiplier: b.rewardMultiplier,
      critChance: b.critChance,
      critDamage: b.critDamage,
      bossDamage: b.bossDamage,
      maxHp: b.maxHp,
      defense: b.defense,
      hpRegen: b.hpRegen,
      xpMultiplier: b.xpMultiplier,
      bugFind: b.bugFind,
      materialFind: b.materialFind,
      evade: b.evade,
      boostBonus: b.boostBonus,
    );
    // ⚠️ 장비의 체력·방어를 **반드시** 태운다(applyEquipment 가 한다). 빼면
    // 시뮬이 "피가 닳는다"고 하는데 실기는 안 닳는다.
    s = applyEquipment(
      s,
      gear,
      critBudget: config.critBudgetGear,
      evadeBudget: config.evadeBudgetGear,
    );
    s = _ceilingData.dex.apply(s, dexConquered, dexConquered);
    // 도감 세트 — 어느 종을 먼저 정복할지 모르므로 "세트가 다 찼을 확률"만큼(정복 비율 ^ 종 수) 기댓값으로 얹는다.
    // 상한 쪽 어림: 정복만으로 마지막 단계(`setStages` share 1)까지 받는 것으로 친다 — 실제는 이보다 약하다.
    s = applySpeciesPassives(s, {
      for (final e in _ceilingData.dex.sets)
        if (e.id != 'world') // 나중에 열리는 종 세트는 곡선 밖(경험치)
          e.stat:
              e.value *
              math
                  .pow(
                    math.min(1.0, dexConquered / _ceilingData.speciesCount),
                    e.species.length,
                  )
                  .toDouble(),
    });
    s = _applySkills(s, activeAvg: activeAvg);
    s = _applyFairy(s, activeAvg: activeAvg);
    s = _applyGuild(s);
    s = applyAbyssImprint(s, config.abyss, imprint);
    // 강화 갈림길(2026-12-28, 끄기 `--no-forks`) — 관문이 보스라 보스 쪽(둘째)을 고른 유저로 어림한다.
    // 보스 체력 −x 는 보스 피해로, 보스에게 받는 피해 −x 는 맷집으로 옮겨 넣는다(일반 몬스터에도 맷집이 붙어 조금 너그럽다).
    if (!_noForks) {
      final m = AbyssMutation.combine([
        for (final line in config.upgradeForks.entries)
          for (final f in line.value.entries)
            if ((levels[line.key] ?? 0) >= f.key)
              f.value[line.key == UpgradeKind.reward ? 0 : 1],
      ]);
      if (m != null) {
        s = applyAbyssMutation(
          s,
          AbyssMutation(
            id: '',
            mult: {
              'bossDamage': 1 / m.of('bossHp'),
              'defense': 1 / m.of('bossThreat'),
              'hpRegen': m.of('hpRegen'),
              'gold': m.of('gold'),
              'maxHp': m.of('maxHp'),
              'attack': m.of('attack'),
            },
          ),
        );
      }
    }
    s = applyResearchStats(
      s,
      _research,
      evadeBudget: config.evadeBudgetResearch,
    );
    return capCritChance(s, config.critChanceMax);
  }

  // ── 길드 버프(1.0.15): 길드 레벨 = guild.json 곡선 × 가정 하루 경험치(balance_targets →
  // guild.expPerDay, 활동적인 20인 길드) · 포인트를 guild.skillOrder 순서로 찍는다. 앱과 같은 함수.
  // ⚠️ 가정이다(펫·도감·스킬 곡선과 같은 처지) — 길드에 안 든 유저는 0, 느슨한 길드는 더 느리다.
  CharacterStats _applyGuild(CharacterStats s) {
    final cfg = _guildConfig;
    final g = _targets.raw['guild'] as Map<String, dynamic>?;
    if (_noGuild || cfg == null || g == null) return s;
    final exp = ((g['expPerDay'] as num?)?.toDouble() ?? 0) * elapsedDays;
    var points = cfg.level.points(cfg.level.levelOf(exp.round()).level);
    final levels = <String, int>{};
    for (final id in (g['skillOrder'] as List? ?? const [])) {
      if (points <= 0) break;
      final def = cfg.skill('$id');
      if (def == null || (levels[def.id] ?? 0) >= def.max) continue;
      levels[def.id] = (levels[def.id] ?? 0) + 1;
      points--;
    }
    return applyGuildStats(s, guildBonus(cfg.skills, levels));
  }

  // ── 캐릭터 스킬(§2.8): 날짜별 가정 곡선(balance_targets.json → skillFillByDay) ──
  // 로드아웃 순서대로 열린 칸만큼 끼고, 채움만큼 레벨을 올린다. 패시브는 상시(앱과 같은
  // 함수), 액티브는 **온라인만** 평균 가동률 — 방치 정산에는 스킬이 없다.
  double get skillFill =>
      _targets.curveAt('skillFillByDay', elapsedDays * _engage);

  CharacterStats _applySkills(CharacterStats s, {bool activeAvg = true}) {
    final cfg = _skillConfig;
    // ⚠️ 온라인 여부로 가르지 않는다 — 탭 부스트(_tapBoostAvg)와 **같은 규약**(버프는 2026-10-25 부터 구간별 가동률).
    // 이 시뮬에서 `stats` 는 "접속해서 싸울 때의 전력"이고, 오프라인은 그 전력 × offlineEfficiency
    // 로 근사한다. 표 맞추기(`--fit-tiers`)도 이 값을 도착 전력으로 쓴다. 온라인에만 넣으면
    // 표를 잴 때(오프라인 상태) 스킬이 빠져 몬스터가 약하게 뽑히고, 실제 접속 플레이는 스킬이
    // 있어 목표보다 빨라진다(2026-09-15 실측: 91일 → 77일).
    final eq = _skillEquip;
    if (cfg == null || eq == null) return s;
    final (:equipped, :levels, :lv) = eq;
    s = applySkillPassives(
      s,
      cfg,
      levels: levels,
      equipped: equipped,
      petCount: 3,
      critBudget: config.critBudgetOther,
      tune: _skillTune,
    );
    var atkSpeed = 1.0, attack = 1.0;
    for (final (i, id) in equipped.indexed) {
      final def = cfg.byId(id);
      if (def == null || !def.isActive) continue;
      final st = cfg.statAt(def, lv, _skillTune);
      final cd = st.cooldown * _skillCdMult;
      if (cd <= 0) continue;
      final chain = _chainGain(cfg, equipped, i, lv);
      final v = st.value(extra: 1 + chain.power);
      final dur = st.seconds * (1 + chain.duration);
      switch (def.effect) {
        case 'attackSpeed':
          final up = (dur / cd).clamp(0.0, 1.0);
          atkSpeed *= 1 + (v - 1) * up;
        case 'burstDamage' || 'areaDamage':
          // 쿨마다 "값 초 분량" 한 방(skillBurstDamage) → 초당 피해 × (1 + 값/쿨).
          attack *= 1 + v / cd;
        case 'petPower':
          // 여왕의 부름 — 곤충 몫(_petShare)만 × 값. 캐릭터 몫은 그대로.
          final up = (dur / cd).clamp(0.0, 1.0);
          attack *= 1 + _petShare * (v - 1) * up;
      }
    }
    if (!activeAvg || (atkSpeed == 1 && attack == 1)) return s;
    return CharacterStats(
      attack: s.attack * attack,
      attackSpeed: s.attackSpeed * atkSpeed,
      rewardMultiplier: s.rewardMultiplier,
      critChance: s.critChance,
      critDamage: s.critDamage,
      bossDamage: s.bossDamage,
      maxHp: s.maxHp,
      defense: s.defense,
      hpRegen: s.hpRegen,
      xpMultiplier: s.xpMultiplier,
      bugFind: s.bugFind,
      materialFind: s.materialFind,
      evade: s.evade,
      boostBonus: s.boostBonus,
    );
  }

  // ── 동행 요정(docs/design_fairy.md): fairy_sim 실측 곡선(accumulation.fairyByDay) ──
  // 패시브(기본·부가 능력치)는 앱과 같은 함수(`applyFairyStats`). 스킬은 스킬 액티브와 같은 규약 —
  // 사냥터는 평균 가동률, 보스전은 시작 때 준비됨([_bossDamageIn]). 생존형(회복·버티기)은 빠진다(보수적).

  /// 지금 날짜의 동행 요정(곡선은 계단 — 그날까지의 마지막 점). 없으면 null.
  Fairy? get _fairy {
    final cfg = _fairyConfig;
    final pts = _targets.accumulation['fairyByDay'] as List?;
    if (_noFairy || cfg == null || pts == null) return null;
    List? cur;
    for (final p in pts) {
      if (((p as List)[0] as num) <= elapsedDays * _engage) cur = p;
    }
    if (cur == null) return null;
    final g = (cur[1] as num).toInt();
    if (g < 0 || g >= FairyGrade.values.length) return null;
    return Fairy(
      id: 'sim',
      kind: _fairyKind,
      grade: FairyGrade.values[g],
      sub: _fairySub,
      level: math.max(1, (cur[2] as num).toInt()),
      baseRoll: (cur[3] as num).toInt(),
      subRoll: (cur[4] as num).toInt(),
    );
  }

  /// 스킬을 쓰는 요정들 — 동행(×1) + 도우미(보통 난이도부터, 능력치 없이 스킬만). 도우미는 한 등급 아래·레벨 1
  /// 로 본다(가루는 동행에 다 쓰는 유저). 종류는 `--fairy-helper=`(기본 ignis · `off` 면 뺀다).
  List<({Fairy f, double mult})> get _fairyCasters {
    final cfg = _fairyConfig;
    final f = _fairy;
    if (cfg == null || f == null) return const [];
    return [
      (f: f, mult: 1.0),
      if (_fairyHelper != 'off' && cfg.helperOpen(_tier) && f.grade.index > 0)
        (
          f: Fairy(
            id: 'sim2',
            kind: _fairyHelper,
            grade: FairyGrade.values[f.grade.index - 1],
            sub: f.sub,
          ),
          mult: cfg.helperSkillMult,
        ),
    ];
  }

  CharacterStats _applyFairy(CharacterStats s, {required bool activeAvg}) {
    final cfg = _fairyConfig;
    final f = _fairy;
    if (cfg == null || f == null) return s;
    final bonus = cfg.statBonus(f);
    s = applyFairyStats(s, bonus);
    // 곤충 몫(티타니아 등)은 곤충 피해에만 — 캐릭터 몫은 그대로(스킬 petPower 와 같은 규약).
    var attack = 1 + _petShare * (bonus['petShare'] ?? 0);
    var speed = 1.0;
    for (final c in _fairyCasters) {
      final def = cfg.byId(c.f.kind);
      if (!activeAvg || def == null) continue;
      final sk = def.skill;
      final cd = sk.cooldown.inMilliseconds / 1000 * _skillCdMult;
      final up = cd <= 0
          ? 0.0
          : (sk.duration.inMilliseconds / 1000 / cd).clamp(0.0, 1.0);
      final v = cfg.skillValue(c.f) * c.mult;
      if (cd > 0) {
        switch (sk.effect) {
          case 'burstDamage':
            attack *= 1 + v / cd;
          case 'attackSpeed':
            speed *= 1 + v * up;
          case 'petPower':
            attack *= 1 + _petShare * v * up;
          case 'critWindow':
            attack *= 1 + (v / cd).clamp(0.0, 1.0) * _forcedCritGain(s);
        }
      }
    }
    if (attack == 1 && speed == 1) return s;
    return CharacterStats(
      attack: s.attack * attack,
      attackSpeed: s.attackSpeed * speed,
      rewardMultiplier: s.rewardMultiplier,
      critChance: s.critChance,
      critDamage: s.critDamage,
      bossDamage: s.bossDamage,
      maxHp: s.maxHp,
      defense: s.defense,
      hpRegen: s.hpRegen,
      xpMultiplier: s.xpMultiplier,
      bugFind: s.bugFind,
      materialFind: s.materialFind,
      evade: s.evade,
      boostBonus: s.boostBonus,
    );
  }

  /// 볼테아 — "모든 공격 치명"이 켜진 동안 피해가 몇 배 오르나(−1). 켜진 비율은 호출부가 곱한다.
  double _forcedCritGain(CharacterStats s) {
    final c = s.critChance.clamp(0.0, 1.0);
    final avg = 1 + c * (s.critDamage - 1);
    return (1 - c) * (s.critDamage - 1) / avg;
  }

  /// 난이도마다 최종 보스를 깬 순간의 요정 보스 관문 기여(요정만 뺐을 때 대비 +%).
  final List<({int tier, String grade, int lv, double share})> fairyBossLog =
      [];

  ({int tier, String grade, int lv, double share}) fairyBossShare() {
    final f = _fairy;
    final saved = _noFairy;
    try {
      _noFairy = true;
      final none = bossHpAtLimit(1);
      _noFairy = saved;
      final withF = bossHpAtLimit(1);
      return (
        tier: _tier,
        grade: f?.grade.key ?? '-',
        lv: f?.level ?? 0,
        share: none <= 0 ? 0 : withF / none - 1,
      );
    } finally {
      _noFairy = saved;
    }
  }

  /// 칸 순서 연계의 평균 몫 — 뒤 스킬 한 번마다 앞 스킬이 적어도 한 번 돌았을 비율(쿨 비)만큼.
  ({double power, double duration}) _chainGain(
    SkillConfig cfg,
    List<String> equipped,
    int i,
    int lv,
  ) {
    final c = cfg.chainInto(equipped, i);
    final from = c == null ? null : cfg.byId(c.from);
    final to = c == null ? null : cfg.byId(c.to);
    if (c == null || from == null || to == null) return (power: 0, duration: 0);
    final a = cfg.statAt(from, lv, _skillTune).cooldown;
    final b = cfg.statAt(to, lv, _skillTune).cooldown;
    final rate = a <= 0 ? 0.0 : (b / a).clamp(0.0, 1.0);
    return switch (c.effect) {
      'power' => (power: c.value * rate, duration: 0),
      'duration' => (power: 0, duration: c.value * rate),
      // 보스 물기(2.5초)마다 한 대 — 방벽 지속 동안 막은 수.
      'blocked' => (power: c.value * c.max * rate, duration: 0),
      _ => (power: 0, duration: 0),
    };
  }

  /// 지금 끼고 있는 스킬 — 로드아웃 순서대로 열린 칸만큼, 채움만큼의 레벨. 없으면 null.
  ({List<String> equipped, Map<String, int> levels, int lv})? get _skillEquip {
    final cfg = _skillConfig;
    if (cfg == null) return null;
    final lv =
        _skillLevel ??
        (skillFill * cfg.maxLevel).floor().clamp(0, cfg.maxLevel);
    if (lv <= 0) return null;
    final equipped = _skillLoadout.take(cfg.slotsFor(_tier)).toList();
    return (
      equipped: equipped,
      levels: {for (final id in equipped) id: lv},
      lv: lv,
    );
  }

  /// 방어형 스킬(§2.8) — 흡즙(처치 회복 ×)·탈피(쓰러지면 부활)·번데기 방벽(피해 무효).
  ///
  /// 능력치가 아니라 **체력 궤적**에 붙으므로 [stats] 에 못 싣는다 — 체력을 굴리는
  /// 곳(도착 기록·궤적·보스 생존)이 이 값을 따로 읽는다. 예전엔 셋 다 빠져 있어서
  /// 방어형 로드아웃의 생존력을 이 도구로 잴 수 없었다(2026-09-20 점검).
  /// 앱과 같은 함수(`skillKillHealMult`·`skillRevive`)로 뽑는다.
  /// 번데기 방벽은 **자동발동**(쿨이 차면 바로)으로 본다 — 물기 직전 반사·쿨 환급은
  /// 직접 눌렀을 때만 붙어서 뺀다(액티브 가동률을 자동으로 재는 것과 같은 규약).
  _SkillDefense get _skillDefense {
    final cfg = _skillConfig;
    final eq = _skillEquip;
    if (cfg == null || eq == null) {
      return (
        healMult: researchKillHealMult(_research),
        revive: null,
        guard: null,
      );
    }
    final r = skillRevive(
      cfg,
      levels: eq.levels,
      equipped: eq.equipped,
      tune: _skillTune,
    );
    ({double duration, double cooldown})? guard;
    for (final id in eq.equipped) {
      final def = cfg.byId(id);
      if (def?.effect != 'invulnerable' || !def!.isActive) continue;
      final st = cfg.statAt(def, eq.levels[id] ?? eq.lv, _skillTune);
      final cd = st.cooldown * _skillCdMult;
      final dur = st.seconds;
      if (cd > 0 && dur > 0) guard = (duration: dur, cooldown: cd);
    }
    return (
      healMult:
          researchKillHealMult(_research) *
          skillKillHealMult(
            cfg,
            levels: eq.levels,
            equipped: eq.equipped,
            tune: _skillTune,
          ),
      revive: r == null
          ? null
          : (
              hpFraction: r.hpFraction,
              cooldown: r.cooldown.inMilliseconds / 1000 * _skillCdMult,
            ),
      guard: guard,
    );
  }

  /// 난이도마다 최종 보스를 깬 순간의 [skillBossShare].
  final List<({int tier, int lv, Map<String, double> share})> skillBossLog = [];

  /// 스킬 **한 칸**이 보스 관문을 얼마나 넓히나 — 그 스킬만 꼈을 때 잡을 수 있는 보스 체력 ÷
  /// 아무것도 안 꼈을 때 − 1. 날짜(±5일씩 흔들린다)와 달리 결정론이라 스킬끼리 바로 비교된다.
  /// 레벨은 지금 채움(skillFillByDay)의 레벨.
  ({int tier, int lv, Map<String, double> share}) skillBossShare() {
    final cfg = _skillConfig;
    final saved = _skillLoadout;
    final out = <String, double>{};
    var lv = 0;
    try {
      _skillLoadout = const [];
      final none = bossHpAtLimit(1);
      for (final def in cfg?.skills ?? const <SkillDef>[]) {
        _skillLoadout = [def.id];
        lv = _skillEquip?.lv ?? 0;
        out[def.id] = none <= 0 ? 0 : bossHpAtLimit(1) / none - 1;
      }
    } finally {
      _skillLoadout = saved;
    }
    return (tier: _tier, lv: lv, share: out);
  }

  /// 보스전 [sec] 초 동안 넣는 총 피해 — 액티브는 **시작 때 준비됨**으로 본다.
  ///
  /// 보스전은 10초 안팎이라 평균 가동률(지속/쿨)로 넣으면 크게 틀린다: 질풍 채집(10초/90초)은
  /// 평균으론 +11% 지만 보스전에선 싸움 내내 켜져 있다. 유저는 도전 버튼을 직접 누르므로
  /// 쿨이 찬 뒤에 들어간다 — 방어형([_bossLive])과 **같은 규약**이다(2026-09-22).
  /// 사냥터(일반 몬스터)는 계속 돌므로 평균 가동률 그대로 둔다([stats]).
  double _bossDamageIn(double sec) {
    final st = _statsNoActives;
    final hit = baselineHitPower(st, boss: true);
    var dmg = hit * st.attackSpeed * sec;
    dmg += _fairyBossExtra(st, hit, sec);
    final cfg = _skillConfig;
    final eq = _skillEquip;
    if (cfg == null || eq == null || sec <= 0) return dmg;
    for (final (i, id) in eq.equipped.indexed) {
      final def = cfg.byId(id);
      if (def == null || !def.isActive) continue;
      final sk = cfg.statAt(def, eq.lv, _skillTune);
      final chain = _chainGain(cfg, eq.equipped, i, eq.lv);
      final cd = sk.cooldown * _skillCdMult;
      final dur = sk.seconds * (1 + chain.duration);
      final v = sk.value(boss: true, extra: 1 + chain.power);
      // 0 초에 첫 발, 그 뒤 쿨마다.
      for (var t = 0.0; t < sec; t += cd <= 0 ? sec : cd) {
        switch (def.effect) {
          case 'attackSpeed':
            dmg += hit * st.attackSpeed * (v - 1) * math.min(dur, sec - t);
          case 'burstDamage' || 'areaDamage':
            // 앱과 같은 함수(값 = 몇 초 분량). 타이밍 보너스는 직접 눌렀을 때만.
            dmg += skillBurstDamage(st, v, boss: true);
          case 'petPower':
            dmg +=
                hit *
                st.attackSpeed *
                _petShare *
                (v - 1) *
                math.min(dur, sec - t);
        }
      }
    }
    return dmg;
  }

  /// 보스전 [sec] 초 동안 요정 스킬이 더하는 피해 — 스킬 액티브와 같은 규약(시작 때 준비됨, 쿨마다).
  double _fairyBossExtra(CharacterStats st, double hit, double sec) {
    var sum = 0.0;
    for (final c in _fairyCasters) {
      sum += _fairyCastExtra(c.f, c.mult, st, hit, sec);
    }
    return sum;
  }

  double _fairyCastExtra(
    Fairy f,
    double mult,
    CharacterStats st,
    double hit,
    double sec,
  ) {
    final cfg = _fairyConfig;
    final def = cfg?.byId(f.kind);
    if (cfg == null || def == null || sec <= 0) return 0;
    final sk = def.skill;
    final cd = sk.cooldown.inMilliseconds / 1000 * _skillCdMult;
    final dur = sk.duration.inMilliseconds / 1000;
    final v = cfg.skillValue(f) * mult;
    var extra = 0.0;
    for (var t = 0.0; t < sec; t += cd <= 0 ? sec : cd) {
      switch (sk.effect) {
        case 'burstDamage' || 'bossBurst':
          extra += skillBurstDamage(st, v, boss: true);
        case 'attackSpeed':
          extra += hit * st.attackSpeed * v * math.min(dur, sec - t);
        case 'petPower':
          extra +=
              hit * st.attackSpeed * _petShare * v * math.min(dur, sec - t);
        case 'critWindow':
          // v = 모든 공격이 치명인 시간(초).
          extra +=
              hit * st.attackSpeed * _forcedCritGain(st) * math.min(v, sec - t);
      }
    }
    return extra;
  }

  /// 보스전에서 버티는 시간(초) — 초당 순손실 [net] 에 방어형 스킬을 얹는다.
  ///
  /// 탈피: 쓰러질 때 쿨이 돌았으면 최대 체력 × 비율로 일어난다(보스전 시작엔 준비됐다고 본다).
  /// 번데기 방벽: 쿨마다 지속 시간만큼 피가 안 준다 → 버티는 시간이 그만큼 늘어난다.
  double _bossLive(double maxHp, double net) {
    if (net <= 0) return double.infinity;
    final d = _skillDefense;
    var live = maxHp / net;
    final r = d.revive;
    if (r != null) {
      var readyAt = 0.0;
      // 쿨이 짧으면 여러 번 — 상한은 무한 루프 방지용.
      for (var i = 0; i < 20 && live >= readyAt; i++) {
        readyAt = live + r.cooldown;
        live += r.hpFraction * maxHp / net;
      }
    }
    final g = d.guard;
    if (g != null) {
      // 막는 시간도 흐르므로 한 바퀴(쿨)마다 지속만큼 늘어난다 — 첫 발은 바로 나간다.
      live += g.duration * (1 + (live / g.cooldown).floor());
    }
    return live;
  }

  CharacterStats get _baseStats => deriveStats(
    config,
    upgradeLevels: levels,
    characterLevel: level,
    // 채집함 상한 = 곤충 버프 상한과 같다(§2.1). 상한까지 모았다고 본다.
    bugsCollected: 50,
  );

  /// 사냥 능력치(앱 `huntStatsOf`) — 실제 전투 능력치에서 **버프·탭 부스트·지속형 액티브를 뺀** 값.
  /// 펫·장비·종 패시브·스킬 패시브·요정·길드·도감은 들어간다. 교환소·선물·일일보상이 쓴다.
  /// (오행 상극도 뺀다 — 지역 속성에 따라 켜지는 값이라 앱 사냥 능력치에 없다.)
  CharacterStats get huntStats => _statsWith(activeAvg: false, hunt: true);

  /// [minutes]분 직접 사냥한 골드·재료(종류당) — 게임과 같은 `huntMinutesReward`.
  ({double gold, double mats}) _huntMinutes(CharacterStats s, double minutes) {
    final r = huntMinutesReward(
      config,
      stats: s,
      stage: stage,
      minutes: minutes,
      tier: _tier,
    );
    return (gold: r.gold.toDouble(), mats: r.materialsEach.toDouble());
  }

  /// 하루치 전투 밖 수입(2026-10-08 규칙) — 골드·재료(종류당)와 내역.
  ///
  /// - 깜짝선물: 활동 시간 ÷ 평균 간격 개. 개당 = 티어 가중 평균의 max(정액, 사냥 huntMinutes 분치)
  ///   (골드·재료 각각). 무료 2배 하루 [GiftConfig.freeDoubleDaily]회 × 평균 배수(2~4 → 3).
  ///   패스 보유자 무제한 2배는 기본 유저가 아니라 뺀다.
  /// - 일일보상: 슬롯마다 max(정액, huntMinutes 분치) × 2("한 번 더 받기" 1배).
  /// - 그 밖(미션·결투): [_otherBonusGold] 정액.
  /// 부르는 쪽이 활동 구간 한가운데에서 부른다(그때 능력치·사냥터로 하루치를 잰다).
  ({
    double gold,
    double mats,
    double giftGold,
    double dailyGold,
    double giftEach,
    double giftCount,
    double capGold,
    double capMats,
  })
  _offBattleIncomeDay() {
    final hs = huntStats;
    final cache = <double, ({double gold, double mats})>{};
    ({double gold, double mats}) hunt(double m) =>
        cache.putIfAbsent(m, () => _huntMinutes(hs, m));

    // 연구소 "선물 감각"(`--research`) — 선물·일일보상 골드·재료 × (1 + v)(게임 `researchScaledAmount` 와 같은 배율).
    final giftResearch = 1 + _research.of(ResearchEffect.giftGold);
    var giftGold = 0.0, giftMats = 0.0, giftEach = 0.0, giftCount = 0.0;
    final gifts = _gifts;
    if (gifts != null && gifts.tiers.isNotEmpty) {
      final w = gifts.tiers.fold<double>(0, (a, t) => a + t.weight);
      if (w > 0) {
        giftCount =
            _activeHoursPerDay *
            3600 /
            ((gifts.intervalMinSec + gifts.intervalMaxSec) /
                2 *
                _giftIntervalMult);
        var eachMats = 0.0;
        for (var i = 0; i < gifts.tiers.length; i++) {
          final t = gifts.tiers[i];
          final o = _giftMinutesOverride;
          final minutes = o != null && i < o.length ? o[i] : t.huntMinutes;
          final h = hunt(minutes);
          final share = t.weight / w;
          giftEach += share * math.max(t.gold.toDouble(), h.gold);
          // 재료 3종을 각각 정액과 비교한다(지금 JSON 은 셋이 같다).
          // 재료는 사냥 분치의 일부만(gifts.json `huntMaterialShare` — 앱과 같다).
          final hm = h.mats * gifts.huntMaterialShare;
          eachMats +=
              share *
              (math.max(t.chitin.toDouble(), hm) +
                  math.max(t.mineral.toDouble(), hm) +
                  math.max(t.sap.toDouble(), hm)) /
              3;
        }
        final avgMult = (gifts.adMultiplierMin + gifts.adMultiplierMax) / 2.0;
        // 패스(무한 버프·곤충학자)는 깜짝선물이 **항상** 2배 받기 — 무과금은 하루 freeDoubleDaily 번.
        final units = _giftAlwaysDouble
            ? giftCount * avgMult
            : giftCount + gifts.freeDoubleDaily * (avgMult - 1);
        giftGold = giftEach * units * giftResearch * _engage;
        giftMats = eachMats * units * giftResearch * _engage;
      }
    }

    var dailyGold = 0.0, dailyMats = 0.0;
    final daily = _daily;
    if (daily != null) {
      for (var i = 0; i < daily.rewards.length; i++) {
        final r = daily.rewards[i];
        final o = _dailyMinutesOverride;
        final minutes = o != null && i < o.length ? o[i] : r.huntMinutes;
        final h = hunt(minutes);
        // "한 번 더 받기" — 무료로 1배 더.
        dailyGold += 2 * math.max(r.gold.toDouble(), h.gold) * giftResearch;
        final hm = h.mats * daily.huntMaterialShare;
        dailyMats +=
            2 *
            giftResearch *
            (math.max(r.chitin.toDouble(), hm) +
                math.max(r.mineral.toDouble(), hm) +
                math.max(r.sap.toDouble(), hm)) /
            3;
      }
    }
    dailyGold *= _engage;
    dailyMats *= _engage;
    // 서버 상한(`GameActions._huntCap`)과의 여유 — 봉투 = 강화·레벨만 반영한 전력 × 공격 100 ·
    // 효율 30, 지금 자리. (서버는 가 본 최고 난이도 최종 사냥터와 큰 쪽이라 실제 여유는 이보다 크거나 같다.)
    final bare = _baseStats;
    final env = CharacterStats(
      attack: bare.attack * 100,
      attackSpeed: bare.attackSpeed,
      rewardMultiplier: bare.rewardMultiplier,
      critChance: bare.critChance,
      critDamage: bare.critDamage,
      bossDamage: bare.bossDamage,
      maxHp: bare.maxHp,
      defense: bare.defense,
      hpRegen: bare.hpRegen,
      xpMultiplier: bare.xpMultiplier,
      bugFind: bare.bugFind,
      materialFind: bare.materialFind,
      evade: bare.evade,
      boostBonus: bare.boostBonus,
    );
    const capMin = 180.0;
    final cap = huntMinutesReward(
      config,
      stats: env,
      stage: stage,
      minutes: capMin,
      tier: _tier,
      efficiency: 30,
    );
    final app = hunt(capMin);
    return (
      gold: giftGold + dailyGold + _otherBonusGold * _engage,
      mats: giftMats + dailyMats,
      giftGold: giftGold,
      dailyGold: dailyGold,
      giftEach: giftEach,
      giftCount: giftCount,
      capGold: app.gold > 0 ? cap.gold / app.gold : double.infinity,
      capMats: app.mats > 0 ? cap.materialsEach / app.mats : double.infinity,
    );
  }

  /// [d]일치(소수 가능) 전투 밖 수입을 넣는다 — [playDay]·[playDays] 공용.
  ({
    double giftGold,
    double dailyGold,
    double giftEach,
    double giftCount,
    double capGold,
    double capMats,
    double gold,
    double mats,
  })
  _addOffBattleIncome(double d) {
    final inc = _offBattleIncomeDay();
    gold += inc.gold * d;
    _toUpgradesAcc += inc.gold * d;
    _goldEarned += inc.gold * d;
    for (final k in const [
      MaterialKind.chitin,
      MaterialKind.mineral,
      MaterialKind.sap,
    ]) {
      materials[k] = (materials[k] ?? 0) + inc.mats * d;
      earnedMaterials[k] = (earnedMaterials[k] ?? 0) + inc.mats * d;
    }
    return (
      gold: inc.gold * d,
      mats: inc.mats * d,
      giftGold: inc.giftGold * d,
      dailyGold: inc.dailyGold * d,
      giftEach: inc.giftEach,
      giftCount: inc.giftCount * d,
      capGold: inc.capGold,
      capMats: inc.capMats,
    );
  }

  /// 날짜별 전투 밖 수입 기록(`--income` 표) — [playDay] 에서만 쌓는다.
  final List<
    ({
      int tier,
      int zone,
      double day,
      double giftGold,
      double dailyGold,
      double giftEach,
      double giftCount,
      double online,
      double offline,
      double capGold,
      double capMats,
      double onlineKills,
      double onlineMats,
      double bossKills,
      double hourGold,
      double hourMats,
      double offBattleGold,
      double offBattleMats,
      double toUpgrades,
    })
  >
  incomeLog = [];

  /// 이번 날 활동·오프라인 처치 골드(버프·접속 보너스 포함 실제 수입).
  double _onlineGoldAcc = 0, _offlineGoldAcc = 0;

  /// 이번 날 활동 중 처치 수 · 활동 중 재료(종류당) · 잡은 사냥터 보스 수 — 연구소 표(`research_table`) 입력.
  double _onlineKillsAcc = 0, _onlineMatsAcc = 0, _bossKillsAcc = 0;

  /// 이번 날 강화에 쓸 수 있게 들어온 골드(처치 − 공방 몫 + 전투 밖 + 사냥터 클리어) — 연구가 깎는 몫의 분모.
  double _toUpgradesAcc = 0;

  // ── 연구소(`--research`) ──
  /// 지금 날짜까지 끝난 연구 레벨의 효과(하루마다 [_researchTick] 이 갱신).
  ResearchEffects _research = ResearchEffects.none;

  /// 연구 일정 — (id, 레벨, 끝나는 날) 과 날짜별 비용(사냥 분).
  ({
    List<({String id, int level, double end})> ends,
    Map<int, double> goldMin,
    Map<int, double> matMin,
  })?
  _researchPlan;
  ResearchConfig? _researchConfig;

  /// 연구에 쓴 골드·재료(종류당) 누계 — 보고용.
  double researchGoldSpent = 0, researchMatSpent = 0;

  double get _offlineEff =>
      researchOfflineEfficiency(config.offlineEfficiency, _research);

  /// 스킬·탈피 쿨타임 배율 — 장비(`--gear-skill-cd`) + 연구 "스킬 숙련"(앱 사냥 화면 `_skillCdMult` 와 같은 함수).
  double get _skillCdMult =>
      skillCooldownMult(config, gearCut: _gearSkillCd, research: _research);

  void _researchInit() {
    if (_researchMode == null || _researchConfig != null) return;
    final raw =
        jsonDecode(File('../app/assets/data/research.json').readAsStringSync())
            as Map<String, dynamic>;
    final rc = ResearchConfig.fromJson(raw);
    _researchConfig = rc;
    _doctrines = {
      for (final id in _doctrineIds)
        for (final p in rc.doctrines)
          if (p.side(id) != null) p.id: id,
    };
    if (_researchMode == 'full') {
      _research = researchEffects(rc, {
        for (final d in rc.defs) d.id: d.maxLevel,
      }, doctrines: _doctrines);
      return;
    }
    final basis = FitBasis.fromJson(raw['fitBasis'] as Map<String, dynamic>);
    final s = scheduleResearch(rc, basis);
    _researchPlan = (
      ends: [
        for (final st in s.starts)
          (id: st.id, level: st.level, end: st.day + st.seconds / 86400),
      ],
      goldMin: s.goldMin,
      matMin: s.matMin,
    );
  }

  /// 날짜가 바뀐 뒤 끝난 레벨을 반영한다.
  void _researchTick() {
    _researchInit();
    final plan = _researchPlan;
    final rc = _researchConfig;
    if (plan == null || rc == null) return;
    final levels = <String, int>{};
    for (final e in plan.ends) {
      if (e.end <= elapsedDays && e.level > (levels[e.id] ?? 0)) {
        levels[e.id] = e.level;
      }
    }
    _research = researchEffects(rc, levels, doctrines: _doctrines);
  }

  Map<String, String> _doctrines = const {};

  /// [day] 날 시작한 연구 레벨의 비용을 낸다 — 사냥 N분치 = [hour] × N ÷ 60(그날 활동 한가운데 자리).
  void _payResearch(double day, ({double gold, double mats}) hour) {
    _researchInit();
    final plan = _researchPlan;
    if (plan == null || fitting) return;
    final d = day.floor();
    final g = (plan.goldMin[d] ?? 0) * hour.gold / 60;
    final m = (plan.matMin[d] ?? 0) * hour.mats / 60;
    gold -= g;
    researchGoldSpent += g;
    researchMatSpent += m;
    for (final k in const [
      MaterialKind.chitin,
      MaterialKind.mineral,
      MaterialKind.sap,
    ]) {
      materials[k] = (materials[k] ?? 0) - m;
    }
  }

  void playDay() {
    // 전투 밖 보상(선물·일일·미션·결투) — 2026-10-08 부터 선물·일일보상은 **이 유저의 사냥 N분치**.
    final day = elapsedDays;
    final z = config.zoneMode ? config.zoneOf(stage) : 0;
    _onlineGoldAcc = 0;
    _offlineGoldAcc = 0;
    _onlineKillsAcc = 0;
    _onlineMatsAcc = 0;
    _bossKillsAcc = 0;
    _toUpgradesAcc = 0;
    // 접속 보너스는 **활동 구간에만** — 켜두는 쪽이 이득이어야 한다.
    // 선물·일일보상은 활동 구간 **한가운데** 능력치로 잰다 — 선물은 접속 중에 계속 나오고
    // 하루 시작 시점으로 재면 새 난이도 첫날(강화 0)이 0 에 가깝게 잡힌다.
    _online = true;
    _run(_activeHoursPerDay * 3600 / 2, 1.0);
    final inc = _addOffBattleIncome(1);
    // 사냥 60분치(버프·접속 보너스 제외 — 연구 비용 "N분치"의 단위) — 활동 한가운데 자리.
    final hour = _huntMinutes(huntStats, 60);
    _payResearch(day, hour);
    _run(_activeHoursPerDay * 3600 / 2, 1.0);
    _online = false;
    _run(_offlineHoursPerDay * 3600, _offlineEff);
    _forgeDays(1);
    _researchTick();
    incomeLog.add((
      tier: _tier,
      zone: z,
      day: day,
      giftGold: inc.giftGold,
      dailyGold: inc.dailyGold,
      giftEach: inc.giftEach,
      giftCount: inc.giftCount,
      online: _onlineGoldAcc,
      offline: _offlineGoldAcc,
      capGold: inc.capGold,
      capMats: inc.capMats,
      onlineKills: _onlineKillsAcc,
      onlineMats: _onlineMatsAcc,
      bossKills: _bossKillsAcc,
      hourGold: hour.gold,
      hourMats: hour.mats,
      offBattleGold: inc.gold,
      offBattleMats: inc.mats,
      toUpgrades: _toUpgradesAcc,
    ));
  }

  /// 회차 시작 직후 도착 기록을 남겨야 하는가(초기화가 끝난 뒤에 잰다).
  bool _entryPending = false;

  /// 사냥터에 **도착했을 때** 일반 몬스터 사냥이 버틸 만한가.
  /// (회차, 사냥터, 몇 대에 잡나, 한 대(최대 체력 %), 20마리 중 최저 체력, 죽었나)
  /// revived = 탈피로 일어난 횟수(방어형 스킬을 낀 로드아웃에서만 0 이 아니다).
  final List<
    ({
      int tier,
      int zone,
      double hits,
      double bite,
      double low,
      bool dead,
      int revived,
      double refThreat,
    })
  >
  entryLog = [];

  void logEntry() {
    final st = stats;
    final z = config.zoneOf(stage);
    final hp = habitatMaxHp(
      config,
      stage - 1,
      playerAttack: baselineHitPower(baselineStats),
      tier: _tier,
    ).toDouble();
    final hit = baselineHitPower(st);
    final dps = hit * st.attackSpeed;
    final fight = dps <= 0 ? 999.0 : hp / dps;
    final walk = _walkSec;
    final inc =
        habitatThreat(
          config,
          stage - 1,
          playerToughness: toughnessOf(_baseStats),
          gearToughness: toughnessOf(st),
          tier: _tier,
        ) *
        100 /
        (100 + st.defense);
    final max = st.maxHp <= 0 ? 1.0 : st.maxHp;
    // 앱과 같은 리듬: 달라붙고 첫 물기(1배) → 간격마다 따라 물기(followMult)
    // → 처치 회복. 걷는 동안은 walkThreatMult 로 게이지가 찬다.
    final iv = config.enemyAtkInterval;
    final delay = config.enemyFirstBiteDelay;
    final h = _HpTrack(max, _skillDefense, evade: evadeChance(config, st));
    var acc = 0.0;
    for (var i = 0; i < config.habitatsPerStage && !h.dead; i++) {
      // 걷기
      var t = 0.0;
      while (t < walk && !h.dead) {
        final step = math.min(0.25, walk - t);
        h.regen(st.hpRegen * 2 * step);
        acc += step * config.walkThreatMult;
        h.clock += step;
        if (acc >= iv) {
          acc -= iv;
          h.bite(inc * iv * config.enemyFollowBiteMult);
        }
        t += step;
      }
      // 싸움
      var bitten = delay <= 0;
      t = 0;
      while (t < fight && !h.dead) {
        final step = math.min(0.25, fight - t);
        h.regen(st.hpRegen * step);
        acc += step;
        h.clock += step;
        if (!bitten && t + step >= delay) {
          bitten = true;
          acc = 0;
          h.bite(inc * iv);
        } else if (acc >= iv) {
          acc -= iv;
          h.bite(inc * iv * config.enemyFollowBiteMult);
        }
        t += step;
      }
      if (!bitten) h.bite(inc * iv); // 죽으면서 무는 한 대
      h.killHeal(config);
    }
    // 적응형 없이 표만 쓸 때 이 사냥터 위협이 얼마면 한 대가 목표(fitBite, 난이도 첫 사냥터 ×0.6)인가 —
    // `--print-threat-refit` 이 이 값으로 표를 낸다(2026-10-10 적응형 위협 제거 검토).
    final target = z == 1 ? 0.12 * 0.6 : 0.12;
    entryLog.add((
      tier: _tier,
      zone: z,
      hits: hit <= 0 ? 0 : hp / hit,
      bite: inc * iv / max,
      low: math.max(0.0, h.low) / max,
      dead: h.dead,
      revived: h.revived,
      refThreat: target * toughnessOf(st) / iv,
    ));
  }

  /// 사냥터 [zone] 클리어 보상(앱 `chapterClearGold` 와 같은 식 — 로드맵 없이 사냥터로 잰다).
  double zoneClearGold(int zone) {
    if (config.chapterClearHours <= 0) return 0;
    return rewardGold(
          config,
          config.zoneStartStage(zone) - 1,
          1.0,
          tier: _tier,
        ) *
        config.exchangeKillsPerHour *
        config.chapterClearHours;
  }

  /// 표를 맞출 때 같은 출발점에서 여러 번 굴려 보려고 상태를 복제한다.
  /// 기록(도달·타격 수 등)은 복제하지 않는다 — 판정에 쓰지 않는다.
  _Player copy() {
    final c = _Player(config, marks)
      ..fitting = fitting
      ..stage = stage
      ..prevStage = prevStage
      ..gold = gold
      ..level = level
      ..careerStage = careerStage
      ..xp = xp
      ..elapsedDays = elapsedDays
      ..forgeLevel = forgeLevel
      ..forgeFund = forgeFund
      ..forgeUpUntil = forgeUpUntil
      ..gear = Map.of(gear)
      ..gearTier = gearTier
      .._zoneKills = _zoneKills
      .._goldEarned = _goldEarned;
    c.levels.addAll(levels);
    c.materials.addAll(materials);
    c.earnedMaterials.addAll(earnedMaterials);
    for (var i = 0; i < gearDraws.length; i++) {
      c.gearDraws[i] = gearDraws[i];
    }
    return c;
  }

  /// 채움 평균(각 항목 100% 에서 자른다).
  double get fillAverage {
    final f = _fillByAxis;
    return f.values.fold(0.0, (a, v) => a + math.min(1.0, v)) / f.length;
  }

  /// 사냥터 모드의 보스 도전 게이지(처치 수).
  double _zoneKills = 0;

  /// 지금 전력으로 [_bossBeatable] 을 **딱 통과하는** 보스 체력 × [margin].
  double bossHpAtLimit(double margin) {
    final st = stats;
    final inc =
        habitatThreat(
          config,
          stage - 1,
          boss: true,
          playerToughness: toughnessOf(_baseStats),
          gearToughness: toughnessOf(st),
          tier: _tier,
        ) *
        100 /
        (100 + st.defense) *
        _hitTaken(st);
    final net = inc - st.hpRegen;
    final live = _bossLive(st.maxHp, net);
    final limit = math.min(_bossPatienceSeconds, live / 1.1);
    return _bossDamageIn(limit) * margin;
  }

  /// 심연 [floor] 층 보스를 지금 전력으로 잡을 수 있나 — [_bossBeatable] 과 같은 판정에 층 배율.
  /// [floor] 층에 닿기까지 고른 심연 축복(2026-12-28, 끄기 `--no-blessings`) — 후보 3장 중 보스에게 가장 좋은 것.
  AbyssMutation? _blessingsAt(int floor) {
    final cfg = config.abyss;
    if (_noBlessings || cfg.blessings.isEmpty) return null;
    double score(AbyssMutation b) =>
        b.of('attack') *
        b.of('attackSpeed') *
        b.of('bossDamage') *
        b.of('critDamage') /
        b.of('bossHp') *
        b.of('maxHp') *
        b.of('defense') /
        b.of('threat');
    final out = <AbyssMutation>[];
    for (var f = cfg.milestoneEvery; f < floor; f += cfg.milestoneEvery) {
      final offer = [...cfg.blessings]..shuffle(math.Random(f * 7919));
      out.add(offer.take(3).reduce((a, b) => score(b) > score(a) ? b : a));
    }
    return AbyssMutation.combine(out);
  }

  bool _abyssBossBeatable(int floor) {
    final bless = _blessingsAt(floor);
    final st = applyAbyssMutation(stats, bless);
    final baseBoss = baselineHitPower(baselineStats, boss: true);
    final hp = bossMaxHp(
      config,
      stage - 1,
      playerAttack: baseBoss,
      tier: _tier,
      abyssFloor: floor,
    ).toDouble();
    final inc =
        habitatThreat(
          config,
          stage - 1,
          boss: true,
          playerToughness: toughnessOf(_baseStats),
          gearToughness: toughnessOf(st),
          tier: _tier,
          abyssFloor: floor,
        ) *
        (bless?.of('threat') ?? 1.0) *
        100 /
        (100 + st.defense) *
        _hitTaken(st);
    final net = inc - st.hpRegen;
    final live = _bossLive(st.maxHp, net);
    // [_bossDamageIn] 은 축복을 모르는 전력으로 잰다 — 공격 쪽 배율만 곱한다.
    final dmg = bless == null
        ? 1.0
        : bless.of('attack') *
              bless.of('attackSpeed') *
              bless.of('bossDamage') *
              bless.of('critDamage') /
              bless.of('bossHp');
    return _bossDamageIn(math.min(_bossPatienceSeconds, live / 1.1)) * dmg >=
        hp;
  }

  /// 지금 전력으로 깰 수 있는 **가장 깊은 층**(전력의 벽). 이 층의 보스는 잡는다.
  int abyssWall({int cap = 5000}) {
    var lo = 0;
    var hi = 1;
    while (hi <= cap && _abyssBossBeatable(hi)) {
      lo = hi;
      hi *= 2;
    }
    if (hi > cap) return cap;
    while (hi - lo > 1) {
      final mid = (lo + hi) ~/ 2;
      if (_abyssBossBeatable(mid)) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  /// [days] 일 동안 1층부터 오를 수 있는 층(시간의 벽) — 층마다 100마리. 활동 시간은 그대로,
  /// 방치는 효율만큼 게이지에 쌓인다(보스 도전은 활동 중에 누른다고 본다).
  /// [floor] 층까지 오르는 데 드는 **활동 환산 시간**(시간) — 층마다 100마리.
  double abyssHoursTo(int floor) {
    final st = stats;
    final need = config.bossUnlockKills.toDouble();
    var h = 0.0;
    for (var f = 1; f < floor; f++) {
      final perHour = estimateClears(
        config: config,
        stageNumber: stage,
        stats: st,
        elapsed: const Duration(hours: 1),
        efficiency: 1.0,
        tier: _tier,
        abyssFloor: f,
      );
      if (perHour <= 0) return double.infinity;
      h += need / perHour;
    }
    return h;
  }

  ({int floors, double minutesAtReach}) abyssFloorsByTime(int days) {
    final st = stats;
    final need = config.bossUnlockKills.toDouble();
    final budgetSec =
        days * (_activeHoursPerDay + _offlineHoursPerDay * _offlineEff) * 3600;
    var used = 0.0;
    var floor = 1;
    var perFloorMin = 0.0;
    while (floor < 5000) {
      // 한 시간 동안 이 층에서 잡는 수(활동 효율 1.0).
      final perHour = estimateClears(
        config: config,
        stageNumber: stage,
        stats: st,
        elapsed: const Duration(hours: 1),
        efficiency: 1.0,
        tier: _tier,
        abyssFloor: floor,
      );
      if (perHour <= 0) break;
      final sec = need / perHour * 3600;
      if (used + sec > budgetSec) break;
      used += sec;
      perFloorMin = sec / 60;
      floor++;
    }
    return (floors: floor, minutesAtReach: perFloorMin);
  }

  /// 물기 중 실제로 맞는 비율 — 회피(기준 밖)만큼 빗나간다. 보스전처럼 한 줄로 근사하는
  /// 곳은 기대값으로 곱하고, 마리 단위로 굴리는 곳은 [_HpTrack] 이 몇 대마다 한 대씩 뺀다.
  double _hitTaken(CharacterStats st) => 1 - evadeChance(config, st);

  /// 몬스터 사이를 걷는 시간(초) — 앱과 같다(walkSeconds ÷ 탭 부스트 이동 배율).
  double get _walkSec =>
      config.walkSeconds / (1 + (_tapBoostAvg - 1) * config.boostSpeedFactor);

  /// 지금 전력으로 [stage] 의 보스를 잡을 수 있나 — 죽이는 시간 < 버티는 시간.
  /// 앱의 도전 판단(유저가 누른다)을 시뮬이 대신한다. 너무 오래 걸리면(120초)
  /// 유저도 안 누른다고 본다.
  bool _bossBeatable(int stage) {
    final st = stats;
    final baseBoss = baselineHitPower(baselineStats, boss: true);
    final hp = bossMaxHp(
      config,
      stage - 1,
      playerAttack: baseBoss,
      tier: _tier,
    ).toDouble();
    final inc =
        habitatThreat(
          config,
          stage - 1,
          boss: true,
          playerToughness: toughnessOf(_baseStats),
          gearToughness: toughnessOf(st),
          tier: _tier,
        ) *
        100 /
        (100 + st.defense) *
        _hitTaken(st);
    final net = inc - st.hpRegen;
    final live = _bossLive(st.maxHp, net);
    // 예전 식(죽이는 시간 ≤ 인내 · 버티는 시간 > 죽이는 시간 × 1.1)과 같다 — 다만 넣는
    // 피해를 [_bossDamageIn] 으로 재서 액티브가 보스전 규약을 탄다.
    return _bossDamageIn(math.min(_bossPatienceSeconds, live / 1.1)) >= hp;
  }

  /// [seconds] 동안 진행하되, 중간중간 업그레이드를 산다(dps 가 오르면 진행도 빨라짐).
  void _run(double seconds, double efficiency) {
    var left = seconds;
    while (left > 0) {
      final slice = left < _sliceSeconds ? left : _sliceSeconds;
      left -= slice;
      final prog = simulateIdleProgress(
        config: config,
        startStage: stage,
        stats: stats,
        elapsed: Duration(milliseconds: (slice * 1000).round()),
        maxAccrual: const Duration(days: 1), // 상한은 호출부가 이미 반영
        efficiency: efficiency,
        // ⚠️ **진행을 결정하는 건 이 호출이다.** 여기 회차를 안 넘기면
        // 통계만 회차를 반영하고 실제 속도는 그대로여서, 배율을 아무리
        // 바꿔도 결과가 안 변한다(2026-08-30 에 실제로 그랬다).
        tier: _tier,
      );
      if (_online && !fitting) {
        final e = evadeLog[_tier] ?? (sec: 0.0, evade: 0.0);
        evadeLog[_tier] = (
          sec: e.sec + slice,
          evade: e.evade + evadeChance(config, stats) * slice,
        );
      }
      elapsedDays += slice / 3600 / (_activeHoursPerDay + _offlineHoursPerDay);
      for (final m in _samplesEcon) {
        if (prevStage < m && stage >= m) {
          blockedAt[m] = (gold: _blockGold, mat: _blockMat);
          _blockGold = 0;
          _blockMat = 0;
          matAt[m] = (
            mat: materials[MaterialKind.chitin] ?? 0,
            gold: gold,
            earned: earnedMaterials[MaterialKind.chitin] ?? 0,
          );
        }
      }
      prevStage = stage;
      stage = prog.newStage;
      // ── 사냥터 모드: 게이지가 차고 보스를 잡을 수 있으면 다음 사냥터 ──
      // 방치 정산(simulateIdleProgress)은 사냥터 안에서 스테이지를 밀지 않는다.
      // "잡을 수 있다" = 보스를 죽이는 시간이 버티는 시간보다 짧다(앱의 도전
      // 버튼을 누르는 판단을 시뮬이 대신한다). 최종 보스를 깨면 worldSize 만큼
      // 더 밀어 캠페인 끝을 표시한다.
      if (config.zoneMode && !fitting) {
        _zoneKills += prog.habitatClears;
        if (_zoneKills >= config.bossUnlockKills && _bossBeatable(stage)) {
          final z = config.zoneOf(stage);
          if (z <= config.zonesPerTier) {
            _matLog(z);
            _bossKillsAcc++; // 처음 잡는 사냥터 보스(최종 뒤 캠페인 끝 표시는 세지 않는다)
            if (z == config.zonesPerTier) {
              skillBossLog.add(skillBossShare());
              fairyBossLog.add(fairyBossShare());
            }
            bossLog.add((
              tier: _tier,
              zone: z,
              day: elapsedDays,
              pct: powerPct(config, _ceilingData, _targets.ceiling, powerParts),
              axis: powerPctByAxis(
                config,
                _ceilingData,
                _targets.ceiling,
                powerParts,
              ),
              upgradeFill: _upgradeFill,
              fill: _fillByAxis,
              forge: forgeLevel,
              gearTier: gearTier,
            ));
          }
          // 사냥터 클리어 보상 — 앱과 같은 규모(chapterClearGold: 그 사냥터
          // chapterClearHours 시간치). 빼고 재면 초반이 시뮬보다 빠르다.
          // 최종 사냥터는 앱이 스테이지를 옮기지 않아 클리어로 기록되지 않고,
          // 회차 전환이 골드를 0 으로 하므로 어차피 남지 않는다 — 주지 않는다.
          if (!config.isFinalZone(z)) {
            gold += zoneClearGold(z);
            _toUpgradesAcc += zoneClearGold(z);
          }
          stage = config.isFinalZone(z)
              ? stage + config.worldSize
              : config.zoneStartStage(z + 1);
          _zoneKills = 0;
          if (!config.isFinalZone(z)) logEntry();
        }
      }
      if (stage > careerStage) careerStage = stage;
      // ⚠️ 기록은 **stage 를 갱신한 뒤**에 한다. 갱신 전에 하면 직전 슬라이스의
      // 구간을 적는 셈이라, 하루의 마지막 슬라이스에서 넘은 스테이지는 다음
      // 날에나 기록된다 — 최종 보스를 넘고도 "미도달"로 찍히던 원인(2026-09-09).
      // 모든 스테이지의 클리어 시각을 남긴다 — 곡선 모양(스테이지당 소요)을 보기 위해.
      for (var s = prevStage; s < stage; s++) {
        reached.putIfAbsent(s, () => elapsedDays);
        // 그 스테이지를 지날 때 **실제 스탯으로** 몇 대에 죽었는지.
        hitsToKill.putIfAbsent(s, () {
          // ⚠️ **두 값을 갈라 쓴다.** 몬스터 체력은 기준(장비·버프 제외)으로
          // 자라고, 실제로 때리는 건 그 전부가 실린 값이다. 예전에는 양쪽에
          // 같은 값을 넘겨 버프·장비가 시뮬 안에서 스스로 상쇄됐다.
          final base = baselineHitPower(baselineStats);
          final hit = baselineHitPower(stats);
          final hp = habitatMaxHp(
            config,
            s - 1,
            playerAttack: base,
            tier: _tier,
          );
          return (hp / (hit <= 0 ? 1.0 : hit)).ceil();
        });
        survivalAt.putIfAbsent(s, () {
          final st = stats; // 장비·패시브·도감·버프 포함한 실제 전투 능력치
          final bossHit = baselineHitPower(st, boss: true);
          final baseBoss = baselineHitPower(baselineStats, boss: true);
          final hp = bossMaxHp(
            config,
            s - 1,
            playerAttack: baseBoss,
            tier: _tier,
          ).toDouble();
          final dps = bossHit * st.attackSpeed;
          // 위협 기준은 **영구 전력**(버프 제외) — 앱과 같은 규칙.
          final tough = toughnessOf(_baseStats);
          final inc =
              habitatThreat(
                config,
                s - 1,
                boss: true,
                playerToughness: tough,
                gearToughness: toughnessOf(st),
                tier: _tier,
              ) *
              100 /
              (100 + st.defense) *
              _hitTaken(st);
          final net = inc - st.hpRegen;
          return (
            kill: dps <= 0 ? 0.0 : hp / dps,
            live: _bossLive(st.maxHp, net),
          );
        });
        // 서식지 한 스테이지(일반 몬스터 N마리 + 보스)의 피격/회복 수지.
        // 앱과 같은 규칙으로 잰다: 걷는 동안은 **무피해 + 회복 2배**,
        // 처치 회복은 마리마다 최대 체력의 killHealPct.
        habitatBudget.putIfAbsent(s, () {
          final st = stats;
          final hit = baselineHitPower(st);
          final hp = habitatMaxHp(
            config,
            s - 1,
            playerAttack: baselineHitPower(baselineStats),
            tier: _tier,
          );
          final dps = hit * st.attackSpeed;
          final fight = dps <= 0 ? 0.0 : hp / dps;
          final walk = _walkSec;
          final tough = toughnessOf(_baseStats);
          final inc =
              habitatThreat(
                config,
                s - 1,
                playerToughness: tough,
                gearToughness: toughnessOf(st),
                tier: _tier,
              ) *
              100 /
              (100 + st.defense);
          final bossHit = baselineHitPower(st, boss: true);
          final bossHp = bossMaxHp(
            config,
            s - 1,
            playerAttack: baselineHitPower(baselineStats, boss: true),
          );
          final bossDps = bossHit * st.attackSpeed;
          final bossFight = bossDps <= 0 ? 0.0 : bossHp / bossDps;
          final bossInc =
              habitatThreat(
                config,
                s - 1,
                boss: true,
                playerToughness: tough,
                gearToughness: toughnessOf(st),
                tier: _tier,
              ) *
              100 /
              (100 + st.defense) *
              1.4; // 보스 한 대는 1.4배(앱과 동일)
          final n = config.habitatsPerStage;
          // 이동 중에도 위협이 붙는다(§walkThreatMult). 예전엔 이동이 완전
          // 공짜여서, 몹이 서너 대에 죽는 구간에서 판의 절반이 안전지대였다.
          // 회피(기준 밖)만큼 빗나간다 — 수지는 기대값으로.
          final dmg =
              (inc * (fight + walk * config.walkThreatMult) * n +
                  bossInc * bossFight) *
              _hitTaken(st);
          final heal =
              (st.hpRegen * fight + st.hpRegen * 2 * walk) * n +
              (st.maxHp * config.killHealPct * n +
                      st.maxHp * config.bossKillHealPct) *
                  _skillDefense.healMult +
              st.hpRegen * bossFight;
          final max = st.maxHp <= 0 ? 1.0 : st.maxHp;
          // ── 체력 궤적 ── (앱의 게이지 규칙 그대로: 간격마다 한 대, 게이지
          // 이월, 처치 회복은 killHealAmount)
          hpTrajectory.putIfAbsent(s, () {
            // 방어형 스킬(흡즙·탈피·번데기 방벽)·회피는 _HpTrack 이 얹는다.
            final h = _HpTrack(
              max,
              _skillDefense,
              evade: evadeChance(config, st),
            );
            var acc = 0.0;
            void tick(
              double sec,
              double incPerSec,
              double interval,
              double mult,
              double regenMul, {
              // 달라붙고 enemyFirstBiteDelay 뒤 반드시 한 대(앱과 같은 규칙).
              // 그 뒤 게이지는 0 부터 — 안 그러면 두 대가 겹친다.
              bool engage = false,
            }) {
              final delay = config.enemyFirstBiteDelay;
              var bitten = !(engage && delay > 0);
              void bite({bool first = false}) {
                final follow = (first || delay <= 0)
                    ? 1.0
                    : config.enemyFollowBiteMult;
                h.bite(incPerSec * interval * mult * follow);
              }

              // 회복은 구간에 고르게, 피격은 게이지가 찰 때마다 한 대.
              var t = 0.0;
              while (t < sec && !h.dead) {
                final step = math.min(0.25, sec - t);
                h.regen(st.hpRegen * regenMul * step);
                acc += step;
                h.clock += step;
                if (!bitten && t + step >= delay) {
                  bitten = true;
                  acc = 0;
                  bite(first: true);
                } else if (acc >= interval) {
                  acc -= interval;
                  bite();
                }
                t += step;
              }
              // 죽으면서 무는 한 대 — 첫 물기 전에 죽어도 마리당 한 대는 들어간다.
              if (!bitten) bite(first: true);
            }

            final iv = config.enemyAtkInterval;
            for (var i = 0; i < n && !h.dead; i++) {
              tick(walk, inc * config.walkThreatMult, iv, 1.0, 2.0);
              tick(fight, inc, iv, 1.0, 1.0, engage: true);
              h.killHeal(config);
            }
            if (!h.dead) {
              tick(
                bossFight,
                bossInc / 1.4,
                config.bossAtkInterval,
                config.bossHitMult,
                1.0,
                engage: true,
              );
              h.killHeal(config, boss: true);
            }
            // 디버그: SIM_DEBUG_STAGE=850 처럼 주면 그 스테이지의 궤적 입력을 찍는다.
            if (Platform.environment['SIM_DEBUG_STAGE'] == '$s') {
              stderr.writeln(
                '[궤적 $s] fight=${fight.toStringAsFixed(2)}s walk=${walk.toStringAsFixed(2)}s '
                'bite=${(inc * iv / max * 100).toStringAsFixed(1)}% '
                'bossFight=${bossFight.toStringAsFixed(1)}s bossBite=${(bossInc / 1.4 * config.bossAtkInterval * config.bossHitMult / max * 100).toStringAsFixed(1)}% '
                'regen/s=${(st.hpRegen / max * 100).toStringAsFixed(2)}% hits=${hitsToKill[s]}',
              );
            }
            return (
              hit: inc * iv / max,
              low: math.max(0.0, h.low) / max,
              end: math.max(0.0, h.hp) / max,
              dead: h.dead,
              revived: h.revived,
            );
          });
          return (dmg: dmg / max, heal: heal / max);
        });
        secPerKill.putIfAbsent(s, () {
          final st = stats;
          final hit = baselineHitPower(st);
          final hp = habitatMaxHp(
            config,
            s - 1,
            playerAttack: baselineHitPower(baselineStats),
            tier: _tier,
          );
          final dps = hit * st.attackSpeed;
          return (dps <= 0 ? 0.0 : hp / dps) + 0.6; // 0.6 = 걷는 시간
        });
      }
      final earned =
          prog.gold *
          _buffMult(_online, (x) => x.gold) *
          (_online
              ? 1 + config.onlineGoldBonus
              : (_idlePass ? _passIdleGoldMult : 1.0));
      if (_online) {
        _onlineGoldAcc += earned;
        _onlineKillsAcc += prog.habitatClears;
      } else {
        _offlineGoldAcc += earned;
      }
      // 공방이 최대가 아니면 처치 골드의 일부를 공방 등급업에 넣는다.
      final toForge = forgeLevel < _ceilingData.forge.maxLevel
          ? earned * (_targets.accumulation['forgeGoldShare'] as num).toDouble()
          : 0.0;
      forgeFund += toForge;
      gold += earned - toForge;
      _toUpgradesAcc += earned - toForge;
      _goldEarned += earned;
      goldEarnedByDay[elapsedDays.floor()] = _goldEarned;
      _gainXp((prog.xp * _buffMult(_online, (x) => x.xp)).round());
      // 재료: 처치당 materialDropChance 확률로 평균 1.5개, 3종에 고르게.
      // `chance × find` 를 그대로 곱하는 게 맞다 — 게임은 확률을 1 에서 자르고
      // 넘친 배율을 수량으로 돌리므로(`materialDrop`) 기대값이 정확히 이 값이다.
      // (그 규칙이 들어오기 전엔 확률만 잘려서, 이 시뮬이 재료를 최대 9배
      // 과대계상하고 있었다 — 2026-09-09.)
      //
      // 방치 처치는 그중 `idleMaterialShare` 만큼만(2026-12-30).
      final idleMats = _idleMatsOverride ?? config.idleMaterialShare;
      final mats = _online || idleMats > 0
          ? (_online ? 1.0 : idleMats) *
                prog.habitatClears *
                config.materialDropChance *
                stats.materialFind *
                _buffMult(_online, (x) => x.materialFind) *
                1.5 *
                materialAmountMult(config, prevStage - 1, tier: _tier)
          : 0.0;
      for (final k in const [
        MaterialKind.chitin,
        MaterialKind.mineral,
        MaterialKind.sap,
      ]) {
        materials[k] = (materials[k] ?? 0) + mats / 3;
        earnedMaterials[k] = (earnedMaterials[k] ?? 0) + mats / 3;
      }
      _onlineMatsAcc += mats / 3;
      _buyUpgrades();
    }
  }

  /// 회차별 활동 중 회피(시간 가중 합) — 표 아래 한 줄로 찍는다.
  final Map<int, ({double sec, double evade})> evadeLog = {};

  void _gainXp(int amount) {
    xp += amount;
    while (xp >= xpForNextLevel(level)) {
      xp -= xpForNextLevel(level);
      level++;
    }
  }

  /// `--mat-log` — 사냥터 보스를 잡을 때마다 재료 사정을 한 줄(재료 비용을 맞출 때 본다):
  /// 재료 줄 7개의 레벨 · 들고 있는 재료 · 그 사냥터에서 번 재료 · 강화가 막힌 이유(재료 %).
  int _mlGold = 0, _mlMat = 0;
  double _mlEarned = 0, _mlGoldEarned = 0;
  void _matLog(int z) {
    if (!_matLogOn) return;
    final earned = earnedMaterials[MaterialKind.chitin] ?? 0;
    final lv = [
      for (final k in config.upgrades.keys)
        if (_spec(k).materialKind != null) '${k.name}${levels[k] ?? 0}',
    ].join(' ');
    final tot = _mlGold + _mlMat;
    stdout.writeln(
      '  [mat] $_tier·${z.toString().padLeft(2)} | ${elapsedDays.toStringAsFixed(1).padLeft(5)}일'
      ' | 재료 막힘 ${(tot == 0 ? 0 : _mlMat / tot * 100).toStringAsFixed(0).padLeft(3)}%'
      ' | 번 ${_short(earned - _mlEarned).padLeft(7)}'
      ' | 골드 100당 ${((earned - _mlEarned) / math.max(1, _goldEarned - _mlGoldEarned) * 100).toStringAsFixed(2)}'
      ' | 보상 x${stats.rewardMultiplier.toStringAsFixed(1)} 재료 x${stats.materialFind.toStringAsFixed(1)}'
      ' | 든 ${[
        for (final k in const [MaterialKind.chitin, MaterialKind.mineral, MaterialKind.sap]) _short(math.max(0, materials[k] ?? 0)),
      ].join("·")}'
      ' | $lv',
    );
    _mlEarned = earned;
    _mlGoldEarned = _goldEarned;
    _mlGold = 0;
    _mlMat = 0;
  }

  /// 재료비 — `--mat-cost-growth=` 가 있으면 그 증가율로 계산한다(탐색용).
  double _matCost(UpgradeSpec spec, int lv) {
    // 게임과 같다 — 초반 레벨은 재료 없이 골드로만(`upgradeMaterialFreeLevels`).
    if (lv < spec.materialFreeLevels) return 0;
    final g = _matCostGrowth ?? spec.materialCostGrowth;
    return (spec.materialBaseCost * _matBaseMult * math.pow(g, lv))
        .ceilToDouble();
  }

  /// 살 수 있는 것 중 **가장 싼** 업그레이드를 계속 산다(고르게 성장하는 플레이어).
  void _buyUpgrades() {
    for (var guard = 0; guard < 10000; guard++) {
      UpgradeKind? best;
      var bestCost = double.infinity;
      var goldBlocked = false;
      var matBlocked = false;
      for (final kind in config.upgrades.keys) {
        final spec = _spec(kind);
        final lv = levels[kind] ?? 0;
        // 상한(`maxLevel`)에 닿은 축은 더 안 산다 — 게임과 같은 규칙.
        if (!spec.canBuyAt(lv)) continue;
        final cost = upgradeCost(spec, lv).toDouble();
        final mk = spec.materialKind;
        final matShort =
            mk != null && _matCost(spec, lv) > (materials[mk] ?? 0);
        if (cost > gold) {
          // 골드가 모자란다 — 재료까지 모자라면 그건 재료 탓이 아니다.
          if (!matShort) goldBlocked = true;
          continue;
        }
        if (matShort) {
          // 골드는 있는데 재료가 없어서 못 산다 = **재료가 병목**.
          matBlocked = true;
          continue;
        }
        if (cost >= bestCost) continue;
        best = kind;
        bestCost = cost;
      }
      if (best == null) {
        if (matBlocked) {
          _blockMat++;
          _mlMat++;
        } else if (goldBlocked) {
          _blockGold++;
          _mlGold++;
        }
        return;
      }
      final spec = _spec(best);
      final lv = levels[best] ?? 0;
      gold -= bestCost;
      final mk = spec.materialKind;
      if (mk != null) {
        materials[mk] = (materials[mk] ?? 0) - _matCost(spec, lv);
      }
      // 대성공(2026-11-10) — 게임과 같은 판정. seed 는 고정(기대값만 맞으면 된다).
      levels[best] = upgradeLevelAfterBuy(config, spec, seed: 0, level: lv);
    }
  }
}

String _short(num v) {
  if (v >= 1e12) return '${(v / 1e12).toStringAsFixed(1)}T';
  if (v >= 1e9) return '${(v / 1e9).toStringAsFixed(1)}B';
  if (v >= 1e6) return '${(v / 1e6).toStringAsFixed(1)}M';
  if (v >= 1e3) return '${(v / 1e3).toStringAsFixed(1)}K';
  return v.toStringAsFixed(0);
}

class _Opts {
  const _Opts(
    this.overrides,
    this.mult,
    this.worlds, {
    this.fitZones,
    this.fitHits = 8,
    this.fitBite = 0.12,
    this.fitGoldStep = 1.6,
    this.fitTiers = false,
    this.fitBossMargin = 0.95,
    this.fitDays,
    this.fitKeepGold = false,
    this.fitFirstBoss,
  });
  final Map<String, dynamic> overrides;

  /// `--fit-zones=0.1,0.3,…` : 사냥터마다 머무를 **의도한 일수**. 주면 사냥터
  /// 표(zoneHp·zoneThreat·zoneGold)를 그 일정에 맞춰 뽑고 검증까지 돌린다.
  final List<double>? fitZones;
  final double fitHits;
  final double fitBite;
  final double fitGoldStep;

  /// `--fit-tiers` : 네 난이도의 표(zoneTiers)를 balance_targets.json 의 일정·
  /// 채움 목표에 맞춰 뽑고, 그 표로 이어서 검증한다.
  final bool fitTiers;

  /// 보스 체력 = 머문 뒤 전력의 한계 × 이 값. 1 에 가까울수록 일정 끝에 딱 뚫린다.
  final double fitBossMargin;

  /// `--fit-days=14,21,33,24` : 표를 뽑을 때 쓸 난이도별 일정(없으면 목표 일수).
  final List<double>? fitDays;

  /// `--fit-keep-gold` : 골드 표는 지금 값 그대로 두고 체력·위협·보스만 다시 뽑는다.
  final bool fitKeepGold;

  /// `--fit-first-boss=150000` : 난이도 0 의 첫 사냥터 보스 체력을 이 값으로 **고정**하고,
  /// 첫 사냥터에는 그 보스를 잡을 수 있게 되는 때까지만 머문다고 보고 표를 뽑는다.
  /// 적응형 위협이 없으면 첫 보스가 '버티는 시간'으로 막지 못해 보스를 손으로 낮추면
  /// 사냥터 2 에 약한 채 도착하는데, fit 은 길게 머문 전력으로 사냥터 2 를 뽑아 도착 직후 죽는다.
  final double? fitFirstBoss;

  /// 공격·체력 스탯의 레벨당 곱연산 성장률(null 이면 현행 덧셈).
  final double? mult;

  /// 캠페인 월드 수(worldSize > 0 일 때).
  final int worlds;
}

/// `--habitats=20 --stages=15 --hp-growth=1.2 --gold-growth=1.14`
_Opts _parseArgs(List<String> args) {
  const map = {
    'habitats': 'habitatsPerStage',
    'stages': 'stagesPerRegion',
    'hp-growth': 'hpGrowth',
    'gold-growth': 'goldGrowth',
    'boss-hp': 'bossHpMult',
    'boss-reward': 'bossRewardMult',
    'xp-growth': 'xpGrowth',
    'gold-base': 'goldBase',
    'hp-base': 'hpBase',
    'world-size': 'worldSize',
    'world-hp': 'worldHpMult',
    'world-gold': 'worldGoldMult',
    'world-boss': 'worldBossHpMult',
    'mat-amt-growth': 'materialAmountGrowth',
    // 적응형 손잡이 — "몇 대에 죽나"를 JSON 고치기 전에 쓸어보기 위한 것.
    'hits': 'hpAdaptTargetHits',
    'hp-adapt-power': 'hpAdaptPower',
    'hp-adapt-max': 'hpAdaptMaxRatio',
    'threat-pct': 'threatAdaptTargetPct',
    'boost-speed': 'boostSpeedFactor',
    // 회복 축 — 처치 회복(킬 속도에 좌우)과 상시 회복(시간 비례)의 비중.
    'walk-threat': 'walkThreatMult',
    'kill-heal': 'killHealPct',
    'boss-kill-heal': 'bossKillHealPct',
  };
  final out = <String, dynamic>{};
  double? mult;
  var worlds = 10;
  List<double>? fitZones;
  var fitHits = 8.0, fitBite = 0.12, fitGoldStep = 1.6;
  var fitTiers = false;
  var fitKeepGold = false;
  double? fitFirstBoss;
  var fitBossMargin = 0.95;
  List<double>? fitDays;
  for (final a in args) {
    final fz = RegExp(r'^--fit-zones=(.+)$').firstMatch(a);
    if (fz != null) {
      fitZones = fz.group(1)!.split(',').map(double.parse).toList();
      continue;
    }
    final fdy = RegExp(r'^--fit-days=(.+)$').firstMatch(a);
    if (fdy != null) {
      fitDays = fdy.group(1)!.split(',').map(double.parse).toList();
      continue;
    }
    final fbm = RegExp(r'^--fit-boss-margin=(.+)$').firstMatch(a);
    if (fbm != null) {
      fitBossMargin = double.parse(fbm.group(1)!);
      continue;
    }
    if (a == '--fit-tiers') {
      fitTiers = true;
      continue;
    }
    if (a == '--fit-keep-gold') {
      fitKeepGold = true;
      continue;
    }
    final ffb = RegExp(r'^--fit-first-boss=(.+)$').firstMatch(a);
    if (ffb != null) {
      fitFirstBoss = double.parse(ffb.group(1)!);
      continue;
    }
    final fh = RegExp(r'^--fit-hits=(.+)$').firstMatch(a);
    if (fh != null) {
      fitHits = double.parse(fh.group(1)!);
      continue;
    }
    final fb = RegExp(r'^--fit-bite=(.+)$').firstMatch(a);
    if (fb != null) {
      fitBite = double.parse(fb.group(1)!);
      continue;
    }
    final fg = RegExp(r'^--fit-gold-step=(.+)$').firstMatch(a);
    if (fg != null) {
      fitGoldStep = double.parse(fg.group(1)!);
      continue;
    }
    // `--set=키=값` : run_config 의 최상위 값을 아무거나 덮어쓴다(사냥터 계단 탐색용).
    final st = RegExp(r'^--set=([A-Za-z]+)=(.+)$').firstMatch(a);
    if (st != null) {
      final v = st.group(2)!;
      out[st.group(1)!] =
          num.tryParse(v) ??
          (v == 'true'
              ? true
              : v == 'false'
              ? false
              : v);
      continue;
    }
    // `--up=종류.필드=값` : 업그레이드 스펙 한 칸을 덮어쓴다(예 --up=attack.perLevel=6).
    final up = RegExp(r'^--up=([A-Za-z]+)\.([A-Za-z]+)=(.+)$').firstMatch(a);
    if (up != null) {
      final list = (out['__up'] ??= <List<String>>[]) as List<List<String>>;
      list.add([up.group(1)!, up.group(2)!, up.group(3)!]);
      continue;
    }
    // 장비 옵션 값을 배율로 조절한다(장비를 더/덜 갖춘 유저).
    final gsc = RegExp(r'^--gear-skill-cd=(.+)$').firstMatch(a);
    if (gsc != null) {
      _gearSkillCd = double.parse(gsc.group(1)!);
      continue;
    }
    final pa = RegExp(r'^--passive-attack=(.+)$').firstMatch(a);
    if (pa != null) {
      _passiveAttackMult = double.parse(pa.group(1)!);
      continue;
    }
    final es = RegExp(r'^--equip-scale=(.+)$').firstMatch(a);
    if (es != null) {
      _gearScale = double.parse(es.group(1)!);
      continue;
    }
    if (a == '--print-threat-refit') {
      _printThreat = true;
      continue;
    }
    final gp = RegExp(r'^--gear-polish=(.+)$').firstMatch(a);
    if (gp != null) {
      _gearPolish = double.parse(gp.group(1)!);
      continue;
    }
    final gs = RegExp(r'^--gear-stars=(\d+)$').firstMatch(a);
    if (gs != null) {
      _gearStars = int.parse(gs.group(1)!);
      continue;
    }
    if (a == '--no-fairy') {
      _noFairy = true;
      continue;
    }
    if (a == '--guild') {
      _noGuild = false;
      continue;
    }
    final fk = RegExp(r'^--fairy-kind=(.+)$').firstMatch(a);
    if (fk != null) {
      _fairyKind = fk.group(1)!;
      continue;
    }
    if (a.startsWith('--fairy-helper=')) {
      _fairyHelper = a.substring(15);
      continue;
    }
    final fx = RegExp(r'^--fairy-set=(\w+\.\w+)=(.+)$').firstMatch(a);
    if (fx != null) {
      _fairySet[fx.group(1)!] = double.parse(fx.group(2)!);
      continue;
    }
    final fs = RegExp(r'^--fairy-sub=(.+)$').firstMatch(a);
    if (fs != null) {
      _fairySub = fs.group(1)!;
      continue;
    }
    final lo = RegExp(r'^--loadout=(.+)$').firstMatch(a);
    if (lo != null) {
      _skillLoadout = lo.group(1)!.split(',').map((e) => e.trim()).toList();
      continue;
    }
    final sl = RegExp(r'^--skill-level=(\d+)$').firstMatch(a);
    if (sl != null) _skillLevel = int.parse(sl.group(1)!);
    final fp = RegExp(r'^--forks=([01])$').firstMatch(a);
    if (fp != null) _forkPick = int.parse(fp.group(1)!);
    final sk = RegExp(r'^--skill=([a-z_]+)\.([A-Za-z]+)=(.+)$').firstMatch(a);
    if (sk != null) {
      _skillOverrides.add((
        sk.group(1)!,
        sk.group(2)!,
        num.parse(sk.group(3)!),
      ));
      continue;
    }
    final egd = RegExp(r'^--endgame-days=(.+)$').firstMatch(a);
    if (egd != null) {
      _endgameDays = int.parse(egd.group(1)!);
      continue;
    }
    final tp = RegExp(r'^--train-pet=(.+)$').firstMatch(a);
    if (tp != null) {
      _trainPet = double.parse(tp.group(1)!);
      continue;
    }
    if (a == '--no-cap-break') {
      _noCapBreak = true;
    } else if (a == '--no-forks') {
      _noForks = true;
    } else if (a == '--no-blessings') {
      _noBlessings = true;
      continue;
    }
    final abw = RegExp(r'^--abyss-weeks=(.+)$').firstMatch(a);
    if (abw != null) {
      _abyssWeeks = int.parse(abw.group(1)!);
      continue;
    }
    final trs = RegExp(r'^--tiers=(.+)$').firstMatch(a);
    if (trs != null) {
      _tierRuns = int.parse(trs.group(1)!);
      continue;
    }
    final tr = RegExp(r'^--tier=(.+)$').firstMatch(a);
    if (tr != null) {
      _tier = int.parse(tr.group(1)!);
      continue;
    }
    final prc = RegExp(r'^--pet-restrain=(.+)$').firstMatch(a);
    if (prc != null) {
      _petRestrainCount = int.parse(prc.group(1)!);
      continue;
    }
    final gm = RegExp(r'^--gift-minutes=(.+)$').firstMatch(a);
    if (gm != null) {
      _giftMinutesOverride = gm.group(1)!.split(',').map(double.parse).toList();
      continue;
    }
    final dm = RegExp(r'^--daily-minutes=(.+)$').firstMatch(a);
    if (dm != null) {
      _dailyMinutesOverride = dm
          .group(1)!
          .split(',')
          .map(double.parse)
          .toList();
      continue;
    }
    final gi = RegExp(r'^--gift-interval-mult=(.+)$').firstMatch(a);
    if (gi != null) {
      _giftIntervalMult = double.parse(gi.group(1)!);
      continue;
    }
    final rc = RegExp(r'^--run-config=(.+)$').firstMatch(a);
    if (rc != null) {
      _runConfigPath = rc.group(1)!;
      continue;
    }
    if (a == '--income') {
      _printIncome = true;
      continue;
    }
    if (a.startsWith('--doctrine=')) {
      _doctrineIds = a.substring(11).split(',');
      continue;
    }
    if (a == '--research' || a.startsWith('--research=')) {
      _researchMode = a == '--research' ? 'schedule' : a.substring(11);
      continue;
    }
    if (a == '--buff-pass') {
      _buffPass = true;
      continue;
    }
    if (a == '--idle-pass') {
      _idlePass = true;
      continue;
    }
    final bs = RegExp(r'^--buff-sessions=(\d+)$').firstMatch(a);
    if (bs != null) {
      _buffSessions = int.parse(bs.group(1)!);
      continue;
    }
    // 곤충학자 패스 손잡이 탐색(iap.json 은 그대로) — `--idle-pass` 와 함께 쓴다.
    final po = RegExp(r'^--pass-offline-hours=(.+)$').firstMatch(a);
    if (po != null) {
      _passOfflineOverride = double.parse(po.group(1)!);
      continue;
    }
    final pg = RegExp(r'^--pass-idle-gold=(.+)$').firstMatch(a);
    if (pg != null) {
      _passIdleGoldOverride = double.parse(pg.group(1)!);
      continue;
    }
    final ah = RegExp(r'^--active-hours=(.+)$').firstMatch(a);
    if (ah != null) {
      _activeHoursPerDay = double.parse(ah.group(1)!);
      continue;
    }
    if (a.startsWith('--idle-mats=')) {
      _idleMatsOverride = double.parse(a.substring(12));
    }
    if (a == '--mat-log') {
      _matLogOn = true;
      continue;
    }
    final en = RegExp(r'^--engage=(.+)$').firstMatch(a);
    if (en != null) {
      _engage = double.parse(en.group(1)!);
      continue;
    }
    final tb = RegExp(r'^--boost=(.+)$').firstMatch(a);
    if (tb != null) {
      _tapBoostAvg = double.parse(tb.group(1)!);
      continue;
    }
    final mb = RegExp(r'^--mat-base-mult=(.+)$').firstMatch(a);
    if (mb != null) {
      _matBaseMult = double.parse(mb.group(1)!);
      continue;
    }
    final mc = RegExp(r'^--mat-cost-growth=(.+)$').firstMatch(a);
    if (mc != null) {
      _matCostGrowth = double.parse(mc.group(1)!);
      continue;
    }
    final m = RegExp(r'^--([a-z-]+)=(.+)$').firstMatch(a);
    if (m == null) continue;
    if (m.group(1) == 'mult') {
      mult = double.parse(m.group(2)!);
      continue;
    }
    // 스킬 손잡이는 main 이 따로 읽는다.
    if (m.group(1) == 'skill-level' || m.group(1) == 'forks') continue;
    if (m.group(1) == 'worlds') {
      worlds = int.parse(m.group(2)!);
      continue;
    }
    final key = map[m.group(1)];
    if (key == null) {
      stderr.writeln('알 수 없는 옵션: ${m.group(1)}');
      continue;
    }
    out[key] = num.parse(m.group(2)!);
  }
  // 로드아웃 검사는 덮어쓰기(--skill=)를 다 모은 뒤에 — 먼저 읽으면 설정이 굳는다.
  final unknown = _skillLoadout.where((id) => _skillConfig?.byId(id) == null);
  if (_skillConfig != null && unknown.isNotEmpty) {
    stderr.writeln('알 수 없는 스킬: ${unknown.join(', ')}');
  }
  return _Opts(
    out,
    mult,
    worlds,
    fitZones: fitZones,
    fitHits: fitHits,
    fitBite: fitBite,
    fitGoldStep: fitGoldStep,
    fitTiers: fitTiers,
    fitBossMargin: fitBossMargin,
    fitDays: fitDays,
    fitKeepGold: fitKeepGold,
    fitFirstBoss: fitFirstBoss,
  );
}

/// 방어형 스킬 묶음(`_Player._skillDefense`).
typedef _SkillDefense = ({
  double healMult,
  ({double hpFraction, double cooldown})? revive,
  ({double duration, double cooldown})? guard,
});

/// 체력 한 줄을 굴린다 — 물기·처치 회복에 방어형 스킬을 얹는다.
///
/// 도착 기록(`logEntry`)과 체력 궤적(`hpTrajectory`)이 **같은 규칙**을 쓰게 한 곳에 둔다.
/// 앱과 같은 순서: 방벽이 켜져 있으면 물기가 없어지고(`_applyHabitatThreat`),
/// 쓰러지는 순간 탈피 쿨이 돌았으면 그 자리에서 일어나고(`_beginDefeat`),
/// 처치 회복은 흡즙 배율을 곱한다(`_healTeamOnKill`).
class _HpTrack {
  _HpTrack(this.max, this.skills, {this.evade = 0}) : hp = max, low = max;

  final double max;
  final _SkillDefense skills;

  /// 회피 확률(상한 후). 앱은 물기마다 주사위를 굴리지만 여기는 결정론이라 **누적해서
  /// 1 이 찰 때마다 한 대를 뺀다**(20% 면 다섯 대마다 한 대) — 평균은 같고 운은 뺀다.
  final double evade;
  double _evadeAcc = 0;
  int evaded = 0;
  double hp;
  double low;

  /// 방벽 주기를 잴 시계(초). 자동발동이라 0 초에 첫 발이 나간다.
  double clock = 0;
  double _reviveReadyAt = 0;
  int revived = 0;
  int blocked = 0;
  bool dead = false;

  bool get _guarded {
    final g = skills.guard;
    return g != null && clock % g.cooldown < g.duration;
  }

  void regen(double v) => hp = math.min(max, hp + v);

  void bite(double dmg) {
    if (dead || dmg <= 0) return;
    if (_guarded) {
      blocked++;
      return;
    }
    // 앱 순서와 같다: 방벽이 먼저 막고, 그다음 회피 판정(_applyHabitatThreat).
    _evadeAcc += evade;
    if (_evadeAcc >= 1) {
      _evadeAcc -= 1;
      evaded++;
      return;
    }
    hp -= dmg;
    if (hp < low) low = hp;
    if (hp > 0) return;
    final r = skills.revive;
    if (r != null && clock >= _reviveReadyAt) {
      _reviveReadyAt = clock + r.cooldown;
      hp = max * r.hpFraction;
      revived++;
      return;
    }
    dead = true;
  }

  void killHeal(RunConfig c, {bool boss = false}) {
    if (dead) return;
    regen(skills.healMult * killHealAmount(c, hp: hp, maxHp: max, boss: boss));
  }
}

/// balance_targets.json → ceiling(강화 채움 기준 `upgradeRef` 를 읽는다).
final Map<String, dynamic>? _ceilingSpec =
    BalanceTargets.load().raw['ceiling'] as Map<String, dynamic>?;
