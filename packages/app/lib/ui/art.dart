import 'package:core_models/core_models.dart';
import 'package:core_run/core_run.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;

import 'labels.dart';
import 'skins.dart';
import 'colors.dart';

/// 아트 플레이스홀더 + **AI 교체 훅**.
/// 지정 경로에 이미지 파일이 있으면 표시하고, 없으면 이모지/그라데이션으로 폴백한다.
/// 파일명·경로 규칙은 `assets/images/{카테고리}/_README.txt` 참고.

const _skyTop = Color(0xFFFCE8B6);
const _skyBottom = Color(0xFFF3CE86);
const _moss = Color(0xFF56813F);
const _soil = Color(0xFF3E2C1A);

/// 지정 asset 이 있으면 이미지, 없으면 [fallback]. (AI 아트 교체 훅)
Widget gameImage(
  String assetPath, {
  required double width,
  required double height,
  required Widget fallback,
  BoxFit fit = BoxFit.contain,
}) {
  // 번들에 없는 파일은 **시도하지 않는다**(2026-10-06 Crashlytics `Unable to load asset:
  // assets/images/fx/gatherer_hand_3.webp`). errorBuilder 가 있어도, 읽기가 실패하기 전에 위젯이
  // 다른 경로로 바뀌면(스킬 효과는 0.2초마다 프레임이 바뀐다) 그 스트림엔 듣는 쪽이 없어
  // 오류가 FlutterError 로 올라가고, 우리 설정(recordFlutterFatalError)이 그걸 크래시로 적었다.
  final known = _assets;
  if (known != null && !known.contains(assetPath)) return fallback;
  return Image.asset(
    assetPath,
    width: width,
    height: height,
    fit: fit,
    filterQuality: FilterQuality.medium,
    errorBuilder: (_, _, _) => fallback,
  );
}

/// 번들에 든 애셋 목록 — [loadAssetManifest] 가 앱 시작 때 채운다. 못 읽었으면 null
/// (그때는 예전처럼 순서대로 시도한다).
Set<String>? _assets;

/// 앱 시작 때 한 번 부른다. [gameImageChain] 이 **없는 파일을 시도하지 않게** 한다.
///
/// 없는 경로를 `Image.asset` 에 넣으면 로드 실패 → errorBuilder 로 넘어가는 동안
/// 빈 프레임이 생긴다. 몬스터는 `_idle_1` 그림이 한 종도 없어서 매 타격마다
/// (대기 ↔ 맞는 자세) 이 빈 프레임이 끼어 반짝였다(2026-09-22 실기 제보).
Future<void> loadAssetManifest() async {
  try {
    final m = await AssetManifest.loadFromAssetBundle(rootBundle);
    _assets = m.listAssets().toSet();
  } catch (_) {
    _assets = null;
  }
}

/// 여러 후보 경로를 순서대로 시도해 처음 존재하는 이미지를 표시, 다 없으면 [fallback].
/// 프레임 애니메이션용: `attack_1.webp` → `attack.webp` → `idle.webp` → 이모지 식으로 폴백.
Widget gameImageChain(
  List<String> paths, {
  required double size,
  required Widget fallback,
  BoxFit fit = BoxFit.contain,
  bool byHeight = false,
  Alignment alignment = Alignment.center,
}) {
  final known = _assets;
  if (known != null) {
    paths = [
      for (final p in paths)
        if (known.contains(p)) p,
    ];
  }
  if (paths.isEmpty) return fallback;
  return Image.asset(
    paths.first,
    width: byHeight ? null : size,
    height: size,
    fit: byHeight ? BoxFit.fitHeight : fit,
    alignment: alignment,
    filterQuality: FilterQuality.medium,
    // 그림이 바뀌는 동안(대기 → 맞는 자세) 이전 그림을 유지한다 — 안 그러면
    // 새 그림이 풀리는 한두 프레임이 비어 깜빡인다.
    gaplessPlayback: true,
    errorBuilder: (_, _, _) => gameImageChain(
      paths.sublist(1),
      size: size,
      fallback: fallback,
      fit: fit,
      byHeight: byHeight,
      alignment: alignment,
    ),
  );
}

/// 캐릭터 스프라이트. assets/images/character/idle.webp
Widget characterSprite({required double size, required Widget fallback}) =>
    gameImage(
      'assets/images/character/idle.webp',
      width: size,
      height: size,
      fallback: fallback,
    );

