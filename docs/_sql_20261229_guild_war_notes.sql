-- 목적: 길드전 "오늘의 작전" 글 — 길드원만 보는 글이라 누구나 보는 길드 소개(guilds.notice)와 따로 둔다.
-- 작성: 2026-12-29
-- 위험: 없음(새 테이블 1개. 기존 데이터는 건드리지 않는다)
-- 되돌리기: 맨 아래 ROLLBACK 절. 서버를 먼저 이전 리비전으로.
-- 순서: 길드 4단계 **서버 배포보다 먼저**. 재실행해도 안전.

begin;

create table if not exists guild_war_notes (
  week     text not null,
  guild_id uuid not null references guilds(id) on delete cascade,
  body     text not null default '',
  day      int  not null default 1 check (day between 1 and 7),
  set_by   uuid,
  primary key (week, guild_id)
);

-- 정책 없이 켠다 = 앱은 읽지도 쓰지도 못한다(상대가 작전을 볼 수 없다).
alter table guild_war_notes enable row level security;
revoke all on guild_war_notes from public, anon, authenticated;
grant select, insert, update, delete on guild_war_notes to service_role;

commit;

-- 확인: 둘 다 true 면 성공.
select
  (select relrowsecurity from pg_class where oid = 'public.guild_war_notes'::regclass) as rls_ok,
  not has_table_privilege('authenticated', 'public.guild_war_notes', 'select') as table_locked_ok;

-- ROLLBACK (적용 후 문제가 생기면 이걸 돌린다)
-- begin;
--   drop table if exists guild_war_notes;
-- commit;
