import 'package:core_run/core_run.dart';

import 'achievement_progress.dart';
import 'iap_grant.dart';
import 'offers.dart';
import 'save_game.dart';

/// 신규 7일 미션(2026-12-26, `missions.json → newbie`) — [NewbieConfig.from] 뒤에 만든 계정만.
/// 하루에 한 칸씩 열리고 마감은 없다(빠진 날은 손해가 아니다 — 출석부와 같은 원칙).
/// 받은 날은 서버 소유 `ofr` 에 적고 서버 행동 `/offer/claim`(kind `newbie`)만 바꾼다.
const kOfferNewbieClaimed = 'nb'; // 받은 날 번호, 쉼표로 이음("1,2")

Set<int> newbieClaimed(SaveGame s) => {
  for (final x in (s.offers[kOfferNewbieClaimed] ?? '').split(','))
    ?int.tryParse(x),
};

/// 지금 몇 일째인가(1부터, 기준 시간대 달력 날짜). 대상이 아니거나 다 받았으면 0.
int newbieDay(SaveGame s, NewbieConfig cfg, BattleConfig battle, DateTime now) {
  final from = DateTime.tryParse(cfg.from);
  if (cfg.days.isEmpty || from == null) return 0;
  DateTime day(DateTime t) =>
      DateTime.parse('${seasonDayKey(battle, t)}T00:00:00Z');
  final start = day(s.createdAt);
  if (start.isBefore(DateTime.utc(from.year, from.month, from.day))) return 0;
  if (newbieClaimed(s).length >= cfg.days.length) return 0;
  return day(now).difference(start).inDays + 1;
}

/// 지금 받을 수 있는 날 번호들 — 열렸고, 목표를 다 채웠고, 아직 안 받았다.
List<int> newbieClaimable(
  SaveGame s,
  NewbieConfig cfg,
  BattleConfig battle,
  DateTime now, {
  int conquerLevel = 1,
}) {
  final today = newbieDay(s, cfg, battle, now);
  final got = newbieClaimed(s);
  return [
    for (var d = 1; d <= cfg.days.length && d <= today; d++)
      if (!got.contains(d) &&
          cfg.days[d - 1].goals.every(
            (g) => achievementDone(s, g, conquerLevel: conquerLevel),
          ))
        d,
  ];
}

/// 받을 수 있는 날을 모두 받는다. 없으면 null.
SaveGame? claimNewbie(
  SaveGame s,
  NewbieConfig cfg,
  BattleConfig battle,
  DateTime now, {
  FairyConfig? fairy,
  int conquerLevel = 1,
}) {
  final days = newbieClaimable(s, cfg, battle, now, conquerLevel: conquerLevel);
  if (days.isEmpty) return null;
  var out = s;
  for (final d in days) {
    out = applyGrantGoods(out, cfg.days[d - 1].grant, fairy);
  }
  final got = ({...newbieClaimed(s), ...days}.toList()..sort()).join(',');
  return out.copyWith(offers: {...out.offers, kOfferNewbieClaimed: got});
}