/// 서식지 스프라이트. `assets/images/habitats/{kind}.webp`
Widget habitatSprite(
  HabitatKind kind, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/habitats/${kind.key}.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 재료 아이콘. `assets/images/materials/{kind}.webp` (없으면 fallback)
Widget materialImage(
  MaterialKind kind, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/materials/${kind.key}.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 버프 아이콘. `assets/images/buffs/{key}.webp` 또는 `.png` (없으면 fallback 글리프)
Widget buffImage(
  BuffKind kind, {
  required double size,
  required Widget fallback,
}) => gameImageChain(
  [
    'assets/images/buffs/${kind.key}.webp',
    'assets/images/buffs/${kind.key}.png',
  ],
  size: size,
  fallback: fallback,
);

/// 곤충젤리(프리미엄 재화) 아이콘.
///
/// ⚠️ 화면 곳곳에서 **💎(다이아)** 로 쓰이고 있었다(16군데). 실제 그림은
/// 초록 젤리병이라 "다이아가 젤리"라는 게 안 읽혔고, 다이아 리그와도 헷갈렸다
/// (실기 지적 2026-08-18). 젤리를 그리는 곳은 전부 이걸 쓴다.
Widget jellyIcon({required double size}) => materialImage(
  MaterialKind.jelly,
  size: size,
  fallback: Text('🍯', style: TextStyle(fontSize: size * 0.85)),
);

/// 골드(화폐) 아이콘. `assets/images/materials/gold.webp` (없으면 이모지)
Widget goldIcon({required double size}) => gameImage(
  'assets/images/materials/gold.webp',
  width: size,
  height: size,
  fallback: Text('💰', style: TextStyle(fontSize: size * 0.85)),
);

/// 업그레이드 아이콘. `assets/images/upgrades/{key}.webp` (없으면 fallback)
Widget upgradeImage(
  UpgradeKind kind, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/upgrades/${kind.key}.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 보스 스프라이트. `assets/images/bosses/{regionId}.webp`
Widget bossSprite(
  String regionId, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/bosses/$regionId.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 필드 배경 씬. [assetPath] 이미지가 있으면 그것을, 없으면 그라데이션 숲.
class SceneBackground extends StatelessWidget {
  const SceneBackground({super.key, this.assetPath});

  final String? assetPath;

  @override
  Widget build(BuildContext context) {
    final gradient = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_skyTop, _skyBottom, _moss, _soil],
          stops: [0.0, 0.42, 0.56, 1.0],
        ),
      ),
      child: Align(
        alignment: const Alignment(0.55, -0.72),
        child: Container(
          width: 150,
          height: 150,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0xFFFFF4D2), Color(0x00FFF4D2)],
            ),
          ),
        ),
      ),
    );
    final path = assetPath;
    if (path == null) return gradient;
    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => gradient,
    );
  }
}

/// 종 → 생애주기 아트 그룹(알·유충·번데기 공통 세트 단위).
/// 딱정벌레류/하늘소/사마귀/메뚜기목/물장군/말벌은 초기 단계 생김새가 그룹별로 다르다.
String bugFamily(String speciesId) {
  const borer = {
    'longhorn_saw',
    'longhorn_whitespot',
    'longhorn_oak',
    'longhorn_relict',
    'jewel_beetle', // 비단벌레 애벌레도 나무속을 파는 길쭉한 모양
  };
  const mantis = {'mantis_jumping', 'mantis_widebelly', 'mantis_giant'};
  const ortho = {'grasshopper_longheaded', 'katydid', 'cricket_field'};
  if (borer.contains(speciesId)) return 'borer';
  if (mantis.contains(speciesId)) return 'mantis';
  if (ortho.contains(speciesId)) return 'ortho';
  if (speciesId == 'water_bug_giant') return 'waterbug';
  if (speciesId == 'hornet_giant') return 'hornet';
  // 사슴벌레(사슴벌레과)와 장수풍뎅이·꽃무지(풍뎅이과)는 애벌레 생김새가 다르다(2026-10-20 문의).
  // 그림이 없으면 예전 공통 세트(scarab)로 내려간다 — [bugFamilyFallback].
  if (speciesId.startsWith('stag_')) return 'stag';
  if (speciesId.startsWith('rhino_')) return 'rhino';
  if (speciesId.startsWith('chafer_')) return 'chafer';
  return 'scarab';
}

