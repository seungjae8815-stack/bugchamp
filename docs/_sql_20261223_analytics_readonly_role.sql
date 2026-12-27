-- 목적: 분석용 읽기 전용 DB 계정 `analytics_ro` — 운영 수치(가입·잔존·결제·이정표)를 SQL Editor 에 손으로 붙여 넣지 않고
--       개발 PC 에서 바로 조회하려고(2026-12-23 사장님). 계정은 `analytics` 스키마의 **뷰 5개만** 읽는다.
-- 작성: 2026-12-23
-- 위험: 없음(기존 테이블·데이터·권한 변경 없음 — 새 스키마·뷰·계정만 만든다).
--   · 원본 테이블에는 권한을 주지 않는다. 뷰는 만든 계정(postgres) 권한으로 읽어서 RLS 를 따로 풀 필요가 없다.
--   · `analytics` 스키마는 API(PostgREST)에 노출되지 않고 anon·authenticated 는 권한이 없다 — 앱에서는 못 읽는다.
--   · 뷰에서 뺀 것: auth.users 의 이메일·비밀번호 해시 등(id·가입 시각·마지막 로그인만) · verified_purchases 의 영수증 토큰.
--     ⚠️ `saves.data` 는 통째로 보인다(닉네임·진행도·결제 지급 기록 키 포함) — 접속 주소를 저장소·채팅에 적지 않는다.
--   · 계정은 읽기 전용 트랜잭션 · 쿼리 15초 제한 · 동시 접속 3개.
-- 비밀번호: **이 파일에 적지 않는다.** 이 SQL 은 로그인할 수 없는 계정을 만들고, 적용한 뒤 SQL Editor 에서 직접 한 줄을 돌린다:
--     alter role analytics_ro with login password '<직접 정한 긴 비밀번호>';
-- 접속: 대시보드 Connect → Direct → Session pooler 의 host·port, 사용자 이름 `analytics_ro.<프로젝트 ref>`.
--       비밀번호만 개발 PC 환경변수 `BUGCHAMP_RO_PW` 에 넣는다(주소에 끼워 넣지 않는다 — 기호·한글은 주소에서 깨진다).
-- 영향 행 수: 0
-- 앱·서버·Edge Function: 고칠 것 없음(아무도 이 스키마를 읽지 않는다).
-- 되돌리기: 아래 ROLLBACK 절.

begin;

create schema if not exists analytics;

create or replace view analytics.users as
  select id, created_at, last_sign_in_at from auth.users;
create or replace view analytics.saves as
  select * from public.saves;
create or replace view analytics.profiles as
  select * from public.profiles;
create or replace view analytics.verified_purchases as
  select user_id, product_id, order_id, environment, verified_at
  from public.verified_purchases;
create or replace view analytics.funnel_events as
  select * from public.funnel_events;

do $$
begin
  if not exists (select 1 from pg_roles where rolname = 'analytics_ro') then
    create role analytics_ro nologin connection limit 3;
  end if;
end $$;

revoke all on schema analytics from public, anon, authenticated;
grant usage on schema analytics to analytics_ro;
grant select on all tables in schema analytics to analytics_ro;

alter role analytics_ro set default_transaction_read_only = on;
alter role analytics_ro set statement_timeout = '15s';
alter role analytics_ro set search_path = analytics;

commit;

-- 확인(적용 뒤): 뷰 5개가 보여야 한다.
-- select table_name from information_schema.role_table_grants
-- where grantee = 'analytics_ro' order by 1;

-- ROLLBACK (계정·뷰를 없앤다 — 원본 테이블은 그대로)
-- begin;
--   drop owned by analytics_ro;
--   drop role if exists analytics_ro;
--   drop schema if exists analytics cascade;
-- commit;
