# 텔레그램 일일 사용자 리포트 (매일 아침 9시)

> 매일 **09:00 KST** 에 곤충키우기 사용자 통계를 텔레그램으로 보낸다.
> 서버리스(Supabase Edge Function + pg_cron) — 별도 서버 안 띄운다.
> 함수 소스: `supabase/functions/daily-report/index.ts`

- **받는 사람 chat_id**: `1025640548` (강대표 / @TLTL1982)
- **봇**: 아스트레일과 **같은 봇**을 공유 → 메시지 맨 앞에 `🐛 곤충키우기 (Bug Champ)` 를 붙여 구분한다.
- **프로젝트 ref**: `rvmpwyycivmtrbbynjyy`

---

## 보내는 내용 (예시)

```
🐛 곤충키우기 (Bug Champ)
📅 2026-08-05 리포트

🎮 실사용(24h): 12명
📆 주간(7일): 53명
🗓 월간(30일): 107명
🌱 정착 사용자: 43명
🔁 D1 리텐션: 27% (15명 중 4명)

🔑 로그인 유저: 10명 (구글 9·애플 2)
💾 세이브 보유자: 110명
👥 누적 계정(익명포함): 138명
🆕 오늘 신규: 9명
💰 결제: 0건 (테스트 4건 제외)
```

> ⚠️ **배포된 함수가 저장소와 어긋난 적이 있다.** 2026-08 에 대시보드에서 직접
> 배포한 버전이 돌고 있어, 저장소 코드를 고쳐도 리포트가 안 바뀌었다.
> **반드시 이 저장소를 고친 뒤 배포**하고, 대시보드 편집기로 직접 수정하지 않는다.

| 항목 | 소스 |
|---|---|
| **실사용(24h)** | 최근 24h 에 세이브를 올린 `saves` = **DAU. 실질 사용자는 이 숫자다.** |
| 주간/월간 | 같은 기준의 7일·30일 |
| 정착 사용자 | 가입 24h 넘긴 계정 중 최근 7일 접속 — 설치만 하고 떠난 사람 제외 |
| D1 리텐션 | 어제 신규(`d1_new`) 중 오늘 접속한 수(`d1_returned`) |
| 환불·취소(24h, 구글) | 2026-11-09 — 구글 Voided Purchases API 로 최근 24h 환불을 상품·계정·사유와 함께 적는다(지급한 젤리는 회수하지 않으니 운영자가 판단). 시크릿 `PLAY_SERVICE_ACCOUNT_JSON`(verify-purchase 와 같음)이 없으면 줄을 뺀다. ⚠️ 서비스 계정에 Play Console **재무 데이터 보기** 권한이 있어야 한다(없으면 "조회 실패(403)"). iOS 환불은 아직 없다(App Store Server Notifications 등록 필요). |
| 계정 연동 | `auth.users.is_anonymous = false` (구글·애플 로그인) |
| 누적 설치 | `auth.users` 전체 |
| 결제 | `verified_purchases` 중 `environment = 'production'` |

> ⚠️ **`누적 설치`를 사용자 수로 읽으면 안 된다.** 앱이 첫 실행에 `signInAnonymously()`
> 를 부르므로 **설치 1회 = 계정 1개**이고, 앱을 지우면 신원이 사라져 재설치하면
> **또 새 계정**이 생긴다. 사람 수가 아니라 설치 시도 횟수에 가깝다.
>
> ⚠️ **결제는 `environment` 로 걸러야 한다.** 예전엔 테이블 전체를 세서 라이선스
> 테스터·샌드박스(TestFlight·심사) 결제가 매출로 잡혔다. `verify-purchase` 가
> Apple 은 응답의 `environment`, Google 은 `purchaseType`(0=Test, 1=Promo)을 보고
> 기록한다. **지급은 어느 값이든 정상 진행한다** — 테스트도 아이템이 나와야 QA 가 된다.

---

## 설정 순서 (1회)

### 1) 통계 RPC 생성 — SQL Editor 에 실행

