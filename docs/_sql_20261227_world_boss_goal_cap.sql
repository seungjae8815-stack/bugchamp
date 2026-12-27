-- 목적: 월드 보스 다음 주 목표를 **앞 주 목표의 1.5배까지**로 묶는다. 지금은 앞 보스가 받은 피해를 그대로 써서,
--       게스트 계정 여러 개로 피해를 부풀리면 다음 주 목표가 몇 배로 뛰어 아무도 상자를 못 연다.
-- 작성: 2026-12-27
-- 위험: 없음(함수 하나만 바꾼다 · 데이터 변경 0행 · 이미 정해진 이번 주 목표는 그대로).
-- 되돌리기: 맨 아래 ROLLBACK 절.
-- 순서: `_sql_20261227_world_boss.sql` 다음. 앱·서버 수정 없음. 다시 돌려도 안전하다.

begin;

create or replace function world_boss_goal(p_week text, p_first double precision, p_min double precision)
returns double precision language sql stable security definer set search_path = public as $$
  select coalesce(
    (select goal from world_boss where week = p_week),
    greatest(p_min, coalesce(
      (select least(damage, goal * 1.5) from world_boss where week < p_week order by week desc limit 1), p_first)));
$$;

revoke execute on function world_boss_goal(text, double precision, double precision) from public, anon, authenticated;
grant execute on function world_boss_goal(text, double precision, double precision) to service_role;

commit;

-- 확인(true 여야 한다)
select pg_get_functiondef('world_boss_goal(text,double precision,double precision)'::regprocedure) like '%goal * 1.5%' as ok;

-- ROLLBACK
-- begin;
--   create or replace function world_boss_goal(p_week text, p_first double precision, p_min double precision)
--   returns double precision language sql stable security definer set search_path = public as $$
--     select coalesce(
--       (select goal from world_boss where week = p_week),
--       greatest(p_min, coalesce(
--         (select damage from world_boss where week < p_week order by week desc limit 1), p_first)));
--   $$;
-- commit;
