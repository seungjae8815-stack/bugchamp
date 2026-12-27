-- 목적: 이정표 기록(funnel_events)이 2026-12-23 권한 추가 뒤에도 0행이다(2026-12-27 조회).
--       앱은 upsert(on conflict (user_id, event) do nothing)로 넣는데, Postgres 는 이때 읽기 권한뿐 아니라
--       **읽기 정책**도 새 줄에 적용한다. 정책이 없어 매번 거절됐다. 자기 줄만 읽는 정책을 더한다.
-- 작성: 2026-12-27
-- 위험: 없음 — 로그인 사용자가 자기 줄의 두 칸(user_id·event)만 읽을 수 있게 된다. 남의 줄은 계속 못 읽는다.
-- 영향 행 수: 0 (데이터 변경 없음)
-- 앱·서버: 고칠 것 없음. 되돌리기: 아래 ROLLBACK 절.

begin;

drop policy if exists funnel_events_select_own on public.funnel_events;
create policy funnel_events_select_own on public.funnel_events
  for select to authenticated using (user_id = (select auth.uid()));

commit;

-- 확인(true 여야 한다). 줄이 쌓이는지는 적용 몇 시간 뒤에 따로 본다.
select count(*) = 1 as ok from pg_policies
 where tablename = 'funnel_events' and policyname = 'funnel_events_select_own';

-- ROLLBACK
-- begin;
--   drop policy if exists funnel_events_select_own on public.funnel_events;
-- commit;