```sql
-- 결제 출처 컬럼(테스트/샌드박스 구분). 없으면 매출 집계에 테스트가 섞인다.
alter table public.verified_purchases
  add column if not exists environment text not null default 'production';

create index if not exists verified_purchases_env_idx
  on public.verified_purchases (environment);

-- 곤충키우기 일일 통계: service_role(Edge Function)만 실행.
-- ※ saves 는 user_id 컬럼이 없다 — **id 가 곧 auth.users.id** 다.
-- ⚠️ 2026-10-15 개편본은 docs/_sql_20261015_daily_stats_real_users.sql (lastSeen 기준 · 진짜 이용자 · 결제자). 아래는 옛 본문.
create or replace function public.bugchamp_daily_stats()
returns jsonb language plpgsql security definer
set search_path = public, auth as $$
declare r jsonb;
begin
  select jsonb_build_object(
    'installs',       (select count(*) from auth.users),
    'new_today',      (select count(*) from auth.users
                         where created_at >= now() - interval '24 hours'),

    'dau',            (select count(*) from public.saves
                         where updated_at >= now() - interval '24 hours'),
    'wau',            (select count(*) from public.saves
                         where updated_at >= now() - interval '7 days'),
    'mau',            (select count(*) from public.saves
                         where updated_at >= now() - interval '30 days'),

    -- 정착: 가입 하루 넘긴 계정 중 최근 7일 접속(설치만 하고 떠난 사람 제외)
    'retained',       (select count(*) from public.saves s
                         join auth.users u on u.id = s.id
                        where s.updated_at >= now() - interval '7 days'
                          and u.created_at <  now() - interval '24 hours'),

    'd1_new',         (select count(*) from auth.users
                        where created_at >= now() - interval '48 hours'
                          and created_at <  now() - interval '24 hours'),
    'd1_returned',    (select count(*) from public.saves s
                         join auth.users u on u.id = s.id
                        where u.created_at >= now() - interval '48 hours'
                          and u.created_at <  now() - interval '24 hours'
                          and s.updated_at >= now() - interval '24 hours'),

    'linked',         (select count(*) from auth.users where is_anonymous = false),
    'linked_google',  (select count(distinct user_id) from auth.identities
                        where provider = 'google'),
    'linked_apple',   (select count(distinct user_id) from auth.identities
                        where provider = 'apple'),

    -- 세이브를 한 번이라도 올린 계정(서버까지 도달한 설치)
    'saves_total',    (select count(*) from public.saves),

    'purchases',      (select count(*) from public.verified_purchases
                        where environment = 'production'),
    'purchases_test', (select count(*) from public.verified_purchases
                        where environment <> 'production')
  ) into r;
  return r;
end; $$;

-- 클라이언트(anon/authenticated)는 실행 불가. Edge Function 의 service_role 만 실행.
revoke all on function public.bugchamp_daily_stats() from public, anon, authenticated;
grant execute on function public.bugchamp_daily_stats() to service_role;
```

### 2) 시크릿 등록 — **별도 터미널**에서 (Claude 에게 값 주지 말 것)

```bash
# 공유 비밀 하나 생성(크론↔함수 인증용). 이 값을 아래 3)의 크론에도 똑같이 넣는다.
openssl rand -hex 16          # 예: 출력된 32자리 문자열을 복사

supabase secrets set \
  TELEGRAM_BOT_TOKEN="<아스트레일과 같은 봇 토큰>" \
  REPORT_SECRET="<위에서 생성한 32자리>" \
  --project-ref rvmpwyycivmtrbbynjyy
```
> `TELEGRAM_CHAT_ID` 는 기본값 `1025640548` 이라 안 넣어도 됨(바꾸려면 함께 set).
> `SUPABASE_URL`·`SUPABASE_SERVICE_ROLE_KEY` 는 Supabase 가 자동 주입.

### 3) 함수 배포

