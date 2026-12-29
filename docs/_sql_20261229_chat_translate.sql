-- 목적: 전체 채팅 자동 번역 — 번역한 글을 저장해 한 번만 번역하고, 하루 글자 수를 구글 무료 한도 안으로 묶는다.
-- 작성: 2026-12-29
-- 위험: 없음(새 테이블 2개·새 함수 1개만. 기존 데이터는 건드리지 않는다).
-- 되돌리기: 맨 아래 ROLLBACK 절.
-- 순서: 서버 재배포 **전에** 돌린다(안 돌리면 채팅이 원문으로만 보인다). 다시 돌려도 안전하다.
-- 하루 상한 수치: packages/app/assets/data/chat.json → translateDailyChars

begin;

-- 글이 지워지면 번역도 함께 지워진다.
create table if not exists chat_translations (
  message_id bigint      not null references chat_messages(id) on delete cascade,
  lang       text        not null check (lang in ('ko','en','ja')),
  body       text        not null,
  created_at timestamptz not null default now(),
  primary key (message_id, lang)
);

create table if not exists chat_translate_usage (
  day   text primary key,            -- UTC 날짜
  chars int  not null default 0
);

-- 정책 없이 RLS 만 켠다 = 서버(service_role) 전용.
alter table chat_translations    enable row level security;
alter table chat_translate_usage enable row level security;
revoke all on chat_translations, chat_translate_usage from anon, authenticated;

-- 오늘 쓴 글자 수에 더한다. 상한을 넘으면 더하지 않고 false.
create or replace function chat_translate_reserve(p_day text, p_chars int, p_max int)
returns boolean language plpgsql security definer set search_path = public as $$
begin
  insert into chat_translate_usage as u (day, chars)
  select p_day, p_chars where p_chars between 1 and p_max
  on conflict (day) do update set chars = u.chars + excluded.chars
    where u.chars + excluded.chars <= p_max;
  return found;
end;
$$;

revoke execute on function chat_translate_reserve(text, int, int) from public, anon, authenticated;
grant  execute on function chat_translate_reserve(text, int, int) to service_role;

commit;

-- 확인(둘 다 true 여야 한다)
select '① 테이블 2개' as "확인",
       (select count(*) from information_schema.tables
         where table_schema = 'public' and table_name in ('chat_translations','chat_translate_usage')) = 2 as ok
union all
select '② 앱에서는 못 부른다',
       not has_function_privilege('authenticated', 'chat_translate_reserve(text,int,int)', 'execute')
       and not has_table_privilege('authenticated', 'chat_translations', 'select');

-- ROLLBACK (적용 후 문제가 생기면 이걸 돌린다 — 채팅은 원문으로 보인다)
-- begin;
--   drop function if exists chat_translate_reserve(text, int, int);
--   drop table if exists chat_translate_usage;
--   drop table if exists chat_translations;
-- commit;
