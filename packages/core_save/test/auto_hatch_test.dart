import 'dart:convert';
import 'dart:io';

import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:test/test.dart';

/// 자동 부화(2026-12-26, `docs/_proposal_egg_flow.md` 2단계).
///
/// ⚠️ 이 테스트가 지키는 것: 꺼 둔 동안의 연쇄가 **앞 알이 끝난 시각**부터 이어지고,
/// 앞 알이 없던 빈 칸은 과거로 거슬러 넣지 않는다(칸을 늘린 순간 알이 한꺼번에 부화하면 안 된다).
void main() {
  Map<String, dynamic> read(String f) =>
      jsonDecode(File('../app/assets/data/$f').readAsStringSync())
          as Map<String, dynamic>;
  final pets = PetConfig.fromJson(read('pets.json'));
  final species = (read('species.json')['species'] as List)
      .cast<Map<String, dynamic>>()
      .map(Species.fromJson)
      .toList();
  final byId = {for (final s in species) s.id: s};
  final sp = species.first;
  final t0 = DateTime.utc(2026, 12, 26, 3);

  IndividualBug egg(String id, {bool gacha = false}) => IndividualBug(
    id: id,
    speciesId: sp.id,
    sizeMm: sp.sizeMinMm,
    potential: 1,
    temperament: Temperament.cunning,
    sex: Sex.male,
    element: Element.fire,
    stage: LifeStage.egg,
    stageSince: t0.subtract(const Duration(days: 3)),
    fromGacha: gacha,
  );
  // 신규 단축(처음 5번 최대 5분)을 다 쓴 계정.
  SaveGame base(List<IndividualBug> bugs) => SaveGame.initial(
    createdAt: t0,
  ).copyWith(bugs: bugs, beginnerHatches: pets.beginnerHatchCount);
  SaveGame run(SaveGame s, DateTime now, Map<String, int> sec) => autoHatch(
    s,
    now: now,
    pet: pets,
    speciesById: byId,
    secondsOf: (e) => sec[e.id] ?? 600,
  );

  test('할 일이 없으면 같은 인스턴스 — 알이 없거나, 칸이 차 있고 아직 안 끝났거나', () {
    final none = base(const []);
    expect(identical(run(none, t0, const {}), none), isTrue);
    final busy = base([
      egg('a'),
      egg('b'),
    ]).copyWith(incubating: {'a': t0.add(const Duration(minutes: 5))});
    expect(identical(run(busy, t0, const {}), busy), isTrue);
  });

  test('자동 부화를 끄면 아무것도 하지 않는다 — 끝난 알도 손으로 꺼낸다', () {
    final s = base([egg('a'), egg('b')]).copyWith(
      hatchManual: true,
      incubating: {'a': t0.subtract(const Duration(minutes: 1))},
    );
    expect(identical(run(s, t0, const {}), s), isTrue);
  });

  test('순서: 먼저 부화로 고른 알 → 빠른 순(뽑기 알도) · 귀한 순은 뽑기 알 먼저', () {
    final s = base([
      egg('slow'),
      egg('fast'),
      egg('gacha', gacha: true),
      egg('pin'),
    ]).copyWith(hatchFirst: {'pin'});
    const sec = {'slow': 9000, 'fast': 300, 'gacha': 10000, 'pin': 9000};
    List<String> order(SaveGame x) => [
      for (final b in hatchQueue(
        x,
        pet: pets,
        speciesById: byId,
        secondsOf: (e) => sec[e.id]!,
      ))
        b.id,
    ];
    expect(order(s), ['pin', 'fast', 'slow', 'gacha']);
    expect(order(s.copyWith(hatchRare: true)).take(2), ['pin', 'gacha']);
    // 빈 칸(1칸)에는 맨 앞 알이 **지금부터** 들어간다 — 3일 전에 주운 알이어도 과거로 거슬러 넣지 않는다.
    final out = run(s, t0, sec);
    expect(out.incubating, {'pin': t0.add(const Duration(seconds: 9000))});
    expect(out.hatchNew, isEmpty);
  });

  test('꺼 둔 동안의 연쇄: 앞 알이 끝난 시각에 다음 알이 들어가고 유충이 된 시각도 그때다', () {
    final s = base([
      egg('a'),
      egg('b'),
      egg('c'),
    ]).copyWith(incubating: {'a': t0.add(const Duration(minutes: 5))});
    const sec = {'a': 300, 'b': 600, 'c': 3600};
    // 25분 뒤 복귀: a(5분) → b(5~15분) → c(15~75분, 아직 부화 중).
    final out = run(s, t0.add(const Duration(minutes: 25)), sec);
    LifeStage st(String id) => out.bugs.firstWhere((b) => b.id == id).stage;
    DateTime? since(String id) =>
        out.bugs.firstWhere((b) => b.id == id).stageSince;
    expect(
      [st('a'), st('b'), st('c')],
      [LifeStage.larva, LifeStage.larva, LifeStage.egg],
    );
    expect(since('a'), t0.add(const Duration(minutes: 5)));
    expect(since('b'), t0.add(const Duration(minutes: 15)));
    expect(out.incubating, {'c': t0.add(const Duration(minutes: 75))});
    expect(out.hatchNew, ['a', 'b']);
    // 한 번 더 불러도 같다(멱등).
    final again = run(out, t0.add(const Duration(minutes: 25)), sec);
    expect(identical(again, out), isTrue);
  });

  test('묵혀 둔 끝난 알 — 마지막 접속 뒤 시간만큼만 이어 부화한다', () {
    final s = base([
      for (var i = 0; i < 45; i++) egg('e$i'),
    ]).copyWith(incubating: {'e0': t0.subtract(const Duration(days: 3))});
    int hatched(SaveGame x) =>
        x.bugs.where((b) => b.stage == LifeStage.larva).length;
    // 다시 켠 순간: 끝나 있던 알 하나만. 1시간 꺼 둔 뒤: 그 하나 + 10분짜리 6개.
    expect(hatched(run(floorHatchEnds(s, t0), t0, const {})), 1);
    final back = t0.add(const Duration(hours: 1));
    expect(hatched(run(floorHatchEnds(s, t0), back, const {})), 7);
    // 아직 안 끝난 알은 건드리지 않는다.
    final busy = base([
      egg('a'),
    ]).copyWith(incubating: {'a': t0.add(const Duration(minutes: 5))});
    expect(identical(floorHatchEnds(busy, t0), busy), isTrue);
  });

  test('칸을 늘려도 알이 한꺼번에 부화하지 않는다 — 새 칸은 지금부터', () {
    final s = base([
      for (var i = 0; i < 10; i++) egg('e$i'),
    ]).copyWith(incubatorCapacity: 5);
    final out = run(s, t0, const {});
    expect(out.incubating.length, 5);
    expect(out.incubating.values.every((t) => t.isAfter(t0)), isTrue);
    expect(out.bugs.every((b) => b.stage == LifeStage.egg), isTrue);
  });

  test('신규 단축: 처음 몇 번은 짧게 · 횟수가 오른다 · 부화한 알은 먼저 부화 목록에서 빠진다', () {
    final s = SaveGame.initial(
      createdAt: t0,
    ).copyWith(bugs: [egg('a'), egg('b')], hatchFirst: {'a', 'gone'});
    final first = run(s, t0, const {'a': 9000, 'b': 9000});
    expect(first.beginnerHatches, 1);
    expect(
      first.incubating['a'],
      t0.add(Duration(seconds: pets.beginnerHatchMaxSec)),
    );
    expect(first.hatchFirst, {'a'}); // 없는 알은 치운다
    final later = run(first, t0.add(const Duration(hours: 1)), const {
      'a': 9000,
      'b': 9000,
    });
    expect(later.hatchFirst, isEmpty);
    expect(later.hatchNew, ['a', 'b']);
  });

  group('한 번에 정리', () {
    final cfg = pets.bugRarity;
    IndividualBug grown(
      String id,
      Grade r, {
      String? kind,
      bool gacha = false,
      BugVariant variant = BugVariant.none,
    }) => egg(id, gacha: gacha).copyWith(
      speciesId: kind ?? sp.id,
      stage: LifeStage.larva,
      rarity: r,
      variant: variant,
    );
    GradeOp tidy(SaveGame s) => hatchTidy(s, pets, byId);
    int worthOf(SaveGame s, String id) =>
        bugRarityWorth(s.bugs.firstWhere((b) => b.id == id), cfg);

    test('같은 종 가장 귀한 곤충에게 먹인다 — 원래 있던 곤충·알·새 종의 첫 곤충은 그대로', () {
      final other = species[1].id;
      final s = base([
        grown('old', Grade.uncommon),
        grown('oldCommon', Grade.common), // 새로 부화한 것이 아니다 — 건드리지 않는다
        grown('n1', Grade.common),
        grown('n2', Grade.common),
        grown('solo', Grade.common, kind: other), // 새 종의 첫 곤충
        egg('e'),
      ]).copyWith(hatchNew: ['n1', 'n2', 'solo']);
      final r = tidy(s);
      expect(r.isOk, isTrue);
      expect(r.extra['fed'], 2);
      final out = r.save!;
      expect(
        {for (final b in out.bugs) b.id},
        {'old', 'oldCommon', 'solo', 'e'},
      );
      expect(
        worthOf(out, 'old'),
        worthOf(s, 'old') + 2 * cfg.feedOfRarity(Grade.common),
      );
      expect(out.hatchNew, ['solo']); // 남은 것만 "새로 부화"에 남는다
      // 더 정리할 것이 없으면 실패(none).
      expect(tidy(out).error, 'none');
    });

    test('지금 가진 곤충보다 귀하게 부화하면 그 곤충이 남아 먹는 쪽이 된다', () {
      final s = base([
        grown('old', Grade.common),
        grown('rare', Grade.rare),
        grown('n', Grade.common),
      ]).copyWith(hatchNew: ['rare', 'n']);
      final out = tidy(s).save!;
      expect({for (final b in out.bugs) b.id}, {'old', 'rare'});
      expect(worthOf(out, 'rare'), greaterThan(worthOf(s, 'rare')));
    });

    test('뽑기 출신·이색은 재료가 아니다 — 남는다', () {
      final s = base([
        grown('old', Grade.legendary),
        grown('g', Grade.uncommon, gacha: true),
        grown('v', Grade.common, variant: BugVariant.albino),
      ]).copyWith(hatchNew: ['g', 'v']);
      expect(tidy(s).error, 'none');
    });

    test('전체 정리(from) — 전부터 있던 곤충도 먹인다 · 잠금·방어팀·프리셋·짝짓기 자식은 남는다', () {
      final s =
          base([
            grown('best', Grade.rare),
            for (final id in ['o1', 'o2', 'lock', 'def', 'pre'])
              grown(id, Grade.common),
            grown('child', Grade.common).copyWith(bred: true),
            grown('trait', Grade.common).copyWith(trait: BugTrait.noble),
            egg('e'),
          ]).copyWith(
            lockedBugIds: {'lock'},
            pvpDefenseIds: ['def'],
            duelPresets: [
              ['pre'],
            ],
          );
      expect(tidy(s).error, 'none'); // 자동 정리는 여전히 새 곤충만
      final r = hatchTidy(s, pets, byId, from: {for (final b in s.bugs) b.id});
      expect(r.extra['gone'], ['o1', 'o2']);
      expect(
        worthOf(r.save!, 'best'),
        worthOf(s, 'best') + 2 * cfg.feedOfRarity(Grade.common),
      );
    });

    test('전설이 꽉 찬 곤충에게는 먹이지 않고 그 종 통으로 추출한다(양분을 버리지 않는다)', () {
      final s = base([
        grown('old', Grade.legendary),
        grown('n', Grade.common),
      ]).copyWith(hatchNew: ['n']);
      final out = tidy(s).save!;
      expect({for (final b in out.bugs) b.id}, {'old'});
      expect(out.nutrients[sp.id], cfg.feedOfRarity(Grade.common));
    });
  });

  test('세이브 왕복 — 새 필드 hF·hR·hN', () {
    final s = base([
      egg('a'),
    ]).copyWith(hatchFirst: {'a'}, hatchRare: true, hatchNew: ['a']);
    final back = SaveGame.fromJson(
      jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
    );
    expect(back.hatchFirst, {'a'});
    expect(back.hatchRare, isTrue);
    expect(back.hatchNew, ['a']);
    expect(base(const []).toJson().keys, isNot(contains('hF')));
  });
}
