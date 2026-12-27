"""새 곤충 10종 — 2차 그림(2026-12-27): 결투장용 위에서 본 모습 10장.

    python docs/art_prompts_newbugs2_spec.py
    python packages/app/tool/make_prompt_page.py docs/art_prompts_newbugs2.json docs/art_prompts_newbugs2.html

기준 그림 = 1차로 받은 옆모습(앱에 들어간 `{id}_adult.webp`) — 색·뿔 모양을 맞춘다. 문구는 art_prompts_duel.md 와 같다.
"""

import json
from pathlib import Path

B = "../packages/app/assets/images/bugs/"
BUGS = [
    ("rhino_hercules", "헤라클레스장수풍뎅이", "hercules beetle: one very long forward-pointing black thorax horn over a shorter head horn, olive-yellow wing cases with small dark spots"),
    ("rhino_caucasus", "코카서스장수풍뎅이", "caucasus beetle: glossy dark bronze-black body, two long curved horns from the thorax and one head horn"),
    ("rhino_elephas", "코끼리장수풍뎅이", "elephant beetle: tan velvety body, one long forked head horn and two short thorax horns"),
    ("stag_giraffa", "기라파톱사슴벌레", "giraffa stag beetle: slender black body, extremely long straight toothed mandibles"),
    ("stag_rainbow", "무지개사슴벌레", "rainbow stag beetle: mirror-like green, gold and red iridescent shell, two upward-curving bronze mandibles"),
    ("chafer_goliath", "골리앗꽃무지", "goliath beetle: velvety dark red wing cases, white pronotum with bold black stripes, short forked black horn on the white head"),
    ("diving_beetle", "물방개", "diving beetle: smooth oval dark olive-green shell with a yellow-orange rim, long fringed swimming hind legs"),
    ("jewel_beetle", "비단벌레", "jewel beetle: slender bullet-shaped metallic green body with two red-copper stripes running along the back, big blue-ringed eyes"),
    ("cricket_field", "왕귀뚜라미", "field cricket: dark brown body, round black head, long thin antennae, big folded hind legs, two tail cerci"),
    ("dung_horned", "뿔소똥구리", "horned dung beetle: round glossy black body with grooved wing cases, one long backward-curving head horn"),
]
DUEL = (
    "Use the attached side-view image as the EXACT reference for this insect's colors, markings and horn/jaw shape. Do NOT redesign. {d}, dorsal view, flat "
    "orthographic bird's-eye view with the camera pointing straight down from directly above, like a pinned entomology specimen photographed from above, no "
    "perspective, no foreshortening, no horizon, no ground plane, the body perfectly bilaterally symmetric, head at the top edge and abdomen at the bottom edge. "
    "Exactly six legs, three on each side. The horn, mandibles and antennae keep the same length and proportion to the body as in the reference side view, do NOT "
    "shorten or lengthen them because of the top-down angle. Mid-air falling pose: the six legs pulled slightly in toward the body, antennae swept back, a single "
    "insect centered with a clear empty margin on all sides, no shadow, plain flat pale sage-green background for easy cutout. Cozy naturalist cartoon, "
    "semi-realistic stylized, soft warm lighting, gentle rim light, hand-painted storybook texture, clean dark outline, clean readable silhouette, mobile game "
    "art, crisp high detail, no text, no labels, no watermark. Square image."
)
items = [
    {
        "title": f"위에서 본 모습 — {ko}",
        "file": f"duel_{i}",
        "ref": f"{B}{i}_adult.webp",
        "note": "결투장에서 쓰는 그림. 머리가 위쪽, 좌우 대칭이어야 합니다.",
        "prompt": DUEL.format(d=d),
    }
    for i, ko, d in BUGS
]


Path("docs/art_prompts_newbugs2.json").write_text(
    json.dumps(
        {
            "title": "새 곤충 2차 — 위에서 본 모습 10장",
            "saveDir": "C:\\Users\\김승재\\Downloads\\새곤충2",
            "intro": "1~10 = 결투장에서 쓰는 위에서 본 모습(기준 그림 = 방금 주신 옆모습). 파일명 그대로 저장해 주세요. "
            "저장할 때 '페이지 저장'이 아니라 그림에서 '이미지 다운로드'를 눌러야 .png/.jpg/.webp 로 저장됩니다.",
            "items": items,
        },
        ensure_ascii=False,
        indent=1,
    ),
    encoding="utf-8",
)
