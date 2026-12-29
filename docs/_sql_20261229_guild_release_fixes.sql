-- 목적: 길드 출시 전 점검 2가지 — ① 끝난 미션에 뒤늦게 들어오는 도움을 막는다(합산은 넘었는데 실패로 굳던 것)
--       ② 길드가 없는 동안 받은 미션 코인을 계정에 보관한다(조용히 사라지던 것)
-- 작성: 2026-12-29
-- 위험: 없음(함수 3개 교체 — 표·데이터는 바꾸지 않는다). 재실행해도 안전.
-- 되돌리기: 맨 아래 ROLLBACK 절.
-- 순서: `_sql_20261229_guild_coin_wallet.sql` 다음. 서버 배포보다 먼저(지금 서버와도 맞는다).

begin;

-- ① 도움 넣기 — 미션 행을 잠근 채 자리뿐 아니라 끝났는지도 본다.
create or replace function public.guild_mission_helper_cap()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  m guild_missions%rowtype;
  n int;
begin
  select * into m from guild_missions where id = new.mission_id for update;
  if not found then raise exception 'mission_not_found'; end if;
  if m.settled or m.ends_at <= clock_timestamp() then raise exception 'mission_closed'; end if;
  select count(*) into n from guild_mission_helpers where mission_id = new.mission_id;
  if n >= m.helper_max then raise exception 'helpers_full'; end if;
  return new;
end;
$$;

create or replace function guild_mission_help(
  p_mission uuid, p_user uuid, p_nick text, p_power double precision, p_stage int,
  p_day text, p_max_rewards int
) returns jsonb language plpgsql security definer set search_path = public as $$
declare
  n  int;
  rw boolean;
begin
  perform pg_advisory_xact_lock(hashtext('guild_mission_help:' || p_user::text));
  select count(*) into n from guild_mission_helpers
   where user_id = p_user and day_key = p_day and rewarded;
  rw := n < p_max_rewards;
  begin
    insert into guild_mission_helpers (mission_id, user_id, nickname, power, stage, day_key, rewarded)
    values (p_mission, p_user, coalesce(p_nick, ''), greatest(0, p_power), greatest(1, p_stage),
            p_day, rw);
  exception
    when unique_violation then
      return jsonb_build_object('error', 'already_helped');
    when foreign_key_violation then
      return jsonb_build_object('error', 'mission_not_found');
    when raise_exception then
      return jsonb_build_object('error',
        case when sqlerrm in ('mission_not_found', 'mission_closed') then sqlerrm else 'helpers_full' end);
  end;
  return jsonb_build_object('ok', true, 'rewarded', rw);
end;
$$;

-- ② 코인 더하기 — 길드가 없으면 보관함으로(다음 가입 때 트리거가 돌려준다). 기여도는 그 길드 것이라 없다.
create or replace function guild_add_coins(p_user uuid, p_coins int)
returns void language plpgsql security definer set search_path = public as $$
begin
  if coalesce(p_coins, 0) <= 0 then return; end if;
  update guild_members
     set coins = coins + p_coins,
         contribution = contribution + p_coins
   where user_id = p_user;
  if not found then
    insert into guild_coin_wallets (user_id, coins) values (p_user, p_coins)
    on conflict (user_id) do update
      set coins = guild_coin_wallets.coins + excluded.coins, updated_at = now();
  end if;
end;
$$;

revoke execute on function guild_mission_help(uuid, uuid, text, double precision, int, text, int) from public, anon, authenticated;
revoke execute on function guild_add_coins(uuid, int) from public, anon, authenticated;

commit;

-- 확인: 셋 다 true 면 성공.
select
  pg_get_functiondef('public.guild_mission_helper_cap()'::regprocedure) like '%mission_closed%' as close_ok,
  pg_get_functiondef('guild_add_coins(uuid,int)'::regprocedure) like '%guild_coin_wallets%' as wallet_ok,
  not has_function_privilege('authenticated', 'guild_add_coins(uuid,int)', 'execute')
    and not has_function_privilege('authenticated',
      'guild_mission_help(uuid,uuid,text,double precision,int,text,int)', 'execute') as private_ok;

-- ROLLBACK: 예전 정의를 다시 돌린다 —
--   guild_mission_helper_cap · guild_add_coins = `_sql_20261001_guild_missions.sql` 의 create or replace 절
--     (guild_add_coins 뒤에 revoke 줄도 함께), guild_mission_help = `_sql_20261005_guild_fixes.sql` ② 절.
