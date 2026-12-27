import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// assets/data/*.json 이 core_models 로 무결하게 파싱되고 기획 제약을 지키는지 검증.
/// flutter test 의 작업 디렉토리는 패키지 루트(packages/app)이므로 상대경로로 읽는다.
Map<String, dynamic> _readJson(String rel) =>
    jsonDecode(File(rel).readAsStringSync()) as Map<String, dynamic>;

void main() {
  // 묶음 할인 배지는 **사실**이어야 한다(2026-10-25) — 올인원 패스 = 패스 4종을 따로 살 때 대비 할인율.
  test('iap.json — 올인원 패스 할인 배지(discountPct)가 패스 4종 합계 대비 실제 할인율과 같다', () {
    final cfg = IapConfig.fromJson(_readJson('assets/data/iap.json'));
    final all = cfg.byId('all_pass')!;
    final sum = [
      'idle_pass',
      'buff_pass',
      'growth_pass',
      'research_pass',
    ].map((id) => cfg.byId(id)!.priceKrw).fold<int>(0, (a, b) => a + b);
    final real = ((1 - all.priceKrw / sum) * 100).round();
    expect(all.discountPct, real);
    // 다른 상품에는 할인 배지를 붙이지 않는다(근거 없는 할인 표기 금지).
    for (final p in cfg.products) {
      if (p.id != 'all_pass') expect(p.discountPct, 0, reason: p.id);
    }
  });

  group('species.json', () {
    final root = _readJson('assets/data/species.json');
    final list = (root['species'] as List).cast<Map<String, dynamic>>();
    final species = list.map(Species.fromJson).toList();

    test('schemaVersion == 1', () {
      expect(root['schemaVersion'], 1);
    });

    test('처음 20종 + 보통부터 나오는 10종', () {
      expect(species.where((s) => s.wildFromTier == 0).length, 20);
      expect(species.where((s) => s.wildFromTier == 1).length, 10);
    });

    test('그림이 없는 종은 아래 목록뿐이다 — 출시 전에 비운다', () {
      // 그림을 넣을 때마다 여기서 지운다. 비어 있지 않으면 출시하지 않는다(그 종이 이모지로 보인다).
      const pendingArt = <String>{};
      bool has(String p) => File('assets/images/$p').existsSync();
      final missing = {
        for (final s in species)
          if (!has('duel/duel_${s.id}.webp')) s.id,
      };
      expect(missing, pendingArt);
      // 옆모습은 30종 모두 있다.
      for (final s in species) {
        expect(has('bugs/${s.id}_adult_1.webp'), isTrue, reason: s.id);
      }
    });

    test('id 중복 없음', () {
      final ids = species.map((s) => s.id).toSet();
      expect(ids.length, species.length);
    });

    test('모든 항목이 Species.fromJson 파싱 성공 (enum 키 유효)', () {
      // map(Species.fromJson) 가 이미 실행됐으므로 통과. 명시적 재확인.
      expect(() => list.map(Species.fromJson).toList(), returnsNormally);
    });

    test('불완전변태 = 사마귀 3종·방아깨비·여치·물장군 (나머지는 완전변태)', () {
      // 2026-10-12 사장님 확정 — 번데기 없이 탈피로 자라는 종만 단계 이름을 약충·탈피 중으로 보여 준다.
      const incomplete = {
        'mantis_giant',
        'mantis_jumping',
        'mantis_widebelly',
        'grasshopper_longheaded',
        'katydid',
        'cricket_field',
        'water_bug_giant',
      };
      for (final s in species) {
        expect(
          s.isIncompleteMetamorphosis,
          incomplete.contains(s.id),
          reason: s.id,
        );
      }
      // 오타("incomplet")는 조용히 완전변태가 되므로 원문 값도 본다.
      for (final m in list) {
        final v = m['metamorphosis'];
        expect(
          v == null || v == 'complete' || v == 'incomplete',
          isTrue,
          reason: '${m['id']}: $v',
        );
      }
    });

    test('사이즈 범위 유효 (0 < min < max)', () {
      for (final s in species) {
        expect(s.sizeMinMm, greaterThan(0), reason: s.id);
        expect(s.sizeMaxMm, greaterThan(s.sizeMinMm), reason: s.id);
      }
    });

    test('암컷 범위는 둘 다 있고 min < max, 장수꽃무지·물방개·비단벌레만 없음 (2026-10-24 §12)', () {
      for (final s in species) {
        if (const {
          'chafer_flower',
          'diving_beetle',
          'jewel_beetle',
        }.contains(s.id)) {
          expect(s.femaleSizeMinMm, isNull, reason: s.id);
          expect(s.femaleSizeMaxMm, isNull, reason: s.id);
        } else {
          expect(s.femaleSizeMinMm, isNotNull, reason: s.id);
          expect(s.femaleSizeMaxMm, isNotNull, reason: s.id);
          expect(s.femaleSizeMinMm, greaterThan(0), reason: s.id);
          expect(
            s.femaleSizeMaxMm,
            greaterThan(s.femaleSizeMinMm!),
            reason: s.id,
          );
        }
      }
    });

    test('모든 baseStat > 0', () {
      for (final s in species) {
        final st = s.baseStats;
        expect(
          st.hp > 0 && st.atk > 0 && st.def > 0 && st.spd > 0,
          isTrue,
          reason: s.id,
        );
      }
    });

    test('다국어 이름 3개 언어 모두 비어있지 않음', () {
      for (final s in species) {
        for (final loc in ['ko', 'en', 'ja']) {
          expect(
            s.name.resolve(loc).trim(),
            isNotEmpty,
            reason: '${s.id}/$loc',
          );
        }
      }
    });

    test('등급 분포 = 일반8·고급7·희귀6·영웅5·전설4', () {
      final byGrade = <Grade, int>{};
      for (final s in species) {
        byGrade[s.grade] = (byGrade[s.grade] ?? 0) + 1;
      }
      expect(byGrade[Grade.common], 8);
      expect(byGrade[Grade.uncommon], 7);
      expect(byGrade[Grade.rare], 6);
      expect(byGrade[Grade.epic], 5);
      expect(byGrade[Grade.legendary], 4);
    });

    test('세 주특기 모두 등장', () {
      final specialties = species.map((s) => s.specialty).toSet();
      expect(specialties, containsAll(Specialty.values));
    });

    test('스탯 총합이 등급에 따라 단조 증가 (평균 기준)', () {
      double avgBst(Grade g) {
        final xs = species.where((s) => s.grade == g).map((s) {
          final b = s.baseStats;
          return (b.hp + b.atk + b.def + b.spd).toDouble();
        }).toList();
        return xs.reduce((a, b) => a + b) / xs.length;
      }

      final order = [
        Grade.common,
        Grade.uncommon,
        Grade.rare,
        Grade.epic,
        Grade.legendary,
      ];
      for (var i = 1; i < order.length; i++) {
        expect(
          avgBst(order[i]),
          greaterThan(avgBst(order[i - 1])),
          reason: '${order[i].key} > ${order[i - 1].key}',
        );
      }
    });

    // ── 종 고유 패시브(§2.1) ───────────────────────────────────
    //
    // `stat` 은 문자열이라(core_models 가 UpgradeKind 를 모른다) 오타가 나면
    // 로딩은 통과하고 **패시브만 조용히 사라진다**. 그걸 여기서 잡는다.
    group('종 고유 패시브', () {
      test('모든 종이 패시브를 가진다 — 하나라도 없으면 그 종만 매력이 없다', () {
        for (final s in species) {
          expect(s.passive, isNotNull, reason: s.id);
        }
      });

      test('stat 키가 전부 실재하는 UpgradeKind 다 (오타 = 조용한 무효화)', () {
        for (final s in species) {
          expect(
            UpgradeKind.fromKeyOrNull(s.passive!.statKey),
            isNotNull,
            reason: '${s.id}: 알 수 없는 stat "${s.passive!.statKey}"',
          );
        }
      });

      test('값이 0보다 크다 — 0 이면 패시브가 있는 척만 하는 셈', () {
        for (final s in species) {
          expect(s.passive!.value, greaterThan(0), reason: s.id);
        }
      });

      test('등급이 높을수록 패시브도 세다(평균 기준)', () {
        // crit 은 확률(%p)이라 단위가 달라 평균에서 뺀다.
        double avg(Grade g) {
          final vs = species
              .where((s) => s.grade == g && s.passive!.statKey != 'crit')
              .map((s) => s.passive!.value)
              .toList();
          return vs.isEmpty ? 0 : vs.reduce((a, b) => a + b) / vs.length;
        }

        const order = [
          Grade.common,
          Grade.uncommon,
          Grade.rare,
          Grade.epic,
          Grade.legendary,
        ];
        for (var i = 1; i < order.length; i++) {
          expect(
            avg(order[i]),
            greaterThan(avg(order[i - 1])),
            reason: '${order[i].key} > ${order[i - 1].key}',
          );
        }
      });

      test('패시브 축이 한쪽에 쏠리지 않는다 — 쏠리면 종 선택이 사라진다', () {
        final kinds = species.map((s) => s.passive!.statKey).toSet();
        expect(kinds.length, greaterThanOrEqualTo(8), reason: '서로 다른 축 수');
      });
    });

    // ── 결투 팀 역할(1.0.21 D3) ──────────────────────────────────
    //
    // `duelRole` 은 모르는 값이면 null(오라 없음)로 읽힌다 — 오타가 나면 그 종만 조용히 오라가 사라진다.
    group('결투 팀 역할', () {
      test('모든 종이 유효한 역할(attack·defense·hp)을 가진다', () {
        final raw = (_readJson('assets/data/species.json')['species'] as List)
            .cast<Map<String, dynamic>>();
        for (final j in raw) {
          expect(
            DuelRole.fromKeyOrNull(j['duelRole'] as String?),
            isNotNull,
            reason: '${j['id']}: duelRole "${j['duelRole']}"',
          );
        }
        for (final s in species) {
          expect(s.duelRole, isNotNull, reason: s.id);
        }
      });

      test('세 역할 모두 있고, 역할마다 희귀(rare) 이상 종이 있다', () {
        for (final r in DuelRole.values) {
          final of = species.where((s) => s.duelRole == r).toList();
          expect(of, isNotEmpty, reason: r.key);
          expect(
            of.any((s) => s.grade.index >= Grade.rare.index),
            isTrue,
            reason: '${r.key} 에 희귀 이상 종이 없다',
          );
        }
      });
    });
  });

  group('dex.json', () {
    final cfg = DexConfig.fromJson(_readJson('assets/data/dex.json'));
    final speciesCount =
        (_readJson('assets/data/species.json')['species'] as List).length;

    test('마일스톤이 종 수를 넘지 않는다 — 못 받는 보상이 있으면 안 된다', () {
      for (final m in [...cfg.discoverMilestones, ...cfg.conquerMilestones]) {
        expect(m.count, lessThanOrEqualTo(speciesCount), reason: m.id);
      }
    });

    test('마지막 마일스톤·영구 보너스 상한은 처음 20종 몫이다(2026-12-27 — 종이 늘어도 그대로)', () {
      expect(speciesCount, greaterThanOrEqualTo(20));
      expect(cfg.discoverMilestones.last.count, 20);
      expect(cfg.conquerMilestones.last.count, 20);
      expect(cfg.variantMilestones.last.count, 20);
      expect(cfg.bonusSpeciesCap, 20);
    });

    test('도감 젤리는 축마다 전부 채웠을 때만 10(2026-11-12 사장님 확정)', () {
      for (final list in [
        cfg.discoverMilestones,
        cfg.conquerMilestones,
        cfg.bossMilestones,
        cfg.variantMilestones,
      ]) {
        expect(list.last.jelly, 10, reason: list.last.id);
        for (final m in list.take(list.length - 1)) {
          expect(m.jelly, 0, reason: m.id);
        }
      }
    });

    test('마일스톤 보상이 뒤로 갈수록 커진다', () {
      for (final list in [cfg.discoverMilestones, cfg.conquerMilestones]) {
        for (var i = 1; i < list.length; i++) {
          expect(list[i].gold, greaterThan(list[i - 1].gold));
        }
      }
    });

    test('도감 세트 — 모든 종이 정확히 한 세트에 있고 능력치 키가 맞고 공격·체력·확률은 없다', () {
      final raw = _readJson('assets/data/dex.json')['sets'] as List;
      expect(cfg.sets.length, raw.length, reason: '모르는 stat 은 조용히 버려진다');
      final ids = [for (final s in cfg.sets) ...s.species]..sort();
      final all = [
        for (final s
            in _readJson('assets/data/species.json')['species'] as List)
          (s as Map)['id'] as String,
      ]..sort();
      expect(ids, all);
      for (final s in cfg.sets) {
        expect(
          const {
            UpgradeKind.attack,
            UpgradeKind.maxHp,
            UpgradeKind.crit,
            UpgradeKind.evade,
          },
          isNot(contains(s.stat)),
          reason: s.id,
        );
        expect(s.value, inInclusiveRange(0.01, 0.10), reason: s.id);
        // 한 종이라도 모자라면 보너스 없음 · 세트 단계 = 가장 뒤처진 종.
        final top = cfg.setStages.length;
        final all = {for (final id in s.species) id: top};
        expect(cfg.setBonus({...all}..remove(s.species.first)), isEmpty);
        expect(cfg.setBonus(all), {s.stat: s.value});
        expect(cfg.setBonus({...all, s.species.first: 1}), {
          s.stat: s.value * cfg.setStages.first.share,
        });
      }
      // 단계가 오를수록 어렵고 세다 · 마지막 단계가 value 그대로.
      for (var i = 1; i < cfg.setStages.length; i++) {
        final a = cfg.setStages[i - 1], b = cfg.setStages[i];
        expect(b.potential, greaterThan(a.potential));
        expect(b.wins, greaterThan(a.wins));
        expect(b.share, greaterThan(a.share));
      }
      expect(cfg.setStages.last.share, 1.0);
    });

    test('전 종 정복 보너스가 과하지 않다 — 도감이 진행의 지름길이 되면 안 된다', () {
      // 업그레이드가 레벨당 x1.15 곱연산이라, 도감 전체가 두어 레벨 수준을
      // 넘으면 방치 루프를 밀어낸다.
      expect(cfg.attackPerConquer * speciesCount, lessThanOrEqualTo(0.5));
      expect(cfg.hpPerConquer * speciesCount, lessThanOrEqualTo(0.6));
    });
  });

  group('traps.json', () {
    final root = _readJson('assets/data/traps.json');
    final list = (root['traps'] as List).cast<Map<String, dynamic>>();
    final traps = list.map(Trap.fromJson).toList();

    test('파싱 성공 & id 중복 없음', () {
      expect(traps, isNotEmpty);
      expect(traps.map((t) => t.id).toSet().length, traps.length);
    });

    test('기본 트랩 sap_trap 존재', () {
      expect(traps.any((t) => t.id == 'sap_trap'), isTrue);
    });

    test('yieldMultiplier 양수', () {
      for (final t in traps) {
        expect(t.yieldMultiplier, greaterThan(0), reason: t.id);
      }
    });
  });

  group('fields.json', () {
    final root = _readJson('assets/data/fields.json');
    final list = (root['fields'] as List).cast<Map<String, dynamic>>();
    final fields = list.map(Field.fromJson).toList();

    test('파싱 성공 & id 중복 없음', () {
      expect(fields, isNotEmpty);
      expect(fields.map((f) => f.id).toSet().length, fields.length);
    });

    test('시작 필드(unlockOrder 0) 존재 & unlockOrder 중복 없음', () {
      expect(fields.any((f) => f.unlockOrder == 0), isTrue);
      final orders = fields.map((f) => f.unlockOrder).toList();
      expect(orders.toSet().length, orders.length);
    });
  });

  group('spawns.json (교차 참조 무결성)', () {
    final speciesRoot = _readJson('assets/data/species.json');
    final speciesIds = (speciesRoot['species'] as List)
        .cast<Map<String, dynamic>>()
        .map((s) => s['id'] as String)
        .toSet();
    final trapIds = (_readJson('assets/data/traps.json')['traps'] as List)
        .cast<Map<String, dynamic>>()
        .map((t) => t['id'] as String)
        .toSet();
    final fieldIds = (_readJson('assets/data/fields.json')['fields'] as List)
        .cast<Map<String, dynamic>>()
        .map((f) => f['id'] as String)
        .toSet();

    final root = _readJson('assets/data/spawns.json');
    final table = SpawnTable.fromJson(root);

    test('SpawnTable.fromJson 파싱 성공 & 비어있지 않음', () {
      expect(table.entries, isNotEmpty);
    });

    test('모든 fieldId / trapId 가 실제 필드·트랩에 존재', () {
      for (final e in table.entries) {
        expect(
          fieldIds.contains(e.fieldId),
          isTrue,
          reason: 'field ${e.fieldId}',
        );
        expect(trapIds.contains(e.trapId), isTrue, reason: 'trap ${e.trapId}');
      }
    });

    test('(fieldId,trapId) 조합 중복 없음', () {
      final keys = table.entries
          .map((e) => '${e.fieldId}|${e.trapId}')
          .toList();
      expect(keys.toSet().length, keys.length);
    });

    test('모든 speciesId 가 실제 종에 존재하고 weight > 0', () {
      for (final e in table.entries) {
        expect(
          e.speciesWeights,
          isNotEmpty,
          reason: '${e.fieldId}/${e.trapId}',
        );
        for (final sw in e.speciesWeights) {
          expect(
            speciesIds.contains(sw.speciesId),
            isTrue,
            reason: '${e.fieldId}/${e.trapId}: ${sw.speciesId}',
          );
          expect(sw.weight, greaterThan(0));
        }
      }
    });

    test('encountersPerHour / materialsPerHour 양수', () {
      for (final e in table.entries) {
        expect(e.encountersPerHour, greaterThan(0));
        expect(e.materialsPerHour, isNotEmpty);
        for (final r in e.materialsPerHour) {
          expect(r.perHour, greaterThan(0));
        }
      }
    });

    test('potentialWeights 는 1~5 범위 (기본값 상속 포함)', () {
      for (final e in table.entries) {
        expect(e.potentialWeights, isNotEmpty);
        for (final pw in e.potentialWeights) {
          expect(pw.potential, inInclusiveRange(kPotentialMin, kPotentialMax));
          expect(pw.weight, greaterThan(0));
        }
      }
    });

    test('시작 조합(oak_forest × sap_trap) 조회 가능', () {
      expect(table.lookup('oak_forest', 'sap_trap'), isNotNull);
      expect(table.lookup('no_such', 'sap_trap'), isNull);
    });
  });

  group('run_config.json', () {
    final config = RunConfig.fromJson(_readJson('assets/data/run_config.json'));

    test('파싱 성공 & 스케일링 계수 > 1 또는 유효', () {
      // 사냥터 구조(2026-09-14): 사냥터 안은 평탄(1.0)이고 계단은 월드 배율이 맡는다.
      expect(config.hpGrowth, greaterThanOrEqualTo(1.0));
      expect(config.goldGrowth, greaterThanOrEqualTo(1.0));
      if (config.zoneMode) {
        expect(config.worldHpMult, greaterThan(1.0));
        expect(config.worldGoldMult, greaterThan(1.0));
        expect(config.bossUnlockKills, greaterThan(0));
      }
      expect(config.habitatsPerStage, greaterThan(0));
      expect(config.bossHpMult, greaterThan(1.0));
    });

    test('업그레이드 3종(attack/attackSpeed/reward) 모두 존재', () {
      for (final kind in UpgradeKind.values) {
        expect(config.upgrades.containsKey(kind), isTrue, reason: kind.key);
      }
    });

    test('지역 서식지 종류가 비어있지 않음', () {
      expect(config.region.habitatKinds, isNotEmpty);
    });
  });

  group('battle.json', () {
    final cfg = BattleConfig.fromJson(_readJson('assets/data/battle.json'));

    test('보상 계수 파싱 & 양수', () {
      expect(cfg.winGoldBase, greaterThan(0));
      expect(cfg.trophyWin, greaterThan(0));
      expect(cfg.trophyLose, lessThan(0)); // 패배는 트로피 감소
    });

    test('스카우트 티어 3종 & 파워↑ 상대일수록 보상↑', () {
      expect(cfg.scoutTiers.length, 3);
      final sorted = [...cfg.scoutTiers]
        ..sort((a, b) => a.powerMult.compareTo(b.powerMult));
      // 파워 오름차순이면 보상배율도 오름차순(하이리스크-하이리턴)
      for (var i = 1; i < sorted.length; i++) {
        expect(
          sorted[i].rewardMult,
          greaterThanOrEqualTo(sorted[i - 1].rewardMult),
        );
      }
    });

    test('리그: minTrophy 오름차순 & 첫 리그 0에서 시작', () {
      expect(cfg.leagues, isNotEmpty);
      expect(cfg.leagues.first.minTrophy, 0);
      for (var i = 1; i < cfg.leagues.length; i++) {
        expect(
          cfg.leagues[i].minTrophy,
          greaterThan(cfg.leagues[i - 1].minTrophy),
          reason: cfg.leagues[i].id,
        );
      }
    });
  });

  test('research.json 로드 · 효과 키 · 선행 유효', () {
    final raw = _readJson('assets/data/research.json');
    final cfg = ResearchConfig.fromJson(raw); // 모르는 분야·효과 키는 throw
    expect(cfg.defs.length, 29);
    for (final d in cfg.defs) {
      expect(d.image, isNotNull, reason: d.id);
      expect(File(d.image!).existsSync(), isTrue, reason: d.id);
    }
    final ids = cfg.defs.map((d) => d.id).toSet();
    for (final d in cfg.defs) {
      expect(ids, contains(d.requires?.id ?? d.id), reason: d.id);
    }
    expect(
      {for (final d in cfg.defs) d.effect},
      // 재생·분해 기술은 옛 키 호환용, 심연 6종은 abyssLab 전용 — 일반 목록 밖.
      ResearchEffect.values.toSet().difference({
        ResearchEffect.huntRegen,
        ResearchEffect.salvageMat,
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
      for (final p in cfg.doctrines) ...[
        ...p.a.effects.keys,
        ...p.b.effects.keys,
      ],
      for (final r in cfg.resonances) ...r.effects.keys,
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
    expect(cfg.abyssLab.defs, hasLength(6));
  });

  group('장비·공방·스킬 (신규)', () {
    final items = ItemConfig.fromJson(_readJson('assets/data/items.json'));
    final forge = ForgeConfig.fromJson(_readJson('assets/data/forge.json'));
    final skills = SkillConfig.fromJson(_readJson('assets/data/skills.json'));

    test('부위 8 × 등급 10 = 80종, 스킬 12종(§2.8)', () {
      expect(items.slots.length, 8);
      expect(items.tierCount, 10);
      expect(skills.skills.length, 12);
    });

    test('pubspec 이 자동 로드하는 assets/data 안에 있다', () {
      for (final f in ['items.json', 'forge.json', 'skills.json']) {
        expect(File('assets/data/$f').existsSync(), isTrue, reason: f);
      }
    });

    /// 2026-09-15: 최대 레벨 16 에서 최상위 등급은 **귀하다**(주력이면 극한에서
    /// 장비가 최고치를 크게 넘친다). 그래도 뽑을 수는 있어야 목표가 남는다.
    // 2026-10-10 실기 지적: 번데기 방벽은 효과값이 켜짐 여부(perLevel 0)라 수련해도 아무것도 안 늘었다.
    // 수련은 조각·시간을 쓰는 행동이라 **모든 스킬이 레벨로 뭔가 자라야** 한다(효과값 또는 지속 시간).
    test('모든 스킬은 레벨이 오르면 효과값이나 지속 시간이 자란다', () {
      for (final d in skills.skills) {
        final grows =
            d.valueAt(skills.maxLevel) > d.valueAt(1) ||
            d.durationAt(skills.maxLevel) > d.durationAt(1);
        expect(grows, isTrue, reason: '${d.id} — 수련해도 아무것도 안 늘어난다');
      }
    });

    test('공방 최고 레벨에서 최상위 등급에 닿는다(창이 헛돌지 않게)', () {
      final w = forge.tierWeights(forge.maxLevel, items.tierCount);
      expect(w.last, greaterThan(0.03));
    });
  });

  // 곤충 그림에 **배경이 딸려 오지 않았는지** — 누끼 실패 감지.
  //
  // 2026-08-19: 스킨 처리가 기본 대기컷을 덮어써서 `_raw_backup`(=누끼 **전**
  // 원본)에서 복구했는데, 그게 배경이 통째로 붙은 파일이라 8종이 사각형
  // 그림으로 나갔다. 눈으로 보기 전엔 모른다 — 불투명 비율로 잡는다.
  test('곤충 그림에 배경이 남아 있지 않다(누끼 확인)', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final bad = <String>[];
    for (final f in Directory(
      'assets/images/bugs',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.webp'))) {
      final img = await decodeImageFromList(f.readAsBytesSync());
      final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) continue;
      final b = data.buffer.asUint8List();
      var opaque = 0;
      for (var i = 3; i < b.length; i += 4) {
        if (b[i] > 8) opaque++;
      }
      final ratio = opaque / (b.length / 4);
      // 곤충은 사각형이 아니다 — 92% 를 넘으면 배경이 붙어 있다는 뜻이다.
      if (ratio > 0.92) {
        bad.add('${f.uri.pathSegments.last} ${(ratio * 100).round()}%');
      }
    }
    expect(bad, isEmpty, reason: '배경이 안 지워진 그림: ${bad.join(', ')}');
  });

  // 스킬 아트는 **파일명 = 스킬 id** 규칙으로 찾는다(§6, 경로를 JSON 에 안 적는다).
  //
  // 그래서 id 를 바꾸거나 스킬을 추가하면 아트가 **조용히 아이콘으로 폴백**한다 —
  // 종 패시브 `stat` 오타가 패시브만 조용히 지우는 것과 같은 부류다.
  // 반대로 남은 그림(id 가 없어진 아트)은 앱 용량만 먹는다.
  test('스킬 12종의 아트가 id 와 1:1 로 맞는다', () {
    final ids =
        ((jsonDecode(File('assets/data/skills.json').readAsStringSync())
                    as Map<String, dynamic>)['skills']
                as List)
            .map((e) => (e as Map<String, dynamic>)['id'] as String)
            .toSet();
    final art = Directory('assets/images/skills')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.webp'))
        .map((f) => f.uri.pathSegments.last.replaceAll('.webp', ''))
        .toSet();
    expect(ids.difference(art), isEmpty, reason: '아트 없는 스킬(아이콘으로 조용히 폴백된다)');
    expect(art.difference(ids), isEmpty, reason: '쓰이지 않는 스킬 아트(id 가 바뀌었나?)');
  });

  // pubspec 애셋 등록 — **Flutter 는 하위 디렉토리를 자동 포함하지 않는다.**
  //
  // `assets/images/ui/` 만 적혀 있으면 `ui/cards/` 는 번들에 안 들어가고,
  // 앱은 에러 없이 **조용히 폴백 아이콘**을 그린다. 눈으로 보기 전엔 모르고,
  // 실기에서 "이미지가 적용이 안 됐다"로 돌아온다(2026-08-17 실제 발생).
  test('이미지 폴더가 전부 pubspec 에 등록돼 있다', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final missing = <String>[];
    for (final d in Directory(
      'assets/images',
    ).listSync(recursive: true).whereType<Directory>()) {
      // `_` 로 시작하는 폴더는 **일부러 번들에서 뺀 것**이다(원본 백업 등).
      // 넣으면 앱 용량만 커진다.
      if (d.path.split(RegExp(r'[\\/]')).any((p) => p.startsWith('_'))) {
        continue;
      }
      final hasImage = d.listSync().whereType<File>().any(
        (f) =>
            f.path.endsWith('.webp') ||
            f.path.endsWith('.png') ||
            f.path.endsWith('.jpg'),
      );
      if (!hasImage) continue;
      // 윈도우 경로 구분자를 pubspec 표기(`/`)에 맞춘다.
      final rel = '${d.path.replaceAll(r'\', '/')}/';
      if (!pubspec.contains('- $rel')) missing.add(rel);
    }
    expect(
      missing,
      isEmpty,
      reason:
          'pubspec.yaml 의 assets 목록에 없는 폴더: $missing — '
          'Flutter 는 하위 폴더를 자동 포함하지 않으므로 한 줄씩 적어야 한다.',
    );
  });

  // 오행 표시는 **한 군데(`elementIcon`)로만** 나가야 한다.
  //
  // 이모지(🔥💧🌿⚙️⛰️)는 기기 폰트마다 모양·색이 달라 작게 쓰면 안 읽힌다.
  // 그림으로 바꿨는데 화면이 여덟 군데라, 처음에 세 군데만 바꾸고 나머지는
  // 그대로 뒀다 — 실기에서 "결투랑 대회에는 예전 게 그대로 나온다"로 돌아왔다
  // (2026-08-17). 새 화면을 만들 때 또 `elementGlyph` 를 부르면 여기서 걸린다.
  test('오행은 elementIcon 으로만 그린다 (이모지 직접 호출 금지)', () {
    final offenders = <String>[];
    for (final f
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      // 정의와 폴백이 있는 곳은 예외 — elementIcon 이 여기 산다.
      if (f.path.replaceAll(r'\', '/').endsWith('lib/ui/labels.dart')) continue;
      if (f.readAsStringSync().contains('elementGlyph(')) {
        offenders.add(f.path.replaceAll(r'\', '/'));
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'elementGlyph 를 직접 부르는 곳: $offenders — '
          'elementIcon(element, size: ...) 을 쓸 것. '
          '애셋이 없으면 elementIcon 이 알아서 이모지로 내려간다.',
    );
  });

  // ARB 플레이스홀더 순서 — **문자열에 나타난 순서 = 파라미터 순서**.
  //
  // `gen-l10n` 은 메타데이터가 없으면 파라미터를 **알파벳 순**으로 만든다.
  // 그래서 "{start} ~ {end}" 가 `(end, start)` 시그니처가 되고, 쓰인 대로 넘긴
  // 호출부는 **조용히 뒤바뀐 값**을 출력한다 — 전부 String 이라 컴파일러도 못 잡는다.
  // 실제로 두 건 발생했다: 참가권 "5/2", 전단지 기간 "8월30일 ~ 8월17일".
  test('ARB 플레이스홀더 순서가 문자열 순서와 일치한다', () {
    final arb =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
            as Map<String, dynamic>;
    final gen = File('lib/l10n/app_localizations.dart').readAsStringSync();
    final bad = <String>[];
    for (final e in arb.entries) {
      if (e.key.startsWith('@') || e.value is! String) continue;
      final order = RegExp(
        r'\{(\w+)\}',
      ).allMatches(e.value as String).map((m) => m.group(1)!).toSet().toList();
      if (order.length < 2) continue;
      final sig = RegExp(
        r'\b'
        '${e.key}'
        r'\((.*?)\);',
        dotAll: true,
      ).firstMatch(gen)?.group(1);
      if (sig == null) continue;
      final params = sig
          .split(',')
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty)
          .map((p) => p.split(' ').last)
          .toList();
      if (!_sameOrder(params, order)) {
        bad.add('${e.key}: 문자열 $order vs 시그니처 $params');
      }
    }
    expect(
      bad,
      isEmpty,
      reason:
          '순서가 어긋난 문구: $bad — '
          'app_en.arb 에 @키의 placeholders 를 문자열 순서대로 적어 고정한다.',
    );
  });

  /// 등급·포텐셜 가중치는 **모르는 키를 조용히 버린다**(`Grade.fromKeyOrNull`).
  /// 오타 하나면 그 등급이 확률표에서 사라지는데, 로딩은 통과하고 화면도
  /// 멀쩡하다 — 종 패시브 stat 키와 똑같은 함정이라 같은 방식으로 막는다.
  group('확률표 키 유효성', () {
    Map<String, dynamic> read(String f) =>
        jsonDecode(File('assets/data/$f').readAsStringSync())
            as Map<String, dynamic>;

    test('dropGradeWeights — 5등급이 빠짐없이, 값이 전부 양수', () {
      final w = read('run_config.json')['dropGradeWeights'] as Map;
      for (final g in Grade.values) {
        expect(w.containsKey(g.key), isTrue, reason: '${g.key} 누락');
        expect((w[g.key] as num) > 0, isTrue, reason: '${g.key} 가 0 이하');
      }
      expect(w.length, Grade.values.length, reason: '모르는 키가 섞였다');
    });

    test('가챠 등급 확률이 야생보다 좋다 — 돈 내고 나빠지면 안 된다', () {
      final wild = (read('run_config.json')['dropGradeWeights'] as Map).map(
        (k, v) => MapEntry(k as String, (v as num).toDouble()),
      );
      final gacha = (read('pets.json')['gachaWeights'] as Map).map(
        (k, v) => MapEntry(k as String, (v as num).toDouble()),
      );
      double share(Map<String, double> m, String k) {
        final total = m.values.fold<double>(0, (a, b) => a + b);
        return total <= 0 ? 0 : (m[k] ?? 0) / total;
      }

      for (final g in [Grade.rare, Grade.epic, Grade.legendary]) {
        expect(
          share(gacha, g.key),
          greaterThan(share(wild, g.key)),
          reason: '${g.key}: 뽑기가 야생보다 나쁘다',
        );
      }
      // 일반은 뽑기에 아예 없어야 한다(일반이 나오는 뽑기는 젤리 모욕).
      expect(gacha.containsKey(Grade.common.key), isFalse);
    });

    test('가챠 포텐셜 표 — 합이 1, 야생에 없는 5성이 들어 있다', () {
      final p = (read('pets.json')['gachaPotentialWeights'] as Map).map(
        (k, v) => MapEntry(int.parse(k as String), (v as num).toDouble()),
      );
      final total = p.values.fold<double>(0, (a, b) => a + b);
      expect(total, closeTo(1.0, 0.001));
      expect(p.keys.every((k) => k >= 1 && k <= 5), isTrue);
      // 야생 공식(1+floor(r*r*4))은 5성이 불가능하다 — 그게 뽑기의 존재 이유다.
      expect((p[5] ?? 0) > 0, isTrue, reason: '5성이 없으면 뽑기가 팔 게 없다');
      // 3성 미만은 넣지 않는다(뽑기는 3성 이상 보장).
      expect(p.keys.every((k) => k >= 3), isTrue);
    });
  });
}

bool _sameOrder(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
