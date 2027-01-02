import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';

import 'bug_rarity_up.dart';
import 'first_free.dart';
import 'individual_grade.dart';
import 'save_game.dart';

/// 결과 창에서 아직 안 본 부화 곤충을 기억하는 수(`SaveGame.hatchNew`) — 세이브 크기 방어.
const kHatchNewMax = 60;

/// 기다리는 알(부화기 밖)을 **자동 부화 순서**로 — "먼저 부화"로 고른 알 → 결제 알 →
/// 빠른 순(설정이 귀한 순이면 뽑기 알 → 귀한 순) → 얻은 순. 화면의 대기 줄과 [autoHatch] 가 같은 순서를 쓴다.
///
/// [secondsOf] = 그 알의 부화 시간(초, 스킨·연구까지 · 신규 단축 전) — 설정이 앱에 있어 호출부가 넘긴다.
List<IndividualBug> hatchQueue(
  SaveGame s, {
  required PetConfig pet,
  required Map<String, Species> speciesById,
  required int Function(IndividualBug egg) secondsOf,
}) {
  final at = <String, int>{};
  final eggs = <IndividualBug>[];
  for (var i = 0; i < s.bugs.length; i++) {
    final b = s.bugs[i];
    if (b.stage != LifeStage.egg || s.incubating.containsKey(b.id)) continue;
    at[b.id] = i;
    eggs.add(b);
  }
  int rank(IndividualBug b) {
    final sp = speciesById[b.speciesId];
    return sp == null ? 0 : pet.rarityOf(b, sp).index;
  }

  // 빠른 순에서는 뽑기 알도 시간대로(2026-12-27 사장님 확정) — 보스 알의 절반이 뽑기 알이라 15시간짜리가 한 칸을 막았다.
  bool paid(IndividualBug b) =>
      b.id.startsWith('iap-') || (s.hatchRare && b.fromGacha);
  int flag(bool v) => v ? 0 : 1;
  eggs.sort((a, b) {
    var c = flag(
      s.hatchFirst.contains(a.id),
    ).compareTo(flag(s.hatchFirst.contains(b.id)));
    if (c != 0) return c;
    c = flag(paid(a)).compareTo(flag(paid(b)));
    if (c != 0) return c;
    c = s.hatchRare
        ? rank(b).compareTo(rank(a))
        : secondsOf(a).compareTo(secondsOf(b));
    if (c != 0) return c;
    return at[a.id]!.compareTo(at[b.id]!);
  });
  return eggs;
}

/// 부화기에 묵혀 둔 끝난 알의 종료 시각을 [floor] 로 끌어올린다. 연쇄는 앞 알이 **끝난 시각**부터라, 손으로 꺼내던
/// 시절에 며칠 묵힌 알이 있으면 자동 부화가 처음 도는 순간 채집함의 알이 한꺼번에 부화했다(2026-12-27).
/// 방치 정산 전에는 마지막 접속 시각, 자동 부화를 다시 켤 때는 지금을 넘긴다. 바뀔 것이 없으면 그대로.
SaveGame floorHatchEnds(SaveGame s, DateTime floor) =>
    s.incubating.values.any((t) => t.isBefore(floor))
    ? s.copyWith(
        incubating: {
          for (final e in s.incubating.entries)
            e.key: e.value.isBefore(floor) ? floor : e.value,
        },
      )
    : s;

