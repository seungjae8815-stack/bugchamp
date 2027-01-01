# SQL 마이그레이션 적용 대장

Supabase 스키마 변경 SQL 의 **적용 여부**를 기록한다.
파일만 있고 적용 기록이 없으면 "이거 돌렸던가?"를 매번 다시 확인해야 한다.

작성 규칙과 안전 수칙은 `.claude/skills/sql-migration/SKILL.md` 를 볼 것.

| 파일 | 목적 | 상태 |
|---|---|---|
| `_sql_20260826_badge.sql` | 뱃지 | 미확인 |
| `_sql_20260831_tier.sql` | 랭킹 회차(tier) 정렬 키 | 미확인 |
| `_sql_20260901_level_tier.sql` | 레벨 랭킹 회차 1차 정렬 | 미확인 |
| `_sql_20260901_wealth_audit.sql` | 재화 감사 | 미확인 |
| `_sql_20260902_find_event2.sql` | 이벤트 조회(일회성) | 미확인 |
| `_sql_gold_overflow.sql` | 골드 오버플로 보정(일회성) | 미확인 |
| `_sql_usage_check.sql` | 사용량 점검(일회성 조회) | 미확인 |
| `_sql_20260915_rank_power.sql` | 진행도 랭킹 동률을 전투력으로(profiles.power + leaderboard_top 재정의) — **새 앱보다 먼저** | 적용(2026-09-15) |
| `_sql_20260915_chat_badge.sql` | 채팅 메시지에 대표 대회 뱃지(insert 트리거가 profiles.badge 에서 찍음) | 적용(2026-09-15) |
| `_sql_20260915_ops_monitor.sql` | 운영 감시 — 리포트 크론 재등록 · `ops_heartbeat` · `ops_settings`(텔레그램 확인 버튼 대기·채팅 요약) · ops-watchdog 10분 크론. ⚠️ **서버 재배포보다 먼저** (없으면 확인 버튼·채팅 요약이 동작하지 않는다) | 적용(2026-09-16) |
| `_sql_20260928_pvp_season_rank.sql` | 결투 **리그** 순위(리그 = 등급, 상위 20% 승급·하위 20% 강등) — 서버 전용 `pvp_season_scores`(league 칸) + `pvp_season_submit`·`pvp_league_rank_of`·`pvp_league_top`·`pvp_league_range`·`pvp_league_count`·`pvp_season_row`(상대 후보·정산 기간 순위표). ⚠️ **서버 재배포보다 먼저** | 적용(2026-10-02 DB 확인 — 표·함수 있음) |
| `_sql_20260929_abyss_weekly.sql` | 심연 주간 최고 층 순위 — 서버 전용 `abyss_weekly_scores` + `abyss_submit`·`abyss_rank_of`·`abyss_top`. ⚠️ **서버 재배포보다 먼저** | 적용(2026-10-02 DB 확인) |
| `_sql_20260929_rank_abyss.sql` | 진행도 랭킹: 극한 최종 사냥터 다음은 **심연 역대 최고 층**(`profiles.abyss_best` — 서버만 씀 · `leaderboard_top` 재정의). 보상 없음(명예용). ⚠️ **서버 재배포보다 먼저** | 적용(2026-10-02 DB 확인 — profiles.abyss_best 있음) |
| `_sql_20261001_guild_base.sql` | 길드 1단계 — 서버 전용 `guilds`·`guild_members`(인원 트리거)·`guild_requests`·`guild_cooldowns` + 조회 RPC 4개 · 채팅 `guild_id` + `chat_read`·`chat_insert` 정책 교체(전체 + 내 길드) · `my_guild_id()`. ⚠️ **서버 재배포보다 먼저** | 적용(2026-10-02) |
| `_sql_20261001_guild_missions.sql` | 길드 2단계 — 서버 전용 `guild_missions`·`guild_mission_helpers`(도움 인원 트리거)·`guild_mission_claims`(1회 수령) + `guild_add_coins`·`guild_add_exp`. ⚠️ `guild_base` **다음**, **서버 재배포보다 먼저** | 적용(2026-10-02) |
| `_sql_20261001_guild_growth.sql` | 길드 3단계 — `guild_members.donate_day` · `guild_donate` · 서버 전용 `guild_shop_buys` + `guild_shop_buy`(코인·한도 원자 처리) · `guild_get`·`guild_list` 재정의(경험치·스킬·티어). ⚠️ `guild_missions` **다음**, **서버 재배포보다 먼저** | 적용(2026-10-02) |
| `_sql_20261001_guild_boss.sql` | 길드 4단계 — 서버 전용 `guild_boss`·`guild_boss_hits`·`guild_boss_claims` + `guild_boss_hit`(보스 행 잠금 · 처치 코인)·`guild_boss_rank`·`guild_boss_top`. ⚠️ `guild_growth` **다음**, **서버 재배포보다 먼저** | 적용(2026-10-02) |
| `_sql_20261001_guild_war.sql` | 길드 5단계 — 서버 전용 `guild_war_scores`·`guild_war_matches`·`guild_war_claims` + `guild_war_set`·`guild_war_add`·`guild_war_totals`·`guild_war_tier_avg`·`guild_war_match`(주별 advisory lock). ⚠️ `guild_boss` **다음**, **서버 재배포보다 먼저** | 적용(2026-10-02) |
| `_sql_20261001_pvp_league_reset.sql` | **1회성** 결투 리그 초기화(1.0.14 출시 직후, 사장님 결정) — 전 세이브 pvpLeague·pvpTrophies·seasonPeakTrophies 0 · 이번 시즌 pvpScoreSeason 삭제 · 이번 시즌 순위표 삭제. 백업 테이블 2개 먼저 생성. ⚠️ **일 2026-10-04 09:00 KST 전**에 | 적용(2026-10-02 확인 — 같은 트랜잭션의 백업 표 2개가 있다). ⚠️ **다시 돌리지 말 것** — 그 뒤 쌓인 이번 주 점수가 지워진다 |
| `_sql_20261001_pvp_league_idle.sql` | 결투 상대 후보 — 순위표가 모자라면 이번 주 안 싸운 같은 리그 사람(방어팀 있음)을 야생 전에 넣는 `pvp_league_idle`. 서버보다 먼저(없으면 서버가 예전처럼 야생) | 적용(2026-10-01) |
| `_sql_20261001_pvp_board_power.sql` | 결투 순위표·후보 전투력 = 결투 방어팀만(홈 전투력 대체 제거) · 점수 기록이 전투력 0 으로 덮지 않게(`pvp_season_submit`·`pvp_league_top`·`pvp_league_range` 재정의). 순서 무관 | 적용(2026-10-02) |
| `_sql_20261003_notice_lang.sql` | 언어별 공지 — `notices` 에 `title_en`·`body_en`·`title_ja`·`body_ja`(비워 둘 수 있음). ⚠️ **서버 재배포보다 먼저**(없으면 서버가 예전 방식으로 물러서지만 영어·일본어 입력이 저장 안 됨) | ✅ 적용 2026-10-03 (확인 4 · 서버 00113 배포) |
| `_sql_20261005_abyss_current_floor.sql` | 심연 주간 순위 = **지금 층**(쓰러지면 한 칸 아래로, 1.0.17) — `abyss_submit` 이 내려간 층도 덮어쓴다(본문만 교체, 데이터 변경 없음). 순서 무관 | ✅ 적용 2026-10-05 (확인 0) |
| `_sql_20261005_guild_fixes.sql` | 길드 공개 전 점검 — 미션 출발·도움 보상 원자화(`guild_mission_start`·`guild_mission_help`) · 보스 공격자 몫 체력 반영·하루 공격 유저 기준(`guild_boss_hit_v2`, 칸 `est_power`·`power`) · 출석 유저 기준(`guild_user_daily`·`guild_donate_v2`) · 길드전 점수 유저·날짜 상한(`guild_war_set_v2`·`add_v2`) · 하루 승자 집계(`guild_war_day_stats`·`tier_avg_stats`, 칸 `updated_at`) · 판정 표시(`guild_war_resolve_lock`, 칸 `resolving_at`) · 상점 환불(`guild_shop_refund`) · 직책 권한 — 부길드장 가입 수락 스위치(칸 `guilds.deputy_can_accept`) · 길드 문장(칸 `guilds.emblem` 1~10·null 허용, `guild_get`·`guild_list`·`guild_boss_top` 이 돌려주게 다시 만듦) · ⑨ 출석 표 35칸(칸 `guild_members.attend_count`, `guild_donate_v3` 횟수+일차 보너스 코인 원자 처리 · `guild_donate_undo` 큰 보상 저장 실패 시 되돌리기) · ⑩ 모집 중 목록(`guild_list` 가 검색어 없을 때 자리 남은 길드만). 옛 함수는 그대로 둔다. ⚠️ `guild_war` **다음**, **서버 재배포보다 먼저** | 적용(2026-12-29 사장님 확인) |
| `_sql_20261005_mail_gold_bigint.sql` | 운영 우편·선물코드 골드 칸 integer → bigint (100억 우편이 22003 으로 실패). 서버 상한 1,000조는 이미 배포 | 적용됨(2026-10-09 확인 — `user_mail.fairy` 칸 있음) |
| `_sql_20261005_mail_fairy.sql` | 운영 우편 골드·재료 칸 bigint(1조 이상) + 요정 재료 칸 `user_mail.fairy` jsonb. ⚠️ **서버 재배포보다 먼저**(새 서버가 `fairy` 칸을 읽는다) | 적용됨(2026-10-09 확인 — `user_mail.fairy` 칸 있음) |
| `_sql_20261005_phantom_clears_check.sql` | **조회 전용** — 최종 보스 직후 난이도 자동 전환 경쟁 버그로 생긴 유령 사냥터 클리어(도감에 보스 없는 `wN@T`) 계정 찾기 | 대기 |
| `_sql_20261005_rank_hidden.sql` | 개발자·운영 계정 랭킹 제외 — `profiles.rank_hidden` + `leaderboard_top`·`abyss_top`·`abyss_rank_of` 가 건너뜀. 개발자 계정 "오리" 숨김. 파일은 2026-10-10 avatar 반환 포함판으로 고침(다시 돌릴 때만 의미) | ✅ 적용(2026-10-10 DB 확인 — `profiles.rank_hidden` 칸 있음, 대장 누락) |
| `_sql_20261014_event_badge_silver_bronze.sql` | 대회 뱃지 개편(1.0.21: 1위 금·2위 은·3위 동·4~10위 입상) — **1회차 2·3위 2명**의 `finalist:1` 을 `silver:1`·`bronze:1` 로(saves.eventBadges + profiles.badge, 조건부라 재실행 안전). ⚠️ **1.0.21 서버 배포 뒤**(1.0.20 서버는 silver/bronze 를 몰라 대표 뱃지를 덮을 수 있다). 실행 뒤 마지막 select 로 확인, 안 바뀌었으면 한 번 더 | ✅ 적용 2026-10-16 (1.0.21 서버 00139 배포 뒤 · 2위 silver:1 · 3위 bronze:1 세이브·대표 뱃지 모두 확인) |
| `_sql_20261010_avatar.sql` | 1.0.19 프로필 그림 — `profiles.avatar`(형식 검사 · 앱 UPDATE 권한) · `chat_messages.avatar` + `chat_stamp_badge` 가 그림도 찍기 · `leaderboard_top`·`pvp_league_top`·`abyss_top`·`event_top` 이 avatar 반환(drop→create, 서버 전용 revoke 다시). 데이터 변경 없음. rank_hidden 적용 DB 기준(숨김 조건 유지). 운영 서버 배포 전에(순서가 바뀌어도 깨지지 않음) | ✅ 적용 2026-10-10 (확인 7줄 모두 true) |
| `_sql_20261015_daily_stats_real_users.sql` | 텔레그램 일일 리포트 — `bugchamp_daily_stats` 활동을 `saves.updated_at` 대신 세이브 `lastSeen` 기준으로(월간 812 → 실제 289) · 새 키 `real_dau/wau/mau`·`real_users`(닉네임+레벨5↑)·`payers`·`new_named_today` · `retained` 는 진짜 이용자만. 함수 본문만 교체, 데이터 변경 없음. 리포트 함수(daily-report)는 새 키가 없으면 옛 모양 | ✅ 적용 2026-10-15 (real_users 308 · mau 290 · real_mau 164 · payers 7) |
| `_sql_20261017_event_score_fix.sql` | 왕충 선발대회 2회차(2026-1005) 운영 보정 — 세계최고채집가 84웨이브 · 84,405점(사장님 지시). 원래 값은 ① 조회 결과를 파일 머리말에 적는다 | 대기 |
| `_sql_20261017_daily_stats_real_new.sql` | 텔레그램 일일 리포트 — 신규·D1 을 '진짜 신규'(레벨 3 이상까지 간 계정)로도 센다. 새 키 `new_real_today`·`d1_new_real`·`d1_returned_real`(10-16 신규 19명 중 실제 7~8명 — 구글 출시 전 자동 테스트 로봇·첫 실행 중복 익명 계정). 함수 본문만 교체, 데이터 변경 없음. 리포트 함수는 새 키가 없으면 지금 모양 | ✅ 적용 2026-10-17 (new_real_today 6 · 설치 20 · D1 Lv3↑ 9명 중 3명) · 함수는 대시보드에서 직접 배포 |
| `_sql_20261109_funnel_events.sql` | 신규 유저 이정표 기록(1.0.28) — 새 테이블 `funnel_events`(계정당 이정표 하나에 한 줄 · 자기 줄만 넣기 RLS · 이름 목록 check). 앱 `domain/funnel_log.dart` 의 `kFunnelEvents` 와 같아야 한다. 1.0.28 출시 **전에** 돌린다(안 돌려도 게임 영향 없음 — 기록만 실패) | ✅ 적용 2026-11-14 (1.0.28 출시 묶음 · 점검 중 · 테스트 기록 truncate 뒤 4표 모두 0행 확인) |
| `_sql_20261110_species_size_rank.sql` | 종별 최대 크기 순위(1.0.28) — 새 테이블 `species_size_records` + RPC `size_submit`·`size_top`·`size_rank_of`(서버 전용, RLS 정책 없음). 서버 재배포 **전에** 돌린다(안 돌리면 크기 순위 창이 비고 기록 실패 로그만 남는다) | ✅ 적용 2026-11-14 (1.0.28 출시 묶음 · 점검 중 · 테스트 기록 truncate 뒤 4표 모두 0행 확인) |
| `_sql_20261110_kotk_entries.sql` | 왕중왕전 참가 기록(1.0.28) — 새 테이블 `kotk_entries`(주·유저마다 곤충 1마리 스냅샷, 서버 전용, RLS 정책 없음). 대진·결과·명예의 전당은 서버가 이 표로 다시 계산한다. 서버 재배포 **전에** 돌린다 | ✅ 적용 2026-11-14 (1.0.28 출시 묶음 · 점검 중 · 테스트 기록 truncate 뒤 4표 모두 0행 확인) |
| `_sql_20261112_rank_active.sql` | 랭킹 화면(`leaderboard_top` — 심연·레벨·진행도 탭)에서 최근 **7일** 동안 서버 세이브 저장(`saves.updated_at`)이 없는 계정을 뺀다(돌아오면 다음 저장에 다시 보임). create or replace — 인자·반환·권한 그대로, rank_hidden 유지. 데이터 변경 없음. 앱·서버 배포와 무관(언제 돌려도 됨). 적용 전 937명 → 195명(742명 숨김) | ✅ 적용 2026-11-12 (`lim, sort` 판에 7일 조건 확인 · 인자 하나짜리 옛 `leaderboard_top(lim)` 은 앱이 안 부름 — 그대로 둠) |
| `_sql_20261112_kotk_results.sql` | 왕중왕전 확정 결과(1.0.28 출시 전 점검) — 새 테이블 `kotk_results`(주마다 처음 계산한 대진·순위, 서버 전용) + `kotk_entries`·`species_size_records` 의 anon·authenticated 권한 거두기. 없어도 서버는 다시 계산만 한다(깨지지 않음). 서버 재배포 **전에** 돌린다 | ✅ 적용 2026-11-14 (1.0.28 출시 묶음 · 점검 중 · 테스트 기록 truncate 뒤 4표 모두 0행 확인) |
| `_sql_20261223_funnel_events_select_grant.sql` | 이정표 기록 `funnel_events` 가 0행이던 것(2026-11-14~) — 앱 upsert 의 on conflict 가 `user_id`·`event` 읽기 권한을 요구하는데 넣기 권한만 있었다. authenticated 에 두 칸 select 권한만 추가(읽기 정책은 없음 — 앱 조회는 계속 0행). 앱·서버 수정 없음 · 적용 뒤 `select count(*) from funnel_events` 로 확인 | ✅ 적용 2026-12-23 (줄이 쌓이는지는 아직 확인 전) |
| `_sql_20261223_analytics_readonly_role.sql` | 분석용 읽기 전용 계정 `analytics_ro` — 새 스키마 `analytics` 의 뷰 5개(`users`·`saves`·`profiles`·`verified_purchases`·`funnel_events`)만 읽는다(원본 테이블 권한 없음 · 이메일·영수증 토큰 제외 · 읽기 전용 · 15초 제한). 비밀번호는 파일에 없다 — 적용 뒤 `alter role analytics_ro with login password …` 를 직접 돌리고 비밀번호는 환경변수 `BUGCHAMP_RO_PW` 에만(접속: Session pooler · 사용자 `analytics_ro.<프로젝트 ref>` · 파이썬 `psycopg`). 앱·서버 수정 없음 | ✅ 적용 2026-12-23 (접속·뷰 5개 조회·원본 표 차단·읽기 전용·15초 제한 확인) |
| `_sql_20261227_world_boss.sql` | 월드 보스 — 새 테이블 `world_boss`(주마다 목표·전체 피해)·`world_boss_hits`(유저별 피해·하루 횟수, 서버 전용) + 함수 `world_boss_goal`·`world_boss_hit`(하루 횟수 확인과 피해 더하기를 한 번에)·`world_boss_view`. 기존 데이터 변경 없음. 서버 재배포 **전에** 돌린다(안 돌리면 월드 보스 화면만 안 열린다) | ✅ 적용 2026-12-27 (확인 두 줄 모두 true) |
| `_sql_20261227_world_boss_goal_cap.sql` | 월드 보스 다음 주 목표를 앞 주 목표의 1.5배까지로 묶는다(함수 `world_boss_goal` 만 · 데이터 변경 없음) — 여러 계정으로 피해를 부풀려 다음 주 상자를 막는 것 방지 | ✅ 적용 2026-12-27 (함수 내용·앱에서 못 부름 확인) |
| `_sql_20261227_funnel_events_select_policy.sql` | 이정표 기록이 권한 추가 뒤에도 0행 — on conflict 가 읽기 **정책**도 요구한다. 자기 줄만 읽는 정책 추가(데이터 변경 없음 · 앱·서버 수정 없음) | ✅ 적용 2026-12-27 (정책 확인 · 줄이 쌓이는 것 확인) |
| `_sql_20261229_chat_translate.sql` | 전체 채팅 자동 번역 — 새 테이블 `chat_translations`(글·언어마다 번역 한 번)·`chat_translate_usage`(하루 글자 수) + 함수 `chat_translate_reserve`(하루 상한 판정). 서버 전용, 기존 데이터 변경 없음. 서버 재배포 **전에** 돌린다(안 돌리면 원문으로만 보인다) | ✅ 적용 2026-12-29 |
| `_sql_20261229_guild_war_match_v2.sql` | 길드전 상대 찾기 새 판 — 지난주 점수가 가까운 길드끼리, 3배 넘게 차이 나면 야생 길드(새 함수 `guild_war_match_v2` · `guild_war_matches.size_a`). 길드 2단계 서버 배포보다 먼저 | 적용(2026-12-29 사장님 확인) |
| `_sql_20261229_guild_war_plans.sql` | 길드전 작전 카드·7일차 출전 순서 — 새 테이블 `guild_war_plans`(서버 전용) + 함수 `guild_war_set_card`. 길드 3단계 서버 배포보다 먼저 | 적용(2026-12-29 사장님 확인) |
| `_sql_20261229_guild_war_notes.sql` | 길드전 "오늘의 작전" 글 — 새 테이블 `guild_war_notes`(서버 전용). 길드 4단계 서버 배포보다 먼저 | 적용(2026-12-29 사장님 확인) |
| `_sql_20261229_guild_gifts.sql` | 길드 선물·길드 패스 — 새 테이블 `guild_gifts`·`guild_gift_claims`·`guild_passes`·`guild_pass_claims`(서버 전용) + 함수 `guild_gift_claim`. 길드 5단계 서버 배포보다 먼저 | 적용(2026-12-29 사장님 확인) |
| `_sql_20261229_guild_audit_fixes.sql` | 길드 보안 점검 — 같은 업로드가 겹쳐도 점수가 한 번만(새 칸 `guild_war_scores.app_total` + 함수 `guild_war_app_total`) · 상대 길드가 해산해도 대전 기록·보상 유지(`guild_war_matches` 외래키 2개 제거). 길드 6단계 서버 배포보다 먼저 | 적용 |
| `_sql_20261229_guild_coin_wallet.sql` | 길드 코인 계정 보관 — 탈퇴·추방·해산 때 보관, 다음 가입 때 돌려줌(새 테이블 `guild_coin_wallets` 서버 전용 + `guild_members` 트리거 2개). 길드 앱 출시보다 먼저 | 적용 |
| `_sql_20261229_guild_given_rank.sql` | 멤버 등급 부여 — `guild_members.given_rank` + `guild_member_list` 에 칸 추가. 길드 서버 배포보다 먼저 | 적용 |
| `_sql_20261229_guild_release_fixes.sql` | 길드 출시 전 점검 — 끝난 미션에 뒤늦은 도움 거절 · 길드 없이 받은 미션 코인 계정 보관(함수 3개 교체). 길드 서버 배포보다 먼저 | 적용 (2026-12-29) |
| `_sql_20261230_guild_test_cleanup.sql` | 시험 길드 2개(테스트·테스트1)와 기록 삭제. 출시 당일 운영 서버 배포 직전 | 대기 |
| `_sql_20270101_chat_mute.sql` | 채팅 도배 자동 금지(1분 8개 초과·같은 글 3번 → 경고·5분·30분·하루, 7일 뒤 초기화) — 새 표 `chat_mutes`(서버 전용) · `chat_rate_limit` 교체(금지 검사 + 3초 간격) · `chat_spam_check` · `chat_my_status`. 서버 `/mute` **재배포보다 먼저** | 적용 (2027-01-01) |

> `미확인` = 이 대장을 만들기(2026-09-08) 전에 있던 파일이라 적용 여부를 알 수 없다.
> 다음에 각 파일을 다룰 때 확인해서 `적용` / `대기` / `폐기` 로 바꾼다.
> 새로 만드는 파일은 처음부터 `대기` 로 적고, 사용자가 돌린 뒤 `적용`으로 바꾼다.
