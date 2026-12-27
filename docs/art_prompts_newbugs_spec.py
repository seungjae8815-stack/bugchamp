"""새 곤충 10종 — 1차 그림 19장(2026-12-27 사장님 "새곤충 10종 만들자").

    python docs/art_prompts_newbugs_spec.py
    python packages/app/tool/make_prompt_page.py docs/art_prompts_newbugs.json docs/art_prompts_newbugs.html

- 형식은 암컷 그림(art_prompts_female_spec.py)과 같다: 가로 3자세 한 장(대기 · 공격 · 피격), 첫 첨부 = 화풍(일부러 다른 생물),
  두 번째 첨부 = 실물 사진(위키미디어 공용·iNaturalist 의 공개 라이선스 — 출처는 카드에).
- 물방개·비단벌레는 암수 겉모습이 거의 같아 암컷 카드가 없다(암컷은 수컷 그림으로 내려간다).
- 알·유충·번데기는 id 앞머리(rhino_·stag_·chafer_)로 기존 계열 그림을 쓴다. 물방개만 애벌레가 전혀 달라 따로 한 장.
- 2차(1차 그림을 받은 뒤): 위에서 본 모습 10 · 프로필 그림 10 — 1차 그림을 기준으로 붙여야 색이 맞는다.
- 사진 고르기: D:/dev/tmp/newbugs/pick.json(저장소 밖 — 페이지 안에 그림으로 들어간다).
"""

import json
import sys
from pathlib import Path

SRC = Path("D:/dev/tmp/newbugs")
B = "../packages/app/assets/images/bugs/"
HORNET, STAG = "hornet_giant_adult_1.webp", "stag_dorcus_adult_1.webp"

AH = (
    "Use the first attached image only as the art style reference (painting style, eyes, outline, palette). "
    "Its subject is deliberately a different creature: copy only the brushwork, outline, lighting and palette, never its shape, pose or composition. "
    "Do NOT copy its anatomy. The second attached image is a real photo for anatomy reference: follow its body "
    "shape and colours, but where it differs from the description below, the description wins. "
)
TAIL = (
    " Cozy naturalist cartoon, semi-realistic stylized, soft warm golden-hour lighting, gentle rim light, hand-painted "
    "storybook texture, clean readable silhouette, mobile game art, crisp high detail, no text, no watermark. Leave a clear "
    "empty margin around every pose: horn tips, mandible tips, antennae, legs and wings must be fully inside the picture, "
    "nothing touching or cut off by the image edges. Wide 3:1 image."
)
AR = (
    " Anatomy rules: exactly six legs (three on the near side, three partly hidden on the far side), correct antennae "
    "for this species, no extra horns or spikes. Three poses in one horizontal row, identical creature at identical "
    "size standing on the same ground line, strict side profile facing right, evenly spaced with wide even gaps, no "
    "dividing lines, no panel borders, no numbers, no labels, no words anywhere, plain flat pale sage-green background; left: standing "
    "idle, weight settled, all legs planted, calm ready stance; center: {c}; right: recoiling from a heavy hit, "
    "knocked backward and tilted up, legs buckling underneath, head thrown back, off balance, still seen from the side (NOT belly-up)."
) + TAIL
GRIP = "lunging seize, {x} thrown wide open and reaching out to clamp, front of the body reared up"
STRIKE = "charging strike, body pitched low and thrust forward, {x} driving straight ahead, rear legs kicking off the ground"
TOSS = "heaving throw, {x} scooping upward, front of the body lifted high, rear legs braced and coiled"

