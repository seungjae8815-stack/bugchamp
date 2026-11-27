# 1.0.29 출시 노트 · 공지 초안

> 초안(2026-11-24). 이 파일 하나에 A~D 를 모았다 — 지난 버전의 `_release_notes_*.txt` · `_appstore_whatsnew_*.txt` · `_notice_*.md` 세 파일 몫.
> 범위: 1.0.28(20260959) 이후 — 오늘 할 일 · 추출·양분 통 · 연구소(가지 보너스·주간 주제·영감·교리·공명·키스톤) · 심연 연구 즉시 완료 ·
> 출석부·출석 패스 · 상점(오늘의 무료 선물·첫 결제 선물·난이도 진입 기념·성장 기금·젤리 저금통) · 젤리 부족 창 바로 구매 · 왕중왕전 대진표 그림 · 아이콘·창 그림.
> **서버 변경 있음 — 운영 서버를 앱보다 먼저(같은 날) + 강제 업데이트(`MIN_SAVE_FEAT` 31)**, 새 SQL 없음(`docs/_checklist_1.0.29.md`).
> 유저에게 불리한 변경: **심연 연구 높은 레벨 시간이 길어짐**(레벨마다 ×1.3 → ×1.6, 대신 젤리 즉시 완료) · 교리 바꾸기 4시간 대기 — 공지(C)에 적었다.
> 빌드 번호·출시일·공지 종료일은 정해지지 않아 `[ ]` 로 비워 두었다.

---

## A. Google Play — 새로운 기능

- 붙여넣기: 아래 코드 블록 안의 세 태그 블록을 **통째로** Play Console 한 칸에.
- 한도: 지난 출시 노트(1.0.27·1.0.28)의 머리말은 **"500자는 세 언어 합계(태그 포함, 줄바꿈 2자)"** 라고 적고 있다. 이번 요청은 "언어별 500자"였다 —
  둘 다 만족하도록 **합계 500자 안**으로 썼다(맨 아래 "확인 필요" 1번).
- 글자 수(손으로 셈 — 붙여넣기 전에 아래 명령으로 한 번 더 확인):
  - 한국어 블록 120자 · 영어 블록 206자 · 일본어 블록 117자(태그 포함, 줄바꿈 제외)
  - 줄바꿈 26개 × 2 = 52 → **합계 495자**(지난 버전과 같은 계산법. 제목의 그림 글자를 2자로 세는 곳이면 498자)
- 재계산:
  `python -c "import io;s=io.open('docs/_release_notes_1.0.29.md',encoding='utf-8').read();b=s[s.index(chr(10)+'<ko-KR>')+1:s.index('</ja-JP>'+chr(10))+8];print(len(b)+b.count(chr(10)))"`

```
<ko-KR>
📅 출석부·연구소 업데이트

• 출석부: 28번 한 바퀴, 마감 없음
• 오늘 할 일: 매일 보상을 한곳에서
• 추출로 희귀도·등급 올리기
• 연구소 교리·키스톤
• 첫 스킬 무료, 상점 새 단장
</ko-KR>
<en-US>
📅 Attendance & Lab update

• Attendance: 28 check-ins, no deadline
• Today's To-Do: daily rewards
• Extract to raise rarity & grade
• Lab doctrines & keystones
• First skill free, new shop layout
</en-US>
<ja-JP>
📅 出席簿・研究所アップデート

• 出席簿：28回で1周、締め切りなし
• 今日のやること：毎日の報酬をまとめて
• 抽出で希少度・等級アップ
• 研究所に教え・キーストーン
• 最初のスキル無料、ショップ一新
</ja-JP>
```

---

## B. App Store — 이 버전의 새로운 기능

- 언어 표시(`[한국어]` 등)는 붙여 넣지 않는다 — 언어별 칸에 본문만.
- 지난 버전 규칙 그대로: 이모지 없음(불릿 `-` 만) · 다른 플랫폼 이름 없음 · "무료 젤리" 같은 표현 없음.
  그래서 여기서는 "오늘의 무료 선물"을 "매일 받는 선물", "스킬 무료 뽑기"를 "스킬 뽑기"로 풀어 썼다.
- **iOS 에 1.0.28 이 출시되지 않았으면** `docs/_appstore_whatsnew_1.0.28.txt` 의 줄을 각 언어 아래에 이어 붙인다.