/// [bugFamily] 의 그림이 없을 때 쓰는 윗 그룹(없으면 null).
String? bugFamilyFallback(String family) =>
    const {'stag', 'rhino', 'chafer'}.contains(family) ? 'scarab' : null;

/// 성충의 **전투 자세**. 프레임 시트에서 잘라 낸 순서 그대로다(§2b).
///
/// 한 장짜리 그림을 코드로 밀고 기울여도 "때린다"는 딱 거기까지다 — 다리가
/// 안 움직이고 턱이 안 벌어지니 결국 미끄러지는 판때기로 보인다. 자세가 바뀌어야
/// 타격이 된다.
enum BugPose {
  idle, // 1 — 대기
  attack, // 2 — 공격
  hurt, // 3 — 피격
}

/// 성충 그림 경로 사슬(앞이 우선). [pose] 가 있으면 전투 자세 1~3, 없으면 한 장짜리 대표 그림.
/// [skin] 은 전용 스킨 그림이 있을 때의 효과 키(없으면 빈 문자열).
///
/// (2026-10-24 §12 암수) 암컷이면 `_female_adult*` 를 **스킨 그림보다 앞에** 둔다 —
/// 암컷 스킨 그림은 없으므로 암컷 기본 그림 + 색 필터다([_femaleSkin]). 수컷 사슬은 예전 그대로.
/// 암컷 그림이 없는 종은 뒤의 수컷 사슬로 조용히 내려간다.
List<String> adultImagePaths(
  String speciesId, {
  int? pose,
  Sex sex = Sex.male,
  String skin = '',
}) {
  const b = 'assets/images/bugs/';
  final sk = skin.isEmpty ? '' : '_$skin';
  return [
    if (sex == Sex.female) ...[
      if (pose != null) '$b${speciesId}_female_adult_$pose.webp',
      '$b${speciesId}_female_adult_1.webp',
      '$b${speciesId}_female_adult.webp',
    ],
    // 전용 스킨 그림이 있으면 그걸 먼저. 없으면 기본 그림으로 조용히 떨어져
    // 색 필터가 대신 입혀진다 — 그림이 한 종씩 들어와도 화면이 안 깨진다.
    if (sk.isNotEmpty) ...[
      if (pose != null) '$b${speciesId}_adult_$pose$sk.webp',
      '$b${speciesId}_adult_1$sk.webp',
      if (pose == null) '$b${speciesId}_adult$sk.webp',
    ],
    if (pose != null) ...[
      '$b${speciesId}_adult_$pose.webp', '$b${speciesId}_adult_$pose.png',
      // 자세가 없으면 대기 프레임 → 예전 한 장짜리 순으로 내려간다.
      '$b${speciesId}_adult_1.webp', '$b${speciesId}_adult_1.png',
    ],
    '$b${speciesId}_adult.webp',
    '$b${speciesId}_adult.png',
    '$b$speciesId.webp',
    '$b$speciesId.png',
  ];
}

/// 암컷 + 전용 그림 스킨 → 암컷 스킨 그림이 없으니 `hasArt` 를 꺼서 색 필터를 입힌다.
SkinView? _femaleSkin(SkinView? skin, Sex sex) =>
    skin != null && skin.hasArt && sex == Sex.female
    ? SkinView(skin.effect)
    : skin;

/// 자세별 성충 이미지. **없으면 기본 성충 그림으로 조용히 내려간다** —
/// 20종을 한 번에 다 그릴 수 없으므로, 종 하나씩 넣어도 화면이 깨지지 않아야 한다.
///
/// **아래쪽에 붙여 그린다.** 프레임 캔버스의 높이는 세 자세 중 가장 높은 것에
/// 맞춰져 있고(대개 공격 자세), 대기 자세는 그 아래쪽에만 있다. 그 여백이 종마다
/// 0~41% 로 제각각이라(사마귀는 대기가 제일 높고, 톱사슴벌레는 공격이 훨씬 높다)
/// 가운데 정렬로 그리면 **종마다 발 높이가 달라진다** — 같은 통나무 위에 서 있는데
/// 누구는 뜨고 누구는 박힌다. 캔버스 바닥 = 발이므로 바닥끼리 맞춘다.
Widget bugPoseImage(
  String speciesId,
  BugPose pose, {
  required double size,
  required Widget fallback,
  SkinView? skin,
  Alignment alignment = Alignment.center,
  double auraBoost = 1,
  Sex sex = Sex.male,
}) {
  final img = gameImageChain(
    adultImagePaths(
      speciesId,
      pose: pose.index + 1,
      sex: sex,
      skin: skin != null && skin.hasArt ? skin.effect : '',
    ),
    size: size,
    fallback: fallback,
    alignment: alignment,
  );
  return _skinned(img, _femaleSkin(skin, sex), size, boost: auraBoost);
}