# (제목, 파일, 화풍 기준, 설명, 공격 자세, 카드 메모)
CARDS = [
    ("헤라클레스장수풍뎅이 수컷", "rhino_hercules", HORNET,
     "a MALE Hercules beetle (Dynastes hercules): one very long black horn growing FORWARD from the pronotum, almost as long as the rest of the "
     "body, gently curved downward at the tip, with short golden-orange hair along its underside and one small tooth on each side; below it a "
     "shorter black horn curving UPWARD from the head with small teeth on its upper edge, so the two horns close like pliers; elytra OLIVE-YELLOW "
     "with scattered small black spots; pronotum and head glossy black; short elbowed antennae.",
     TOSS.format(x="the long upper horn and the lower head horn"),
     "위 뿔(긴 것)은 앞가슴에서, 아래 뿔(짧은 것)은 머리에서 나온다. 딱지날개는 올리브빛 노란색에 검은 점."),
    ("코카서스장수풍뎅이 수컷", "rhino_caucasus", HORNET,
     "a MALE Caucasus beetle (Chalcosoma chiron): glossy black with a dark bronze-green metallic sheen over the whole body; exactly THREE long horns: "
     "two long smooth curved horns growing forward from the two shoulders of the pronotum, and one long horn curving up from the head between them "
     "(plus only a tiny blunt bump in the middle of the pronotum); smooth shiny elytra, long strong legs with sharp claws, short elbowed antennae.",
     STRIKE.format(x="all three horns"),
     "뿔 셋 = 어깨 양쪽 2개 + 머리 1개. 검은색에 청동빛 광택. 헤라클레스와 헷갈리지 않게 노란색이 없다."),
    ("코끼리장수풍뎅이 수컷", "rhino_elephas", HORNET,
     "a MALE elephant beetle (Megasoma elephas): very bulky heavy rounded body entirely covered in short velvety GOLDEN-BROWN hair (not glossy); one "
     "long thick black head horn curving upward and SPLIT into a small fork at the tip, plus two short pointed black cone horns on the front corners "
     "of the pronotum; long sturdy black legs, short elbowed antennae.",
     GRIP.format(x="the long forked head horn and strong front legs"),
     "온몸이 짧은 황갈색 털(벨벳). 머리 뿔 끝이 둘로 갈라진다. 가장 무겁고 둥근 몸."),
    ("기라파톱사슴벌레 수컷", "stag_giraffa", HORNET,
     "a MALE giraffe stag beetle (Prosopocoilus giraffa): glossy black slender flattened body; EXTREMELY long, nearly straight, slim mandibles about as "
     "long as the whole rest of the body, with several small inner teeth, one bigger inner tooth near the middle and a little fork at the tips; wide "
     "head, short elbowed antennae with a small comb-like club.",
     GRIP.format(x="extremely long mandibles"),
     "큰턱이 몸길이만큼 길고 거의 곧다. 검은 광택. 턱 끝이 잘리지 않게 여백 필수."),
    ("무지개사슴벌레 수컷", "stag_rainbow", HORNET,
     "a MALE rainbow stag beetle (Phalacrognathus muelleri): brilliant mirror-like METALLIC shell, emerald green shifting to copper-red and gold along the "
     "elytra and pronotum; two medium-length mandibles that curve UPWARD like a pair of small tusks and split at the tips, metallic copper-green; "
     "smooth rounded body, short elbowed antennae with a small club.",
     TOSS.format(x="upturned mandibles"),
     "초록 → 구릿빛 붉은색 금속 광택. 큰턱이 위로 휘어 올라간다."),
    ("골리앗꽃무지 수컷", "chafer_goliath", HORNET,
     "a MALE Goliath beetle (Goliathus goliatus): big heavy broad flower chafer; pronotum chalk WHITE with bold thick black lengthwise stripes; elytra "
     "velvety dark maroon-brown with a thin white edge near the shoulders; white head with a short black Y-shaped forked horn at the front; thick "
     "black legs, short elbowed antennae.",
     STRIKE.format(x="the short Y-shaped head horn"),
     "흰 앞가슴에 굵은 검은 세로 줄 · 벨벳 같은 짙은 밤색 딱지날개 · 머리 앞 짧은 Y자 뿔."),
    ("물방개", "diving_beetle", HORNET,
     "a predaceous diving beetle (Cybister chinensis): smooth streamlined flat OVAL body like a polished pebble, glossy dark olive-green to black-green, "
     "with a clear yellow-brown band running all along the outer edge of the pronotum and elytra; short yellowish front legs with round suction pads, "
     "long powerful oar-like HIND legs with a fringe of golden swimming hairs; short thin thread antennae; no horn, no big jaws.",
     GRIP.format(x="front legs with round suction pads"),
     "매끈한 타원 몸 · 가장자리 노란 테두리 · 노처럼 넓적하고 털 난 뒷다리. 암수 공용(암컷 카드 없음)."),
    ("비단벌레", "jewel_beetle", HORNET,
     "a Japanese jewel beetle (Chrysochroa fulgidissima): slender bullet-shaped body tapering to a pointed rear; brilliant metallic EMERALD GREEN shell "
     "with two broad lengthwise purple-red metallic stripes along the elytra and pronotum; large dark eyes, short saw-toothed thread antennae, slim "
     "metallic green legs; no horn, no big jaws.",
     TOSS.format(x="the blunt armoured head"),
     "금속 초록 바탕에 붉은 보라 세로 줄 두 개 · 뒤로 갈수록 뾰족한 탄환 모양. 암수 공용(암컷 카드 없음)."),
    ("왕귀뚜라미 수컷", "cricket_field", STAG,
     "a MALE emma field cricket (Teleogryllus emma): glossy dark brown to black-brown stocky cricket, big round shiny head with a pale yellow eyebrow-like "
     "stripe above each eye, short wide wrinkled wings lying flat on the back, very long thin thread antennae longer than the body, thick strong "
     "jumping hind legs with spines, two short tail filaments (cerci), NO ovipositor.",
     STRIKE.format(x="the big round head and open jaws"),
     "둥글고 반들거리는 큰 머리 · 눈 위 노란 눈썹 무늬 · 긴 실 더듬이 · 굵은 뒷다리."),
    ("뿔소똥구리 수컷", "dung_horned", HORNET,
     "a MALE horned dung beetle (Copris ochus): short, very round and domed glossy black body; ONE long slim horn curving backward and up from the front of "
     "the head; pronotum steeply cut at the front with four blunt bumps; elytra with clear lengthwise grooves; wide flat shovel-like toothed front "
     "legs; tiny elbowed antennae with a small club. No dung ball in the picture.",
     TOSS.format(x="the long curved head horn"),
     "동그랗고 볼록한 검은 몸 · 머리 뿔 하나 · 삽 같은 앞다리. 똥 구슬은 그리지 않는다."),
    # ── 암컷 8종 ──
    ("헤라클레스장수풍뎅이 암컷", "rhino_hercules_female", HORNET,
     "a FEMALE Hercules beetle (Dynastes hercules): NO horns at all, stout rounded oval body, dull dark brown-black, front half of the body and elytra "
     "covered with rough texture and short reddish-brown hairs, only the rear third of the elytra showing a little olive-yellow with dark spots, "
     "small flat head, strong toothed digging front legs.",
     TOSS.format(x="flat hornless head"),
     "뿔이 전혀 없다. 어두운 갈색에 짧은 털, 딱지날개 뒤쪽만 올리브색이 조금."),
    ("코카서스장수풍뎅이 암컷", "rhino_caucasus_female", HORNET,
     "a FEMALE Caucasus beetle (Chalcosoma chiron): NO horns at all, stout oval body, dull black-brown, rough finely wrinkled elytra covered with very short "
     "brown velvety hairs, small flat head, strong toothed digging front legs.",
     STRIKE.format(x="flat hornless head"),
     "뿔이 전혀 없다. 광택 없는 흑갈색, 거친 딱지날개."),
    ("코끼리장수풍뎅이 암컷", "rhino_elephas_female", HORNET,
     "a FEMALE elephant beetle (Megasoma elephas): NO horns at all, very bulky rounded body, black rough pronotum without hair, elytra covered with short "
     "golden-brown velvety hair, small flat head, thick toothed digging front legs.",
     GRIP.format(x="strong front legs"),
     "뿔이 없다. 앞가슴은 털 없는 거친 검은색, 딱지날개만 황갈색 털."),
    ("기라파톱사슴벌레 암컷", "stag_giraffa_female", HORNET,
     "a FEMALE giraffe stag beetle (Prosopocoilus giraffa): glossy black compact oval body, small head, VERY SHORT stubby mandibles (NOT long jaws), smooth "
     "shiny elytra, short elbowed antennae with a small club.",
     GRIP.format(x="short stubby mandibles"),
     "긴 큰턱이 없다. 작고 매끈한 검은 타원 몸."),
    ("무지개사슴벌레 암컷", "stag_rainbow_female", HORNET,
     "a FEMALE rainbow stag beetle (Phalacrognathus muelleri): brilliant mirror-like metallic emerald green shell shifting to copper-red and gold, rounded oval "
     "body, small head, VERY SHORT stubby dark mandibles (NOT the upturned tusks of the male), short elbowed antennae.",
     TOSS.format(x="short stubby mandibles"),
     "색은 수컷처럼 화려하지만 위로 휜 큰턱이 없다."),
    ("골리앗꽃무지 암컷", "chafer_goliath_female", HORNET,
     "a FEMALE Goliath beetle (Goliathus goliatus): big broad flower chafer; pronotum chalk white with bold thick black lengthwise stripes; elytra dark "
     "maroon-brown and slightly glossier than the male's; head with NO horn, only a flat wedge-shaped shovel-like front edge; thick black legs with "
     "toothed digging front legs.",
     STRIKE.format(x="flat wedge-shaped head"),
     "Y자 뿔이 없고 머리 앞이 납작한 쐐기 모양."),
    ("왕귀뚜라미 암컷", "cricket_field_female", STAG,
     "a FEMALE emma field cricket (Teleogryllus emma): glossy dark brown stocky cricket, big round shiny head with a pale yellow eyebrow-like stripe above each "
     "eye, a LONG thin straight needle-like ovipositor projecting backward from the rear (almost as long as the body), smooth straight-veined wings, "
     "very long thin thread antennae, thick spiny jumping hind legs, two short tail filaments (cerci).",
     STRIKE.format(x="the big round head and open jaws"),
     "꽁무니에 바늘처럼 긴 산란관이 뻗는다."),
    ("뿔소똥구리 암컷", "dung_horned_female", HORNET,
     "a FEMALE horned dung beetle (Copris ochus): short, very round and domed glossy black body; NO long horn, only a tiny short blunt bump on the head; "
     "pronotum smooth and rounded with a low ridge; elytra with clear lengthwise grooves; wide flat shovel-like toothed front legs. No dung ball.",
     TOSS.format(x="flat shovel-like head"),
     "긴 뿔이 없고 작은 혹만 있다."),
]
PHOTOS = json.loads((SRC / "pick.json").read_text(encoding="utf-8"))  # 파일 → photo · photoNote · photoCredit