[한국어]
```
출석부와 더 깊어진 연구소

- 출석부: 하루 한 번 출석해 보상을 받아요. 28번이 한 바퀴이고 마감이 없어서, 빠진 날이 있어도 손해가 없어요
- 오늘 할 일: 점심·저녁 보상, 미션, 스킬 뽑기, 보스 소탕을 한곳에서 줄마다 또는 한 번에 받아요
- 추출: 곤충을 추출해 종별 양분 통·정수 통에 모아 두고, 원할 때 희귀도와 등급을 올려요
- 연구소: 가지 보너스, 매주 바뀌는 연구 주제, 가끔 떠오르는 영감, 둘 중 하나를 고르는 갈림길 교리 10짝, 공명, 편의 기능을 여는 키스톤
- 심연 연구를 젤리로 바로 끝낼 수 있어요. 대신 높은 레벨일수록 연구 시간이 길어졌어요
- 상점: 매일 받는 선물, 첫 결제 선물, 새 난이도에 처음 들어서면 48시간 동안 젤리 팩 +30%, 성장 기금, 젤리 저금통, 출석 패스
- 젤리가 모자랄 때 그 창에서 바로 젤리 팩을 살 수 있어요
- 첫 스킬: 일반 스킬 하나를 무료로 골라 바로 열 수 있어요
- 상점을 묶음별로 정리하고, 요정·스킬 탭에서도 입문 패키지를 볼 수 있어요
- 왕중왕전 대진표를 가지 모양 그림으로 볼 수 있어요
- 홈 아이콘과 창 그림을 새로 단장했어요
```

[English (U.S.)]
```
Attendance and a deeper Lab

- Attendance: check in once a day for rewards. A round is 28 check-ins with no deadline, so missed days cost you nothing
- Today's To-Do: collect lunch and dinner rewards, missions, the skill draw and boss sweeps in one place, one by one or all at once
- Extract: extract bugs into per-species nutrient and essence stores, then raise rarity and grade whenever you like
- Lab: branch bonuses, a weekly research theme, occasional inspiration, 10 pairs of Crossroad Doctrines to choose between, resonance, and keystones that unlock convenience features
- Abyss research can now be finished instantly with jelly. In return, higher levels take longer than before
- Shop: a daily gift, a first purchase gift, +30% jelly from jelly packs for 48 hours after you first reach a new difficulty, plus the Growth Fund, Jelly Piggy Bank and Attendance Pass
- Buy a jelly pack right from the "Not enough jelly" window
- First skill: pick any Common skill and unlock it for free
- The shop is now grouped into sections, and starter packs also appear in the Fairy and Skill tabs
- The King of Kings bracket is now drawn as a tree
- Refreshed home icons and window art
```

[日本語]
```
出席簿と、さらに深くなった研究所

- 出席簿：1日1回出席して報酬を受け取れます。28回で1周、締め切りがないので休んだ日があっても損はありません
- 今日のやること：昼・夜の報酬、ミッション、スキルガチャ、ボス掃討を一か所で、1つずつでもまとめてでも受け取れます
- 抽出：昆虫を抽出して種ごとの養分・エッセンスの袋にため、好きなときに希少度と等級を上げられます
- 研究所：分野ボーナス、毎週変わる研究テーマ、ときどきのひらめき、どちらかを選ぶ分かれ道の教え10ペア、共鳴、便利機能を開くキーストーン
- 深淵研究をゼリーですぐ完了できます。そのかわり、高いレベルほど研究時間が長くなりました
- ショップ：毎日のギフト、初回購入ギフト、新しい難易度に初めて到達してから48時間はゼリーパック+30%、成長基金、ゼリー貯金箱、出席パス
- ゼリーが足りないとき、その画面からすぐゼリーパックを購入できます
- 最初のスキル：一般スキルを1つ選んで無料で解放できます
- ショップをジャンル別に整理し、妖精・スキルタブでも入門パッケージを見られるようにしました
- 王中王戦のトーナメント表を枝分かれの図で見られます
- ホームのアイコンとウィンドウの絵を新しくしました
```

---

## C. 게임 안 공지