/// 자동 부화(2026-12-26 사장님 확정, `docs/_proposal_egg_flow.md` 2단계) — 끝난 알을 꺼내 유충으로 만들고
/// 빈 칸에 다음 알을 넣는다. **꺼 둔 동안의 연쇄도 한 번에** 계산한다: 다음 알은 앞 알이 끝난 시각에
/// 들어간 것으로 치고, 유충이 된 시각도 알이 끝난 시각이다. 앞 알이 없던 빈 칸은 [now] 부터
/// (과거로 거슬러 넣으면 칸을 늘리거나 업데이트한 순간 채집함의 알이 한꺼번에 부화한다).
///
/// 할 일이 없으면 [s] 를 **그대로**(같은 인스턴스) 돌려준다 — 저장 길마다 불러도 비용이 없게.
/// 손으로 넣던 시절 2주 넘게 한 유저의 부화한 곤충 중앙값이 5마리였다(부화기 1칸이 하루에 까는 양은 약 30마리).
SaveGame autoHatch(
  SaveGame s, {
  required DateTime now,
  required PetConfig pet,
  required Map<String, Species> speciesById,
  required int Function(IndividualBug egg) secondsOf,
}) {
  // 자동 부화를 끈 유저는 손으로 넣고 꺼낸다(예전 방식 그대로).
  if (s.hatchManual) return s;
  var cur = s;
  final freed = <DateTime>[]; // 이번에 비운 칸이 비워진 시각
  final hatched = <String>[];
  // 칸마다 연쇄가 이어지므로 넉넉한 상한(채집함 100칸 × 여유) — 시계가 한참 앞으로 가도 멈춘다.
  for (var guard = 0; guard < 400; guard++) {
    final done = [
      for (final e in cur.incubating.entries)
        if (!now.isBefore(e.value)) e,
    ]..sort((a, b) => a.value.compareTo(b.value));
    if (done.isNotEmpty) {
      final at = {for (final e in done) e.key: e.value};
      cur = cur.copyWith(
        bugs: [
          for (final b in cur.bugs)
            at.containsKey(b.id) && b.stage == LifeStage.egg
                ? b.copyWith(stage: LifeStage.larva, stageSince: at[b.id])
                : b,
        ],
        incubating: {
          for (final e in cur.incubating.entries)
            if (!at.containsKey(e.key)) e.key: e.value,
        },
      );
      freed.addAll(at.values);
      hatched.addAll(at.keys);
    }
    var placed = false;
    while (cur.incubating.length < cur.incubatorCapacity) {
      final q = hatchQueue(
        cur,
        pet: pet,
        speciesById: speciesById,
        secondsOf: secondsOf,
      );
      if (q.isEmpty) break;
      final egg = q.first;
      final start = freed.isEmpty ? now : freed.removeAt(0);
      final sec = beginnerHatchSeconds(cur, pet, secondsOf(egg));
      cur = cur.copyWith(
        incubating: {
          ...cur.incubating,
          egg.id: start.add(Duration(seconds: sec)),
        },
        beginnerHatches: cur.beginnerHatches < pet.beginnerHatchCount
            ? cur.beginnerHatches + 1
            : null,
      );
      placed = true;
    }
    if (done.isEmpty && !placed) break;
  }
  if (identical(cur, s) && s.hatchNew.isEmpty) return s;
  final ids = {for (final b in cur.bugs) b.id};
  final news = [...cur.hatchNew, ...hatched].where(ids.contains).toList();
  // 바뀐 것이 없고, 먹이거나 내보내 사라진 곤충도 목록에 없으면 그대로.
  if (identical(cur, s) && news.length == s.hatchNew.length) return s;
  return cur.copyWith(
    // 부화했거나 사라진 알은 "먼저 부화" 목록에서 뺀다.
    hatchFirst: {
      for (final b in cur.bugs)
        if (b.stage == LifeStage.egg && cur.hatchFirst.contains(b.id)) b.id,
    },
    hatchNew: news.length > kHatchNewMax
        ? news.sublist(news.length - kHatchNewMax)
        : news,
  );
}