/// 스킨 → **색 필터(전용 그림이 없을 때만) + 후광·반짝임**을 입힌 위젯.
///
/// 한 곳에 모은다 — 성충 프레임과 생애주기 그림이 갈리면 채집함에서는
/// 반짝이는데 전투에서는 안 반짝이는 식이 된다.
///
/// [boost] 는 등장 강조([SkinAura.boost]) — 결투 입장처럼 크게 그릴 때만 1 보다 크게.
Widget _skinned(Widget img, SkinView? skin, double size, {double boost = 1}) {
  if (skin == null) return img;
  // ⚠️ 전용 그림에는 필터를 얹지 않는다 — 이미 그 색이라 두 번 물들면 뭉갠다.
  final f = skin.hasArt ? null : bugSkinFilter(skin.effect);
  final tinted = f == null ? img : ColorFiltered(colorFilter: f, child: img);
  return SkinAura(effect: skin.effect, size: size, boost: boost, child: tinted);
}

/// 전용 스킨 그림이 **없는** 그림(결투의 위에서 본 모습 등)에 스킨·이색을 입힌다.
/// 그 그림에는 스킨판이 없으므로 `hasArt` 와 관계없이 늘 색 필터 + 후광이다.
Widget skinnedWithoutArt(
  Widget img,
  SkinView? skin,
  double size, {
  double auraBoost = 1,
}) => _skinned(
  img,
  skin == null ? null : SkinView(skin.effect),
  size,
  boost: auraBoost,
);

/// 생애주기 단계별 곤충 이미지.
/// - 성충: 종별 `bugs/{id}_adult.webp` → `bugs/{id}.webp`
/// - 알/유충/번데기: 종별 override 있으면 우선 → **그룹 공통** `bugs/stage_{family}_{stage}.webp`
///   → 전체 공통 `bugs/stage_{stage}.webp` → 폴백.
/// [skin] 은 스킨 **효과 키** — 색과 빛을 함께 입힌다(§2.6 외형만, 스탯 무관).
Widget bugStageImage(
  String speciesId,
  LifeStage stage, {
  required double size,
  required Widget fallback,
  SkinView? skin,
  Sex sex = Sex.male,
}) {
  final List<String> paths;
  if (stage == LifeStage.adult) {
    // 알·유충·번데기는 스킨 그림을 따로 두지 않는다(성충이 되어야 보이는 게 스킨의 값어치다).
    paths = adultImagePaths(
      speciesId,
      sex: sex,
      skin: skin != null && skin.hasArt ? skin.effect : '',
    );
  } else {
    final fam = bugFamily(speciesId);
    final up = bugFamilyFallback(fam);
    final s = stage.key;
    paths = [
      'assets/images/bugs/${speciesId}_$s.webp',
      'assets/images/bugs/${speciesId}_$s.png',
      'assets/images/bugs/stage_${fam}_$s.webp',
      'assets/images/bugs/stage_${fam}_$s.png',
      if (up != null) ...[
        'assets/images/bugs/stage_${up}_$s.webp',
        'assets/images/bugs/stage_${up}_$s.png',
      ],
      'assets/images/bugs/stage_$s.webp',
      'assets/images/bugs/stage_$s.png',
    ];
  }
  final img = gameImageChain(paths, size: size, fallback: fallback);
  return _skinned(img, _femaleSkin(skin, sex), size);
}

