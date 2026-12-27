-- 목적: 신규 유저 이정표 기록(funnel_events)이 2026-11-14 부터 한 줄도 안 쌓였다(2026-12-23 조회 0행).
--       앱 `domain/funnel_log.dart` 는 upsert(on conflict (user_id, event) do nothing)로 넣는데,
--       Postgres 는 on conflict 에 적힌 칸의 **읽기 권한**을 요구한다. 표에는 넣기 권한만 있어 매번 거절됐다.
--       로그인 사용자에게 그 두 칸의 읽기 권한만 준다.
-- 작성: 2026-12-23
-- 위험: 없음 — 권한 한 줄. 읽기 **정책**은 만들지 않으므로 RLS 가 앱의 조회를 계속 0행으로 막는다
--       (자기 줄도 못 읽는다 — 앱은 읽지 않는다). `at` 칸 권한은 주지 않는다.
-- 영향 행 수: 0 (데이터 변경 없음)
-- 앱·서버: 고칠 것 없음 — 지금 나가 있는 앱이 5분마다 다시 보내서, 적용한 뒤 접속한 유저부터 쌓인다.
--          (이미 지난 이정표는 기기에 "아직 못 보냄"으로 남아 있어 적용 뒤 한꺼번에 들어온다 —
--           그 줄들의 시각은 닿은 때가 아니라 적용 뒤 접속한 때다. 걸린 시간은 **적용일 뒤 가입자**로만 본다.)
-- 되돌리기: 아래 ROLLBACK 절.

begin;

grant select (user_id, event) on public.funnel_events to authenticated;

commit;

-- 확인(적용 뒤 하루쯤 지나서): 0 이 아니면 고쳐진 것이다.
-- select count(*), min(at), max(at) from public.funnel_events;

-- ROLLBACK
-- begin;
--   revoke select (user_id, event) on public.funnel_events from authenticated;
-- commit;
