-- 목적: 1.0.31 로 길드를 열기 전에 시험하며 만든 길드 2개('테스트' · '테스트1')와 그 기록을 지운다.
-- 작성: 2026-12-29
-- 위험: 데이터 삭제 — 아래 id 두 개의 길드만. 유저 계정·세이브는 건드리지 않는다. 두 길드장의 길드 코인은 함께 사라진다.
--       이름이 다르거나 길드원이 2명 이상이면(실제 유저가 들어왔으면) 아무것도 지우지 않고 멈춘다.
-- 되돌리기: 되돌릴 수 없음 — 시험 기록이라 남길 것이 없다.
-- 순서: 출시 당일, 운영 서버 배포 직전.

begin;

do $$
declare
  ids uuid[] := array['74b16c83-353f-4ba2-97f2-8c17d7162a78',
                      '67c7342d-9389-4338-912a-787404504cf2']::uuid[];
begin
  if exists (select 1 from guilds where id = any(ids) and name not in ('테스트', '테스트1'))
     or exists (select 1 from guild_members where guild_id = any(ids)
                 group by guild_id having count(*) > 1) then
    raise exception '시험 길드가 아닌 것 같아 멈췄습니다';
  end if;
  delete from guild_boss_hits where guild_id = any(ids);
  delete from guild_missions  where guild_id = any(ids);  -- 도움·보상 기록도 함께 지워진다
  delete from guilds          where id = any(ids);        -- 길드원·채팅·보스·선물도 함께 지워진다
end;
$$;

commit;

-- 확인: 남은_시험길드 가 0 이면 성공. 전체_길드 는 그대로 남은 다른 길드 수다.
select (select count(*) from guilds
         where id in ('74b16c83-353f-4ba2-97f2-8c17d7162a78',
                      '67c7342d-9389-4338-912a-787404504cf2')) as "남은_시험길드",
       (select count(*) from guilds) as "전체_길드";
