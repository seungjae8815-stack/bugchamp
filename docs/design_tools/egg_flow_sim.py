"""알 흐름 개편 검토용 시뮬 — 드롭 예산 · 자동 부화 · 보스 뽑기 알(docs/_proposal_egg_flow.md).

실데이터(species.json · pets.json)를 읽고 1분 단위로 60일을 돈다. 설계 검토용 간이 모델이다(자릿수로 본다).

모델:
- 알은 **시간 기준**으로 들어온다: 켜 둔 동안 시간당 on개 · 꺼 둔 동안 시간당 off개(마지막 접속 뒤 8시간까지) × 곤충 감각 배율.
  도감에서 발견한 종이 EARLY_HELD 종이 될 때까지는 켜 둔 동안 EARLY_MULT 배(신규 유저 첫 접속).
- 사냥터 보스 첫 처치 = 뽑기 표 알 1개(채집함이 차도 받는다). 보스 시각은 접속 시간 기준 표(절반 챙기는 유저, 하루 2시간)의
  난이도 끝 날짜 3.1·8.2·21.3·44.0일에 11마리씩 고르게.
- 채집함 50칸(알 + 부화한 곤충 + 종마다 남긴 1마리). 차면 야생 알은 버려진다.
- 부화기: 자동이면 비는 대로 넣고 끝나는 대로 꺼낸다. 순서 short(빠른 순)·fifo(얻은 순)·rare(귀한 순), boss_first 면 보스 알이 맨 앞.
  손(manual)이면 접속했을 때만 넣고 꺼낸다(귀한 순 — 지금 유저). 계정의 처음 5번 부화는 최대 5분(pets.json beginnerHatch).
- 종마다 가장 귀한 1마리를 남기고 나머지는 접속했을 때 먹인다(양분 feed). 전설 = 양분 1024 또는 전설 희귀도 곤충 부화.

사용: python -I docs/design_tools/egg_flow_sim.py
"""
import json
import os
import random
import sys

sys.stdout.reconfigure(encoding="utf-8")
DATA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../packages/app/assets/data")
pets = json.load(open(f"{DATA}/pets.json", encoding="utf-8"))
species = json.load(open(f"{DATA}/species.json", encoding="utf-8"))
species = species if isinstance(species, list) else species["species"]

