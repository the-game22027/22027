/// Files outside the fixed folders when the rule came in (2026-11-27). The list may only shrink:
/// move a file into its layer folder, then remove its line (ROADMAP M1.6). Refresh with
/// `dart run test/architecture/folder_rules.dart`.
const folderRuleAllowlist = <String>{
  'FILE_DIRECTLY_IN_LAYER: lib/features/home/data/home_repository.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/home/presentation/home_screen.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/leaderboards/data/leaderboard_models.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/leaderboards/data/leaderboards_repository.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/predictions/data/prediction_models.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/predictions/data/predictions_repository.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/server_status/data/health_repository.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/server_status/presentation/server_status_screen.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/settings/presentation/settings_screen.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/social/data/blocks_repository.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/social/data/friends_repository.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/social/data/social_mappers.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/social/data/social_models.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/social/data/user_directory_repository.dart',
  'FILE_DIRECTLY_IN_LAYER: lib/features/splash/presentation/splash_screen.dart',
  'FOLDER_OUTSIDE_LAYERS: lib/features/home/application/home_providers.dart',
  'FOLDER_OUTSIDE_LAYERS: lib/features/leaderboards/application/leaderboard_providers.dart',
  'FOLDER_OUTSIDE_LAYERS: lib/features/predictions/application/own_prediction_controller.dart',
  'FOLDER_OUTSIDE_LAYERS: lib/features/server_status/application/server_health_provider.dart',
  'FOLDER_OUTSIDE_LAYERS: lib/features/social/application/social_actions.dart',
  'FOLDER_OUTSIDE_LAYERS: lib/features/social/application/social_providers.dart',
};
