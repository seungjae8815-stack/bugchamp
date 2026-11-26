# 연구소 3·4단계 그림 — 교리 20 · 공명 5 · 키스톤 5 (2026-11-16 초안) — 30장

> ⚠️ **수치는 아직 없다.** 그림은 "그 칸이 무엇을 하는가(주제)"만 따른다 — 수치가 바뀌어도 다시 그리지 않는다.
> 주제가 바뀌는 칸만 다시 그린다. 확정도: **키스톤 > 교리 > 공명**(공명은 조합이 가장 바뀌기 쉽다 — 마지막에 그린다).
> 화면 연결은 아직 없다(3·4단계 구현 때 이 파일 이름 그대로 붙인다 · 없으면 Material 아이콘).

정사각 1:1 PNG(1024px) → webp(256px), 저장 폴더 `packages/app/assets/images/ui/research/`.
기준 그림: `packages/app/assets/images/ui/research/antenna.webp`(일반 연구 배지 — 크림색 안쪽). 종류마다 **배지 안쪽 색**으로 갈린다:

| 종류 | 배지 | 왜 |
|---|---|---|
| 교리 | 안쪽 **연한 꿀금색**, A 는 테 왼쪽 위 · B 는 오른쪽 위에 작은 **갈림길 표지판** | 둘 중 하나만 켜는 칸 — 짝이 한눈에 보이게 |
| 공명 | 안쪽 **청록**, 테에 작은 **고리 두 개가 맞물린** 장식 | 가지 둘을 잇는 칸 |
| 키스톤 | **육각형 돌 배지**(두꺼운 회갈색 돌 테), 안쪽 짙은 숲 초록 | 가지 끝 큰 해금 — 모양부터 달라야 한다 |

---

## 공통 앞·끝 (소재만 아래 표에서 끼운다)

**교리 앞**: `Use the attached image only as the art style reference: keep the same round badge with a thick light cream rim and the same painterly style. Do NOT copy its subject. Make the inner disc of the badge a soft pale honey-gold color instead of cream, and add a tiny wooden crossroads signpost on the {upper-left | upper-right} edge of the rim. A single research doctrine icon for a cozy insect-collecting mobile game:`
(A 칸은 `upper-left`, B 칸은 `upper-right` 로 바꾼다)

**공명 앞**: `Use the attached image only as the art style reference: keep the same round badge with a thick light cream rim and the same painterly style. Do NOT copy its subject. Make the inner disc of the badge a deep teal color instead of cream, and decorate the bottom of the rim with two small interlocking golden rings. A single research resonance icon for a cozy insect-collecting mobile game:`

**키스톤 앞**: `Use the attached image only as the art style reference for painting style only. Do NOT copy its subject or its round badge shape. Make a hexagonal badge with a thick carved grey-brown stone rim with small moss patches, and a deep forest-green inner disc. A single keystone research icon for a cozy insect-collecting mobile game:`

**공통 끝**: `Centered inside the badge, one clear bold silhouette readable at 30 pixels. Style: glossy stylized mobile game icon, cozy naturalist storybook palette (moss green, honey amber, warm bark brown, soft cream), warm bark brown outlines, semi-realistic painterly shading, soft rim light, high detail. Transparent background outside the badge. Square 1:1 image. no text, no letters, no numbers, no labels, no watermark, no logo.`

---

## 1. 갈림길 교리 20장 (가지마다 2쌍 · 쌍마다 A ↔ B 하나만 켠다)