- 올리는 곳·한도는 `docs/_notice_1.0.22.md` 기준: 운영 패널, **제목 100자 · 본문 1000자(언어마다)**. 지금도 같은지는 확인하지 못했다("확인 필요" 9번).
- 한 편에 다 넣으면 1000자를 넘어 **두 편**으로 나눴다: ① 업데이트 안내 ② 출석부·상점 안내(헷갈릴 수 있는 점).
- 글자 수는 손으로 센 **근사치**다(줄바꿈 1자로 셈): ①한 약 875 · 영 약 970 · 일 약 810 / ②한 약 805 · 영 약 950 · 일 약 740.
  영어 두 편은 한도에 가깝다 — 패널에서 넘친다고 하면 "[ Other ]" 절부터 줄인다.
- 가격(₩)은 스토어마다 달라 본문에 넣지 않았다.
- 종료일: `endsAt` = 출시일 [  ] + 2주(지난 공지와 같은 방식 — 날짜 미정).

### C-1. 업데이트 안내

#### 한국어 — 제목
```
1.0.29 업데이트 — 출석부 · 오늘 할 일 · 연구소 갈림길 교리
```
#### 한국어 — 본문
```
1.0.29 업데이트가 나왔어요. 이전 버전은 업데이트한 뒤에 접속할 수 있어요.

[ 매일 하는 일 ]
- 오늘 할 일: 미션 칸 아래 버튼에서 점심·저녁 보상, 미션, 스킬 무료 뽑기, 무료 보스 소탕을 한 줄씩 또는 한 번에 받아요. 버프는 직접 켜요
- 출석부: 하루 한 번 출석하고 보상을 받아요. 자세한 내용은 '출석부·상점 안내' 공지에 적었어요

[ 추출 ]
- 곤충 상세의 '추출'로 곤충을 그 종의 양분 통·정수 통에 모아 두고, 등급·희귀도 줄 옆 '올리기'로 원할 때 올려요
- 추출하려면 인터넷에 연결되어 있어야 해요

[ 연구소 ]
- 가지 보너스: 한 가지의 연구가 모두 Lv10·20·30 이상이면 그 가지 효과가 5·10·15% 커져요(결투 능력치는 빼요)
- 연구 주제: 매주 한 가지가 주제가 되고, 그 주에 시작하는 그 가지 연구는 시간 −20% · 가끔 영감이 떠오르면 −50%
- 갈림길 교리 10짝: 둘 중 하나를 골라요. 처음엔 바로 켜지고, 다른 쪽으로 바꾸면 4시간 뒤에 켜져요(그동안 그 짝 효과는 없어요). 고를 때 인터넷 연결이 필요해요
- 공명: 서로 다른 가지의 두 연구가 Lv20이면 저절로 켜져요
- 키스톤: 한 가지의 연구가 모두 Lv15면 자동 강화·일괄 추출·출정 프리셋·별 강화 자동 시작·매일 무료 자동 받기가 가지마다 하나씩 열려요

[ 심연 연구 ]
- 젤리로 바로 끝낼 수 있어요
- 대신 레벨이 오를 때마다 연구 시간이 늘어나는 폭이 커졌어요(1.3배 → 1.6배). 높은 레벨은 예전보다 오래 걸려요

[ 그 밖에 ]
- 첫 스킬: 스킬 탭에서 일반 스킬 하나를 무료로 골라 바로 열어요(계정당 한 번)
- 패스 매일 보상(곤충학자 패스 젤리 · 성장 몫)과 깜짝 선물 자동 수령이 앱을 켜 둔 채 날이 바뀌거나 돌아왔을 때도 들어와요
- 왕중왕전 대진표를 가지 모양 그림으로 볼 수 있어요
- 젤리가 모자랄 때 그 창에서 바로 젤리 팩을 살 수 있어요
- 홈 아이콘과 창 그림을 새로 단장했어요
```

