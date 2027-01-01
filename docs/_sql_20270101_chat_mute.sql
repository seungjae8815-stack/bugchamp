-- 목적: 채팅 도배 자동 금지(경고 → 5분 → 30분 → 하루) · 운영자가 텔레그램으로 거는 채팅 금지(/mute)
-- 작성: 2027-01-01
-- 위험: 없음(새 테이블 1개 · 새 인덱스 · 함수. 채팅 글은 건드리지 않는다). 돌린 순간부터 모든 앱 버전에 적용된다.
-- 되돌리기: 맨 아래 ROLLBACK 절.
-- 순서: 서버 재배포 **전에** 돌린다(/mute 가 이 표를 쓴다). 다시 돌려도 안전하다.
--
-- 규칙(2027-01-01 사장님 확정): 1분에 8개 넘게, 또는 같은 글을 5분 안에 3번(5글자 이상 — "ㅋㅋㅋ"는 봐준다) →
--   첫 번째 경고 · 두 번째 5분 · 세 번째 30분 · 그다음부터 하루. 7일 동안 조용하면 경고부터 다시.
-- 걸린 글 자체는 올라간다 — 거절하면 트랜잭션이 되돌려져 벌칙 기록도 함께 사라진다.

begin;

create table if not exists public.chat_mutes (
  user_id        uuid primary key references auth.users(id) on delete cascade,
  nickname       text        not null default '',
  strikes        int         not null default 0,
  last_strike_at timestamptz,
  muted_until    timestamptz,
  reason         text        not null default 'auto'   -- auto | admin
);
-- 정책 없이 RLS 만 켠다 = 서버(service_role) 전용. 앱은 아래 chat_my_status 로 자기 것만 본다.
alter table public.chat_mutes enable row level security;
revoke all on public.chat_mutes from anon, authenticated;

create index if not exists chat_messages_user_idx
  on public.chat_messages (user_id, created_at desc);

-- 넣기 전: 금지 중이면 거절 · 3초 간격(docs/backend_supabase.md §8-2 의 함수를 대신한다).
-- 서버가 넣는 글(운영자 글 · 길드 도움 카드)은 auth.uid() 가 없어 지나간다.
create or replace function public.chat_rate_limit()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  last_at timestamptz;
begin
  if auth.uid() is null then return new; end if;
  -- 한 사람의 글을 한 줄로 세운다 — 동시에 여러 개 보내 간격·개수 검사를 피하지 못하게.
  perform pg_advisory_xact_lock(hashtext('chat:' || new.user_id::text));
  new.created_at := clock_timestamp();   -- 시각은 서버 것만(지난 시각을 보내 검사를 피하지 못하게)
  if exists (select 1 from chat_mutes
              where user_id = new.user_id and muted_until > clock_timestamp()) then
    raise exception 'chat_muted';
  end if;
  select max(created_at) into last_at from chat_messages where user_id = new.user_id;
  if last_at is not null and clock_timestamp() - last_at < interval '3 seconds' then
    raise exception 'rate_limited';
  end if;
  return new;
end;
$$;

drop trigger if exists chat_rate_limit_trg on public.chat_messages;
create trigger chat_rate_limit_trg
  before insert on public.chat_messages
  for each row execute function public.chat_rate_limit();

-- 넣은 뒤: 도배면 벌칙을 적는다.
-- shortcut: 자기 글을 지우며 도배하면 개수가 안 쌓인다, 그런 유저가 보이면 글 수를 chat_mutes 에 따로 센다.
create or replace function public.chat_spam_check()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  m     chat_mutes;
  since timestamptz;
  norm  text := lower(regexp_replace(new.body, '\s', '', 'g'));
  n     int;
  wait  interval;
begin
  if auth.uid() is null then return null; end if;
  select * into m from chat_mutes where user_id = new.user_id;
  since := coalesce(m.last_strike_at, '-infinity');   -- 이미 벌칙을 준 글은 다시 세지 않는다

  if (select count(*) from chat_messages
       where user_id = new.user_id and created_at > since
         and created_at > clock_timestamp() - interval '1 minute') <= 8
     and (char_length(norm) < 5 or
          (select count(*) from chat_messages
            where user_id = new.user_id and created_at > since
              and created_at > clock_timestamp() - interval '5 minutes'
              and lower(regexp_replace(body, '\s', '', 'g')) = norm) < 3)
  then
    return null;
  end if;

  n := case when m.last_strike_at > clock_timestamp() - interval '7 days'
            then m.strikes + 1 else 1 end;
  wait := case when n <= 1 then null
               when n = 2 then interval '5 minutes'
               when n = 3 then interval '30 minutes'
               else interval '1 day' end;
  insert into chat_mutes as c (user_id, nickname, strikes, last_strike_at, muted_until, reason)
  values (new.user_id, new.nickname, n, clock_timestamp(), clock_timestamp() + wait, 'auto')
  on conflict (user_id) do update set
    nickname = excluded.nickname, strikes = excluded.strikes,
    last_strike_at = excluded.last_strike_at, muted_until = excluded.muted_until, reason = 'auto';
  return null;
end;
$$;

drop trigger if exists chat_spam_check_trg on public.chat_messages;
create trigger chat_spam_check_trg
  after insert on public.chat_messages
  for each row execute function public.chat_spam_check();

-- 내 상태 — left: 남은 금지 초(0 = 금지 아님) · fresh: 방금 경고·금지를 받았나.
create or replace function public.chat_my_status()
returns json language sql stable security definer set search_path = public as $$
  select json_build_object(
    'left', greatest(0, ceil(coalesce(extract(epoch from max(muted_until) - now()), 0)))::int,
    'fresh', coalesce(max(last_strike_at) > now() - interval '10 seconds', false))
  from chat_mutes where user_id = auth.uid();
$$;
revoke execute on function public.chat_my_status() from public, anon;
grant  execute on function public.chat_my_status() to authenticated;
revoke execute on function public.chat_rate_limit(), public.chat_spam_check() from public, anon, authenticated;

commit;

-- 확인(넷 다 true 여야 한다)
select '① 테이블' as "확인", to_regclass('public.chat_mutes') is not null as ok
union all
select '② 트리거 2개', (select count(*) from pg_trigger
         where tgname in ('chat_rate_limit_trg','chat_spam_check_trg')) = 2
union all
select '③ 앱은 표를 못 읽는다', not has_table_privilege('authenticated', 'public.chat_mutes', 'select')
union all
select '④ 앱은 내 상태를 볼 수 있다', has_function_privilege('authenticated', 'public.chat_my_status()', 'execute');

-- ROLLBACK (적용 후 문제가 생기면 이걸 돌린다 — 3초 간격은 금지 검사만 빠진 채 남는다)
-- begin;
--   drop trigger if exists chat_spam_check_trg on public.chat_messages;
--   drop function if exists public.chat_spam_check();
--   drop function if exists public.chat_my_status();
--   drop table if exists public.chat_mutes cascade;
--   create or replace function public.chat_rate_limit() returns trigger
--   language plpgsql security definer set search_path = public as $$
--   declare last_at timestamptz;
--   begin
--     if auth.uid() is null then return new; end if;
--     select max(created_at) into last_at from chat_messages where user_id = new.user_id;
--     if last_at is not null and now() - last_at < interval '3 seconds' then raise exception 'rate_limited'; end if;
--     return new;
--   end; $$;
-- commit;
