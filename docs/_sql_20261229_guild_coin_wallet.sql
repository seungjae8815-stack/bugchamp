-- 목적: 길드를 나가거나(탈퇴·추방·해산) 옮겨도 길드 코인을 계정에 보관했다가 다음 길드에 들어갈 때 돌려준다
--       (2026-12-29 사장님 확정 — 길드 패스로 산 코인까지 사라지던 것). 기여도·출석 표는 예전처럼 처음부터.
-- 작성: 2026-12-29
-- 위험: 없음(새 테이블 1개 · 새 트리거 2개. 기존 데이터는 바꾸지 않는다).
-- 되돌리기: 맨 아래 ROLLBACK 절(보관 중이던 코인은 사라진다).
-- 순서: 앱 출시보다 먼저(앱이 "나가도 코인은 남는다"고 안내한다). 서버 코드는 이 표를 모른다. 재실행해도 안전.

begin;

-- 길드가 없는 동안만 줄이 있다. 서버 전용(RLS 켜고 정책 없음).
create table if not exists guild_coin_wallets (
  user_id    uuid        primary key references auth.users(id) on delete cascade,
  coins      bigint      not null check (coins > 0),
  updated_at timestamptz not null default now()
);
alter table guild_coin_wallets enable row level security;
revoke all on guild_coin_wallets from anon, authenticated;

create or replace function public.guild_coin_keep()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  -- 계정 삭제로 함께 지워지는 중이면 남길 곳이 없다(넣으면 외래키 오류로 계정 삭제가 막힌다).
  if old.coins > 0 and exists (select 1 from auth.users where id = old.user_id) then
    insert into guild_coin_wallets (user_id, coins) values (old.user_id, old.coins)
    on conflict (user_id) do update
      set coins = guild_coin_wallets.coins + excluded.coins, updated_at = now();
  end if;
  return old;
end;
$$;
drop trigger if exists guild_coin_keep_trg on guild_members;
create trigger guild_coin_keep_trg
  after delete on guild_members
  for each row execute function public.guild_coin_keep();

-- 가입이 실패하면(정원 초과·이미 길드 있음) 같은 트랜잭션이라 보관분도 그대로 남는다.
create or replace function public.guild_coin_restore()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  kept bigint;
begin
  delete from guild_coin_wallets where user_id = new.user_id returning coins into kept;
  new.coins := new.coins + coalesce(kept, 0);
  return new;
end;
$$;
drop trigger if exists guild_coin_restore_trg on guild_members;
create trigger guild_coin_restore_trg
  before insert on guild_members
  for each row execute function public.guild_coin_restore();

commit;

-- 확인: 셋 다 true 면 성공.
select
  (select relrowsecurity from pg_class where oid = 'guild_coin_wallets'::regclass) as rls_ok,
  not has_table_privilege('anon', 'guild_coin_wallets', 'select')
    and not has_table_privilege('authenticated', 'guild_coin_wallets', 'select') as private_ok,
  (select count(*) from pg_trigger
    where tgrelid = 'guild_members'::regclass
      and tgname in ('guild_coin_keep_trg', 'guild_coin_restore_trg')) = 2 as triggers_ok;

-- ROLLBACK
-- begin;
--   drop trigger if exists guild_coin_keep_trg on guild_members;
--   drop trigger if exists guild_coin_restore_trg on guild_members;
--   drop function if exists guild_coin_keep();
--   drop function if exists guild_coin_restore();
--   drop table if exists guild_coin_wallets;
-- commit;