#### English — Title
```
Update 1.0.29 — Attendance, Today's To-Do & Crossroad Doctrines
```
#### English — Body
```
Update 1.0.29 is here. Older versions must update to play.

[ Daily ]
- Today's To-Do: daily rewards, missions, skill draw and sweeps in one place
- Attendance: check in once a day (see the Attendance & shop notice)

[ Extract ]
- Extract bugs into stores, raise rarity or grade anytime (online)

[ Lab ]
- Branch bonus: whole branch at Lv10/20/30 → +5/10/15% (not duel stats)
- Weekly theme −20% time, occasional inspiration −50%
- 10 Crossroad Doctrine pairs: pick a side; switching takes 4 h
- Resonance: two researches from different branches at Lv20
- Keystones: whole branch at Lv15 unlocks convenience features

[ Abyss research ]
- Finish instantly with jelly
- In return, each level takes longer (x1.3 → x1.6 per level)

[ Other ]
- First skill: unlock any Common skill for free (once)
- Pass dailies and gift auto-claim now work while the app stays open
- King of Kings bracket as a tree
- Buy jelly right from the Not enough jelly window
- Refreshed icons and window art
```

#### 日本語 — タイトル
```
1.0.29 アップデート — 出席簿・今日のやること・分かれ道の教え
```
#### 日本語 — 本文
```
1.0.29 アップデートが配信されました。以前のバージョンはアップデート後にプレイできます。

[ 毎日のこと ]
- 今日のやること：ミッション欄の下のボタンで、昼・夜の報酬、ミッション、スキル無料ガチャ、無料ボス掃討を1つずつ、またはまとめて受け取れます。バフは自分でオンにします
- 出席簿：1日1回出席して報酬を受け取れます。詳しくは「出席簿・ショップのご案内」をご覧ください

[ 抽出 ]
- 昆虫の詳細の「抽出」でその種の養分・エッセンスの袋にためておき、等級・希少度の横の「上げる」で好きなときに上げられます
- 抽出にはインターネット接続が必要です

[ 研究所 ]
- 分野ボーナス：1つの分野の研究がすべてLv10・20・30以上になると、その分野の効果が5・10・15%上がります(決闘の能力値は対象外)
- 研究テーマ：毎週1つの分野がテーマになり、その週に始めるその分野の研究は時間−20%。ときどきひらめきで−50%
- 分かれ道の教え10ペア：どちらか一方を選びます。最初はすぐ有効、切り替えは4時間後に有効です(その間そのペアの効果はありません)。選ぶときはインターネット接続が必要です
- 共鳴：別の分野の研究2つがLv20になると自動で有効になります
- キーストーン：1つの分野の研究がすべてLv15になると、自動強化・一括抽出・出陣プリセット・星強化の自動開始・毎日の無料を自動受け取りが分野ごとに1つ開きます

[ 深淵研究 ]
- ゼリーですぐ完了できます
- そのかわり、レベルごとの研究時間の伸びが大きくなりました(1.3倍 → 1.6倍)。高いレベルは以前より時間がかかります

[ そのほか ]
- 最初のスキル：スキルタブで一般スキルを1つ無料で解放できます(アカウントにつき1回)
- パスの毎日の報酬とギフトの自動受け取りが、アプリを開いたまま日付が変わったときや戻ったときにも届きます
- 王中王戦のトーナメント表を枝分かれの図で見られます
- ゼリーが足りないとき、その画面からすぐゼリーパックを購入できます
- ホームのアイコンとウィンドウの絵を新しくしました
```

### C-2. 출석부 · 상점 안내 (헷갈릴 수 있는 점)