```bash
# supabase CLI 가 전역 설치돼 있지 않다면 npx 로 그대로 쓸 수 있다(Node 필요).
npx supabase login          # 최초 1회
npx supabase functions deploy daily-report --no-verify-jwt \
  --project-ref rvmpwyycivmtrbbynjyy
npx supabase functions deploy verify-purchase \
  --project-ref rvmpwyycivmtrbbynjyy
```
> `--no-verify-jwt` 는 `daily-report` 에만 준다: 크론(pg_net)이 JWT 없이 호출한다.
> 대신 함수가 `REPORT_SECRET` 로 막는다. `verify-purchase` 는 앱이 JWT 를 달고 부른다.

### 4) 크론 등록 — SQL Editor 에 실행 (매일 09:00 KST)

```sql
-- pg_cron / pg_net 확장 활성화(이미 켜져 있으면 무시됨)
create extension if not exists pg_cron;
create extension if not exists pg_net;

-- 09:00 KST = 00:00 UTC. (Supabase 크론은 UTC 기준)
select cron.schedule(
  'bugchamp-daily-report',
  '0 0 * * *',
  $$
    select net.http_post(
      url     := 'https://rvmpwyycivmtrbbynjyy.supabase.co/functions/v1/daily-report',
      headers := '{"Content-Type": "application/json"}'::jsonb,
      body    := jsonb_build_object('secret', '<위 2)의 REPORT_SECRET 과 동일한 값>')
    );
  $$
);
```
> 크론 이름(`bugchamp-daily-report`)이 이미 있으면 먼저
> `select cron.unschedule('bugchamp-daily-report');` 후 다시 등록.

---

## 바로 테스트 (9시까지 안 기다리고)

```bash
curl -X POST "https://rvmpwyycivmtrbbynjyy.supabase.co/functions/v1/daily-report" \
  -H "Content-Type: application/json" \
  -d '{"secret":"<REPORT_SECRET>"}'
```
→ 텔레그램에 리포트가 오면 성공. `{"ok":true,...}` 응답.
- `403 forbidden` → secret 불일치
- `503 bot token missing` → `TELEGRAM_BOT_TOKEN` 시크릿 미설정
- `500 stats failed` → RPC 문제(1번 SQL 재실행 확인)

---

## 운영 메모

- **시간 변경**: 크론식 `0 0 * * *`(UTC) 를 바꾼다. 예) 08:00 KST = `0 23 * * *`(전날 23 UTC).
- **크론 목록 확인**: `select * from cron.job;`
- **최근 크론 실행 로그**: `select * from cron.job_run_details order by start_time desc limit 10;`
- **받는 사람 추가**: 다른 chat_id 로도 보내려면 함수의 `sendTelegram` 를 여러 chat_id 반복 호출로 확장.
- **봇 토큰 보안**: 토큰은 Supabase 시크릿에만 존재. 저장소·앱에 넣지 않는다.

---

## 유저 문의 → 텔레그램 (2026-08-30 신설)

게임 내 채팅으로 버그를 알리는 유저가 많은데, **채팅은 흘러가서 운영자가
놓친다**(2026-08-30 제보 다수). 놓치면 안 되는 신호는 따로 받는다.

전체 채팅 상단의 **"운영자에게 문의"** 버튼 → 권위 서버 `POST /support` →
텔레그램. 일일 리포트와 **같은 봇**을 쓴다.

### 왜 앱이 직접 안 보내나

봇 토큰은 비밀이다. 앱에 넣으면 누구나 꺼내 아무 메시지나 보낼 수 있다
(스팸·사칭). 서버는 이미 토큰을 안전하게 쥐고 있고, **누가 보냈는지도
인증으로 안다**.

### 설정 — 사장님 작업 (1회)

⚠️ **일일 리포트와 다른 곳**이다. 리포트는 Supabase Edge Function 이라 토큰이
`supabase secrets` 에 있고, 문의는 **Cloud Run 권위 서버**가 보낸다. 같은 봇을
쓰지만 **사는 집이 달라서 토큰을 양쪽에 각각 넣어야 한다**.

```powershell
gcloud run services update bugchamp-server --region asia-northeast3 `
  --update-env-vars TELEGRAM_BOT_TOKEN="<아스트레일과 같은 봇 토큰>"
