// 사냥터 사다리(2026-11-12) — "맨몸 유저가 각 사냥터 보스를 잡으려면 그 전 사냥터에서 몇 시간 사냥해야 하나".
//
// balance_sim 은 평균 유저(버프 75% · 선물·일일보상 골드 · 스킬·펫·장비)를 잰다. 그 유저는 하루 30분만 켜도 첫날 사냥터 3 에
// 간다 — 실제 신규 유저와 동떨어진다(운영 DB: 떠난 유저 강화 합 중앙값 48). 이 도구는 반대 끝을 잰다:
//   · 강화는 시뮬과 같이 **가장 싼 것부터** 한 레벨씩 산다(대성공·재료는 없다고 본다 — 초반 50레벨은 재료 0)
//   · 수입은 **켜 둔 채 사냥한 골드뿐**(접속 보너스 포함 · 버프·선물·일일보상·방치·펫·장비·스킬 없음)
//   · 보스 판정은 시뮬과 같다: 넣는 피해(min(인내 240초, 버티는 시간 ÷ 1.1)) ≥ 보스 체력
// 사냥터마다 "그 보스가 처음 잡히는 누적 골드"를 찾고, 앞 보스를 잡은 힘으로 **그 사냥터**에서 그 골드를 버는 데 걸리는 시간을 보인다.
// 그 시간이 사냥터마다 고르게 늘어야 완만하다(튀는 칸 = 벽). 도착 판정(몇 대 · 한 대 %)도 함께.
//
// 사용: dart run tool/zone_ladder.dart [--tier=0] [--level=캐릭터레벨(기본 1) | --level=auto(잡은 만큼 오른다)] [--set=bossHp.2=값 ...] [--run-config=경로]
//
// 표 맞추기(2026-12-23 — "쉬움은 켜 둔 채 약 6시간"): --fit-hours=h,h,... 를 주면 --fit-from(기본 3) 사냥터부터
//   · 보스 체력 = 그 사냥터에서 h 시간 사냥한 뒤의 힘으로 겨우 잡히는 값
//   · 다음 사냥터 몬스터 체력·위협 = 그 보스를 잡은 힘으로 도착했을 때 --fit-hits(기본 6)대 · 한 대 --fit-bite(기본 0.12)
// 로 표를 다시 쓴 뒤 사다리를 찍는다(골드 표는 그대로). --out=경로 를 주면 바뀐 run_config 를 그 파일에 쓴다.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:core_models/core_models.dart' show MaterialKind;
import 'package:core_run/core_run.dart';

const _patience = 240.0; // balance_sim `_bossPatienceSeconds` 와 같다.