/// 곤충 아바타. species.imageAsset 없으면 등급색 원 + 이모지 폴백.
Widget bugAvatar(Species s, {double size = 44, SkinView? skin}) {
  final placeholder = Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          gradeColor(s.grade),
          Color.lerp(gradeColor(s.grade), Colors.black, 0.28)!,
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: gradeColor(s.grade).withValues(alpha: 0.4),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Text('🪲', style: TextStyle(fontSize: size * 0.52)),
  );
  final path = s.imageAsset;
  if (path == null) return placeholder;
  final avatar = ClipOval(
    child: Image.asset(
      'assets/images/bugs/$path',
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    ),
  );
  return _skinned(avatar, skin, size);
}

/// 서식지 표시용 이모지 폴백.
String habitatGlyph(HabitatKind k) => switch (k) {
  HabitatKind.tree => '🌳',
  HabitatKind.flower => '🌸',
  HabitatKind.rock => '🪨',
  HabitatKind.stump => '🪵',
  HabitatKind.mushroom => '🍄',
};

// ─────────────────────────────────────────────────────────────
// 스킬·메뉴 아이콘 (2026-09-16)
//
// 파일명 = JSON id 규칙(§6)이라 경로를 JSON 에 따로 적지 않는다.
// 애셋이 없으면 지금까지 쓰던 Material 아이콘으로 폴백한다 — 아트가
// 빠져도 화면이 비지 않아야 한다.
// ─────────────────────────────────────────────────────────────

/// 스킬 아이콘. `assets/images/skills/{skillId}.webp`
Widget skillImage(
  String skillId, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/skills/$skillId.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 스킬 조각. `assets/images/ui/skill/shard_{grade}.webp`
///
/// 등급마다 색·모양이 다른 그림이다 — 전부 같은 다이아 아이콘이라
/// 무슨 조각인지 색으로만 갈렸다(실기 지적 2026-09-20).
/// 아트가 없으면 등급색 다이아로 폴백한다(§6).
Widget skillShardImage(
  Grade grade, {
  required double size,
  bool wild = false,
}) => gameImage(
  'assets/images/ui/skill/shard_${wild ? 'wild_' : ''}${grade.key}.webp',
  width: size,
  height: size,
  fallback: Icon(
    wild ? Icons.hexagon_rounded : Icons.diamond_rounded,
    size: size,
    color: gradeColor(grade),
  ),
);

/// 하단 메뉴 아이콘. `assets/images/ui/nav/{name}.webp`
/// (home / character / storage / battle / shop)
Widget navImage(
  String name, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/ui/nav/$name.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 탭 아이콘(장비·스킬·요정 하단 탭 · 옛 캐릭터 탭 안 버튼). `assets/images/ui/tab/{name}.webp`
/// (fairy / pets / skills / stats)
Widget tabImage(
  String name, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/ui/tab/$name.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 스킬 화면 버튼 아이콘. `assets/images/ui/skill/{name}.webp`
/// (gacha / sweep / gradeup / auto)
Widget skillButtonImage(
  String name, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/ui/skill/$name.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 젤리 가격표 한 줄 — `[젤리아이콘] 30 ×1`.
///
/// ⚠️ "젤리 30" 처럼 **글자로 쓰지 않는다**(실기 지적 2026-09-16).
/// 프리미엄 재화는 가격표로 읽혀야 하고(§2.6), 글자로 쓰면 버튼에서
/// 줄바꿈이 난다("10회 · 젤리 300" 이 두 줄이 됐다).
/// [label] 은 앞에 붙는 말(소탕·즉시완료 등), [times] 는 뒤에 붙는 배수.
Widget jellyPrice({
  required int cost,
  String? label,
  String? times,
  double size = 14,

  /// 글자색. 안 주면 **둘러싼 글자색**(버튼 안이면 버튼 글자색)을 따른다 — 팝업 황동 버튼은 진갈색,
  /// 회색 나무 버튼은 크림이라, 색을 박아 두면 버튼마다 어긋났다(2026-10-02 출시 점검).
  Color? color,
  double fontSize = 12,

  /// 그림 버튼(나무·황동) 위에서 쓸 때 — 팝업 버튼 글씨와 같은 검은 그림자.
  bool shadow = false,
}) => Builder(
  builder: (context) => _jellyPrice(
    cost,
    label,
    times,
    size,
    color ?? DefaultTextStyle.of(context).style.color ?? Colors.white,
    fontSize,
    shadow,
  ),
);

Widget _jellyPrice(
  int cost,
  String? label,
  String? times,
  double size,
  Color color,
  double fontSize,
  bool shadow,
) => Row(
  mainAxisSize: MainAxisSize.min,
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    if (label != null) ...[
      Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          shadows: shadow ? _priceShadow : null,
        ),
      ),
      const SizedBox(width: 4),
    ],
    jellyIcon(size: size),
    const SizedBox(width: 2),
    Text(
      '$cost',
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        shadows: shadow ? _priceShadow : null,
      ),
    ),
    if (times != null) ...[
      const SizedBox(width: 3),
      Text(
        times,
        style: TextStyle(
          color: color.withValues(alpha: 0.75),
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          shadows: shadow ? _priceShadow : null,
        ),
      ),
    ],
  ],
);