| # | 가지 | 교리 | 저장 파일 | 소재(앞·끝 사이) |
|---|---|---|---|---|
| D1A | 사냥 | 보스 전문 — 보스 피해 ↑ · 처치 회복 ↓ | `doctrine_bossFocus.webp` | a single large horned boss beetle silhouette pierced by one golden spear, a small red target ring behind it |
| D1B | 사냥 | 물량 전문 — 처치 회복·정예 ↑ · 보스 피해 ↓ | `doctrine_swarmFocus.webp` | a swarm of five small green beetles in a row being swept by one curved golden scythe arc |
| D2A | 사냥 | 몰입 사냥 — 켜 둔 사냥 골드 ↑ | `doctrine_activeHunt.webp` | a small butterfly net swinging fast with motion streaks and gold coins popping out of it |
| D2B | 사냥 | 느긋한 방치 — 방치 골드 ↑ | `doctrine_idleHunt.webp` | a sleeping beetle on a leaf hammock under a crescent moon, a small pile of gold coins growing beside it |
| D3A | 육성 | 순혈 — 부모 오행·기질 확정 쪽 ↑ | `doctrine_pureBlood.webp` | two identical beetles facing each other with one bright drop of the same color between them, a clean single-color family crest |
| D3B | 육성 | 잡종 강세 — 혈통 특성 새로 열림 ↑ | `doctrine_hybridVigor.webp` | two different-colored beetles touching antennae with a small rainbow sprout growing between them |
| D4A | 육성 | 부화 장인 — 부화 시간 ↓ | `doctrine_hatchMaster.webp` | a cracking cream insect egg in a warm nest with a tiny brass stopwatch beside it |
| D4B | 육성 | 산란 장인 — 짝짓기 시간 ↓ | `doctrine_layMaster.webp` | a cluster of five small pearly eggs on a leaf with a small pink heart above them and a tiny hourglass |
| D5A | 결투 | 선봉 — 첫 출전 곤충 공격 ↑ | `doctrine_vanguard.webp` | a brave stag beetle charging forward at the front with a small red pennant flag on its back, two faint beetle shadows behind it |
| D5B | 결투 | 후위 — 마지막 곤충 체력·판 사이 회복 ↑ | `doctrine_rearguard.webp` | a sturdy rhinoceros beetle standing last in line behind a round leaf shield, a small green healing sparkle above it |
| D6A | 결투 | 급소 교리 — 치명 쪽 ↑ | `doctrine_precision.webp` | a sharp beetle mandible tip glinting with a four-pointed golden star spark, a small crosshair behind it |
| D6B | 결투 | 근성 교리 — 탭 반격·근성 쪽 ↑ | `doctrine_tenacity.webp` | a small beetle gripping the edge of a round arena rim with all legs, refusing to fall, an orange determination flare above it |
| D7A | 장비 | 별 장인 — 별 강화 시간 ↓ | `doctrine_starSmith.webp` | a small amber gear piece with a glowing five-pointed star being hammered on a tiny anvil |
| D7B | 장비 | 다듬기 장인 — 다듬기 비용 ↓ | `doctrine_polishSmith.webp` | a polishing cloth rubbing a shining amber gem so it sparkles, a small whetstone beside it |
| D8A | 장비 | 모루 속도 — 공방 등급업 시간 ↓ | `doctrine_forgeSpeed.webp` | a glowing brass anvil with a tiny winged clock hovering over it, sparks flying |
| D8B | 장비 | 화석 절약 — 화석 비용 ↓ | `doctrine_fossilThrift.webp` | a small ammonite fossil inside a tied leather pouch with one fossil chip being saved back, a tiny green down arrow |
| D9A | 경제 | 선물 감각 — 깜짝 선물 ↑ | `doctrine_giftSense.webp` | a small ribbon-tied gift box bursting open with gold sparkles and a tiny beetle peeking out |
| D9B | 경제 | 흥정 — 교환소 받는 양 ↑ | `doctrine_haggle.webp` | a small brass merchant balance scale tipping in favor of a heavier pile of gold coins |
| D10A | 경제 | 시간 학파 — 연구 시간 ↓ | `doctrine_timeSchool.webp` | a glass lab flask with a small hourglass inside it, sand pouring fast |
| D10B | 경제 | 절약 학파 — 연구 골드·재료 ↓ | `doctrine_thriftSchool.webp` | a glass lab flask resting on a small stack of gold coins with a little piggy-bank-shaped seed pod beside it |

> 결투 교리(D5·D6)는 `duelCap` 안 · `duel_build_sim` 으로 수치를 맞춘다(그림과 무관).

## 2. 공명 5장 (다른 가지 두 연구가 모두 Lv20 이면 열림)

| # | 잇는 연구 | 효과(주제) | 저장 파일 | 소재(앞·끝 사이) |
|---|---|---|---|---|
| R1 | 혈통 연구 + 급소 공략 | 혈통 특성 곤충의 결투 치명 ↑ | `resonance_bloodStrike.webp` | a glowing red bloodline crest emblem with a sharp golden mandible tip crossing over it |
| R2 | 대물 사냥 + 장비 지식 | 보스전에서 장비 효과 ↑ | `resonance_bossGear.webp` | an amber armor piece and a small boss beetle horn crossed like an emblem, teal glow between them |
| R3 | 부화 연구 + 선물 감각 | 깜짝 선물에 화석 덤 | `resonance_nestGift.webp` | a small gift box sitting in a cozy twig nest with a little ammonite fossil on top |
| R4 | 훈련 이론 + 근성 단련 | 탭 반격 힘 ↑ | `resonance_gritLore.webp` | an open training notebook with a small beetle footprint on it and an orange determination flare rising from the page |
| R5 | 휴식 효율 + 교환 상술 | 방치 중 재료 ↑ | `resonance_idleTrade.webp` | a sleeping beetle on a leaf next to a tiny balance scale holding a brown chitin flake and a honey amber sap crystal |

## 3. 키스톤 5장 (가지 맨 아래 · 편의 해금만 — 사장님 확정)

| # | 가지 | 해금 | 저장 파일 | 소재(앞·끝 사이) |
|---|---|---|---|---|
| K1 | 사냥 | 자동 강화 — 추천 강화 줄을 골드가 차면 자동으로 산다 | `keystone_hunt.webp` | a small brass clockwork gear turning an upward golden arrow by itself, gold coins feeding into it |
| K2 | 육성 | 일괄 추출 — 여러 곤충을 한 번에 추출 | `keystone_nurture.webp` | a wide glass funnel with three small translucent beetle silhouettes dissolving into it at once, green and amber drops falling into two jars |
| K3 | 결투 | 출정 프리셋 3벌 · 방어팀 2벌 | `keystone_duel.webp` | three small round shields stacked in a fan, each with a different beetle silhouette, crossed with a tiny pennant |
| K4 | 장비 | 모루 필터 — 정한 등급 아래 제련 결과를 바로 재료로 | `keystone_gear.webp` | a brass anvil with a fine mesh sieve on top letting small grey scraps fall through while one shining amber gear piece stays on top |
| K5 | 경제 | 교환소 품목 1줄 추가(젤리 품목 아님) | `keystone_economy.webp` | a small wooden market stall counter with an extra glowing new shelf slot appearing, a brass key beside it |

> 산란 예약은 넣지 않는다(사장님 확정) → 육성 키스톤은 **일괄 추출**(아직 안 만든 편의 기능)로 바꿔 제안했다.
> 자동 부화 수령·자동 산란은 부화 마찰 원칙(§2.7) 때문에 키스톤에 넣지 않는다.
