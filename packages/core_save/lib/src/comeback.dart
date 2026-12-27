import 'package:core_run/core_run.dart';

import 'iap_grant.dart';
import 'save_game.dart';

/// `SaveGame.offers`(서버 소유) 키 — 복귀 선물(2026-12-27).
const kOfferComeback = 'cb'; // 받을 선물의 쉰 날 문턱("3"·"7"). 없으면 받을 것 없음
const kOfferComebackAt = 'cbA'; // 마지막으로 받은 시각(ISO, UTC)

/// 지금 받을 수 있는 복귀 선물(없으면 null).
ComebackTier? comebackReady(SaveGame s, ComebackConfig cfg) {
  final days = int.tryParse(s.offers[kOfferComeback] ?? '');
  for (final t in cfg.tiers) {
    if (t.days == days) return t;
  }
  return null;
}

/// 마지막 접속([SaveGame.lastSeen])에서 오래 쉬었으면 받을 선물을 적는다. 서버는 업로드를 합치기 **전에** 부른다 —
/// 저장본의 `lastSeen` 은 서버 시계라 기기 시계를 돌려 받을 수 없다. 앱은 창을 띄우려고 같은 함수를 부른다(값은 서버 것이 이긴다).
SaveGame markComeback(SaveGame s, ComebackConfig cfg, DateTime now) {
  final away = now.difference(s.lastSeen);
  ComebackTier? hit;
  for (final t in cfg.tiers) {
    if (away >= Duration(days: t.days) && t.days > (hit?.days ?? 0)) hit = t;
  }
  if (hit == null) return s;
  final last = DateTime.tryParse(s.offers[kOfferComebackAt] ?? '');
  if (last != null && now.difference(last).inDays < cfg.cooldownDays) return s;
  if (hit.days <= (comebackReady(s, cfg)?.days ?? 0)) return s;
  return s.copyWith(offers: {...s.offers, kOfferComeback: '${hit.days}'});
}

/// 복귀 선물을 받는다. 받을 것이 없으면 null. 보스 알은 받을 알(`bossEggs`)에 더해 자리가 날 때 들어온다.
SaveGame? claimComeback(
  SaveGame s,
  ComebackConfig cfg,
  DateTime now, {
  FairyConfig? fairy,
}) {
  final t = comebackReady(s, cfg);
  if (t == null) return null;
  final out = applyGrantGoods(s, t.grant, fairy);
  return out.copyWith(
    bossEggs: out.bossEggs + t.bossEggs,
    offers: {...out.offers, kOfferComebackAt: now.toUtc().toIso8601String()}
      ..remove(kOfferComeback),
  );
}
