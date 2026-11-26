# 홈 아이콘 줄 · 출석부 · 상점 새 상품 그림 (1.0.29, 2026-11-24) — 15장

> 2026-11-24 사장님: 코드로 그린 아이콘(Material 글리프)을 **진짜 그림**으로 바꾼다.
> 그림이 없는 동안에만 예전 글리프가 보이고, **파일을 아래 경로에 넣기만 하면 바로 바뀐다**(코드 수정 없음).

**쓰는 법** — 작업 페이지 `docs/art_prompts_offers.html`(카드마다 그림·프롬프트·파일명 복사 버튼)을 연다.
이 글은 같은 내용의 기록이고, 고칠 땐 `docs/art_prompts_offers.json` 을 고친 뒤
`python packages/app/tool/make_prompt_page.py docs/art_prompts_offers.json docs/art_prompts_offers.html` 로 다시 만든다.

**시트 4장 = 그림 15개**(2026-11-24 사장님 — 한 장에 여러 개). 1~3 은 아이콘 4개씩(2x2 · 세이지 배경을 색으로 지운다 · 기준 그림 `materials/jelly.webp`),
4 는 상점 상품 3개(칸마다 배경 · 오른쪽 아래 칸은 비움 · 기준 그림 `shop/starter_pack.webp`). 받으면 잘라서 256px(아이콘)·512px(상품) webp 로 넣는다.

---

### 1. 홈 아이콘 줄 ① 첫 결제 선물 · 공지 · 랭킹 · 편지함 — `sheet_offers_home_1`
홈 오른쪽 위 아이콘 줄(23px — 아주 작다, 어두운 바탕). 첫 결제 선물은 상점 맨 위 카드 줄에도 쓴다.
자를 순서: top-left = 첫 결제 선물 (`ui/icon/first_gift`) · top-right = 공지 (`ui/icon/home_notice`) · bottom-left = 랭킹 (`ui/icon/home_rank`) · bottom-right = 편지함 (`ui/icon/home_mail`)
```
Use the attached image only as the art style reference. Do NOT copy its subject. Make a sprite sheet of 4 separate small game icons, four icons in a 2x2 grid (top row 2, bottom row 2). These four icons will be shown very small (about 22 pixels) on a dark background: use very simple bold shapes, minimal inner detail and bright saturated colors. top-left: "First purchase gift": a bright red gift box with a wide golden ribbon and a big golden bow, lid slightly lifted, warm red accent; top-right: "Notice": a small brass megaphone made from a curled leaf-and-wood horn pointing up-right, with three short thick sound-wave arcs attached right at its mouth, honey gold accent; bottom-left: "Ranking": a three-step winners podium made of polished wood, the middle step tallest with a tiny golden beetle-shaped trophy standing on it, gold accent; bottom-right: "Mailbox": a closed cream-colored envelope sealed with a round honey-gold wax seal shaped like a simple leaf, slightly tilted, soft cream accent. Style for every icon: glossy stylized mobile game icon, cozy naturalist storybook palette (moss green, honey amber, warm bark brown, soft cream) with the accent colors named above, semi-realistic painterly shading, bold readable silhouettes that stay clear at very small size, thick warm brown outline around each icon, all icons the same size and the same style. Every icon must be ONE connected shape with no detached floating parts. Plain flat pale sage-green background everywhere. IMPORTANT: no glow, no aura, no halo, no light rays and no sparkles outside each outline - the flat pale sage-green background must touch each thick brown outline directly on every side (the background will be removed by color). Leave WIDE empty sage-green gaps between icons so each one can be cut out separately; icons must not touch or overlap. no text, no letters, no numbers, no labels, no watermark, no logo.
```

