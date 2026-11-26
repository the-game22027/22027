/// Dart files that were over 200 lines when the rule came in (2026-11-26), with their length
/// then. Each may only shrink, and leaves this list once it fits (ROADMAP M1.6).
const fileLengthAllowlist = <String, int>{
  'lib/features/account/presentation/account_screen.dart': 252,
  'lib/features/battles/application/battle_session_controller.dart': 712,
  'lib/features/battles/application/battle_state.dart': 2225,
  'lib/features/battles/data/battle_events.dart': 2896,
  'test/core/network/interceptors_test.dart': 225,
  'test/core/network/token_refresh_test.dart': 218,
  'test/features/account/account_deletion_test.dart': 230,
  'test/features/account/google_sign_in_test.dart': 263,
  'test/features/account/profile_test.dart': 261,
  'test/features/battles/battle_events_test.dart': 533,
  'test/features/battles/battle_session_test.dart': 1094,
  'test/features/battles/battle_state_test.dart': 1715,
  'test/features/football/football_test.dart': 234,
  'test/features/predictions/predictions_test.dart': 281,
  'test/features/social/social_test.dart': 445,
  'test_live/live_battle.dart': 907,
  'test_live/rest_checks_live_test.dart': 294,
};
