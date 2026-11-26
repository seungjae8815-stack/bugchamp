import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 갈림길 교리 · 공명 · 키스톤(2026-11-16 사장님 확정) — 실데이터(research.json)로 규칙을 본다.
void main() {
  final cfg = ResearchConfig.fromJson(
    jsonDecode(File('../app/assets/data/research.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final t0 = DateTime.utc(2026, 11, 16, 12);
  final pair = cfg.doctrinePair('huntFocus')!;
  SaveGame base({int lv = 10, int jelly = 0}) =>
      SaveGame.initial(createdAt: t0).copyWith(
        researchLevels: {pair.requires.id: lv},
        materials: {MaterialKind.jelly: jelly},
      );

  test('데이터 — 교리 10짝 · 공명 5 · 키스톤 5, 그림 경로가 있다', () {
    expect(cfg.doctrines, hasLength(10));
    expect(cfg.resonances, hasLength(5));
    expect(cfg.keystones, hasLength(5));
    for (final b in ResearchBranch.values) {
      expect(cfg.doctrines.where((p) => p.branch == b), hasLength(2));
      expect(cfg.keystoneOf(b), isNotNull, reason: b.key);
    }
    for (final p in cfg.doctrines) {
      expect(cfg.byId(p.requires.id), isNotNull, reason: p.id);
      for (final d in [p.a, p.b]) {
        expect(d.effects, isNotEmpty, reason: d.id);
        expect(File('../app/${d.image}').existsSync(), isTrue, reason: d.image);
      }
    }
    for (final r in cfg.resonances) {
      expect(r.needs, hasLength(2));
      final branches = {for (final id in r.needs) cfg.byId(id)!.branch};
      expect(branches, hasLength(2), reason: '${r.id} 는 다른 가지 둘을 잇는다');
      expect(File('../app/${r.image}').existsSync(), isTrue, reason: r.image);
    }
    for (final k in cfg.keystones) {
      expect(File('../app/${k.image}').existsSync(), isTrue, reason: k.image);
    }
  });

  test('잠긴 짝은 못 고른다 · 처음 고르면 바로 켜진다', () {
    expect(
      chooseDoctrine(base(lv: 9), cfg, 'huntFocus', 'bossFocus', t0).error,
      'locked',
    );
    final r = chooseDoctrine(base(), cfg, 'huntFocus', 'bossFocus', t0);
    expect(r.isOk, isTrue);
    expect(r.save!.researchDoctrines, {'huntFocus': 'bossFocus'});
    // 요구 연구(대물 사냥 Lv10) 몫을 빼고 본다.
    final fx = researchFxOf(r.save!, cfg);
    final plain = researchFxOf(base(), cfg);
    expect(
      fx.of(ResearchEffect.bossDmg) - plain.of(ResearchEffect.bossDmg),
      closeTo(0.15, 1e-9),
    );
    expect(
      fx.of(ResearchEffect.killHeal) - plain.of(ResearchEffect.killHeal),
      closeTo(-0.10, 1e-9),
    );
  });

  test('바꾸면 지금 교리가 꺼지고 대기 뒤에 켜진다 · 젤리로 바로 켤 수 있다', () {
    final first = chooseDoctrine(
      base(jelly: 500),
      cfg,
      'huntFocus',
      'bossFocus',
      t0,
    ).save!;
    final sw = chooseDoctrine(first, cfg, 'huntFocus', 'swarmFocus', t0);
    expect(sw.isOk, isTrue);
    final s = sw.save!;
    expect(s.researchDoctrines, isEmpty);
    expect(s.researchDoctrinePending, {'huntFocus': 'swarmFocus'});
    expect(
      researchFxOf(s, cfg).of(ResearchEffect.bossDmg),
      researchFxOf(base(), cfg).of(ResearchEffect.bossDmg),
    );
    // 대기 중엔 그대로 · 끝나면 켜진다(멱등).
    final mid = settleDoctrines(s, t0.add(const Duration(hours: 1)));
    expect(identical(mid, s), isTrue);
    final done = settleDoctrines(
      s,
      t0.add(Duration(seconds: cfg.doctrineRespecSeconds)),
    );
    expect(done.researchDoctrines, {'huntFocus': 'swarmFocus'});
    expect(done.researchDoctrinePending, isEmpty);
    expect(done.researchDoctrineAt, isEmpty);
    // 같은 걸 다시 고르면 거절.
    expect(
      chooseDoctrine(s, cfg, 'huntFocus', 'swarmFocus', t0).error,
      'already',
    );
    // 젤리로 바로 켜기 — 값표는 연구 즉시 완료와 같다.
    final cost = cfg.instantJelly(Duration(seconds: cfg.doctrineRespecSeconds));
    expect(cost, greaterThan(0));
    final inst = chooseDoctrine(
      s,
      cfg,
      'huntFocus',
      'swarmFocus',
      t0,
      instant: true,
    );
    expect(inst.isOk, isTrue);
    expect(inst.extra['jelly'], cost);
    expect(inst.save!.materialCount(MaterialKind.jelly), 500 - cost);
    expect(inst.save!.researchDoctrines, {'huntFocus': 'swarmFocus'});
    // 젤리가 모자라면 거절.
    final poor = s.copyWith(materials: const {MaterialKind.jelly: 0});
    expect(
      chooseDoctrine(
        poor,
        cfg,
        'huntFocus',
        'swarmFocus',
        t0,
        instant: true,
      ).error,
      'not_enough_jelly',
    );
  });

  test('세이브 왕복 — 교리·대기·프리셋·키스톤 켜기', () {
    final s = SaveGame.initial(createdAt: t0).copyWith(
      researchDoctrines: const {'huntFocus': 'bossFocus'},
      researchDoctrinePending: const {'lineup': 'rearguard'},
      researchDoctrineAt: const {'lineup': 123},
      duelPresets: const [
        ['a', 'b', 'c'],
        [],
        ['d'],
      ],
      autoUpgradeOn: true,
      autoDailyOn: true,
    );
    final back = SaveGame.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(back.researchDoctrines, s.researchDoctrines);
    expect(back.researchDoctrinePending, s.researchDoctrinePending);
    expect(back.researchDoctrineAt, s.researchDoctrineAt);
    expect(back.duelPresets, s.duelPresets);
    expect(back.autoUpgradeOn, isTrue);
    expect(back.autoStarOn, isFalse);
    expect(back.autoDailyOn, isTrue);
    // 기본값이면 키를 쓰지 않는다(세이브 크기).
    final empty = SaveGame.initial(createdAt: t0).toJson();
    for (final k in ['rsD', 'rsDP', 'rsDT', 'dPs', 'kAU', 'kAS', 'kAD']) {
      expect(empty.containsKey(k), isFalse, reason: k);
    }
  });

  test('공명은 두 연구가 모두 문턱이면 켜진다 · 키스톤은 가지 전부 문턱', () {
    final r = cfg.resonances.first;
    final half = {r.needs.first: cfg.resonanceLevel};
    expect(cfg.resonanceOn(r, half), isFalse);
    final both = {for (final id in r.needs) id: cfg.resonanceLevel};
    expect(cfg.resonanceOn(r, both), isTrue);
    for (final e in r.effects.entries) {
      expect(
        researchEffects(cfg, both).of(e.key),
        greaterThanOrEqualTo(e.value - 1e-9),
      );
    }
    final k = cfg.keystoneOf(ResearchBranch.hunt)!;
    final all = {
      for (final d in cfg.defs)
        if (d.branch == ResearchBranch.hunt) d.id: cfg.keystoneLevel,
    };
    expect(cfg.keystoneOn(k.id, all), isTrue);
    expect(cfg.keystoneOn(k.id, {...all, all.keys.first: 0}), isFalse);
  });

  test('절약 학파 · 화석 절약은 연구 비용을 줄인다(표본은 그대로)', () {
    final d = cfg.byId('jaw')!;
    final lv = d.fossilFrom;
    final s = SaveGame.initial(
      createdAt: t0,
    ).copyWith(researchLevels: {'jaw': lv - 1, 'barter': 10, 'forgeLore': 10});
    ({int gold, int materialsEach}) hunt(double m) =>
        (gold: (m * 1000).round(), materialsEach: (m * 10).round());
    final p0 = researchPrice(s, cfg, 'jaw', huntAtTop: hunt);
    final s1 = s.copyWith(
      researchDoctrines: const {
        'labPath': 'thriftSchool',
        'forgePath': 'fossilThrift',
      },
    );
    final p1 = researchPrice(s1, cfg, 'jaw', huntAtTop: hunt);
    expect(p1.samples, p0.samples);
    expect(p1.gold, lessThan(p0.gold));
    expect(p1.materialsEach, lessThan(p0.materialsEach));
    expect(p1.fossil, lessThan(p0.fossil));
    // 시간 학파(2026-11-16 강화) — 표본·시간을 줄이고 골드는 그대로.
    final s2 = s.copyWith(researchDoctrines: const {'labPath': 'timeSchool'});
    final p2 = researchPrice(s2, cfg, 'jaw', huntAtTop: hunt);
    expect(p0.samples, greaterThan(1));
    expect(p2.samples, lessThan(p0.samples));
    expect(p2.time, lessThan(p0.time));
    expect(p2.gold, p0.gold);
  });
}
