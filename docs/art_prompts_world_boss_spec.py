"""월드 보스 그림 6장(2026-12-27 사장님 확정).

    python docs/art_prompts_world_boss_spec.py
    python packages/app/tool/make_prompt_page.py docs/art_prompts_world_boss.json docs/art_prompts_world_boss.html
"""

import json
from pathlib import Path

A = "packages/app/assets/images/"
STYLE = (
    "Use the attached image only as the art style reference (painting style, outline, lighting). Its subject is a different creature: "
    "do NOT copy its shape, pose or colours. "
)
BOSS = (
    " Exactly six legs, anatomy of a real insect, no human features, no weapons, no armour. ONE creature only, full body, three-quarter front "
    "view facing left, towering heroic idle pose seen slightly from below, huge and majestic rather than scary. Cozy naturalist cartoon, "
    "semi-realistic stylized, hand-painted storybook texture, warm rim light, thick clean dark-brown outline, clean readable silhouette, "
    "mobile game boss art, crisp high detail. Flat solid sage green background (#9CAF88) everywhere, no ground, no shadow on the background, "
    "no glow spilling onto the background. Leave a clear empty margin on all four sides: nothing touches or is cut off by the image edges. "
    "No text, no watermark. Square image."
)
BOSSES = [
    ("수정껍질 거대풍뎅이", "wb_crystal", "e10", "가장 먼저 나올 수 있는 보스 중 하나. 등에 수정이 돋은 둥근 풍뎅이.",
     "a colossal ancient scarab beetle whose dome-shaped shell has grown large clusters of translucent aqua-blue and violet crystals, short sturdy "
     "legs, small fan-shaped antennae, gentle glowing amber eyes, tiny moss patches between the crystals"),
    ("폭풍날개 산누에나방", "wb_storm", "n10", "날개를 편 나방. 날개 무늬가 번개 구름처럼 보인다.",
     "a colossal silk moth with four wide open wings, both pairs of wings fully visible, deep indigo wings with storm-cloud swirls, thin golden "
     "lightning-shaped veins and one large pale moon eyespot on each wing, thick cream-white fluffy body, large feathery golden antennae"),
    ("가시숲 사마귀 여왕", "wb_thorn", "h10", "가시덤불을 두른 사마귀. 앞다리 낫 2개.",
     "a colossal queen praying mantis, body of dark green bark-like texture with curved rose thorns along the back and forelegs, two raptorial "
     "forelegs folded and raised, four slender walking legs, wings folded like layered leaves, a natural crown of small red flowers and thorns growing from the head"),
    ("용암뿔 장수풍뎅이", "wb_magma", "x10", "검은 돌 껍질 틈으로 용암빛. 뿔 끝이 주황색.",
     "a colossal male rhinoceros beetle made of cracked black volcanic rock, glowing orange lava lines in the cracks of its shell, one large "
     "forked head horn with a bright orange molten tip and one short horn on the pronotum, heavy powerful legs, ember-orange eyes"),
]

items = [
    {
        "title": f"보스 — {t}",
        "file": f,
        "ref": f"../{A}bosses/{ref}.webp",
        "note": f"{note} 화면 위쪽에 크게 보인다(ui/{f}).",
        "prompt": f"{STYLE}Game boss illustration: {d}.{BOSS}",
    }
    for t, f, ref, note, d in BOSSES
]
items.append({
    "title": "배경 — 보스 결전지",
    "file": "wb_bg",
    "ref": f"../{A}ui/kotk_bg.webp",
    "note": "세로 배경(ui/wb_bg). 위쪽 1/3 에 보스가 서고 아래는 카드가 덮는다.",
    "prompt": "Use the attached image only as the art style reference. Do NOT copy its composition. Vertical mobile game background, no creatures and no "
              "people: a wide ancient forest clearing at dusk, giant mossy roots and broken stone pillars framing the left and right edges, an open flat "
              "stone platform in the upper-middle area lit by a warm golden beam of light, drifting fireflies, dark calm muted lower half with very low detail so "
              "that panels can be placed on top. Cozy naturalist storybook painting, deep browns, moss green and ember orange. No text, no watermark, no "
              "frame. Tall 9:16 image.",
})
items.append({
    "title": "아이콘 4개 (한 장)",
    "file": "sheet_world_boss",
    "ref": f"../{A}materials/jelly.webp",
    "note": "자를 순서: top-left = 월드 보스 입구 (ui/icon/world_boss) · top-right = 공격 (ui/icon/wb_attack) · bottom-left = 닫힌 상자 (ui/icon/wb_box) · bottom-right = 열린 상자 (ui/icon/wb_box_open). 어두운 바탕에 22~42px.",
    "prompt": "Use the attached image only as the art style reference. Do NOT copy its subject. Make a sprite sheet of 4 separate small game icons, four icons in a "
              "2x2 grid (top row 2, bottom row 2). These icons will be shown small (about 22 to 42 pixels) on a dark background: very simple bold shapes, minimal inner "
              "detail, bright saturated colors. top-left: \"World boss\": the front view of a big round beetle head with one large forked horn and two glowing orange eyes; "
              "top-right: \"Attack\": a bold curved beetle horn striking a chunky yellow impact star; bottom-left: \"Shared chest closed\": a chunky closed "
              "wooden treasure chest with honey-gold bands and a small leaf-shaped lock; bottom-right: \"Shared chest open\": the same chest with the lid open and "
              "warm golden light and three round gold coins visible inside. Every icon is fully separate with wide empty space around it, nothing touches or "
              "crosses the center lines. Thick clean dark-brown outlines, soft glossy cel shading, same light from the top-left. No glow around the icons. Flat solid "
              "sage green background (#9CAF88) everywhere, no gradient, no shadow on the background. No text, no letters, no numbers, no watermark, no frames "
              "around the cells. Square image.",
})
out = {
    "title": "월드 보스 — 그림 6장",
    "saveDir": "C:\\Users\\김승재\\Downloads\\월드보스",
    "intro": "보스 4장 · 배경 1장 · 아이콘 시트 1장(4개). 보스 1번을 먼저 뽑아 보여 주시면 화풍을 확인합니다. 배경 초록은 색으로 지웁니다.",
    "items": items,
}
Path("docs/art_prompts_world_boss.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