const _priceShadow = [Shadow(color: Color(0xCC000000), blurRadius: 3)];

// ─────────────────────────────────────────────────────────────
// 시트로 뽑은 아이콘 (2026-09-18) — 부위·미션·등급·팝업 제목
//
// 전부 `gameImage` 라 **애셋이 없으면 예전 Material 아이콘으로 떨어진다**(§6).
// 파일명 = 뜻 이름 규칙이라 경로를 JSON 에 적지 않는다.
// ─────────────────────────────────────────────────────────────

/// 부위 강화 아이콘. `assets/images/ui/part/{horn_jaw|cuticle|wing|build}.webp`
Widget partImage(
  BugPart part, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/ui/part/${switch (part) {
    BugPart.hornJaw => 'horn_jaw',
    BugPart.cuticle => 'cuticle',
    BugPart.wing => 'wing',
    BugPart.build => 'build',
  }}.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 미션 아이콘. `assets/images/ui/mission/{종류}.webp`
Widget missionImage(
  MissionType type, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/ui/mission/${switch (type) {
    MissionType.killMonsters => 'kill_monsters',
    MissionType.killBosses => 'kill_bosses',
    MissionType.buyUpgrades => 'buy_upgrades',
    MissionType.forgeItems => 'forge_items',
    MissionType.reachStage => 'reach_stage',
  }}.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 등급·영예 아이콘. `assets/images/ui/rank/{trophy|promote|crown}.webp`
Widget rankImage(
  String name, {
  required double size,
  required Widget fallback,
}) => gameImage(
  'assets/images/ui/rank/$name.webp',
  width: size,
  height: size,
  fallback: fallback,
);

/// 팝업 제목 아이콘. `assets/images/ui/dlg/{이름}.webp`
///
/// 팝업의 `iconWidget:` 에 바로 넣는다 — 애셋이 없으면 [fallback] 아이콘이 뜬다.
Widget dialogIcon(
  String name, {
  double size = 30,
  IconData fallback = Icons.auto_awesome_rounded,
}) => gameImage(
  'assets/images/ui/dlg/$name.webp',
  width: size,
  height: size,
  fallback: Icon(fallback, size: size * 0.75, color: kHoney),
);

/// 게임 아이콘 그림(`assets/images/ui/icon/<name>.webp`, 2026-10-14 시트 41장) — 예전에 Material 아이콘·이모지로
/// 그리던 자리를 바꾼다. 그림이 없으면(구버전 번들 등) [fallback] 아이콘을 [color] 로 그린다.
/// [dim] 이면 흑백·반투명(빈 별·잠김 등) — 같은 그림을 두 벌 그리지 않는다.
Widget gameIcon(
  String name, {
  double size = 24,
  IconData fallback = Icons.auto_awesome_rounded,
  Color color = kHoney,
  bool dim = false,
  String? assetPath,
}) {
  final img = gameImage(
    assetPath ?? 'assets/images/ui/icon/$name.webp',
    width: size,
    height: size,
    fallback: Icon(fallback, size: size * 0.85, color: color),
  );
  if (!dim) return img;
  return Opacity(
    opacity: 0.45,
    child: ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ]),
      child: img,
    ),
  );
}

/// 이미 있는 아트를 팝업 제목에 그대로 쓴다(새로 그릴 필요가 없던 것들).
Widget dialogAsset(
  String assetPath, {
  double size = 30,
  IconData fallback = Icons.auto_awesome_rounded,
}) => gameImage(
  assetPath,
  width: size,
  height: size,
  fallback: Icon(fallback, size: size * 0.75, color: kHoney),
);
