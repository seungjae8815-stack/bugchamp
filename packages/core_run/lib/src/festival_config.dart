import 'package:core_models/core_models.dart';

import 'iap_config.dart';

/// 숲 축제(2026-12-27, `missions.json → festival`) — [from] 부터 [everyDays] 일마다 되풀이되는 [days] 일짜리 이벤트.
/// 매일 할 일로 도토리를 모으고 교환소에서 바꾼다. 끝난 뒤 [shopDays] 일 동안은 교환만 된다.
/// ❌ 되풀이되는 통로라 젤리는 주지 않는다(§2.6 — 테스트).
class FestivalConfig {
  const FestivalConfig({
    this.from = '',
    this.days = 0,
    this.everyDays = 0,
    this.shopDays = 0,
    this.tasks = const [],
    this.shop = const [],
  });

  /// 1회차 첫날(기준 시간대 날짜 `yyyy-mm-dd`).
  final String from;
  final int days;
  final int everyDays;
  final int shopDays;

  /// 하루 할 일 — 날마다 처음부터.
  final List<FestivalTask> tasks;
  final List<FestivalItem> shop;

  FestivalItem? item(String id) {
    for (final e in shop) {
      if (e.id == id) return e;
    }
    return null;
  }

  factory FestivalConfig.fromJson(Map<String, dynamic> j) => FestivalConfig(
    from: j['from'] as String? ?? '',
    days: (j['days'] as num?)?.toInt() ?? 0,
    everyDays: (j['everyDays'] as num?)?.toInt() ?? 0,
    shopDays: (j['shopDays'] as num?)?.toInt() ?? 0,
    tasks: [
      for (final e in (j['tasks'] as List?) ?? const [])
        FestivalTask.fromJson(e as Map<String, dynamic>),
    ],
    shop: [
      for (final e in (j['shop'] as List?) ?? const [])
        FestivalItem.fromJson(e as Map<String, dynamic>),
    ],
  );
}

/// 하루 할 일 하나. [kind]: `login` 접속 · `missions` 오늘 받은 홈 미션 수 · `duels` 오늘 끝낸 결투 수.
class FestivalTask {
  const FestivalTask({
    required this.id,
    required this.kind,
    required this.goal,
    required this.points,
    required this.name,
  });

  static const kinds = {'login', 'missions', 'duels'};

  final String id;
  final String kind;
  final int goal;
  final int points;
  final LocalizedText name;

  factory FestivalTask.fromJson(Map<String, dynamic> j) => FestivalTask(
    id: j['id'] as String,
    kind: j['kind'] as String,
    goal: (j['goal'] as num).toInt(),
    points: (j['points'] as num).toInt(),
    name: LocalizedText.fromJson(j['name'] as Map<String, dynamic>),
  );
}

/// 교환소 물건 하나 — 한 회차에 [limit] 번까지.
class FestivalItem {
  const FestivalItem({
    required this.id,
    required this.name,
    required this.price,
    required this.limit,
    this.bossEggs = 0,
    this.potions = 0,
    this.fossil = 0,
    this.grant = const IapGrant(),
  });

  final String id;
  final LocalizedText name;
  final int price;
  final int limit;

  /// 보스 알(절반은 뽑기와 같은 알) — 채집함에 자리가 날 때 들어온다.
  final int bossEggs;
  final int potions;
  final int fossil;
  final IapGrant grant;

  factory FestivalItem.fromJson(Map<String, dynamic> j) => FestivalItem(
    id: j['id'] as String,
    name: LocalizedText.fromJson(j['name'] as Map<String, dynamic>),
    price: (j['price'] as num).toInt(),
    limit: (j['limit'] as num).toInt(),
    bossEggs: (j['bossEggs'] as num?)?.toInt() ?? 0,
    potions: (j['potions'] as num?)?.toInt() ?? 0,
    fossil: (j['fossil'] as num?)?.toInt() ?? 0,
    grant: IapGrant.fromJson(j['grant'] as Map<String, dynamic>? ?? const {}),
  );
}
