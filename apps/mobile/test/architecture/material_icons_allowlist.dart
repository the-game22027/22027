/// The files that still draw a Material icon (`Icons.…`), by folder. Each owner replaces them with
/// `AppIcon` in phase C of the UI overhaul and deletes its lines here; `material_icons_test.dart`
/// fails on a file that uses `Icons.` and is not listed, and on a listed file that no longer does.
const materialIconAllowlist = <String, Set<String>>{
  'lib/core/design/components': {
    'app_top_bar.dart',
    'match_nav_bar.dart',
    'screen_header.dart',
    'side_menu_frame.dart',
    'status_views.dart',
  },
  'lib/core/widgets': {'app_bar_shortcuts.dart'},
  'lib/features/account/presentation/views': {
    'account_screen.dart',
    'sessions_screen.dart',
  },
  'lib/features/account/presentation/widgets': {
    'account_actions_card.dart',
    'favourite_team_picker.dart',
    'favourite_team_search_sheet.dart',
    'password_form_extras.dart',
    'password_form_fields.dart',
  },
  'lib/features/battles/arena/presentation/views': {
    'game_guide_screen.dart',
    'play_home_screen.dart',
  },
  'lib/features/battles/games/high_press/presentation/widgets': {
    'high_press_check_row.dart',
  },
  'lib/features/battles/games/mines/presentation/widgets': {
    'mines_bury_header_card.dart',
    'mines_bury_slots_card.dart',
    'mines_heart_column.dart',
    'mines_notice_banner.dart',
    'mines_turn_controls.dart',
  },
  'lib/features/battles/games/shared/presentation/widgets': {'game_guide.dart'},
  'lib/features/battles/lobby/presentation/widgets': {
    'invite_friend_row.dart',
    'room_code_card.dart',
    'room_invite_sheet.dart',
    'room_member_tile.dart',
    'room_segment_list.dart',
  },
  'lib/features/home/presentation/views': {'match_details_screen.dart'},
  'lib/features/home/presentation/widgets': {'no_matches_view.dart'},
  'lib/features/leaderboards/presentation/widgets': {
    'leaderboard_controls.dart',
  },
  'lib/features/onboarding/presentation/views': {'onboard_predict_screen.dart'},
  'lib/features/onboarding/presentation/widgets': {
    'onboard_battle_stage.dart',
    'onboard_league_stage.dart',
  },
  'lib/features/server_status/presentation/views': {
    'server_status_screen.dart',
  },
  'lib/features/settings/presentation/widgets': {'settings_link_row.dart'},
  'lib/features/social/presentation/views': {'squad_screen.dart'},
  'lib/features/social/presentation/widgets': {
    'friend_search_input.dart',
    'incoming_friend_request_row.dart',
    'squad_friend_row.dart',
    'squad_room_invite_banner.dart',
  },
};