GRADES = ["common", "uncommon", "rare", "epic", "legendary"]
WILD = pets["bugRarity"]["wildWeights"]
GACHA = pets["bugRarity"]["gachaWeights"]
HM = pets["bugRarity"].get("hatchTierMult", [1, 1, 1, 1])  # 가 본 최고 난이도마다 부화 시간 배율
WILD_TIERS = [WILD] + pets["bugRarity"].get("wildWeightsByTier", [])  # 난이도마다(2026-12-27)
FEED = pets["bugRarity"]["feed"]
WORTH = pets["bugRarity"]["worth"]
HATCH = [pets["incubateDurationsSec"][g] // 60 for g in GRADES]
BEGIN_N = pets["beginnerHatch"]["count"]
BEGIN_MIN = pets["beginnerHatch"]["maxSec"] // 60
NSP = sum(1 for s in species if not s.get("wildFromTier"))  # 처음 20종(새 종은 보통부터 — 이 모델 밖)
BOX = 50
DAY = 1440
DAYS = 60
OFF_CAP = 480  # 방치 상한 8시간
EARLY_HELD = 10
EARLY_MULT = 4
TIER_END_DAYS = [3.1, 8.2, 21.3, 44.0]  # CLAUDE.md §2.4 접속 시간 기준 표(절반 챙김)

# 접속 시간대(분): 가벼운 유저 = 아침 10분 + 저녁 2시간 · 오래 켜 두는 유저 = 아침 10분 + 8시간.
PROFILES = {"가벼운": [(480, 490), (1200, 1320)], "오래": [(480, 490), (840, 1320)]}


def boss_times(profile):
    """보스 첫 처치 시각(분) 44개 — 난이도 구간마다 11마리를 고르게, 그날 저녁 접속 시작 시각에."""
    out, start = [], 0.0
    eve = PROFILES[profile][-1][0]
    for end in TIER_END_DAYS:
        for k in range(11):
            d = start + (end - start) * (k + 1) / 11
            out.append(int(d) * DAY + eve + 5 + k)
        start = end
    return sorted(out)


def sim(profile="가벼운", on=10.0, off=1.2, find=1.0, slots=1, auto=True, order="fifo",
        boss=True, boss_first=True, early=True, autofeed=False, tiers=False, wish=0.0, seed=1):
    rng = random.Random(seed)
    win = PROFILES[profile]
    eggs = []      # [rarity, species, 얻은 분, 보스 알?]
    hatching = []  # [끝나는 분, rarity, species, 얻은 분, 보스 알?]
    pending = []   # 부화했지만 아직 정리 전(칸 차지)
    keep = [-1] * NSP
    nut = [0] * NSP
    legend_at = [None] * NSP
    seen = set()
    found = set()  # 알로라도 얻어 본 종(도감 발견) — 줄지 않는다
    bosses = boss_times(profile) if boss else []
    bi = 0
    got = lost = hatched = idle = placed = 0
    boss_wait = []
    snap = {}
    last_on = -10**9

    def used():
        return len(eggs) + len(hatching) + len(pending) + sum(k >= 0 for k in keep)

    def take(r, s, t):
        if keep[s] < 0:
            keep[s] = r
            nut[s] += WORTH[r]
        elif r > keep[s]:
            nut[s] += WORTH[r] - WORTH[keep[s]] + FEED[keep[s]]
            keep[s] = r
        else:
            nut[s] += FEED[r]
        if (keep[s] == 4 or nut[s] >= WORTH[4]) and legend_at[s] is None:
            legend_at[s] = t / DAY

    def wild_species():
        # 찾는 곤충(wildWishChance) — 아직 전설이 아닌 첫 종을 정해 두고, 전설이 되면 다음 종으로 바꾼다.
        if wish and rng.random() < wish:
            return next((i for i, x in enumerate(legend_at) if x is None), 0)
        return rng.randrange(NSP)

    def pick():
        if boss_first:
            bs = [i for i, e in enumerate(eggs) if e[3]]
            if bs:
                return eggs.pop(min(bs, key=lambda i: eggs[i][2]))
        if order == "short":
            i = min(range(len(eggs)), key=lambda i: (eggs[i][0], eggs[i][2]))
        elif order == "rare":
            i = max(range(len(eggs)), key=lambda i: (eggs[i][0], -eggs[i][2]))
        else:
            i = min(range(len(eggs)), key=lambda i: eggs[i][2])
        return eggs.pop(i)

    for t in range(DAYS * DAY):
        m = t % DAY
        online = any(a <= m < b for a, b in win)
        if online:
            last_on = t
        # 야생 알
        if online:
            rate = on * find * (EARLY_MULT if early and len(found) < EARLY_HELD else 1) / 60
        else:
            rate = off * find / 60 if t - last_on <= OFF_CAP else 0
        if rng.random() < rate:
            if used() < BOX:
                got += 1
                tier = sum(t / DAY >= e for e in TIER_END_DAYS[:len(WILD_TIERS) - 1]) if tiers else 0
                eggs.append([rng.choices(range(5), weights=WILD_TIERS[tier])[0], wild_species(), t, False])
                found.add(eggs[-1][1])
            else:
                lost += 1
        # 보스 뽑기 알(칸이 차도 받는다)
        while bi < len(bosses) and bosses[bi] <= t:
            eggs.append([rng.choices(range(5), weights=GACHA)[0], rng.randrange(NSP), t, True])
            found.add(eggs[-1][1])
            bi += 1
        act = auto or online
        if act:
            done = [h for h in hatching if h[0] <= t]
            hatching = [h for h in hatching if h[0] > t]
            for _, r, s, t0, b in done:
                hatched += 1
                seen.add(s)
                if b:
                    boss_wait.append((t - t0) / 60)
                if autofeed:
                    take(r, s, t)
                else:
                    pending.append((r, s))
        if online and pending:  # 접속하면 한 번에 정리
            for r, s in pending:
                take(r, s, t)
            pending = []
        if act:
            while len(hatching) < slots and eggs:
                e = pick() if auto else eggs.pop(max(range(len(eggs)), key=lambda i: eggs[i][0]))
                dur = HATCH[e[0]]
                if tiers:
                    dur *= HM[sum(t / DAY >= x for x in TIER_END_DAYS[:3])]
                if placed < BEGIN_N:
                    dur = min(dur, BEGIN_MIN)
                placed += 1
                hatching.append([t + dur, e[0], e[1], e[2], e[3]])
        idle += slots - len(hatching)
        if t + 1 in (DAY, 7 * DAY, 30 * DAY):
            snap[(t + 1) // DAY] = (hatched, len(seen), sum(x is not None for x in legend_at))
    L = sorted(x for x in legend_at if x is not None)
    return {
        "got": got / DAYS, "lost": lost / max(1, got + lost) * 100, "hpd": hatched / DAYS,
        "idle": idle / (DAYS * DAY * slots) * 100, "d1": snap[1][0], "sp1": snap[1][1], "d7": snap[7][0],
        "first": legend_at[0] if legend_at[0] is not None else DAYS, "leg30": snap[30][2], "leg60": len(L), "nut": sum(nut) / NSP,
        "bw": sum(boss_wait) / len(boss_wait) if boss_wait else 0,
        "bleft": sum(1 for e in eggs if e[3]) + sum(1 for h in hatching if h[4]),
    }


def show(title, rows, seeds=5):
    print(f"\n[{title}]")
    print(f"{'':40}받은알/일 버림% 부화/일 놂%  첫날부화 첫날종 7일부화 전설종30일 60일 양분/종 보스알대기h 못깐보스알")
    for name, kw in rows:
        rs = [sim(seed=s, **kw) for s in range(seeds)]
        a = lambda k: sum(r[k] for r in rs) / len(rs)
        print(f"{name:38} {a('got'):7.0f} {a('lost'):5.0f} {a('hpd'):7.1f} {a('idle'):4.0f} {a('d1'):8.0f} {a('sp1'):6.1f}"
              f" {a('d7'):7.0f} {a('leg30'):8.1f} {a('leg60'):5.1f} {a('nut'):8.0f} {a('bw'):9.1f} {a('bleft'):8.1f}")


if __name__ == "__main__":
    if "--tiers" in sys.argv:  # 난이도별 희귀도 표(wildWeightsByTier) 켬·끔 비교
        for prof in ("가벼운", "오래"):
            show(f"난이도별 희귀도 — {prof} 유저 · 빠른 순", [
                (f"감각 ×{f} · {n}칸 · " + ("난이도별" if tr else "쉬움 표 그대로"),
                 dict(profile=prof, order="short", find=f, slots=n, tiers=tr))
                for f, n in [(1, 1), (2, 3), (3, 5)] for tr in (False, True)
            ])
        sys.exit()
    if "--wish" in sys.argv:  # 찾는 곤충 확률 — 정해 둔 첫 종이 전설 희귀도가 되는 날 · 60일 전설 종 수
        for f, n in [(1, 1), (2, 3), (3, 5)]:
            for w in (0, 0.1, 0.15, 0.2, 0.3):
                rs = [sim(seed=s, order="short", find=f, slots=n, tiers=True, wish=w) for s in range(12)]
                a = lambda k: sum(r[k] for r in rs) / len(rs)
                print(f"감각 ×{f} · {n}칸 · 찾기 {w:.0%}: 첫 종 전설 {a('first'):4.1f}일 · 30일 {a('leg30'):4.1f}종 · 60일 {a('leg60'):4.1f}종 · 첫 주 발견 {a('sp1'):4.1f}종/첫날")
        sys.exit()
    NOW = dict(on=45, off=4.9, boss=False, early=False)
    show("지금 규칙(손으로 · 접속했을 때만 · 귀한 알부터) — 실제 유저는 이보다 낮다(2주에 5마리)", [
        ("지금 · 곤충 감각 ×1", dict(auto=False, **NOW)),
        ("지금 · 곤충 감각 ×6", dict(auto=False, find=6, **NOW)),
        ("지금 · ×1 · 5칸", dict(auto=False, slots=5, **NOW)),
    ])
    show("드롭 기준점 고르기 — 자동 1칸 · 빠른 순 · 보스 알 맨 앞", [
        (f"켜 둠 {a} · 꺼 둠 {b}", dict(order="short", on=a, off=b))
        for a, b in [(8, 1.0), (10, 1.2), (12, 1.5), (16, 2.0), (24, 3.0)]
    ], seeds=8)
    show("부화 순서 고르기 — 제안 드롭(켜 둠 10 · 꺼 둠 1.2) · 자동 1칸", [
        ("빠른 순 · 보스 알 맨 앞", dict(order="short")),
        ("얻은 순 · 보스 알 맨 앞", dict(order="fifo")),
        ("귀한 순 · 보스 알 맨 앞", dict(order="rare")),
        ("빠른 순 · 보스 알도 줄 서기", dict(order="short", boss_first=False)),
        ("얻은 순 · 보스 알도 줄 서기", dict(order="fifo", boss_first=False)),
    ], seeds=8)
    for prof in ("가벼운", "오래"):
        show(f"곤충 감각 × 부화기 칸 — {prof} 유저 · 빠른 순 · (정리 = 접속 때 / 자동)", [
            (f"감각 ×{f} · {n}칸" + (" · 자동 양분" if af else ""), dict(profile=prof, order="short", find=f, slots=n, autofeed=af))
            for f, n, af in [(1, 1, False), (1, 2, False), (2, 2, False), (3, 3, False), (3, 3, True), (3, 5, False), (3, 5, True)]
        ])
    show("신규 부스트 · 보스 알 빼 보기 — 자동 1칸 · 빠른 순", [
        ("제안 그대로", dict(order="short")),
        ("신규 부스트 없음", dict(order="short", early=False)),
        ("보스 알 없음", dict(order="short", boss=False)),
    ], seeds=8)