items = []
for title, file, ref, desc, pose, note in CARDS:
    it = dict(title=title, file=file, ref=B + ref, note=note,
              prompt=AH + "Character pose sheet of the same insect: " + desc + AR.format(c=pose))
    if file in PHOTOS:
        it.update(PHOTOS[file])
    else:
        it["prompt"] = it["prompt"].replace(
            "The second attached image is a real photo for anatomy reference: follow its body shape and colours, but where it differs "
            "from the description below, the description wins. ", "")
        it["note"] += " (맞는 사진을 못 찾아 글로만 설명 — 사진 없이 뽑는다)"
    items.append(it)

items.append(dict(
    title="물방개 알 · 유충 · 번데기", file="diving_beetle_stages", ref=B + "stage_scarab_larva.png",
    note="왼쪽부터 알 · 유충 · 번데기. 유충은 물속의 길쭉한 사냥꾼이라 굼벵이와 전혀 다르다.",
    prompt="Use the attached image only as the art style reference (painting style, outline, palette). Do NOT copy its subject. Three separate pictures of the life "
    "stages of a predaceous diving beetle (Cybister) in one horizontal row, evenly spaced with wide even gaps, similar visual size, plain flat pale "
    "sage-green background, no dividing lines, no numbers, no labels; left: EGG - one single long smooth cream-yellow sausage-shaped egg; center: LARVA - a "
    "long slender yellow-brown segmented water predator, strict side profile facing right, flat head with two long thin curved sickle jaws, six thin legs "
    "with fine hairs, body tapering to a narrow tail with a hair fringe, slightly arched; right: PUPA - a pale creamy-white soft beetle pupa resting on "
    "its back, folded legs and short wing pads visible, rounded oval shape." + TAIL,
))
spec = dict(
    title="새 곤충 10종 — 1차 19장",
    saveDir=r"C:\Users\김승재\Downloads\새곤충",
    intro="1~10 = 새 곤충 기본 그림(급한 것 먼저) · 11~18 = 암컷 · 19 = 물방개 알·유충·번데기. 한 장에 자세 3개(대기 · 공격 · 피격)가 가로로 들어갑니다. "
    "첫 그림 = 화풍 기준(일부러 다른 생물), 두 번째 = 실물 사진. 받은 그림은 파일명 그대로 저장해 주세요. "
    "위에서 본 모습 10장과 프로필 그림은 1~10번 그림을 받은 뒤 그 그림을 기준으로 다시 드립니다.",
    items=items,
)
out = Path(__file__).with_name("art_prompts_newbugs.json")
out.write_text(json.dumps(spec, ensure_ascii=False, indent=1), encoding="utf-8")
sys.stdout.reconfigure(encoding="utf-8")
print(len(items), "장 →", out, "· 사진 없는 카드:", [i["file"] for i in items if "photo" not in i])