#### 한국어 — 제목
```
출석부 · 상점 새 선물과 새 상품 안내 (1.0.29)
```
#### 한국어 — 본문
```
1.0.29에 출석부와 상점 새 상품이 생겼어요. 헷갈릴 수 있는 점을 먼저 알려 드려요.

[ 출석부 ]
- 하루 한 번 출석하면 보상을 받아요(날짜는 한국 시간 기준). 무료 보상은 누구나 받아요
- 출석 28번이 한 바퀴예요. 달력이 아니라 내가 출석한 횟수로 세서, 사람마다 따로 돌아요
- 마감이 없어요. 빠진 날이 있어도 손해가 없고, 28번을 채우면 다음 출석부터 새 바퀴예요
- 출석 패스: 지금 도는 한 바퀴 동안 출석할 때마다 패스 보상(젤리 10, 7번째마다 30 + 추가 보상)을 함께 받아요. 이번 바퀴에 이미 출석한 몫은 사는 즉시 받고, 다음 바퀴에는 이어지지 않아요

[ 상점 선물 ]
- 오늘의 무료 선물: 상점 맨 위에서 하루 한 번, 요정 가루 10
- 첫 결제 선물: 어떤 상품이든 처음 결제할 때 한 번, 희귀 요정 알 1 · 2시간 가속기 2 · 희귀 만능 조각 20. 업데이트 전에 결제한 적이 있는 계정도 다음 결제 때 한 번 받아요
- 난이도 진입 기념: 보통 이상 난이도에 처음 들어선 때부터 48시간 동안 젤리 팩의 젤리 +30%. 첫 구매 2배가 남은 팩은 2배만 받아요(겹치지 않아요)

[ 새 상품 ]
- 성장 기금(계정당 1회): 모은 사냥터 보스 수에 따라 9번에 걸쳐 젤리 2,000. 이미 모은 보스 몫은 사는 즉시 받아요
- 젤리 저금통: 하루 15개씩 최대 400개까지 저절로 쌓여요. 200개 이상일 때 사면 쌓인 만큼 받고, 0개부터 다시 쌓여요. 처음에는 계정을 만든 날부터 센 만큼 쌓여 있어요
- 주간 묶음 · 연구 패스 · 요정·스킬 성장 패스는 상점에서 내렸어요. 이미 산 효과는 그대로이고, 연구·성장 패스는 올인원 패스에 들어 있어요

출석과 성장 기금 받기는 인터넷에 연결되어 있어야 해요.
```

#### English — Title
```
Attendance, shop gifts and new items (1.0.29)
```
#### English — Body
```
1.0.29 adds Attendance and new shop offers. Good to know:

[ Attendance ]
- Check in once a day (resets 00:00 KST). Free rewards for everyone
- A round is 28 of your check-ins, not days. No deadline
- Attendance Pass: +10 jelly (30 every 7th) + extras per check-in this round. Earlier check-ins pay out at once

[ Shop gifts ]
- Today's free gift: 10 fairy dust, once a day
- First purchase gift (once): 1 rare fairy egg, 2 two-hour accelerators, 20 rare wild shards. Also for past buyers, on the next purchase
- New difficulty bonus: jelly packs +30% for 48 h after you first enter Normal or higher. Packs with first-purchase 2x left give 2x only

[ New items ]
- Growth Fund (once): 2,000 jelly in 9 steps as you collect zone bosses. Reached steps pay out at once
- Jelly Piggy Bank: saves 15 jelly a day up to 400. Buy at 200+ to collect it all
- Weekly Bundle, Research and Growth Pass left the shop (still in the All-in-One Pass)
```

#### 日本語 — タイトル
```
出席簿・ショップの新しいギフトと新商品のご案内 (1.0.29)
```
#### 日本語 — 本文
```
1.0.29 で出席簿とショップの新商品が加わりました。分かりにくい点を先にお知らせします。

[ 出席簿 ]
- 1日1回出席すると報酬を受け取れます(日付は日本時間と同じ0時に変わります)。無料報酬はどなたでも受け取れます
- 出席28回で1周です。カレンダーではなく自分の出席回数で数えるので、人それぞれ別々に進みます
- 締め切りはありません。休んだ日があっても損はなく、28回のあとは次の出席から新しい1周です
- 出席パス：今の1周の間、出席のたびにパス報酬(ゼリー10、7回目ごとに30＋追加報酬)も受け取れます。今周すでに出席した分は購入後すぐ受け取れ、次の1周には引き継がれません

[ ショップのギフト ]
- 今日の無料ギフト：ショップのいちばん上で1日1回、妖精の粉10
- 初回購入ギフト：どの商品でも初めての購入のとき1回、レア妖精の卵1・2時間加速器2・レア万能のかけら20。アップデート前に購入したことがあるアカウントも、次の購入で1回受け取れます
- 難易度到達記念：「ふつう」以上の難易度に初めて到達してから48時間、ゼリーパックのゼリー+30%。初回購入2倍が残っているパックは2倍だけです(重なりません)

[ 新商品 ]
- 成長基金(アカウントにつき1回)：集めた狩場ボスの数に応じて、9回に分けて合計ゼリー2,000。達成済みの分は購入後すぐ受け取れます
- ゼリー貯金箱：毎日15個ずつ最大400個まで自動で貯まり、200個以上のとき購入すると中身をすべて受け取れます。受け取った後は0個からまた貯まります。最初はアカウントを作った日から数えた分が貯まっています
- 週間セット・研究パス・妖精・スキル成長パスはショップから外しました。購入済みの効果はそのまま、研究・成長パスはオールインワンパスに含まれます

出席と基金の受け取りにはインターネット接続が必要です。
```