### 2. 홈 아이콘 줄 ② 설정 · 오늘 할 일 · 출석부 · 출석 도장 — `sheet_offers_home_2`
설정 = 홈 아이콘 줄(23px) · 오늘 할 일 = 홈 버튼(15px)·창 제목 · 출석부 = 버프 줄 위 버튼(28px)·상점 줄·창 제목 · 도장 = 출석부에서 받은 칸 위에 찍힌다(40px).
자를 순서: top-left = 설정 (`ui/icon/home_settings`) · top-right = 오늘 할 일 (`ui/icon/today`) · bottom-left = 출석부 (`ui/icon/attendance`) · bottom-right = 출석 도장 (`ui/icon/attendance_stamp`)
```
Use the attached image only as the art style reference. Do NOT copy its subject. Make a sprite sheet of 4 separate small game icons, four icons in a 2x2 grid (top row 2, bottom row 2). top-left: "Settings": one chunky brass cogwheel gear with eight rounded teeth and a round hole in the middle, a tiny green leaf sprouting from one tooth, polished brass accent; top-right: "Daily to-do list": a small wooden clipboard with a cream paper showing three round boxes in a column, two filled with bold green check marks and one empty, leaf green accent; bottom-left: "Attendance book": a small spiral-bound wooden calendar notebook with a cream page divided into a few simple squares, one square stamped with a red-orange beetle-shaped mark, a green ribbon bookmark hanging from the bottom, red-orange accent; bottom-right: "Attendance stamp": a round red ink stamp impression as if pressed on paper - a bold warm-red ring with slightly rough inky edges and, inside it, a simple bold beetle silhouette with a check-mark shape on its back, everything in the same warm red ink, rotated about 12 degrees, flat ink look, no stamp handle, no 3D object (this one icon has a red ring instead of a brown outline). Style for every icon: glossy stylized mobile game icon, cozy naturalist storybook palette (moss green, honey amber, warm bark brown, soft cream) with the accent colors named above, semi-realistic painterly shading, bold readable silhouettes that stay clear at very small size, thick warm brown outline around each icon, all icons the same size and the same style. Every icon must be ONE connected shape with no detached floating parts. Plain flat pale sage-green background everywhere. IMPORTANT: no glow, no aura, no halo, no light rays and no sparkles outside each outline - the flat pale sage-green background must touch each thick brown outline directly on every side (the background will be removed by color). Leave WIDE empty sage-green gaps between icons so each one can be cut out separately; icons must not touch or overlap. no text, no letters, no numbers, no labels, no watermark, no logo.
```

### 3. 상점 맨 위 카드 · 일일 보상 — 오늘의 무료 선물 · 난이도 진입 기념 · 점심 보상 · 저녁 보상 — `sheet_offers_shop`
상점 맨 위 카드 줄(40px) · 오늘 할 일·편지함 줄(30px). 무료 선물은 첫 결제 선물(빨간 상자)과 갈리게 초록 상자.
자를 순서: top-left = 오늘의 무료 선물 (`ui/icon/shop_free`) · top-right = 난이도 진입 기념 (`ui/icon/tier_bonus`) · bottom-left = 점심 보상 (`ui/icon/daily_lunch`) · bottom-right = 저녁 보상 (`ui/icon/daily_dinner`)
```
Use the attached image only as the art style reference. Do NOT copy its subject. Make a sprite sheet of 4 separate small game icons, four icons in a 2x2 grid (top row 2, bottom row 2). top-left: "Daily free gift": a small leaf-green gift box wrapped with a cream ribbon and a bow made of two fresh leaves, a tiny round paper tag hanging from the bow, leaf green accent; top-right: "Limited-time jelly bonus": a small brass hourglass with honey-amber sand running down, standing right against a glass jar of bright green jelly that has a small golden upward-arrow ribbon wrapped around it, honey amber accent; bottom-left: "Lunch reward": a cheerful bright midday sun with short rounded rays rising directly behind a small wicker picnic basket with a checkered cream cloth and a few gold coins peeking out, the sun overlapping the basket, sunny yellow accent; bottom-right: "Dinner reward": a soft pale-yellow crescent moon rising directly behind the same kind of small wicker picnic basket, this one with a deep twilight-blue cloth and a few gold coins peeking out, the moon overlapping the basket, deep blue accent. Style for every icon: glossy stylized mobile game icon, cozy naturalist storybook palette (moss green, honey amber, warm bark brown, soft cream) with the accent colors named above, semi-realistic painterly shading, bold readable silhouettes that stay clear at very small size, thick warm brown outline around each icon, all icons the same size and the same style. Every icon must be ONE connected shape with no detached floating parts. Plain flat pale sage-green background everywhere. IMPORTANT: no glow, no aura, no halo, no light rays and no sparkles outside each outline - the flat pale sage-green background must touch each thick brown outline directly on every side (the background will be removed by color). Leave WIDE empty sage-green gaps between icons so each one can be cut out separately; icons must not touch or overlap. no text, no letters, no numbers, no labels, no watermark, no logo.
```

