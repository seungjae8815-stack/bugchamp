-- 목적: 길드 출시 전 보안 점검(6단계) — ① 같은 업로드가 겹쳐도 길드전 점수가 두 번 들어가지 않게(앱 몫 누적을 기억)
--       ② 상대 길드가 해산해도 대전 기록·못 받은 보상이 사라지지 않게(대전표의 길드 외래키 제거)
-- 작성: 2026-12-29
-- 위험: 없음(새 칸 1개 · 새 함수 1개 · 외래키 2개 제거. 기존 데이터는 바꾸지 않는다). 길드전은 아직 열리지 않았다.
-- 되돌리기: 맨 아래 ROLLBACK 절. 서버를 먼저 되돌린 뒤에.
-- 순서: 길드 6단계 **서버 배포보다 먼저**(서버가 guild_war_app_total 을 부른다). 재실행해도 안전.

begin;

-- ① 앱이 센 몫(부화·제련·사냥·훈련)의 그날 누적. score 에는 서버가 센 몫(미션 등)도 섞여 있어 따로 기억한다.
alter table guild_war_scores add column if not exists app_total int not null default 0;

-- p_total = 그날 앱 몫 누적. 이미 넣은 누적(길드를 옮겼으면 다른 길드 몫까지 합)보다 큰 만큼만 더한다.
create or replace function guild_war_app_total(
  p_week text, p_guild uuid, p_user uuid, p_day int, p_total int
) returns void language plpgsql security definer set search_path = public as $$
declare
  extra int;
begin
  perform pg_advisory_xact_lock(hashtext('guild_war_user:' || p_week || ':' || p_user::text || ':' || p_day));
  select p_total - coalesce(sum(app_total), 0) into extra from guild_war_scores
   where week = p_week and user_id = p_user and day = p_day;
  if extra <= 0 then return; end if;
  insert into guild_war_scores (week, guild_id, user_id, day, score, app_total, updated_at)
  values (p_week, p_guild, p_user, p_day, extra, extra, now())
  on conflict (week, guild_id, user_id, day) do update
    set score = guild_war_scores.score + extra,
        app_total = guild_war_scores.app_total + extra,
        updated_at = now();
end;
$$;
revoke execute on function guild_war_app_total(text, uuid, uuid, int, int) from public, anon, authenticated;
grant  execute on function guild_war_app_total(text, uuid, uuid, int, int) to service_role;

-- ② 길드가 지워져도 대전 줄은 남긴다(예전: guild_a 가 해산하면 줄이 함께 지워져 이긴 쪽 보상까지 사라졌다).
alter table guild_war_matches drop constraint if exists guild_war_matches_guild_a_fkey;
alter table guild_war_matches drop constraint if exists guild_war_matches_guild_b_fkey;

commit;

-- 확인: 셋 다 true 면 성공.
select
  exists (select 1 from information_schema.columns
           where table_name = 'guild_war_scores' and column_name = 'app_total') as col_ok,
  not has_function_privilege('anon', 'guild_war_app_total(text, uuid, uuid, int, int)', 'execute') as fn_ok,
  not exists (select 1 from pg_constraint
               where conrelid = 'guild_war_matches'::regclass and contype = 'f') as fk_ok;

-- ROLLBACK
-- begin;
--   drop function if exists guild_war_app_total(text, uuid, uuid, int, int);
--   alter table guild_war_scores drop column if exists app_total;
--   -- 외래키를 되살리려면 해산한 길드의 줄을 먼저 지워야 한다:
--   -- delete from guild_war_matches m where not exists (select 1 from guilds g where g.id = m.guild_a);
--   -- update guild_war_matches m set guild_b = null where guild_b is not null and not exists (select 1 from guilds g where g.id = m.guild_b);
--   -- alter table guild_war_matches add constraint guild_war_matches_guild_a_fkey foreign key (guild_a) references guilds(id) on delete cascade;
--   -- alter table guild_war_matches add constraint guild_war_matches_guild_b_fkey foreign key (guild_b) references guilds(id) on delete set null;
-- commit;
