-- 목적: 길드전 작전 카드(집중·방해·승부수)와 7일차 출전 순서를 적는 표 — 서버 전용.
-- 작성: 2026-12-29
-- 위험: 없음(새 테이블 1개 · 새 함수 1개. 기존 데이터는 건드리지 않는다)
-- 되돌리기: 맨 아래 ROLLBACK 절. 서버를 먼저 이전 리비전으로.
-- 순서: 길드 3단계 **서버 배포보다 먼저**. 재실행해도 안전.

begin;

-- 2~6일차 줄 = 그날 건 카드, 7일차 줄 = 출전 순서(유저 id 배열).
create table if not exists guild_war_plans (
  week       text not null,
  guild_id   uuid not null references guilds(id) on delete cascade,
  day        int  not null check (day between 2 and 7),
  card       text check (card in ('focus', 'disrupt', 'stakes')),
  lineup     jsonb,
  set_by     uuid,
  updated_at timestamptz not null default now(),
  primary key (week, guild_id, day),
  check ((day = 7 and card is null) or (day < 7 and card is not null))
);
-- 종류마다 한 주에 한 장.
create unique index if not exists guild_war_plans_card_uq
  on guild_war_plans (week, guild_id, card) where card is not null;

-- 정책 없이 켠다 = 앱은 읽지도 쓰지도 못한다(상대가 미리 볼 수 없다).
alter table guild_war_plans enable row level security;
revoke all on guild_war_plans from public, anon, authenticated;
grant select, insert, update, delete on guild_war_plans to service_role;

-- 카드 걸기(p_card = null 이면 뺀다). p_min_day 앞(이미 시작된 날)에 쓴 종류면 false.
create or replace function guild_war_set_card(
  p_week text, p_guild uuid, p_day int, p_card text, p_min_day int, p_user uuid)
returns boolean language plpgsql security definer set search_path = public as $$
begin
  if p_day < p_min_day or p_day > 6 then return false; end if;
  -- 길드장·부길드장이 동시에 눌러도 한 줄로.
  perform pg_advisory_xact_lock(hashtext('guild_war_card:' || p_week || p_guild::text));
  if p_card is null then
    delete from guild_war_plans where week = p_week and guild_id = p_guild and day = p_day;
    return true;
  end if;
  if exists (select 1 from guild_war_plans
              where week = p_week and guild_id = p_guild and card = p_card and day < p_min_day) then
    return false;
  end if;
  delete from guild_war_plans
   where week = p_week and guild_id = p_guild and (day = p_day or card = p_card);
  insert into guild_war_plans (week, guild_id, day, card, set_by)
  values (p_week, p_guild, p_day, p_card, p_user);
  return true;
end;
$$;
revoke execute on function guild_war_set_card(text, uuid, int, text, int, uuid) from public, anon, authenticated;
grant  execute on function guild_war_set_card(text, uuid, int, text, int, uuid) to service_role;

commit;

-- 확인: 셋 다 true 면 성공.
select
  (select relrowsecurity from pg_class where oid = 'public.guild_war_plans'::regclass) as rls_ok,
  not has_table_privilege('authenticated', 'public.guild_war_plans', 'select') as table_locked_ok,
  not has_function_privilege('authenticated',
    'public.guild_war_set_card(text, uuid, int, text, int, uuid)', 'execute') as func_locked_ok;

-- ROLLBACK (적용 후 문제가 생기면 이걸 돌린다)
-- begin;
--   drop function if exists guild_war_set_card(text, uuid, int, text, int, uuid);
--   drop table if exists guild_war_plans;
-- commit;
