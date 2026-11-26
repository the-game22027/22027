/// Dart files that were over 200 lines when the rule came in (2026-11-26), with their length
/// then. Each may only shrink, and leaves this list once it fits (ROADMAP M1.6).
const fileLengthAllowlist = <String, int>{
  'test/core/network/interceptors_test.dart': 225,
  'test/core/network/token_refresh_test.dart': 218,
  'test/features/predictions/predictions_test.dart': 280,
  'test/features/social/social_test.dart': 445,
  'test_live/rest_checks_live_test.dart': 294,
};
