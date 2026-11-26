/// Import rule violations that existed when the rules came in (2026-11-26). The list may only
/// shrink: fix one, then remove its line (ROADMAP M1.6). Refresh with
/// `dart run test/architecture/import_rules.dart`.
const importRuleAllowlist = <String>{
  'FEATURE_IMPORTS_FEATURE: lib/features/battles/application/battle_session_controller.dart -> package:the_game/features/rooms/data/battle_room.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/battles/application/battle_session_controller.dart -> package:the_game/features/rooms/data/rooms_repository.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/battles/data/battle_events.dart -> package:the_game/features/rooms/data/battle_room.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/battles/data/battle_events.dart -> package:the_game/features/social/data/social_models.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/battles/data/play_state_repository.dart -> package:the_game/features/rooms/data/battle_room.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/battles/data/play_state_repository.dart -> package:the_game/features/rooms/data/rooms_repository.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/leaderboards/data/leaderboard_models.dart -> package:the_game/features/social/data/social_models.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/leaderboards/data/leaderboards_repository.dart -> package:the_game/features/social/data/social_mappers.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/predictions/data/prediction_models.dart -> package:the_game/features/social/data/social_models.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/predictions/data/predictions_repository.dart -> package:the_game/features/social/data/social_mappers.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/predictions/data/predictions_repository.dart -> package:the_game/features/social/data/social_models.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/rooms/data/battle_room.dart -> package:the_game/features/battles/data/battle_events.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/rooms/data/battle_room.dart -> package:the_game/features/social/data/social_models.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/rooms/data/rooms_repository.dart -> package:the_game/features/battles/data/battle_events.dart',
  'FEATURE_IMPORTS_FEATURE: lib/features/rooms/data/rooms_repository.dart -> package:the_game/features/social/data/social_mappers.dart',
  'PRESENTATION_IMPORTS_DATA: lib/features/account/presentation/profile_screen.dart -> package:the_game/features/account/data/profile_repository.dart',
  'PRESENTATION_IMPORTS_DATA: lib/features/account/presentation/sessions_screen.dart -> package:the_game/features/account/data/sessions_repository.dart',
  'PRESENTATION_IMPORTS_DATA: lib/features/server_status/presentation/server_status_screen.dart -> package:the_game/features/server_status/data/health_repository.dart',
};
