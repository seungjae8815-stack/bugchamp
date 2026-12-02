// 갈림길 교리 · 공명(2026-11-16) — 교리는 서버 소유(업로드로 못 바꾼다) · `/research/doctrine` 액션 ·
// 결투 팀의 선봉/후위(3마리만)·피의 일격(혈통 특성 곤충만).
import 'package:core_battle/core_battle.dart';
import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:core_save/core_save.dart';
import 'package:server/src/actions.dart';
import 'package:server/src/game_config.dart';
import 'package:test/test.dart';

final t0 = DateTime.utc(2026, 11, 16, 12);

void main() {
  late GameConfig cfg;
  late GameActions actions;
  late ResearchConfig rc;

  setUpAll(() async {
    cfg = await GameConfig.load(dir: '../app/assets/data');
    actions = GameActions(config: cfg, now: () => t0);
    rc = cfg.research!;
  });

  IndividualBug adult(String id, {BugTrait trait = BugTrait.none}) =>
      IndividualBug(
        id: id,
        speciesId: 'stag_giant',
        sizeMm: 60,
        potential: 3,
        temperament: Temperament.steadfast,
        sex: Sex.male,
        element: Element.wood,
        stage: LifeStage.adult,
        stageSince: t0.subtract(const Duration(days: 30)),
        trait: trait,
      );

  SaveGame base({
    Map<String, int> levels = const {},
    Map<String, String> doctrines = const {},
  }) => SaveGame.initial(createdAt: t0.subtract(const Duration(days: 40)))
      .copyWith(
        lastSeen: t0.subtract(const Duration(seconds: 60)),
        bugs: [
          adult('a', trait: BugTrait.fierce),
          adult('b'),
          adult('c'),
        ],
        pvpDefenseIds: const ['a', 'b', 'c'],
        researchLevels: levels,
        researchDoctrines: doctrines,
        materials: const {MaterialKind.jelly: 1000},
      );

  List<DuelBug> team(SaveGame s, {int? teamSize}) {
    final ids = teamSize == 1 ? const ['a'] : const ['a', 'b', 'c'];
    final v = actions.validateDuelTeam(
      s,
      ids,
      speciesById: cfg.speciesById,
      petConfig: cfg.pet,
      enhance: cfg.enhance,
      teamSize: teamSize,
    );
    expect(v.error, isNull);
    return v.team;
  }

  test('업로드로 교리를 켜거나 대기를 건너뛸 수 없다(서버 소유)', () {
    final stored = base(levels: const {'bossHunter': 10});
    final json = stored.toJson()
      ..['rsD'] = {'huntFocus': 'bossFocus'}
      ..['feat'] = kSaveFeatureLevel;
    final r = actions.mergeSave(stored, json);
    expect(r.isOk, isTrue, reason: r.error);
    expect(r.save!.researchDoctrines, isEmpty);
  });

  test('업로드 병합이 대기가 끝난 교리를 켠다', () {
    final stored = base(levels: const {'bossHunter': 10}).copyWith(
      researchDoctrinePending: const {'huntFocus': 'swarmFocus'},
      researchDoctrineAt: {'huntFocus': t0.millisecondsSinceEpoch - 1},
    );
    final json = stored.toJson()..['feat'] = kSaveFeatureLevel;
    final r = actions.mergeSave(stored, json);
    expect(r.isOk, isTrue, reason: r.error);
    expect(r.save!.researchDoctrines, {'huntFocus': 'swarmFocus'});
    expect(r.save!.researchDoctrinePending, isEmpty);
  });

  test('교리 액션 — 고르기 · 잠김 · 젤리로 바로 켜기', () {
    expect(
      actions
          .researchDoctrine(base(), pair: 'lineup', doctrine: 'vanguard')
          .error,
      'locked',
    );
    final open = base(levels: const {'recovery': 10});
    final r = actions.researchDoctrine(
      open,
      pair: 'lineup',
      doctrine: 'vanguard',
    );
    expect(r.isOk, isTrue);
    expect(r.save!.researchDoctrines, {'lineup': 'vanguard'});
    final sw = actions.researchDoctrine(
      r.save!,
      pair: 'lineup',
      doctrine: 'rearguard',
    );
    expect(sw.save!.researchDoctrinePending, {'lineup': 'rearguard'});
    final inst = actions.researchDoctrine(
      sw.save!,
      pair: 'lineup',
      doctrine: 'rearguard',
      instant: true,
    );
    expect(inst.isOk, isTrue);
    expect(inst.extra['jelly'], greaterThan(0));
    expect(inst.save!.researchDoctrines, {'lineup': 'rearguard'});
  });

  test('선봉은 첫 곤충 공격 · 후위는 마지막 곤충 체력 — 3마리 결투만', () {
    const lv = {'recovery': 10};
    final plain = team(base(levels: lv));
    final van = team(base(levels: lv, doctrines: const {'lineup': 'vanguard'}));
    final rear = team(
      base(levels: lv, doctrines: const {'lineup': 'rearguard'}),
    );
    final lead = rc
        .doctrinePair('lineup')!
        .a
        .effects[ResearchEffect.duelLeadAtk]!;
    final anchor = rc
        .doctrinePair('lineup')!
        .b
        .effects[ResearchEffect.duelAnchorHp]!;
    expect(van[0].atk, closeTo(plain[0].atk * (1 + lead), 1e-6));
    expect(van[1].atk, closeTo(plain[1].atk, 1e-6));
    expect(van[2].maxHp, closeTo(plain[2].maxHp, 1e-6));
    expect(rear[2].maxHp, closeTo(plain[2].maxHp * (1 + anchor), 1e-6));
    expect(rear[0].atk, closeTo(plain[0].atk, 1e-6));
    // 대회(1마리)에는 없다.
    final one = team(
      base(levels: lv, doctrines: const {'lineup': 'vanguard'}),
      teamSize: 1,
    );
    expect(
      one[0].atk,
      closeTo(team(base(levels: lv), teamSize: 1)[0].atk, 1e-6),
    );
  });

  test('피의 일격 공명 — 혈통 특성 곤충만 치명이 오른다', () {
    final r = rc.resonances.firstWhere((x) => x.id == 'bloodStrike');
    final both = {for (final id in r.needs) id: rc.resonanceLevel};
    final crit = r.effects[ResearchEffect.traitDuelCrit]!;
    // 두 연구 중 하나만 문턱이면 공명이 없다 — 연구 자체 몫은 같게 두고 공명 몫만 비교한다.
    final half = {...both, r.needs.first: rc.resonanceLevel - 1};
    final on = team(base(levels: both));
    final off = team(base(levels: half));
    final fxOn = researchEffects(rc, both).of(ResearchEffect.duelCrit);
    final fxOff = researchEffects(rc, half).of(ResearchEffect.duelCrit);
    // 'a' 는 혈통 특성(맹렬) — 공명 몫 + 연구 차이 · 'b' 는 연구 차이만.
    expect(on[0].crit - off[0].crit, closeTo(fxOn - fxOff + crit, 1e-9));
    expect(on[1].crit - off[1].crit, closeTo(fxOn - fxOff, 1e-9));
  });

  test('시간 학파 — 줄어든 표본 값으로 시작한 연구는 표본이 잘리지 않는다', () {
    final jaw = rc.byId('jaw')!;
    final lv = jaw.fossilFrom;
    final full = rc.costAt(jaw, lv).samples;
    final levels = {'barter': 10, 'jaw': lv - 1};
    const doc = {'labPath': 'timeSchool'};
    final reduced = rc.samplesAt(
      jaw,
      lv,
      researchEffects(rc, levels, doctrines: doc),
    );
    expect(reduced, lessThan(full));
    final stored = base(levels: levels, doctrines: doc).copyWith(
      lastSeen: t0.subtract(const Duration(seconds: 10)),
      researchSamples: 1000,
      // 운 좋은 드롭 여유를 다 쓴 상태 — 표본 차이를 여유가 덮지 못하게.
      researchDropSlackAt: t0,
    );
    final json =
        stored
            .copyWith(
              researchSamples: 1000 - reduced,
              researchSlots: [
                ResearchSlot(
                  id: 'jaw',
                  level: lv,
                  endsAt: t0.add(rc.timeAt(jaw, lv)),
                ),
              ],
            )
            .toJson()
          ..['feat'] = kSaveFeatureLevel;
    final r = actions.mergeSave(stored, json);
    expect(r.isOk, isTrue, reason: r.error);
    expect(r.save!.researchSlots.single.id, 'jaw');
    expect(r.save!.researchSamples, 1000 - reduced);
  });

  test('연구 시간은 켜진 교리로만 봐준다 — 절약 학파 계정이 시간 학파 시간으로 당긴 칸은 되돌린다', () {
    final jaw = rc.byId('jaw')!;
    final lv = jaw.fossilFrom;
    final levels = {'barter': 10, 'jaw': lv - 1};
    ({int gold, int materialsEach}) hunt(double m) =>
        (gold: (m * 10).round(), materialsEach: m.round());
    final week = abyssWeekId(t0, cfg.battle);
    Duration timeWith(String d) => researchPrice(
      base(levels: levels, doctrines: {'labPath': d}),
      rc,
      'jaw',
      huntAtTop: hunt,
      weekId: week,
    ).time;
    final short = timeWith('timeSchool');
    expect(short, lessThan(timeWith('thriftSchool')));
    bool accepted(String doctrine) {
      final stored = base(levels: levels, doctrines: {'labPath': doctrine})
          .copyWith(
            lastSeen: t0.subtract(const Duration(seconds: 10)),
            researchSamples: 1000,
          );
      final json =
          stored
              .copyWith(
                researchSlots: [
                  ResearchSlot(id: 'jaw', level: lv, endsAt: t0.add(short)),
                ],
              )
              .toJson()
            ..['feat'] = kSaveFeatureLevel;
      final r = actions.mergeSave(stored, json);
      expect(r.isOk, isTrue, reason: r.error);
      return r.save!.researchSlots.any((x) => x.id == 'jaw');
    }

    expect(accepted('timeSchool'), isTrue);
    expect(accepted('thriftSchool'), isFalse);
  });

  test('교리·심연 즉시 완료 서버 행동은 저장 횟수를 올린다 — 옛 업로드가 덮지 못한다', () {
    final open = base(levels: const {'recovery': 10}).copyWith(saveRev: 3);
    final r = actions.researchDoctrine(
      open,
      pair: 'lineup',
      doctrine: 'vanguard',
    );
    expect(r.save!.saveRev, 3 + GameActions.serverRevJump);
    // 행동 전 세이브(옛 rev)를 다시 올리면 `/save` 가 낡은 업로드로 막는다.
    expect(GameActions.staleUploadRev(r.save!, open.toJson()), 3);

    final d = rc.abyssLab.defs.first;
    final lab = startAbyssLab(
      base().copyWith(
        abyssUnlocked: true,
        abyssSpores: rc.costAt(d, 1).samples,
        materials: const {MaterialKind.jelly: 5000},
      ),
      rc,
      d.id,
      t0,
    ).save!;
    final fin = actions.abyssLabFinish(lab);
    expect(fin.isOk, isTrue, reason: fin.error);
    expect(fin.save!.abyssLabLevels[d.id], 1);
    expect(fin.save!.saveRev, lab.saveRev + GameActions.serverRevJump);
    expect(fin.extra['jelly'], greaterThan(0));
  });
}
