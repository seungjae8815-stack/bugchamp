-- 목적: 길드전 상대 찾기 새 판 — 같은 티어 안에서 **지난주 점수가 가까운 길드**와 붙이고, 너무 차이 나면
--       붙이지 않는다(서버가 야생 길드를 상대로 준다). 야생 길드 인원으로 쓸 우리 인원(size_a)도 적어 둔다.
-- 작성: 2026-12-29
-- 위험: 없음(새 칸 1개 · 새 함수 1개. 기존 행은 바뀌지 않는다. 옛 함수 guild_war_match 는 그대로 둔다)
-- 되돌리기: 맨 아래 ROLLBACK 절. 서버를 먼저 이전 리비전으로.
-- 순서: 길드 2단계 **서버 배포보다 먼저**. 재실행해도 안전.

begin;

alter table guild_war_matches add column if not exists size_a int not null default 0;

create or replace function guild_war_match_v2(
  p_week text, p_guild uuid, p_min int, p_prev text default null, p_max_ratio float8 default 0)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  m     guild_war_matches%rowtype;
  me    guilds%rowtype;
  n     int;
  mine  float8;
  opp   uuid;
  prev  uuid;
begin
  -- 두 길드가 동시에 조회해도 같은 상대를 두 번 잡지 않게 주마다 한 줄로 세운다.
  perform pg_advisory_xact_lock(hashtext('guild_war_match:' || p_week));
  select * into m from guild_war_matches
   where week = p_week and (guild_a = p_guild or guild_b = p_guild) limit 1;
  if found then return to_jsonb(m); end if;
  select count(*) into n from guild_members where guild_id = p_guild;
  if n < p_min then return null; end if;
  select * into me from guilds where id = p_guild;
  select case when w.guild_a = p_guild then w.guild_b else w.guild_a end into prev
    from guild_war_matches w
   where w.week = p_prev and (w.guild_a = p_guild or w.guild_b = p_guild)
   limit 1;
  select coalesce(sum(s.score), 0) into mine
    from guild_war_scores s where s.week = p_prev and s.guild_id = p_guild;

  with cand as (
    select g.id, g.tier, g.gr,
           (select coalesce(sum(s.score), 0)::float8 from guild_war_scores s
             where s.week = p_prev and s.guild_id = g.id) as pts
      from guilds g
     where g.id <> p_guild
       and (select count(*) from guild_members x where x.guild_id = g.id) >= p_min
       and not exists (select 1 from guild_war_matches w
                        where w.week = p_week and (w.guild_a = g.id or w.guild_b = g.id))
  ), gap as (
    -- 지난주 점수 비(로그). 한쪽이라도 기록이 없으면 0(모름).
    select c.*, case when mine > 0 and c.pts > 0 then abs(ln(mine / c.pts)) else 0 end as d
      from cand c
  )
  select id into opp from gap
   where p_max_ratio <= 1 or d <= ln(p_max_ratio)
   order by (id is not distinct from prev) asc, (tier = me.tier) desc, d,
            abs(gr - me.gr), random()
   limit 1;

  insert into guild_war_matches (week, guild_a, guild_b, tier_a, tier_b, size_a)
  values (p_week, p_guild, opp, me.tier,
          coalesce((select tier from guilds where id = opp), me.tier), n)
  returning * into m;
  return to_jsonb(m);
end;
$$;

-- 서버(service_role)만 부른다.
revoke execute on function guild_war_match_v2(text, uuid, int, text, float8) from public, anon, authenticated;
grant  execute on function guild_war_match_v2(text, uuid, int, text, float8) to service_role;

commit;

-- 확인: 둘 다 true 면 성공.
select
  exists (select 1 from information_schema.columns
           where table_schema = 'public' and table_name = 'guild_war_matches' and column_name = 'size_a') as size_a_ok,
  not has_function_privilege('authenticated',
    'public.guild_war_match_v2(text, uuid, int, text, float8)', 'execute') as locked_ok;

-- ROLLBACK (적용 후 문제가 생기면 이걸 돌린다)
-- begin;
--   drop function if exists guild_war_match_v2(text, uuid, int, text, float8);
--   alter table guild_war_matches drop column if exists size_a;
-- commit;