---

## D. 앱 안 "업데이트 내용" 창에 더할 줄 (제안 — ARB 는 고치지 않았다)

지금 창(`packages/app/lib/ui/whats_new.dart` `whatsNewItems`)은 1.0.29 6줄이고, 1.0.27 이하에서 올라온 기기에는 1.0.28 7줄이 뒤에 붙는다.
9가지를 한 줄씩 더하면 11줄(건너뛴 기기 18줄)이라 길다. 묶는 방법을 고른다.

- **3줄로 묶기 (추천)** — 출석부 / 상점 / 편의. 창이 9줄(건너뛴 기기 16줄).
- 5줄로 따로 — 출석부 / 상점 선물 / 새 상품 / 젤리 부족 창 / 대진표·새 단장. 하나하나 또렷하지만 창이 11줄.
- 더하지 않기 — 공지 C-2 로만 알린다. 손은 안 가지만 출석부를 창에서 못 본다.

### 3줄 안 (추천)

| 키(제안) | 나오는 곳 |
|---|---|
| `whatsNew29Attendance` | 업데이트 내용 창 — "오늘 할 일" 줄 바로 아래 |
| `whatsNew29Shop` | 업데이트 내용 창 — 심연 연구 줄 아래 |
| `whatsNew29Polish` | 업데이트 내용 창 — 맨 끝(1.0.29 묶음의 마지막) |

```
"whatsNew29Attendance"
  ko: 출석부 — 하루 한 번 출석하면 보상 · 28번이 한 바퀴이고 마감이 없어서 빠진 날이 있어도 괜찮아요
  en: Attendance — check in once a day for rewards · a round is 28 check-ins with no deadline, so missed days are fine
  ja: 出席簿 — 1日1回の出席で報酬・28回で1周、締め切りがないので休んだ日があっても大丈夫です

"whatsNew29Shop"
  ko: 상점 — 오늘의 무료 선물 · 첫 결제 선물 · 새 난이도 진입 기념 48시간 젤리 팩 +30% · 성장 기금·젤리 저금통·출석 패스
  en: Shop — today's free gift · first purchase gift · +30% jelly packs for 48 h after reaching a new difficulty · Growth Fund, Jelly Piggy Bank, Attendance Pass
  ja: ショップ — 今日の無料ギフト・初回購入ギフト・新しい難易度到達から48時間ゼリーパック+30%・成長基金・ゼリー貯金箱・出席パス

"whatsNew29Polish"
  ko: 편의 — 젤리가 모자랄 때 그 창에서 바로 구매 · 왕중왕전 대진표를 가지 모양 그림으로 · 아이콘과 창 그림 새 단장
  en: Quality of life — buy jelly right from the Not enough jelly window · King of Kings bracket drawn as a tree · refreshed icons and window art
  ja: 便利機能 — ゼリーが足りないときその画面ですぐ購入・王中王戦のトーナメント表を枝分かれの図で・アイコンとウィンドウの絵を一新
```

글자 수(한국어, 근사): 55 · 68 · 62 — 지금 가장 긴 줄(`whatsNew29Keystone` 약 70자)보다 길지 않다.

### 5줄 안으로 갈 때 바뀌는 줄