void main(List<String> args) {
  final tier =
      int.tryParse(
        args
                .map((a) => RegExp(r'^--tier=(\d+)$').firstMatch(a)?.group(1))
                .whereType<String>()
                .firstOrNull ??
            '0',
      ) ??
      0;
  final path =
      args
          .map((a) => RegExp(r'^--run-config=(.+)$').firstMatch(a)?.group(1))
          .whereType<String>()
          .firstOrNull ??
      '../app/assets/data/run_config.json';
  final autoLevel = args.contains('--level=auto');
  var charLevel =
      int.tryParse(
        args
                .map((a) => RegExp(r'^--level=(\d+)$').firstMatch(a)?.group(1))
                .whereType<String>()
                .firstOrNull ??
            '1',
      ) ??
      1;
  final json =
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  // --set=bossHp.2=1200000 : 이 난이도 표의 칸을 바꿔 본다(사냥터 번호는 1부터). 여러 번 줄 수 있다.
  for (final a in args) {
    final m = RegExp(r'^--set=(\w+)\.(\d+)=([\d.]+)$').firstMatch(a);
    if (m == null) continue;
    final row = ((json['zoneTiers'] as List)[tier] as Map)[m.group(1)] as List;
    row[int.parse(m.group(2)!) - 1] = num.parse(m.group(3)!);
  }
  var cfg = RunConfig.fromJson(json);
  String? argOf(String name) => args
      .map((a) => RegExp('^--$name=(.+)\$').firstMatch(a)?.group(1))
      .whereType<String>()
      .firstOrNull;
  final fitHours = argOf('fit-hours')?.split(',').map(double.parse).toList();
  final fitFrom = int.parse(argOf('fit-from') ?? '3');
  final fitHits = double.parse(argOf('fit-hits') ?? '6');
  final fitBite = double.parse(argOf('fit-bite') ?? '0.12');
  final table = (json['zoneTiers'] as List)[tier] as Map<String, dynamic>;
  void setCell(String key, int zone, double v) {
    (table[key] as List)[zone - 1] = v >= 100
        ? v.roundToDouble()
        : (v * 100).roundToDouble() / 100;
    cfg = RunConfig.fromJson(json);
  }

  CharacterStats statsOf(Map<UpgradeKind, int> lv) => deriveStats(
    cfg,
    upgradeLevels: lv,
    characterLevel: charLevel,
    bugsCollected: 0,
  );

  bool beatable(CharacterStats st, int zone) {
    final depth = cfg.zoneStartStage(zone) - 1;
    final hp = bossMaxHp(cfg, depth, tier: tier).toDouble();
    final inc =
        habitatThreat(
          cfg,
          depth,
          boss: true,
          playerToughness: toughnessOf(st),
          gearToughness: toughnessOf(st),
          tier: tier,
        ) *
        100 /
        (100 + st.defense) *
        (1 - evadeChance(cfg, st));
    final net = inc - st.hpRegen;
    final live = net <= 0 ? double.infinity : st.maxHp / net;
    final sec = math.min(_patience, live / 1.1);
    return baselineHitPower(st, boss: true) * st.attackSpeed * sec >= hp;
  }

  // 사냥터 [zone] 에서 켜 두고 사냥할 때 시간당 골드(접속 보너스 포함).
  double goldPerHour(CharacterStats st, int zone) {
    final depth = cfg.zoneStartStage(zone) - 1;
    final hp = habitatMaxHp(cfg, depth, tier: tier).toDouble();
    final secPerKill =
        hp / baselineHitPower(st) / st.attackSpeed + cfg.walkSeconds;
    final g =
        rewardGold(cfg, depth, st.rewardMultiplier, tier: tier) *
        (1 + cfg.onlineGoldBonus);
    return g / secPerKill * 3600;
  }

  ({double hits, double bite}) arrival(CharacterStats st, int zone) {
    final depth = cfg.zoneStartStage(zone) - 1;
    final hp = habitatMaxHp(cfg, depth, tier: tier).toDouble();
    final threat = habitatThreat(
      cfg,
      depth,
      playerToughness: toughnessOf(st),
      gearToughness: toughnessOf(st),
      tier: tier,
    );
    return (
      hits: hp / baselineHitPower(st),
      bite: threat * cfg.enemyAtkInterval * 100 / (100 + st.defense) / st.maxHp,
    );
  }

  // --level=auto: [hours] 동안 [zone] 에서 잡은 몬스터의 경험치로 레벨을 올린다(게임과 같은 식 · 버프 없음).
  var xp = 0.0;
  void gainXp(CharacterStats st, int zone, double hours) {
    if (!autoLevel) return;
    final depth = cfg.zoneStartStage(zone) - 1;
    final secPerKill =
        habitatMaxHp(cfg, depth, tier: tier) /
            baselineHitPower(st) /
            st.attackSpeed +
        cfg.walkSeconds;
    xp += hours * 3600 / secPerKill * rewardXp(cfg, depth) * st.xpMultiplier;
    while (xp >= xpForNextLevel(charLevel)) {
      xp -= xpForNextLevel(charLevel);
      charLevel++;
    }
  }

  // 종류마다 시간당 재료(켜 둔 사냥만 — 게임 드롭과 같은 기대값).
  double matsPerHourEach(CharacterStats st, int zone) {
    final depth = cfg.zoneStartStage(zone) - 1;
    final secPerKill =
        habitatMaxHp(cfg, depth, tier: tier) /
            baselineHitPower(st) /
            st.attackSpeed +
        cfg.walkSeconds;
    return 3600 /
        secPerKill *
        cfg.materialDropChance *
        st.materialFind *
        1.5 *
        materialAmountMult(cfg, depth, tier: tier) /
        3;
  }

  // [have] 를 주면 재료가 모자란 줄은 건너뛴다(골드만 드는 줄을 먼저 산다 — 그동안 재료가 쌓인다).
  UpgradeKind? cheapest(
    Map<UpgradeKind, int> lv, [
    Map<MaterialKind, double>? have,
  ]) {
    UpgradeKind? best;
    var bestCost = double.infinity;
    for (final e in cfg.upgrades.entries) {
      final l = lv[e.key] ?? 0;
      if (!e.value.canBuyAt(l)) continue;
      final mk = e.value.materialKind;
      if (have != null &&
          mk != null &&
          upgradeMaterialCost(e.value, l) > (have[mk] ?? 0)) {
        continue;
      }
      final c = upgradeCost(e.value, l).toDouble();
      if (c < bestCost) {
        bestCost = c;
        best = e.key;
      }
    }
    return best;
  }

  if (fitHours != null) {
    final fl = <UpgradeKind, int>{};
    final last = cfg.zonesPerTier;
    for (var z = 1; z <= last; z++) {
      final h = z >= fitFrom && z - fitFrom < fitHours.length
          ? fitHours[z - fitFrom]
          : null;
      if (h == null) {
        // 손으로 맞춘 앞 사냥터: 지금 표 그대로 보스가 잡힐 때까지 산다.
        while (!beatable(statsOf(fl), z)) {
          final k = cheapest(fl);
          if (k == null) break;
          final st = statsOf(fl);
          gainXp(
            st,
            z,
            upgradeCost(cfg.upgrades[k]!, fl[k] ?? 0) / goldPerHour(st, z),
          );
          fl[k] = (fl[k] ?? 0) + 1;
        }
        continue;
      }
      if (z > fitFrom) {
        // 도착 몬스터: 표 값에 정비례라 비율로 맞춘다.
        final a = arrival(statsOf(fl), z);
        setCell('hp', z, (table['hp'] as List)[z - 1] * fitHits / a.hits);
        setCell(
          'threat',
          z,
          (table['threat'] as List)[z - 1] * fitBite / a.bite,
        );
      }
      for (var t = 0.0; t < h;) {
        final k = cheapest(fl);
        if (k == null) break;
        final st = statsOf(fl);
        final dt =
            upgradeCost(cfg.upgrades[k]!, fl[k] ?? 0) / goldPerHour(st, z);
        gainXp(st, z, math.min(dt, h - t));
        t += dt;
        if (t <= h) fl[k] = (fl[k] ?? 0) + 1;
      }
      // 보스: 지금 힘으로 넣을 수 있는 피해의 97%(겨우 잡힌다). 버티는 시간은 보스 체력과 무관하다.
      var lo = 1.0, hi = 1e15;
      for (var i = 0; i < 80; i++) {
        final mid = math.sqrt(lo * hi);
        setCell('bossHp', z, mid);
        beatable(statsOf(fl), z) ? lo = mid : hi = mid;
      }
      setCell('bossHp', z, lo * 0.97);
    }
    for (final k in ['hp', 'bossHp', 'threat']) {
      stdout.writeln('"$k": ${jsonEncode(table[k])},');
    }
    stdout.writeln('맞춘 뒤 레벨 $charLevel');
    if (autoLevel) {
      charLevel = 1;
      xp = 0;
    }
    final out = argOf('out');
    if (out != null) {
      File(
        out,
      ).writeAsStringSync(const JsonEncoder.withIndent(' ').convert(json));
    }
  }

  final lv = <UpgradeKind, int>{};
  var spent = 0.0;
  final zones = cfg.zonesPerTier + 1;
  final need = <int, ({double gold, int total, CharacterStats st, int lv})>{};
  var zone = 1;
  // 사냥터마다 머문 시간 — 강화를 하나 살 때마다 **그 순간의 사냥 속도**로 그 값을 버는 시간을 더한다.
  final hoursIn = <int, double>{};
  final mats = <MaterialKind, double>{};
  for (var guard = 0; guard < 200000 && zone <= zones; guard++) {
    var st = statsOf(lv);
    while (zone <= zones && beatable(st, zone)) {
      need[zone] = (
        gold: spent,
        total: lv.values.fold(0, (a, b) => a + b),
        st: st,
        lv: charLevel,
      );
      zone++;
    }
    if (zone > zones) break;
    // 재료가 되는 줄 중 가장 싼 것 — 없으면 가장 싼 줄의 재료가 모일 때까지 기다린다.
    final best = cheapest(lv, mats) ?? cheapest(lv);
    if (best == null) break;
    final spec = cfg.upgrades[best]!;
    final bestCost = upgradeCost(spec, lv[best] ?? 0).toDouble();
    final matCost = upgradeMaterialCost(spec, lv[best] ?? 0).toDouble();
    final rate = matsPerHourEach(st, zone);
    final mk = spec.materialKind;
    final dt = math.max(
      bestCost / goldPerHour(st, zone),
      mk == null ? 0.0 : (matCost - (mats[mk] ?? 0)) / rate,
    );
    for (final k in const [
      MaterialKind.chitin,
      MaterialKind.mineral,
      MaterialKind.sap,
    ]) {
      mats[k] = (mats[k] ?? 0) + dt * rate;
    }
    if (mk != null) mats[mk] = mats[mk]! - matCost;
    gainXp(st, zone, dt);
    hoursIn[zone] = (hoursIn[zone] ?? 0) + dt;
    spent += bestCost;
    lv[best] = (lv[best] ?? 0) + 1;
  }

  String s(num v) => v >= 1e9
      ? '${(v / 1e9).toStringAsFixed(1)}B'
      : v >= 1e6
      ? '${(v / 1e6).toStringAsFixed(1)}M'
      : v >= 1e3
      ? '${(v / 1e3).toStringAsFixed(1)}K'
      : v.toStringAsFixed(0);
  stdout.writeln('난이도 $tier · 맨몸(강화만, 싼 것부터) · 수입 = 켜 둔 사냥 골드만(버프·선물·방치 없음)');
  stdout.writeln('보스 | 강화합 | 누적 골드 | 그 사냥터 사냥 시간 | 도착 몇 대 · 한 대 | 처음 잡을 때 보스전');
  for (var z = 1; z <= zones; z++) {
    final n = need[z];
    if (n == null) {
      stdout.writeln('${z.toString().padLeft(3)}  | 못 잡음(강화 상한)');
      continue;
    }
    final prev = z == 1 ? null : need[z - 1];
    final hours = hoursIn[z] ?? 0;
    // 이 사냥터에 도착한 직후(앞 보스를 막 잡은 전력)의 일반 몬스터.
    final a = arrival(prev?.st ?? statsOf(const {}), z);
    // 처음 잡힐 때 보스전 길이(초) — 인내 240초에 가까우면 "물렁한 보스"(오래 때려야 한다).
    final fight =
        bossMaxHp(cfg, cfg.zoneStartStage(z) - 1, tier: tier) /
        (baselineHitPower(n.st, boss: true) * n.st.attackSpeed);
    stdout.writeln(
      '${z.toString().padLeft(3)}  | ${n.total.toString().padLeft(5)} | ${s(n.gold).padLeft(8)} | '
      '${hours.toStringAsFixed(1).padLeft(7)}시간 | ${a.hits.toStringAsFixed(1).padLeft(5)}대 · ${(a.bite * 100).toStringAsFixed(0)}%'
      ' | ${fight.toStringAsFixed(0).padLeft(4)}초 | Lv${n.lv}',
    );
  }
}