```

`TELEGRAM_CHAT_ID` 는 코드 기본값이 `1025640548`(리포트와 같은 방)이라 **안
넣어도 된다**. 다른 방으로 받고 싶을 때만 함께 넣는다.

토큰을 콘솔에 평문으로 두는 게 걸리면 Secret Manager 로:

```powershell
gcloud secrets create bugchamp-telegram-token --data-file=-   # 값 붙여넣고 Ctrl+Z, Enter
gcloud run services update bugchamp-server --region asia-northeast3 `
  --update-secrets TELEGRAM_BOT_TOKEN=bugchamp-telegram-token:latest
```

⚠️ **토큰이 없으면 기능이 조용히 꺼진다**(버튼을 눌러도 503). 기본값을 두지
않았다 — 잘못된 곳으로 유저 문의가 새는 것보다 안 가는 게 낫다.

확인: 앱에서 문의를 한 번 보내 텔레그램에 오는지 본다. 안 오면
`gcloud run services logs read bugchamp-server --region asia-northeast3 --limit 50`.

### 받는 메시지

```
🐛 문의

부화했는데 곤충이 없어져요

──────
닉네임: 크론병
스테이지: 812
회차: 0
레벨: 77
골드: 3921847...
곤충: 63
앱버전: 1.0.6+20260831
uid: 3f2a...
```

상황 값은 **서버가 세이브에서 읽는다** — 앱이 보내면 조작할 수 있고,
무엇보다 앱이 빠뜨리면 "버그예요"라는 한 줄만 받고 아무것도 못 한다.

### 도배 방지

유저당 **1분에 한 번**. 넘으면 429 와 남은 시간을 돌려주고 앱이 안내한다.
본문은 500자에서 자른다(텔레그램이 잘라 버리면 뒷부분이 사라진다).

## 텔레그램 답장 → 유저 우편 (2026-09-15 신설)

문의 알림에 텔레그램 **답장(Reply)** 으로 글을 쓰면, 서버가 알림의 `uid:` 줄로 유저를 찾아
**제목 `[운영자 답변]` 글 우편**(보상 0)을 보낸다. 성공하면 봇이 그 답장에 `✅ 우편 발송됨` 을 단다.

- 경로: 텔레그램 → `POST /telegram/webhook`(권위 서버) → `user_mail` 삽입.
- 인증: `setWebhook` 때 정한 **비밀 헤더**(`TELEGRAM_WEBHOOK_SECRET`). 값이 없으면 기능이 잠긴다(401).
- 받는 것: 우리 방(`TELEGRAM_CHAT_ID`) · `🐛 문의` 로 시작하고 `uid:` 줄이 있는 알림에 단 답장만.
  나머지(일일 리포트에 단 답장·일반 메시지)는 조용히 무시한다.
- 우편 본문 = 답장 → `── 문의 내용 ──` → 원래 문의(200자). 합쳐 1000자를 넘으면 원문을 빼고,
  답장 자체가 1000자를 넘으면 잘라서 보내고 방에 "잘림"을 알린다.
- 앱: 글만 있는 우편은 버튼이 **확인**이고, 누르면 전문 팝업을 먼저 띄운 뒤 읽음 처리한다.
  "모두 받기"에는 포함되지 않는다(읽기 전에 사라지지 않게). 구버전 앱에서는 "받기"로 보이고
  본문이 2줄까지만 보인다.
- ⚠️ `send()` 의 `uid: <uuid>` 줄 형식을 바꾸면 답장 기능이 끊긴다.

### ⚠️ 봇 하나에 웹훅은 하나

