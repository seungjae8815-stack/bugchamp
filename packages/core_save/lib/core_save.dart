/// Bug Champ 세이브 모델·마이그레이션 (순수 Dart).
///
/// 앱(Flutter)과 권위 서버가 **같은 모델·같은 마이그레이션**을 쓰기 위해
/// app 레이어에서 분리했다. 두 벌이 되면 서버가 저장한 세이브를 앱이 못 읽거나
/// 그 반대가 생긴다.
///
/// Flutter / Hive / Riverpod 에 의존하지 않는다 — 영속화는 상위 레이어의 일.
library;

export 'src/abyss_progress.dart';
export 'src/achievement_progress.dart';
export 'src/auto_hatch.dart';
export 'src/festival.dart';
export 'src/first_free.dart';
export 'src/boss_dex.dart';
export 'src/boss_egg.dart';
export 'src/equip_swap.dart';
export 'src/fairy_progress.dart';
export 'src/forge_transcend.dart';
export 'src/gift_claim.dart';
export 'src/gift_mail.dart';
export 'src/iap_grant.dart';
export 'src/hunt_mods.dart';
export 'src/idle_drops.dart';
export 'src/breed_order.dart';
export 'src/bug_rarity_up.dart';
export 'src/individual_grade.dart';
export 'src/mission_progress.dart';
export 'src/comeback.dart';
export 'src/newbie_missions.dart';
export 'src/offers.dart';
export 'src/offline_buffs.dart';
export 'src/pvp_league.dart';
export 'src/research_progress.dart';
export 'src/save_game.dart';
export 'src/save_migrations.dart';
export 'src/sex_size_migration.dart';
export 'src/skill_extras.dart';
export 'src/skill_progress.dart';
export 'src/dex_sets.dart';
export 'src/duel_chest.dart';
export 'src/duel_win_gold.dart';
export 'src/team_aura.dart';
export 'src/tier_progress.dart';
export 'src/train_points.dart';
export 'src/training_progress.dart';
export 'src/world_boss.dart';
export 'src/zone_fall.dart';
