import 'dart:convert';
import 'dart:io';

import 'package:app/data/game_data.dart';
import 'package:app/domain/providers.dart' show kResearchTabIndex;
import 'package:app/domain/providers.dart' show kFairyTabIndex;
import 'package:app/domain/red_dots.dart';
import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart' show dailyDateKey;
import 'package:core_save/core_save.dart';
import 'package:flutter_test/flutter_test.dart';

/// 빨간 점 판정(2026-10-19) — 놓치면 손해인 것만, 그리고 해소되면 꺼지는지.
Map<String, dynamic> _json(String f) =>
    jsonDecode(File('assets/data/$f').readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> _name(String s) => {'ko': s, 'en': s, 'ja': s};

GameData _data() => GameData.fromDecoded(
  species: {
    'species': [
      {
        'id': 'stag',
        'name': _name('stag'),
        'grade': 'common',
        'specialty': 'grip',
        'baseStats': {'hp': 100, 'atk': 40, 'def': 30, 'spd': 20},
        'sizeMinMm': 20,
        'sizeMaxMm': 60,
      },
    ],
  },
  traps: {
    'traps': [
      {'id': 'sap_trap', 'name': _name('S')},
    ],
  },
  fields: {
    'fields': [
      {'id': 'oak_forest', 'name': _name('O'), 'unlockOrder': 0},
    ],
  },
  spawns: {
    'schemaVersion': 1,
    'defaultPotentialWeights': [
      {'potential': 1, 'weight': 1},
    ],
    'spawns': <dynamic>[],
  },
  petConfig: _json('pets.json'),
  battleConfig: _json('battle.json'),
  skillConfig: _json('skills.json'),
);

// 수요일 낮(KST) — 결투 정산 기간(일 09시~월 09시)이 아니다.
final _now = DateTime.utc(2026, 10, 21, 3);

IndividualBug _bug(
  String id, {
  Sex sex = Sex.male,
  LifeStage stage = LifeStage.adult,
  DateTime? breakthroughEndsAt,
}) => IndividualBug(
  id: id,
  speciesId: 'stag',
  sizeMm: 40,
  potential: 1,
  temperament: Temperament.steadfast,
  sex: sex,
  stage: stage,
  stageSince: _now.subtract(const Duration(days: 30)),
  breakthroughEndsAt: breakthroughEndsAt,
);

RedDots _dots(GameData d, SaveGame s) =>
    computeRedDots(save: s, data: d, nowUtc: _now, localNow: _now);

void main() {
  final data = _data();
  final base = SaveGame.initial(createdAt: DateTime.utc(2026, 1, 1));

  test('부화기 — 자동 부화라 기다리는 알로는 안 켜지고, 아직 안 본 부화 곤충이 있으면 켜진다', () {
    final egg = _bug('e1', stage: LifeStage.egg);
    expect(_dots(data, base.copyWith(bugs: [egg])).incubator, isFalse);
    expect(
      _dots(
        data,
        base.copyWith(bugs: [_bug('a1')], hatchNew: ['a1']),
      ).incubator,
      isTrue,
    );
  });

  test('짝짓기 — 같은 종 성충 암수가 있으면 켜지고, 한쪽뿐이면 꺼진다', () {
    final pair = [_bug('m'), _bug('f', sex: Sex.female)];
    expect(_dots(data, base.copyWith(bugs: pair)).breeding, isTrue);
    expect(_dots(data, base.copyWith(bugs: [_bug('m')])).breeding, isFalse);
  });

  test('하단 탭 점은 받을 것만 — 짝지을 수 있음·가득 찬 티켓은 화면 안의 점으로만', () {
    final d = _dots(
      data,
      base.copyWith(
        bugs: [
          _bug('m'),
          _bug('f', sex: Sex.female),
        ],
        claimedLeagues: {'bronze'}, // 브론즈 보상은 받을 것이라 점이 맞다
        pvpTickets: data.battleConfig!.ticketMax,
        ticketsAt: _now,
      ),
    );
    expect(d.breeding && d.ticketFull, isTrue);
    expect(d.storageTab, isFalse);
    expect(d.battleTab, isFalse);
  });

  test('펫·장비 안내 점 — 사냥터 2 부터, 하나라도 끼면 꺼진다', () {
    final z1 = base.copyWith(bugs: [_bug('a')]);
    expect(_dots(data, z1).petHint || _dots(data, z1).gearHint, isFalse);
    final z2 = z1.copyWith(bestStage: 101);
    expect(_dots(data, z2).storageTab, isTrue);
    expect(_dots(data, z2).equipTab, isTrue);
    expect(_dots(data, z2.copyWith(equippedBugIds: ['a'])).petHint, isFalse);
  });

  test('요정 — 다 깬 둥지 · 돌아온 심부름 · 동행 없음에만 켜진다', () {
    const f = Fairy(id: 'f', kind: 'ignis', grade: FairyGrade.rare, sub: 'hp');
    RedDots at(FairyState s) => _dots(data, base.copyWith(fairy: s));
    FairyState nest(DateTime t) => FairyState(
      nest: FairyNest(
        eggId: 'e',
        grade: FairyGrade.rare,
        kind: 'ignis',
        sub: 'hp',
        baseRoll: 0,
        subRoll: 0,
        endsAt: t,
      ),
    );
    final later = _now.add(const Duration(hours: 1));
    expect(at(nest(_now)).fairyNest, isTrue);
    expect(at(nest(later)).fairyTab, isFalse);
    expect(at(const FairyState(fairies: [f])).fairyHint, isTrue);
    const with1 = FairyState(fairies: [f], companionId: 'f');
    expect(at(with1).fairyTab, isFalse);
    final out = with1.copyWith(
      errand: FairyErrand(id: 'dust', fairyIds: const [], endsAt: _now),
    );
    expect(at(out).tabDots, contains(kFairyTabIndex));
  });

  test('돌파가 끝난 곤충만 칸에 점 · 채집함 탭도 켜진다', () {
    final s = base.copyWith(
      bugs: [
        _bug('done', breakthroughEndsAt: _now),
        _bug('busy', breakthroughEndsAt: _now.add(const Duration(hours: 1))),
      ],
    );
    final d = _dots(data, s);
    expect(d.breakthroughBugs, {'done'});
    expect(d.storageTab, isTrue);
  });

  test('결투 티켓 — 가득이면 "가득" 점, 모자라면 무료 충전 점, 무료를 다 쓰면 없음', () {
    final cfg = data.battleConfig!;
    // 성충이 없으면 결투를 못 한다 — 점도 없다(2026-12-28).
    final none = _dots(data, base.copyWith(pvpTickets: 0, ticketsAt: _now));
    expect(none.ticketFree, isFalse);
    final duelist = base.copyWith(bugs: [_bug('a')]);
    final full = _dots(
      data,
      duelist.copyWith(pvpTickets: cfg.ticketMax, ticketsAt: _now),
    );
    expect(full.ticketFull, isTrue);
    expect(full.ticketFree, isFalse);

    final low = duelist.copyWith(pvpTickets: 0, ticketsAt: _now);
    expect(_dots(data, low).ticketFree, isTrue);

    final used = low.copyWith(
      adUseDate: dailyDateKey(_now),
      adUseCounts: {kAdFeaturePvpTicket: cfg.ticketAdDailyLimit},
    );
    expect(_dots(data, used).ticketFree, isFalse);
    expect(_dots(data, used).ticketFull, isFalse);
  });

  test('스킬 무료 뽑기 — 오늘 안 썼으면 켜지고 다 쓰면 꺼진다 · 소탕은 잡은 보스가 없으면 없다', () {
    final cfg = data.skillConfig!;
    final d = _dots(data, base);
    expect(d.skillDraw, isTrue);
    expect(d.skillSweep, isFalse, reason: '보스를 한 마리도 안 잡았으면 소탕할 수 없다');
    final used = base.copyWith(
      skillDayKey: dailyDateKey(_now),
      skillFreeDrawsUsed: cfg.gachaFreePerDay,
    );
    expect(_dots(data, used).skillDraw, isFalse);
  });

  test('끝난 타이머 — 스킬 수련 · 공방 등급업', () {
    expect(_dots(data, base).skillTraining, isFalse);
    expect(
      _dots(data, base.copyWith(skillTrainingEndsAt: _now)).skillTraining,
      isTrue,
    );
    expect(_dots(data, base.copyWith(forgeUpAt: _now)).equipTab, isTrue);
    expect(
      _dots(
        data,
        base.copyWith(forgeUpAt: _now.add(const Duration(minutes: 5))),
      ).forge,
      isFalse,
    );
  });

  group('연구소 — 빈 칸 + 시작 가능 · 끝난 연구', () {
    // 사냥 분치 가격을 재려면 사냥 설정이 있어야 한다.
    final rd = GameData.fromDecoded(
      species: _json('species.json'),
      traps: _json('traps.json'),
      fields: _json('fields.json'),
      spawns: _json('spawns.json'),
      runConfig: _json('run_config.json'),
      petConfig: _json('pets.json'),
      itemConfig: _json('items.json'),
      forgeConfig: _json('forge.json'),
      battleConfig: _json('battle.json'),
      researchConfig: _json('research.json'),
    );
    final rich = base.copyWith(
      gold: 1000000000000,
      researchSamples: 100000,
      materials: {
        MaterialKind.chitin: 1000000000,
        MaterialKind.mineral: 1000000000,
        MaterialKind.sap: 1000000000,
        MaterialKind.fossil: 1000000,
      },
    );

    test('빈 칸이 있고 시작할 수 있는 연구가 있으면 점', () {
      final d = _dots(rd, rich);
      expect(d.researchIdle, isTrue);
      expect(d.tabDots, isNot(contains(kResearchTabIndex)));
    });

    test('재화가 없으면 빈 칸이어도 점 없음', () {
      expect(_dots(rd, base).researchIdle, isFalse);
      expect(_dots(rd, base).researchTab, isFalse);
    });

    test('칸이 다 차 있으면 점 없음(쉬움 = 1칸)', () {
      final busy = rich.copyWith(
        researchSlots: [
          ResearchSlot(
            id: 'jaw',
            level: 1,
            endsAt: _now.add(const Duration(hours: 1)),
          ),
        ],
      );
      final d = _dots(rd, busy);
      expect(d.researchIdle, isFalse);
      expect(d.researchDone, isFalse);
      expect(d.researchTab, isFalse);
    });

    test('끝난 연구가 있으면 점', () {
      final done = base.copyWith(
        researchSlots: [ResearchSlot(id: 'jaw', level: 1, endsAt: _now)],
      );
      expect(_dots(rd, done).researchDone, isTrue);
      expect(_dots(rd, done).tabDots, contains(kResearchTabIndex));
    });
  });
}
