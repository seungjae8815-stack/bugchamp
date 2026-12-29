-- 목적: 길드 선물(길드원이 상품을 사면 모두에게 상자)·길드 패스 기록 — 서버 전용 표 4개 + 수령 함수 1개.
-- 작성: 2026-12-29
-- 위험: 없음(새 테이블·새 함수만. 기존 데이터는 건드리지 않는다)
-- 되돌리기: 맨 아래 ROLLBACK 절. 서버를 먼저 되돌린 뒤에. ⚠️ 출시 뒤에 지우면 받은 기록이 사라져 다시 받게 된다.
-- 순서: 길드 5단계 **서버 배포보다 먼저**. 재실행해도 안전.

begin;

-- 선물 한 줄 = 결제 한 건. purchase_key(영수증 고유값)가 유일해 같은 결제로 두 번 생기지 않는다.
create table if not exists guild_gifts (
  id           bigint generated always as identity primary key,
  guild_id     uuid not null references guilds(id) on delete cascade,
  buyer_id     uuid not null references auth.users(id) on delete cascade,
  buyer_nick   text not null default '',
  size         text not null,
  purchase_key text not null unique,
  show_name    boolean not null default false,
  created_at   timestamptz not null default now()
);
create index if not exists guild_gifts_guild_idx on guild_gifts (guild_id, created_at);

create table if not exists guild_gift_claims (
  gift_id    bigint not null references guild_gifts(id) on delete cascade,
  user_id    uuid   not null references auth.users(id) on delete cascade,
  day_key    text   not null,
  claimed_at timestamptz not null default now(),
  primary key (gift_id, user_id)
);
create index if not exists guild_gift_claims_user_idx on guild_gift_claims (user_id, claimed_at);

-- 길드 패스가 끝나는 시각(원본은 서버 세이브 — 길드원 몫을 세려고 옮겨 적는다).
create table if not exists guild_passes (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  expires_at timestamptz not null
);

-- 패스 몫을 받은 기록: start:<몇 번째 구매> · own:<날> · share:<날>. 유일 키라 두 번 못 받는다.
create table if not exists guild_pass_claims (
  user_id    uuid not null references auth.users(id) on delete cascade,
  claim_key  text not null,
  claimed_at timestamptz not null default now(),
  primary key (user_id, claim_key)
);

-- 정책 없이 켠다 = 앱은 읽지도 쓰지도 못한다(누가 샀는지 숨긴다).
alter table guild_gifts       enable row level security;
alter table guild_gift_claims enable row level security;
alter table guild_passes      enable row level security;
alter table guild_pass_claims enable row level security;
revoke all on guild_gifts, guild_gift_claims, guild_passes, guild_pass_claims from public, anon, authenticated;
grant select, insert, update, delete
  on guild_gifts, guild_gift_claims, guild_passes, guild_pass_claims to service_role;

-- 받을 수 있는 선물을 오래된 것부터 하루 상한까지 받는다. 같은 사람의 요청은 한 줄로 세운다.
create or replace function guild_gift_claim(
  p_user uuid, p_guild uuid, p_day text, p_since timestamptz, p_max int)
returns table (id bigint, size text)
language plpgsql security definer set search_path = public as $$
#variable_conflict use_column
declare
  v_left int;
begin
  perform pg_advisory_xact_lock(hashtext('guild_gift:' || p_user::text));
  select p_max - count(*) into v_left
    from guild_gift_claims c where c.user_id = p_user and c.day_key = p_day;
  if v_left <= 0 then return; end if;
  return query
  with pick as (
    select g.id, g.size
      from guild_gifts g
      join guild_members m on m.guild_id = g.guild_id and m.user_id = p_user
     where g.guild_id = p_guild
       and g.created_at >= p_since
       and g.created_at >= m.joined_at          -- 살 때 이미 길드에 있던 사람만
       and not exists (select 1 from guild_gift_claims c
                        where c.gift_id = g.id and c.user_id = p_user)
     order by g.created_at, g.id
     limit v_left
  ), ins as (
    insert into guild_gift_claims (gift_id, user_id, day_key)
    select pick.id, p_user, p_day from pick
    on conflict do nothing
    returning gift_id
  )
  select pick.id, pick.size from pick join ins on ins.gift_id = pick.id;
end;
$$;
revoke execute on function guild_gift_claim(uuid, uuid, text, timestamptz, int) from public, anon, authenticated;
grant  execute on function guild_gift_claim(uuid, uuid, text, timestamptz, int) to service_role;

commit;

-- 확인: 셋 다 true 면 성공.
select
  (select bool_and(relrowsecurity) from pg_class where oid in (
    'public.guild_gifts'::regclass, 'public.guild_gift_claims'::regclass,
    'public.guild_passes'::regclass, 'public.guild_pass_claims'::regclass)) as rls_ok,
  not has_table_privilege('authenticated', 'public.guild_gifts', 'select') as table_locked_ok,
  not has_function_privilege('authenticated',
    'public.guild_gift_claim(uuid, uuid, text, timestamptz, int)', 'execute') as func_locked_ok;

-- ROLLBACK (적용 후 문제가 생기면 이걸 돌린다)
-- begin;
--   drop function if exists guild_gift_claim(uuid, uuid, text, timestamptz, int);
--   drop table if exists guild_pass_claims, guild_passes, guild_gift_claims, guild_gifts;
-- commit;
