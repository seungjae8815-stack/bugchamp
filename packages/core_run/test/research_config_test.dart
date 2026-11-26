import 'dart:convert';
import 'dart:io';

import 'package:core_run/core_run.dart';
import 'package:test/test.dart';

ResearchConfig _real() => ResearchConfig.fromJson(
  jsonDecode(File('../app/assets/data/research.json').readAsStringSync())
      as Map<String, dynamic>,
);

void main() {
  final c = _real();

  test('효과·시간·비용 곡선', () {
    for (final d in c.defs) {
      expect(c.effectAt(d, 0), 0, reason: d.id);
      for (var l = 1; l <= d.maxLevel; l++) {
        expect(c.effectAt(d, l), greaterThan(c.effectAt(d, l - 1)));
        if (l > 1) {
          expect(c.timeAt(d, l), greaterThan(c.timeAt(d, l - 1)));
          expect(
            c.costAt(d, l).goldMinutes,
            greaterThanOrEqualTo(c.costAt(d, l - 1).goldMinutes),
          );
        }
      }
    }
  });

  test('증가율 감쇠(decay) — 1 이면 등비, 작으면 뒤로 갈수록 덜 커진다', () {
    const geo = ResearchDef(
      id: 'a',
      branch: ResearchBranch.hunt,
      effect: ResearchEffect.gold,
      maxLevel: 10,
      firstSeconds: 100,
      timeGrowth: 2,
      goldMinutesFirst: 10,
      costGrowth: 2,
      fossilFrom: 3,
      fossilFirst: 5,
    );
    const cfg = ResearchConfig();
    expect(cfg.timeAt(geo, 1).inSeconds, 100);
    expect(cfg.timeAt(geo, 4).inSeconds, 800);
    expect(cfg.costAt(geo, 4).goldMinutes, 80);
    expect(cfg.costAt(geo, 4).fossil, 10);
    final dec = ResearchDef.fromJson({
      'id': 'b',
      'branch': 'hunt',
      'kind': 'gold',
      'maxLevel': 10,
      'time': {'firstSeconds': 100, 'growth': 2, 'decay': 0.5},
      'cost': {
        'goldMinutesFirst': 10,
        'growth': 2,
        'decay': 0.5,
        'fossilFrom': 3,
        'fossilFirst': 5,
      },
    });
    // 단계 배율 = 1 + (2-1)×0.5^(i-1): ×2 · ×1.5 · ×1.25
    expect(cfg.timeAt(dec, 2).inSeconds, 200);
    expect(cfg.timeAt(dec, 3).inSeconds, 300);
    expect(cfg.timeAt(dec, 4).inSeconds, 375);
    expect(cfg.costAt(dec, 4).goldMinutes, closeTo(37.5, 1e-9));
    // 화석은 fossilFrom 레벨이 fossilFirst, 그 뒤 같은 배율(3→4 ×1.25).
    expect(cfg.costAt(dec, 3).fossil, 5);
    expect(cfg.costAt(dec, 4).fossil, 6);
  });

  test('칸 수 — 극한 2칸 · 심연 3칸(2026-10-25) · 젤리로 먼저', () {
    expect(c.slotsFor(0, 0), 1);
    expect(c.slotsFor(2, 0), 1);
    expect(c.slotsFor(3, 0), 2);
    expect(c.slotsFor(3, 0, abyss: true), 3);
    expect(c.slotsFor(0, 1), 2);
    expect(c.slotsFor(0, 5), 3);
    expect(c.slotsFor(3, 2), 3);
  });

  test('시간 단축 효과는 0.5 를 넘지 않는다', () {
    final all = {for (final d in c.defs) d.id: d.maxLevel};
    final big = ResearchConfig(
      defs: [
        for (final d in c.defs)
          ResearchDef(
            id: d.id,
            branch: d.branch,
            effect: d.effect,
            maxLevel: d.maxLevel,
            perLevel: 0.5,
          ),
      ],
    );
    expect(researchEffects(big, all).of(ResearchEffect.hatchTime), 0.5);
    expect(
      researchEffects(c, all).of(ResearchEffect.hatchTime),
      lessThanOrEqualTo(0.5),
    );
    expect(researchEffects(c, {}).of(ResearchEffect.gold), 0);
    // 장비 시간·다듬기 비용도 시간 단축과 같은 0.5 · 회피·스킬 쿨타임은 연구 몫 0.2.
    for (final e in [
      ResearchEffect.forgeTime,
      ResearchEffect.starTime,
      ResearchEffect.polishCost,
    ]) {
      expect(researchEffects(big, all).of(e), 0.5, reason: e.key);
    }
    expect(researchEffects(big, all).of(ResearchEffect.huntEvade), 0.2);
    expect(researchEffects(big, all).of(ResearchEffect.skillCooldown), 0.2);
    expect(researchEffects(big, all).of(ResearchEffect.gold), greaterThan(0.5));
  });

  test('즉시 완료 젤리는 5 단위', () {
    for (final s in [1, 60, 1800, 86400, 400000]) {
      expect(c.instantJelly(Duration(seconds: s)) % 5, 0);
    }
    expect(c.instantJelly(Duration.zero), 0);
  });

  test('실데이터: 29개, id 유일, 효과 유일, 선행 유효, 분야별 11·7·6·3·2', () {
    expect(c.defs.length, 29);
    final ids = c.defs.map((d) => d.id).toSet();
    expect(ids.length, 29);
    // 재생(huntRegen)·분해 기술(salvageMat)은 2026-11-12 같은 id 가 처치 회복·펫 교감으로 바뀌어 쓰는 연구가 없다(값은 옛 키 호환용).
    expect(
      c.defs.map((d) => d.effect).toSet(),
      ResearchEffect.values.toSet().difference({
        ResearchEffect.huntRegen,
        ResearchEffect.salvageMat,
        // 심연 연구소(abyssLab) 전용 — 일반 연구 목록 밖.
        ResearchEffect.abyssShortcut,
        ResearchEffect.abyssFastFloor,
        ResearchEffect.mutationTame,
        ResearchEffect.crystalBonus,
        ResearchEffect.sporeBonus,
        ResearchEffect.abyssIdleGold,
        // 갈림길 교리·공명 전용(2026-11-16) — 교리·공명이 쓰는지는 아래에서 따로 본다.
        ResearchEffect.onlineGold,
        ResearchEffect.inheritChance,
        ResearchEffect.fossilCost,
        ResearchEffect.researchCost,
        ResearchEffect.duelLeadAtk,
        ResearchEffect.duelAnchorHp,
        ResearchEffect.traitDuelCrit,
        ResearchEffect.idleMaterial,
        ResearchEffect.sampleCost,
      }),
    );
    // 교리·공명 전용 효과는 교리·공명 어딘가가 쓴다(안 쓰는 키가 남지 않게).
    final extra = {
      for (final p in c.doctrines) ...[
        ...p.a.effects.keys,
        ...p.b.effects.keys,
      ],
      for (final r in c.resonances) ...r.effects.keys,
    };
    for (final e in const [
      ResearchEffect.onlineGold,
      ResearchEffect.inheritChance,
      ResearchEffect.fossilCost,
      ResearchEffect.researchCost,
      ResearchEffect.duelLeadAtk,
      ResearchEffect.duelAnchorHp,
      ResearchEffect.traitDuelCrit,
      ResearchEffect.idleMaterial,
      ResearchEffect.sampleCost,
    ]) {
      expect(extra, contains(e), reason: e.key);
    }
    // 분야마다 첫 연구만 바로 열리고, 나머지는 같은 분야 **앞에 적힌** 연구 5레벨(갈래 — 설계 §11).
    // 트리 칸은 분야 안에서 겹치지 않고 열 0~2 · 부모보다 아래 행.
    for (final b in ResearchBranch.values) {
      final list = c.defs.where((d) => d.branch == b).toList();
      expect(list.first.requires, isNull, reason: b.key);
      final cells = <(int, int)>{};
      for (var i = 0; i < list.length; i++) {
        final d = list[i];
        final t = d.tree!;
        expect(t.col, inInclusiveRange(0, 2), reason: d.id);
        expect(cells.add((t.col, t.row)), isTrue, reason: d.id);
        if (i == 0) continue;
        final r = d.requires!;
        expect(r.level, 5, reason: d.id);
        final pi = list.indexWhere((e) => e.id == r.id);
        expect(pi, inInclusiveRange(0, i - 1), reason: d.id);
        expect(list[pi].tree!.row, lessThan(t.row), reason: d.id);
      }
    }
    for (final d in c.defs) {
      final r = d.requires;
      if (r != null) {
        expect(ids, contains(r.id));
        expect(c.byId(r.id)!.branch, d.branch);
      }
      expect(d.name.keys, containsAll(['ko', 'en', 'ja']));
    }
    int n(ResearchBranch b) => c.defs.where((d) => d.branch == b).length;
    expect(n(ResearchBranch.hunt), 11);
    expect(n(ResearchBranch.nurture), 7);
    expect(n(ResearchBranch.duel), 6);
    expect(n(ResearchBranch.gear), 3);
    expect(n(ResearchBranch.economy), 2);
  });

  // 가지 구간 보너스(2026-11-14 사장님 확정 — 연구소 다양화 1단계).
  test('가지 구간 보너스 — 가지 안 모두 Lv10 부터 · 결투 능력치는 그대로 · 상한은 그대로', () {
    expect(c.branchBonusLevels, [10, 20, 30]);
    Map<String, int> all(ResearchBranch b, int lv) => {
      for (final d in c.defs)
        if (d.branch == b) d.id: lv,
    };
    final hunt9 = all(ResearchBranch.hunt, 9);
    final hunt10 = all(ResearchBranch.hunt, 10);
    expect(c.branchBonusOf(ResearchBranch.hunt, hunt9).step, 0);
    expect(c.branchBonusOf(ResearchBranch.hunt, hunt10).mult, 0.05);
    final jaw = c.byId('jaw')!;
    expect(
      researchEffects(c, hunt10).of(jaw.effect),
      closeTo(c.effectAt(jaw, 10) * 1.05, 1e-9),
    );
    // 하나라도 9 면 보너스 없음.
    final one9 = {...hunt10, 'jaw': 9};
    expect(c.branchBonusOf(ResearchBranch.hunt, one9).mult, 0);
    // 결투 가지 Lv30 — 결투 능력치는 곱하지 않는다(다 찍은 결투 승률 불변).
    final duel30 = all(ResearchBranch.duel, 30);
    final muscle = c.byId('duelMuscle')!;
    expect(c.branchBonusOf(ResearchBranch.duel, duel30).mult, 0.15);
    expect(
      researchEffects(c, duel30).of(ResearchEffect.duelAtk),
      closeTo(c.effectAt(muscle, 30), 1e-9),
    );
    // 상한 있는 효과(회피 0.2)는 보너스가 붙어도 상한 안.
    final hunt30 = all(ResearchBranch.hunt, 30);
    expect(
      researchEffects(c, hunt30).of(ResearchEffect.huntEvade),
      lessThanOrEqualTo(kResearchEvadeMax),
    );
  });

  // 주간 연구 주제 · 영감(2026-11-15 사장님 확정 — 연구소 다양화 2단계).
  test('주간 주제 — 다섯 주에 가지 다섯이 한 번씩 · 꺼지면 없음', () {
    final c = _real();
    expect(c.themeCut, greaterThan(0));
    final seen = <ResearchBranch>{};
    var day = DateTime.utc(2026, 11, 16);
    for (var i = 0; i < ResearchBranch.values.length; i++) {
      final w = day.toIso8601String().substring(0, 10);
      final b = c.themeBranchOf(w)!;
      expect(
        b,
        isNot(
          c.themeBranchOf(
            day.add(const Duration(days: 7)).toIso8601String().substring(0, 10),
          ),
        ),
      );
      seen.add(b);
      day = day.add(const Duration(days: 7));
    }
    expect(seen, ResearchBranch.values.toSet());
    expect(c.themeBranchOf(null), isNull);
    expect(const ResearchConfig().themeBranchOf('2026-11-16'), isNull);
  });

  test('영감 — Lv1 은 없음 · 정해진 값 · 확률 근처', () {
    final c = _real();
    final d = c.defs.first;
    expect(c.inspiredAt(seed: 1, id: d.id, level: 1), isFalse);
    var hit = 0, n = 0;
    for (var seed = 0; seed < 200; seed++) {
      for (var lv = 2; lv <= 30; lv++) {
        final a = c.inspiredAt(seed: seed, id: d.id, level: lv);
        expect(c.inspiredAt(seed: seed, id: d.id, level: lv), a);
        if (a) hit++;
        n++;
      }
    }
    expect(hit / n, closeTo(c.inspireChance, 0.02));
    // 주제 × 영감 배율.
    final w = '2026-11-16';
    final themed = c.defs.firstWhere((x) => x.branch == c.themeBranchOf(w));
    var lv = 2;
    while (!c.inspiredAt(seed: 7, id: themed.id, level: lv)) {
      lv++;
    }
    expect(
      c.timeMultOf(themed, lv, seed: 7, weekId: w),
      closeTo((1 - c.themeCut) * (1 - c.inspireCut), 1e-9),
    );
    expect(c.timeMultOf(themed, 1, seed: 7), 1);
  });
}