```
"whatsNew29ShopGift"   (whatsNew29Shop 대신)
  ko: 상점 선물 — 오늘의 무료 선물 · 첫 결제 선물 · 새 난이도 진입 기념 48시간 젤리 팩 +30%
  en: Shop gifts — today's free gift · first purchase gift · +30% jelly packs for 48 h after reaching a new difficulty
  ja: ショップのギフト — 今日の無料ギフト・初回購入ギフト・新しい難易度到達から48時間ゼリーパック+30%

"whatsNew29Offers"
  ko: 새 상품 — 성장 기금(보스를 모을수록 젤리) · 젤리 저금통(매일 쌓이는 젤리) · 출석 패스(출석마다 패스 보상)
  en: New items — Growth Fund (jelly as you collect bosses) · Jelly Piggy Bank (jelly that piles up daily) · Attendance Pass (pass rewards per check-in)
  ja: 新商品 — 成長基金（ボスを集めるほどゼリー）・ゼリー貯金箱（毎日貯まるゼリー）・出席パス（出席ごとにパス報酬）

"whatsNew29JellyShort"
  ko: 젤리 부족 창 — 젤리가 모자랄 때 그 창에서 바로 젤리 팩을 살 수 있어요
  en: Not enough jelly — buy a jelly pack right from that window
  ja: ゼリー不足の画面 — その画面からすぐゼリーパックを購入できます

"whatsNew29Look"   (whatsNew29Polish 대신)
  ko: 보기 좋게 — 왕중왕전 대진표를 가지 모양 그림으로 · 홈 아이콘과 창 그림 새 단장
  en: New look — King of Kings bracket drawn as a tree · refreshed home icons and window art
  ja: 見やすく — 王中王戦のトーナメント表を枝分かれの図で・ホームのアイコンとウィンドウの絵を一新
```

반영할 때 함께 손댈 곳(이번에는 하지 않음): `whats_new.dart` 줄 추가 · `flutter gen-l10n` → `dart run tool/gen_keep_words_l10n.dart` ·
`docs/_checklist_1.0.29.md` §5 의 "1.0.29 6줄" 숫자. 줄 아이콘 그림은 정하지 않았다.

---

## 근거

| 쓴 내용 | 출처 |
|---|---|
| 출석 28번 = 한 바퀴 · 마감 없음 · 사람마다 따로 · 패스는 지금 바퀴에만 | `packages/core_save/lib/src/offers.dart`(2026-11-24 주석 · `seasonLength` = 7 × `weeks` 4 · `seasonPaidOn`) · `iap.json` `season_pass.desc` · `docs/_checklist_1.0.29.md` 58행 |
| 출석 날짜 = 한국 시간(KST) | `offers.dart` `seasonDayKey`(결투 시즌 기준 시간대) · `CLAUDE.md` §2.6 "서버 날짜(KST)" |
| 출석 패스 젤리 10 · 7번째마다 30 + 추가 보상 · 이미 출석한 몫 즉시 | `iap.json` `seasonPass.paid`(7개 목록을 돌려 씀) · `season_pass.desc` · `offers.dart` `buySeasonPass` |
| 오늘의 무료 선물 = 요정 가루 10 · 하루 한 번 | `iap.json` `shopDailyFree` · `CLAUDE.md` §2.6 결제 유도 8종 |
| 첫 결제 선물 구성 · 업데이트 전 결제 계정도 다음 결제에 한 번 | `iap.json` `firstPurchaseGift` · `CLAUDE.md` §2.6 "업데이트 전에 결제한 계정도 표식이 없어 다음 결제에 받는다" |
| 난이도 진입 기념 48시간 · 젤리 팩 +30% · 보통 이상 · 첫 구매 2배가 남으면 2배만 | `iap.json` `tierEntryBonus` · `_offerComment` · `CLAUDE.md` §2.6 |
| 성장 기금 9번 · 합 젤리 2,000 · 계정당 1회 · 이미 닿은 몫 즉시 | `iap.json` `growthFund.milestones`(합 2,000) · `growth_fund.desc` |
| 젤리 저금통 하루 15 · 최대 400 · 100부터 · 받은 뒤 0부터 · 계정 만든 날부터 셈 | `iap.json` `piggyBank` · `piggy_bank.desc` · `offers.dart` `piggyJelly`(`createdAt`) |
| 가지 보너스 Lv10·20·30 → 5·10·15%(결투 능력치 제외) | `CLAUDE.md` §2.7 연구소 다양화 1단계(×1.05·1.10·1.15) |
| 연구 주제 −20% · 영감 −50% | `CLAUDE.md` §2.7 2단계 · `app_ko.arb` `whatsNew29Lab` |
| 교리 10짝 · 첫 선택 바로 · 바꾸면 4시간 · 그동안 효과 없음 · 인터넷 필요 | `CLAUDE.md` §2.7 3·4단계 · `docs/_checklist_1.0.29.md` 29~30행·86행 |
| 공명 = 다른 가지 두 연구 Lv20 · 키스톤 = 가지 연구 모두 Lv15 · 5종 | `CLAUDE.md` §2.7 3·4단계 · `app_ko.arb` `whatsNew29Keystone` |
| 심연 연구 젤리 즉시 완료 · 레벨마다 시간 ×1.3 → ×1.6 | `CLAUDE.md` §2.4 심연 "젤리 즉시 완료 · 시간 ×1.6(2026-11-14)" |
| 추출은 연결이 필요 | `docs/_checklist_1.0.29.md` 17행 |
| 강제 업데이트 | `docs/_checklist_1.0.29.md` 84행 |
| 왕중왕전 대진표 가지 모양 | `docs/_checklist_1.0.29.md` 63행 · `app_ko.arb` `kotkBracket*` |
| 용어(영·일) | `app_en.arb` · `app_ja.arb` 의 `attendance*` · `firstGift*` · `tierBonus*` · `todayTitle` · `kotkTitle` · `research*Title` · `iap.json` 상품 이름 |