`setWebhook` 을 하면 그 봇의 모든 수신(update)이 이 서버로 온다. **아스트레일과 봇을 같이 쓰므로**,
아스트레일이 봇으로 메시지를 **받고** 있다면(웹훅이든 `getUpdates` 폴링이든) 그쪽이 끊긴다.
아스트레일이 보내기만 한다면 문제없다.
> ⚠️ **2026-09-15 사고:** 아스트레일 봇(@astrailcount_bot)을 **UGC 서버가 `getUpdates` 롱폴링으로 받고 있었다**
> (쓰레드 댓글 답글 승인 버튼). 웹훅을 거는 순간 텔레그램이 getUpdates 를 409 로 거부해 UGC 승인이 멈췄다.
> → 곤충키우기 문의는 **전용 봇 @bugchamp_bot** 으로 옮겼다(Cloud Run `TELEGRAM_BOT_TOKEN` 교체 + 새 봇에 웹훅).
> 아스트레일 봇은 웹훅 없이 UGC·일일 리포트가 그대로 쓴다. **아스트레일 봇에 다시 웹훅을 걸지 말 것.** 모르겠으면 **곤충키우기 전용 봇**을 새로 만든다
(@BotFather → `/newbot` → 새 봇에게 `/start` 한 번 → 새 토큰을 `TELEGRAM_BOT_TOKEN` 에).
일일 리포트(Supabase 쪽 토큰)는 그대로 둬도 된다.

먼저 현재 웹훅 확인 — `url` 이 비어 있지 않으면 누군가 이미 쓰고 있다:

```powershell
Invoke-RestMethod "https://api.telegram.org/bot<봇토큰>/getWebhookInfo"
```

### 설정 — 사장님 작업 (1회, 서버 배포 후)

```powershell
# 1) 비밀값 만들기(영문·숫자만 허용)
$secret = -join ((48..57) + (65..90) + (97..122) | Get-Random -Count 40 | ForEach-Object { [char]$_ })

# 2) Cloud Run 에 넣기
gcloud run services update bugchamp-server --region asia-northeast3 `
  --update-env-vars TELEGRAM_WEBHOOK_SECRET=$secret

# 3) 텔레그램에 웹훅 등록(message 만 받는다)
Invoke-RestMethod -Method Post "https://api.telegram.org/bot<봇토큰>/setWebhook" `
  -ContentType "application/json" `
  -Body (@{ url = "https://bugchamp-server-867649520275.asia-northeast3.run.app/telegram/webhook"; secret_token = $secret; allowed_updates = @("message") } | ConvertTo-Json)
