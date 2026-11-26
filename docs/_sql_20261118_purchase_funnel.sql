-- 목적: 무엇이 실제로 팔리는지 본다(읽기 전용 — select 만, 아무것도 바꾸지 않는다).
--       결제 유도 제안(docs/_proposal_next_features.md "결제 유도")의 우선순위를 우리 데이터로 정하려고.
-- 작성: 2026-11-18
-- 위험: 없음(조회만)
-- 쓰는 법: Supabase SQL Editor 에 **쿼리 하나씩** 붙여 넣고 결과를 그대로 알려 주면 된다.
-- 가격표는 iap.json 과 같다(상품을 더하면 아래 price 목록에도 더한다).

-- ① 상품별: 몇 건 · 몇 명 · 매출 (실결제만)
with price(product_id, krw) as (values
  ('starter_pack',5500),('idle_pass',9900),('idle_pass_c',9900),('buff_pass',6600),
  ('jelly_s',1200),('jelly_m',5500),('jelly_l',11000),('jelly_xl',29000),('jelly_xxl',59000),
  ('skin_gold_rhino',3300),('skin_albino_stag',3300),('fairy_starter',4400),('skill_starter',4400),
  ('growth_pass',5500),('research_pass',5500),('all_pass',16500),('weekly_bundle',2200))
select v.product_id                       as "상품",
       count(*)                           as "건수",
       count(distinct v.user_id)          as "구매자",
       coalesce(sum(p.krw), 0)            as "매출(원)",
       min(v.verified_at)::date           as "첫 판매",
       max(v.verified_at)::date           as "마지막 판매"
from verified_purchases v
left join price p using (product_id)
where v.environment = 'production'
group by 1
order by 4 desc;

-- ② 첫 결제: 처음 산 상품이 무엇이었나 · 가입 뒤 며칠째였나
with first_buy as (
  select distinct on (v.user_id) v.user_id, v.product_id, v.verified_at, u.created_at
  from verified_purchases v
  join auth.users u on u.id = v.user_id
  where v.environment = 'production'
  order by v.user_id, v.verified_at
)
select product_id                                                              as "첫 상품",
       count(*)                                                                as "사람 수",
       round(avg(extract(epoch from verified_at - created_at) / 86400)::numeric, 1) as "가입 뒤 평균 일수",
       count(*) filter (where verified_at - created_at < interval '1 day')     as "첫날",
       count(*) filter (where verified_at - created_at >= interval '1 day'
                          and verified_at - created_at < interval '3 days')    as "1~3일",
       count(*) filter (where verified_at - created_at >= interval '3 days'
                          and verified_at - created_at < interval '7 days')    as "3~7일",
       count(*) filter (where verified_at - created_at >= interval '7 days')   as "7일 뒤"
from first_buy
group by 1
order by 2 desc;

-- ③ 다시 사는가: 구매자 한 사람이 몇 번 샀나 · 누가 매출을 만드나
with price(product_id, krw) as (values
  ('starter_pack',5500),('idle_pass',9900),('idle_pass_c',9900),('buff_pass',6600),
  ('jelly_s',1200),('jelly_m',5500),('jelly_l',11000),('jelly_xl',29000),('jelly_xxl',59000),
  ('skin_gold_rhino',3300),('skin_albino_stag',3300),('fairy_starter',4400),('skill_starter',4400),
  ('growth_pass',5500),('research_pass',5500),('all_pass',16500),('weekly_bundle',2200)),
per_user as (
  select v.user_id, count(*) as n, coalesce(sum(p.krw), 0) as krw
  from verified_purchases v
  left join price p using (product_id)
  where v.environment = 'production'
  group by 1
)
select case when n = 1 then '1번' when n = 2 then '2번' when n <= 5 then '3~5번' else '6번 이상' end as "구매 횟수",
       count(*)   as "사람 수",
       sum(krw)   as "매출(원)",
       max(krw)   as "한 사람 최대(원)"
from per_user
group by 1
order by min(n);

-- ④ 전환율: 진짜 이용자(레벨 5 이상) 중 몇 %가 한 번이라도 샀나 · 가 본 난이도별
with payer as (
  select distinct user_id from verified_purchases where environment = 'production'
),
s as (
  select s.id,
         coalesce((s.data->>'maxTierReached')::int, 0) as tier,
         coalesce((s.data->>'level')::int, 0)          as lv,
         (pa.user_id is not null)                      as paid
  from saves s
  left join payer pa on pa.user_id = s.id
)
select case tier when 0 then '쉬움' when 1 then '보통' when 2 then '어려움' else '극한 이상' end as "가 본 최고 난이도",
       count(*)                                                    as "이용자(레벨 5↑)",
       count(*) filter (where paid)                                as "구매자",
       round(100.0 * count(*) filter (where paid) / count(*), 1)   as "전환율(%)"
from s
where lv >= 5
group by tier
order by tier;

-- ⑤ 패스는 다시 사는가: 패스별로 2번 이상 산 사람
select product_id                                 as "패스",
       count(*)                                   as "산 사람",
       count(*) filter (where n >= 2)             as "2번 이상",
       round(100.0 * count(*) filter (where n >= 2) / count(*), 0) as "재구매율(%)"
from (
  select user_id, product_id, count(*) as n
  from verified_purchases
  where environment = 'production'
    and product_id in ('idle_pass','idle_pass_c','buff_pass','growth_pass','research_pass','all_pass','weekly_bundle')
  group by 1, 2
) t
group by 1
order by 2 desc;
