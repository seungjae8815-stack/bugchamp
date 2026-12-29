-- 목적: 길드장·부길드장이 길드원에게 멤버 등급을 부여(2026-12-29 사장님 확정). 자동 등급(기여도)보다 높을 때만 보인다 · 표시 전용.
-- 작성: 2026-12-29
-- 위험: 없음(기본값 있는 새 칸 1개 · 멤버 목록 함수에 칸 1개 추가. 기존 데이터는 바꾸지 않는다).
-- 되돌리기: 맨 아래 ROLLBACK 절(부여한 등급은 사라진다).
-- 순서: 길드 앱·서버 배포보다 먼저. 재실행해도 안전. 옛 서버는 새 칸을 읽지 않는다.

begin;

alter table guild_members add column if not exists given_rank text not null default '';
comment on column guild_members.given_rank is '길드장·부길드장이 부여한 멤버 등급 id(guild.json memberRanks). 빈 값 = 기여도 자동만';

-- 돌려주는 칸이 늘어 create or replace 로는 바꿀 수 없다 — 지우고 다시 만든다(같은 트랜잭션).
drop function if exists guild_member_list(uuid);
create function guild_member_list(p_guild uuid)
returns table(guild_id uuid, user_id uuid, role text, joined_at timestamptz,
              last_seen timestamptz, contribution bigint,
              nickname text, power double precision, badge text, given_rank text)
language sql stable security definer set search_path = public as $$
  select m.guild_id, m.user_id, m.role, m.joined_at, m.last_seen, m.contribution,
         coalesce(p.nickname, ''), coalesce(p.power, 0)::double precision, coalesce(p.badge, ''),
         m.given_rank
  from guild_members m
  left join profiles p on p.id = m.user_id
  where m.guild_id = p_guild;
$$;
revoke execute on function guild_member_list(uuid) from public, anon, authenticated;
grant  execute on function guild_member_list(uuid) to service_role;

commit;

-- PostgREST 가 바뀐 함수를 바로 알게 한다.
notify pgrst, 'reload schema';

-- 확인: 둘 다 true 여야 한다.
select
  exists(select 1 from information_schema.columns
          where table_name = 'guild_members' and column_name = 'given_rank') as 칸,
  has_function_privilege('service_role', 'guild_member_list(uuid)', 'execute')
    and not has_function_privilege('authenticated', 'guild_member_list(uuid)', 'execute') as 함수권한;

-- ROLLBACK (적용 후 문제가 생기면 이걸 돌린다)
-- begin;
--   drop function if exists guild_member_list(uuid);
--   create function guild_member_list(p_guild uuid)
--   returns table(guild_id uuid, user_id uuid, role text, joined_at timestamptz,
--                 last_seen timestamptz, contribution bigint,
--                 nickname text, power double precision, badge text)
--   language sql stable security definer set search_path = public as $$
--     select m.guild_id, m.user_id, m.role, m.joined_at, m.last_seen, m.contribution,
--            coalesce(p.nickname, ''), coalesce(p.power, 0)::double precision, coalesce(p.badge, '')
--     from guild_members m left join profiles p on p.id = m.user_id where m.guild_id = p_guild;
--   $$;
--   revoke execute on function guild_member_list(uuid) from public, anon, authenticated;
--   grant  execute on function guild_member_list(uuid) to service_role;
--   alter table guild_members drop column if exists given_rank;
-- commit;