```

확인: 앱에서 문의를 보내고 → 텔레그램에서 그 알림에 답장 → `✅ 우편 발송됨` 이 달리고 게임 편지함에 뜨는지 본다.
안 되면 `getWebhookInfo` 의 `last_error_message`(401 이면 비밀값 불일치)와 서버 로그를 본다.
끄려면 `Invoke-RestMethod "https://api.telegram.org/bot<봇토큰>/deleteWebhook"`.

## 운영 감시 전체 (2026-09-15 신설) — 전부 전용 봇 @bugchamp_bot 으로

| 알림 | 언제 | 어디서 |
|---|---|---|
| 💰/🧪 결제 | 결제 검증 직후(실결제·테스트 구분, 닉네임, 오늘 누적) | Edge Function `verify-purchase` |
| ⚠️ 결제 이상 | 가짜·무효 영수증, 다른 계정 영수증 재사용 | `verify-purchase` |
| 📅 일일 리포트 | 매일 09:00 KST(사용자 지표 + 매출 24h·누적·상품별) | `daily-report` + 크론 |
| ⚠️ 리포트 누락 | 09:30 까지 발송 기록이 없으면 하루 1번 | `ops-watchdog`(10분 크론) |
| 🚨/✅ 서버 응답 없음·복구 | /health 연속 2번 실패 / 되살아남 | `ops-watchdog` |
| 🚨 서버 오류 급증 | 10분에 5xx 20건 이상(30분 쿨타임) | 권위 서버 `OpsMonitor` |
| ⚠️ 세이브 너무 큼·요청 초과 | 700KB 이상 / 1MB 초과 거절 | `OpsMonitor` |
| 📊 서버 요약 | 1시간마다, 일이 있을 때만(상한에 잘린 업로드·위조 곤충·큰 세이브·느린 응답) | `OpsMonitor` |
| 💥/🧊/↩️/🔥 크래시 | 새 크래시·ANR·재발·급증(릴리즈 빌드만 수집) | Firebase Crashlytics → `firebase/functions`(us-east1) |

- 비밀값: Supabase 시크릿 `TELEGRAM_BOT_TOKEN`·`REPORT_SECRET` · Cloud Run `TELEGRAM_BOT_TOKEN`·`TELEGRAM_WEBHOOK_SECRET` ·
  Firebase(Secret Manager) `TELEGRAM_BOT_TOKEN`. **봇 토큰을 바꾸면 세 곳 모두** 바꾼다.
- ⚠️ **시크릿에 BOM·CRLF 를 넣지 말 것.** PowerShell 로 만들면 값 앞에 BOM(3바이트), 뒤에 CRLF 가 붙는다.
  서버는 걷어내지만(`adminOk`), **다른 도구로 그 키를 쓰면 401** 이 난다. 실제로 `bugchamp-admin-key` 가
  40자인데 46바이트로 저장돼 있었다(2026-09-17 에 v2 로 정리 — 값은 그대로, 40바이트·BOM 없음).
  만들 때: `printf '%s' "$KEY" | gcloud secrets versions add <이름> --data-file=-`
  확인: `gcloud secrets versions access latest --secret=<이름> | wc -c` 가 키 길이와 같아야 한다.
- 크론 SQL: `docs/_sql_20260915_ops_monitor.sql`(비밀값 자리표시 — 실제 값 넣은 파일은 커밋 금지).
- 크래시 함수 배포: `firebase/` 폴더에서 `firebase deploy --only functions:ops --project bugchamp`.
- ⚠️ iOS 크래시는 dSYM 업로드(Codemagic 단계)를 붙여야 함수 이름으로 읽힌다 — 아직 안 붙였다.

## 텔레그램 운영 명령 · 채팅 요약 (2026-09-15)

전용 봇 대화방에서 `/` 를 누르면 명령 메뉴가 뜬다(`setMyCommands` 등록). 목록은 `/help`.

| 명령 | 하는 일 | 확인 버튼 |
|---|---|---|
| `/stats` | 지금 통계 | - |
| `/user 닉네임·uid` | 계정 조회(운영 패널과 같은 함수 `lookupUser`) | - |
| `/chat` · `/chat 50` · `/chat 닉네임` | 최근 채팅 | - |
| `/del 번호` | 채팅 삭제 | - |
| `/say 내용` | 운영자 채팅 | - |
| `/chatmin N` | 채팅 요약 기준(기본 5) — `ops_settings.chat_summary_min` | - |
| `/notice 제목 \| 본문` | 공지 | ✅ |
| `/mail 대상 \| 제목 \| 본문 \| 젤리 100 골드 5만` | 한 명 우편 | ✅ |
| `/mailall 제목 \| 본문 \| 보상` | 전체 우편 | ✅ |
| `/code 코드 \| 보상 \| 횟수` | 선물코드 | ✅ |
| `/grant 대상 \| 상품id` | 상품 지급(`grantProduct`, 소모품은 우편) | ✅ |

- 받는 곳은 **우리 방(chat id)뿐**. 재화·전체 발송은 **[실행][취소] 버튼**, 30분 지나면 만료, 두 번 눌러도 한 번만 실행.
- 확인 대기는 `ops_settings`(`tg_pending:*`)에 둔다 — Cloud Run 인스턴스가 여럿이어도 버튼이 동작하게.
- 지급 상한은 운영 패널과 같은 `rewardFields`.
- ⚠️ 웹훅 `allowed_updates` 에 **`callback_query`** 가 있어야 버튼이 온다(2026-09-15 재등록).
- **채팅 요약**: `ops-watchdog`(10분)이 마지막 요약 뒤 새 채팅이 기준 이상 쌓이면 묶어서 보낸다
  (커서 `ops_settings.chat_summary_cursor`). 기준보다 적으면 기다렸다가 이어서 센다.
  다른 언어 글은 서버 `/ops/chat-ko` 가 한국어로 번역해 아래 줄에 붙인다(앱 채팅 번역과 하루 한도 공용 · 인증 = 양쪽이 가진
  `TELEGRAM_BOT_TOKEN` 의 해시 · 실패하면 원문만). 길드 글은 `[길드]`, 도움 요청 카드는 뺀다. `/chat` 도 같다.
