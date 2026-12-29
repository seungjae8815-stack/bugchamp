import 'package:meta/meta.dart';

/// 길드 선물 상자 한 종류 — 상품 값(원)이 [minKrw] 이상이면 이 크기(`guild.json → gift.sizes`).
@immutable
class GuildGiftSize {
  const GuildGiftSize({
    required this.id,
    this.minKrw = 0,
    this.coins = 0,
    this.fossil = 0,
    this.rareShards = 0,
  });

  final String id;
  final int minKrw;
  final int coins;
  final int fossil;

  /// 희귀 스킬 만능 조각.
  final int rareShards;

  factory GuildGiftSize.fromJson(Map<String, dynamic> j) {
    int i(String k) => (j[k] as num?)?.toInt() ?? 0;
    return GuildGiftSize(
      id: j['id'] as String? ?? '',
      minKrw: i('minKrw'),
      coins: i('coins'),
      fossil: i('fossil'),
      rareShards: i('rareShards'),
    );
  }
}

/// 길드 선물 — 길드원이 상품을 사면 그때 길드에 있던 모두가 상자 하나. ❌ 젤리 없음(§2.6).
@immutable
class GuildGiftConfig {
  const GuildGiftConfig({
    this.perDay = 5,
    this.keepDays = 3,
    this.sizes = const [],
  });

  /// 한 사람이 하루에 받는 상자 수.
  final int perDay;

  /// 이 일수가 지난 상자는 못 받는다.
  final int keepDays;
  final List<GuildGiftSize> sizes;

  /// [priceKrw] 짜리 상품의 상자(작은 상품이면 null).
  GuildGiftSize? sizeFor(int priceKrw) {
    GuildGiftSize? best;
    for (final s in sizes) {
      if (priceKrw >= s.minKrw && (best == null || s.minKrw > best.minKrw)) {
        best = s;
      }
    }
    return best;
  }

  GuildGiftSize? byId(String id) => sizes.where((s) => s.id == id).firstOrNull;

  factory GuildGiftConfig.fromJson(Map<String, dynamic>? j) => j == null
      ? const GuildGiftConfig()
      : GuildGiftConfig(
          perDay: (j['perDay'] as num?)?.toInt() ?? 5,
          keepDays: (j['keepDays'] as num?)?.toInt() ?? 3,
          sizes: [
            for (final x in (j['sizes'] as List? ?? const []))
              GuildGiftSize.fromJson((x as Map).cast<String, dynamic>()),
          ],
        );
}

/// 길드 패스(`guild_pass`) — 기간은 `iap.json`, 길드에서 받는 몫은 여기(`guild.json → pass`).
@immutable
class GuildPassConfig {
  const GuildPassConfig({
    this.startCoins = 0,
    this.dailyCoins = 0,
    this.dailyFossil = 0,
    this.extraStarts = 0,
    this.shareCoins = 0,
    this.shareFossil = 0,
    this.shareMax = 0,
  });

  /// 살 때마다 한 번.
  final int startCoins;
  final int dailyCoins;
  final int dailyFossil;

  /// 길드 미션 하루 출발 추가.
  final int extraStarts;

  /// 길드원 모두가 매일 받는 몫 — 켜진 패스 한 장당, [shareMax] 장까지.
  final int shareCoins;
  final int shareFossil;
  final int shareMax;

  factory GuildPassConfig.fromJson(Map<String, dynamic>? j) {
    int i(String k) => (j?[k] as num?)?.toInt() ?? 0;
    return GuildPassConfig(
      startCoins: i('startCoins'),
      dailyCoins: i('dailyCoins'),
      dailyFossil: i('dailyFossil'),
      extraStarts: i('extraStarts'),
      shareCoins: i('shareCoins'),
      shareFossil: i('shareFossil'),
      shareMax: i('shareMax'),
    );
  }
}