### 4. 상점 상품 3개 — 성장 기금 · 젤리 저금통 · 출석 패스 (배경 있는 그림) — `sheet_offers_products`
상점 상품 카드 그림(44px) · 기금은 보상 표 창 제목에도. 기존 상품처럼 칸마다 배경까지 그린다(배경을 지우지 않는다).
자를 순서: top-left = 성장 기금 (`shop/growth_fund`) · top-right = 젤리 저금통 (`shop/piggy_bank`) · bottom-left = 출석 패스 (`shop/season_pass`) · bottom-right = 비워 둠
```
Use the attached image only as the art style reference. Do NOT copy its subject. Make ONE image divided into a 2x2 grid of four equal square panels separated by wide plain white gaps. Three panels are separate mobile game shop item illustrations, each with its own soft blurred background filling its whole panel; the bottom-right panel must stay completely empty plain white. top-left panel, "growth fund": a small wooden staircase of five rising steps, each step holding a taller stack of glass jars filled with glowing green jelly, the top step crowned with a small golden trophy shaped like a horned beetle, a leafy vine climbing up along the stairs; background a soft blurred warm green-to-gold gradient. top-right panel, "jelly piggy bank": a chubby round glass piggy bank shaped like a cute fat beetle grub with a coin slot on its back and a cork plug, two thirds filled with glowing green jelly cubes, one jelly cube just dropping into the slot, a small wooden mallet resting beside it; background a soft blurred warm cream-to-mint gradient. bottom-left panel, "premium attendance pass": an elegant golden ticket with a deep violet band and a small embossed beetle emblem, leaning against an open spiral-bound wooden calendar notebook whose cream page shows a grid of squares with several red beetle stamp marks, a jar of green jelly and a speckled fairy egg beside it; background a soft blurred deep violet-to-gold gradient. Style for every panel: cozy naturalist storybook painting, semi-realistic painterly shading, warm soft lighting, rich detail, same rendering style as the reference, single object group centered in its panel, three-quarter front view, the subject fully inside its panel with some margin. no people, no hands, no text, no letters, no numbers, no price tag, no border decoration, no frame, no watermark, no logo.
```

---

## 이미 있는 그림을 다시 쓴 곳 (새로 뽑지 않아도 된다)

- 오늘 할 일: 스킬 무료 뽑기 = `ui/skill/gacha.webp` · 보스 소탕 = `ui/skill/sweep.webp` · 미션 = `ui/mission/<종류>.webp` · 버프 = `buffs/goldRush.png`
- 편지함 깜짝 선물 줄 = `ui/dlg/gift.webp`
- 출석부 보상 칸 = 젤리 · 요정 가루 · 가속기 · 요정 알 · 만능 조각 그림 그대로
- 젤리 부족 창의 팩 버튼 = 상점 젤리 팩 그림(`shop/jelly_s.webp` 등)

## 남은 코드 아이콘(2026-11-24 사장님 "바꾸자")
업데이트 내용 창 · 미션 칸 제목·보상 표시 · 일일 보상 창 · 스타터 안내 창 · 알림 설정 줄 — 이미 있는 그림으로 바꾸고,
새로 필요한 4개(미션 · 즐길 거리 · 알림 · 방해 금지)는 `docs/art_prompts_icons_1124.html`(시트 1장).