---

## 확인 필요

1. **Play 한도 기준** — 요청은 "언어별 500자", 지난 노트 머리말은 "세 언어 합계 500자". 합계 495자로 써서 어느 쪽이든 들어간다. 언어별이 맞다면 B 의 본문을 불릿만 `•` 로 바꿔 더 길게 쓸 수 있다.
2. **`CLAUDE.md` §2.6 이 옛 규칙** — "28일 시즌(첫 시즌 anchor 2026-11-23)"으로 적혀 있지만 코드(`offers.dart`, 2026-11-24)와 체크리스트는 "사람마다 한 바퀴 · 마감 없음"이다. 이 문서는 코드를 따랐다. CLAUDE.md 는 고치지 않았다.
3. **새 상품 3개 스토어 등록** — 성장 기금·젤리 저금통·출석 패스는 Play Console·App Store Connect 등록과 `ops.ts` 재배포 전에는 "스토어에 등록되지 않음"만 뜬다(`iap.json` `_offer2Comment`). 등록이 늦으면 A·B·C 에서 세 이름을 뺀다.
4. **아이콘·창 그림** — 체크리스트 64행은 "그림 15장을 넣은 뒤"로 적혀 있다. 빌드에 들어갔는지, "설정·창 제목"까지 바뀌었는지는 문서에서 확인하지 못해 "홈 아이콘과 창 그림"으로만 썼다.
5. **iOS 1.0.28 출시 여부** — 안 나갔으면 B 에 1.0.28 줄을 이어 붙인다.
6. **App Store 표현** — "무료"를 피해 썼다. "첫 결제 선물"·"젤리 팩 +30%" 같은 상품 안내가 심사에서 문제된 적이 있는지는 모른다.
7. **진행 중이던 심연 연구** — 업데이트 때 이미 돌고 있던 칸의 남은 시간이 바뀌는지 확인하지 못해 공지에 적지 않았다.
8. **난이도 진입 기념의 기존 계정** — 업데이트 전에 들어선 난이도에도 남은 시간이 적용되는지, 이미 극한인 계정은 대상이 없는지 확인하지 못해 "처음 들어선 때부터 48시간"으로만 썼다.
9. **공지 한도** — 제목 100자·본문 1000자는 1.0.22 공지 문서의 값이다. 글자 수는 손으로 센 근사치라 영어 두 편은 패널에서 한 번 확인한다.
10. **넣지 않은 것** — 복귀 창의 "곤충학자 패스였다면 골드 +N" 줄(요청 목록에 없음) · 연구 칭호 4개 · 연구 상세의 체감 표시 · 저금통·기금의 가격.
11. **용어가 갈리는 곳(기존 데이터 — 고치지 않음)** — 일본어 "가지": `whatsNew29Lab` 은 分野, 연구소 화면(`researchBranchBonus`)은 系統(이 문서는 系統). 만능 조각: 상품 설명은 "Rare universal skill shards / 希少の万能かけら", 출석·첫 결제 선물은 "rare wild shards / レア万能のかけら". `localization-lead` 에게 넘길 일.
12. **왕중왕전 대진표** — "지난주 결과 → 대진표 보기"에서 열린다(체크리스트 63행). 제1회 결과(2026-11-22) 뒤에 나가면 바로 볼 수 있지만, 출시일에 따라 볼 대진이 없는 계정도 있다.