/// 한 번에 정리(2026-12-26) — 새로 부화한 곤충(`hatchNew`) 중 **재료가 될 수 있는 것**을 같은 종의
/// 가장 귀한 곤충에게 먹인다([rarityFeed] — 한 마리씩 먹이던 것과 같은 양). 남는 것: 새 종의 첫 곤충 ·
/// 지금 가진 곤충보다 귀한 곤충(그 곤충이 먹는 쪽이 된다) · 재료 규칙([rarityUpFodder])이 빼는 곤충
/// (뽑기·결제 출신 · 이색 · 키운 · 보호) · 방어팀·출정 프리셋 · 짝짓기로 낳았거나 혈통 특성이 있는 곤충.
/// 전설을 넘치는 양분은 버려지므로, 넘치는 재료는 먹이지 않고 그 종 통으로 추출한다([extractBugs]).
///
/// [from] = 재료로 쓸 후보 id(2027-01-02 사장님 — 전부터 쌓인 곤충이 채집함을 채워 알이 못 들어오고 부화기가 놀았다,
/// 유저가 확인하고 누를 때만). 없으면 새로 부화한 곤충만(패스 자동 정리 — **원래 있던 곤충은 건드리지 않는다**).
///
/// extra: `fed`(사라진 마리) · `gone`(사라진 곤충 id) · `ups`(희귀도가 오른 곤충 id → 새 희귀도 키).
/// 정리할 것이 없으면 `none` 실패.
/// 서버는 사라진 곤충 가치만 인정하므로 호출부가 먹이기처럼 **먼저 올린다**.
GradeOp hatchTidy(
  SaveGame s,
  PetConfig pet,
  Map<String, Species> speciesById, {
  Set<String>? from,
}) {
  final cfg = pet.bugRarity;
  if (!cfg.worthOn) return const GradeOp.fail('off');
  final news = from ?? s.hatchNew.toSet();
  final keep = {...s.pvpDefenseIds, for (final t in s.duelPresets) ...t};
  final kinds = <String>{
    for (final b in s.bugs)
      if (news.contains(b.id) && b.stage != LifeStage.egg) b.speciesId,
  };
  final top = cfg.worthOfRarity(Grade.legendary);
  var cur = s;
  var fed = 0;
  final ups = <String, String>{};
  for (final kind in kinds) {
    // 먹는 쪽 = 그 종에서 양분이 가장 많은 곤충(표본 제외). 같으면 원래 있던 곤충.
    IndividualBug? keeper;
    for (final b in cur.bugs) {
      if (b.speciesId != kind ||
          b.stage == LifeStage.egg ||
          cur.kotkLockedBugIds.contains(b.id)) {
        continue;
      }
      final k = keeper;
      final w = bugRarityWorth(b, cfg);
      if (k == null ||
          w > bugRarityWorth(k, cfg) ||
          (w == bugRarityWorth(k, cfg) &&
              news.contains(k.id) &&
              !news.contains(b.id))) {
        keeper = b;
      }
    }
    if (keeper == null) continue;
    var room = top - bugRarityWorth(keeper, cfg);
    final feed = <String>[], rest = <String>[];
    for (final f in rarityUpFodder(cur, keeper, pet, speciesById)) {
      if (!news.contains(f.id) ||
          keep.contains(f.id) ||
          f.bred ||
          f.trait != BugTrait.none) {
        continue;
      }
      final v = bugFeedValue(f, cfg);
      if (v <= room) {
        feed.add(f.id);
        room -= v;
      } else {
        rest.add(f.id);
      }
    }
    if (feed.isNotEmpty) {
      final r = rarityFeed(cur, keeper.id, feed, pet, speciesById);
      if (r.isOk) {
        cur = r.save!;
        fed += feed.length;
        if (r.extra['from'] != r.extra['to']) {
          ups[keeper.id] = '${r.extra['to']}';
        }
      }
    }
    if (rest.isNotEmpty) {
      final r = extractBugs(cur, rest, pet, speciesById);
      if (r.isOk) {
        cur = r.save!;
        fed += (r.extra['extracted'] as num?)?.toInt() ?? 0;
      }
    }
  }
  if (fed == 0) return const GradeOp.fail('none');
  final left = {for (final b in cur.bugs) b.id};
  return GradeOp.ok(
    cur.copyWith(hatchNew: s.hatchNew.where(left.contains).toList()),
    extra: {
      'fed': fed,
      'gone': [
        for (final b in s.bugs)
          if (!left.contains(b.id)) b.id,
      ],
      'ups': ups,
    },
  );
}
