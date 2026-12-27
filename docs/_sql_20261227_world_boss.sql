-- 목적: 월드 보스(주마다 모두가 함께 치는 보스 하나) — 전체 피해·유저별 피해를 서버 전용 테이블에 적는다.
-- 작성: 2026-12-27
-- 위험: 없음(새 테이블 2개·새 함수 2개만. 기존 데이터는 건드리지 않는다).
-- 되돌리기: 맨 아래 ROLLBACK 절.
-- 순서: 서버 재배포 **전에** 돌린다(안 돌리면 월드 보스 화면만 "불러오지 못했어요"가 뜬다). 다시 돌려도 안전하다.
-- 규칙: packages/core_run/lib/src/world_boss_config.dart · 수치: battle.json → worldBoss

begin;

create table if not exists world_boss (
  week       text             primary key,          -- 결투 시즌 주(월요일 날짜)
  goal       double precision not null,             -- 목표 = 바로 앞 보스가 받은 전체 피해(바닥 있음)
  damage     double precision not null default 0,
  updated_at timestamptz      not null default now()
);

create table if not exists world_boss_hits (
  week       text             not null,
  user_id    uuid             not null references auth.users(id) on delete cascade,
  nickname   text             not null default '',
  avatar     text,
  damage     double precision not null default 0,
  hits       int              not null default 0,
  day_key    text             not null default '',  -- 아래 횟수를 센 날(KST)
  day_hits   int              not null default 0,
  updated_at timestamptz      not null default now(),
  primary key (week, user_id)
);
create index if not exists world_boss_hits_rank_idx on world_boss_hits (week, damage desc);

-- 정책 없이 RLS 만 켠다 = 서버(service_role) 전용.
alter table world_boss      enable row level security;
alter table world_boss_hits enable row level security;
revoke all on world_boss, world_boss_hits from anon, authenticated;

-- 그 주 목표 — 줄이 있으면 그 값, 없으면 바로 앞 보스가 받은 피해.
create or replace function world_boss_goal(p_week text, p_first double precision, p_min double precision)
returns double precision language sql stable security definer set search_path = public as $$
  select coalesce(
    (select goal from world_boss where week = p_week),
    greatest(p_min, coalesce(
      (select damage from world_boss where week < p_week order by week desc limit 1), p_first)));
$$;

-- 공격 한 번 — 하루 횟수 확인과 피해 더하기를 한 번에(동시에 눌러도 횟수를 못 넘는다).
create or replace function world_boss_hit(
  p_week text, p_user uuid, p_nick text, p_avatar text, p_day text, p_damage double precision,
  p_max_daily int, p_cap_share double precision, p_first double precision, p_min double precision
) returns jsonb language plpgsql security definer set search_path = public as $$
declare
  g    double precision;
  dmg  double precision;
  n    int;
begin
  insert into world_boss (week, goal) values (p_week, world_boss_goal(p_week, p_first, p_min))
  on conflict (week) do nothing;
  select goal into g from world_boss where week = p_week;
  dmg := greatest(0, least(p_damage, g * p_cap_share));

  insert into world_boss_hits as h (week, user_id, nickname, avatar, damage, hits, day_key, day_hits)
  values (p_week, p_user, p_nick, p_avatar, dmg, 1, p_day, 1)
  on conflict (week, user_id) do update set
    nickname = p_nick, avatar = p_avatar,
    damage   = h.damage + dmg,
    hits     = h.hits + 1,
    day_hits = case when h.day_key = p_day then h.day_hits + 1 else 1 end,
    day_key  = p_day,
    updated_at = now()
  where h.day_key <> p_day or h.day_hits < p_max_daily
  returning day_hits into n;
  if n is null then return jsonb_build_object('ok', false); end if;

  update world_boss set damage = damage + dmg, updated_at = now() where week = p_week;
  return jsonb_build_object('ok', true, 'damage', dmg, 'dayHits', n);
end;
$$;

-- 화면 하나에 필요한 것 전부(전체 피해·목표·참가 수·내 기록·내 순위·상위 20명).
create or replace function world_boss_view(
  p_week text, p_user uuid, p_day text, p_first double precision, p_min double precision
) returns jsonb language sql stable security definer set search_path = public as $$
  with me as (select * from world_boss_hits where week = p_week and user_id = p_user)
  select jsonb_build_object(
    'goal',     world_boss_goal(p_week, p_first, p_min),
    'damage',   coalesce((select damage from world_boss where week = p_week), 0),
    'people',   (select count(*) from world_boss_hits where week = p_week),
    'myDamage', coalesce((select damage from me), 0),
    'myHits',   coalesce((select hits from me), 0),
    'dayHits',  coalesce((select day_hits from me where day_key = p_day), 0),
    'myRank',   (select count(*) + 1 from world_boss_hits h, me where h.week = p_week and h.damage > me.damage
                 having (select count(*) from me) > 0),
    'top', coalesce((
      select jsonb_agg(jsonb_build_object('nickname', t.nickname, 'avatar', t.avatar, 'damage', t.damage,
                                          'me', t.user_id = p_user) order by t.damage desc, t.updated_at)
      from (select * from world_boss_hits where week = p_week order by damage desc, updated_at limit 20) t
    ), '[]'::jsonb));
$$;

revoke execute on function world_boss_goal(text, double precision, double precision) from public, anon, authenticated;
revoke execute on function world_boss_hit(text, uuid, text, text, text, double precision, int, double precision, double precision, double precision) from public, anon, authenticated;
revoke execute on function world_boss_view(text, uuid, text, double precision, double precision) from public, anon, authenticated;
grant execute on function world_boss_goal(text, double precision, double precision) to service_role;
grant execute on function world_boss_hit(text, uuid, text, text, text, double precision, int, double precision, double precision, double precision) to service_role;
grant execute on function world_boss_view(text, uuid, text, double precision, double precision) to service_role;

commit;

-- 확인(둘 다 true 여야 한다)
select '① 테이블 2개' as "확인",
       (select count(*) from information_schema.tables
         where table_schema = 'public' and table_name in ('world_boss','world_boss_hits')) = 2 as ok
union all
select '② 앱에서는 못 부른다',
       not has_function_privilege('authenticated', 'world_boss_view(text,uuid,text,double precision,double precision)', 'execute')
       and not has_table_privilege('anon', 'world_boss_hits', 'select');

-- ROLLBACK (적용 후 문제가 생기면 이걸 돌린다 — 서버를 먼저 월드 보스가 꺼진 버전으로)
-- begin;
--   drop function if exists world_boss_hit(text, uuid, text, text, text, double precision, int, double precision, double precision, double precision);
--   drop function if exists world_boss_view(text, uuid, text, double precision, double precision);
--   drop function if exists world_boss_goal(text, double precision, double precision);
--   drop table if exists world_boss_hits;
--   drop table if exists world_boss;
-- commit;
