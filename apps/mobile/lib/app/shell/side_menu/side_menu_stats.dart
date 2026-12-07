import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/app/shell/side_menu/side_menu_player_card.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_queries.dart';
import 'package:the_game/features/leaderboards/presentation/view_models/leaderboard_selection.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

const _weeklyBattles = LeaderboardSelection(
  kind: LeaderboardKind.weekly,
  category: LeaderboardCategory.battles,
);
const _allTimeBattles = LeaderboardSelection(
  kind: LeaderboardKind.allTime,
  category: LeaderboardCategory.battles,
);

/// Reads the profile and the three numbers, and draws the card. A number that cannot be read (loading,
/// offline) shows a dash: the app never guesses a value the server owns.
class SideMenuPlayerCardLoader extends ConsumerWidget {
  const SideMenuPlayerCardLoader({this.onAvatarTap, super.key});

  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileViewModelProvider).value;
    final friends = ref.watch(friendsProvider).value;
    final weekly = ref.watch(myRankProvider(_weeklyBattles)).value;
    final allTime = ref.watch(myRankProvider(_allTimeBattles)).value;
    final friendCount = friends == null
        ? null
        : '${friends.items.length}${friends.hasMorePages ? '+' : ''}';
    return SideMenuPlayerCard(
      initials: _initialsOf(profile?.displayName),
      avatarUrl: profile?.avatarUrl,
      displayName: profile?.displayName ?? '',
      username: profile?.username,
      onAvatarTap: onAvatarTap,
      stats: [
        SideMenuStat(
          value: friendCount,
          label: l10n.sideMenuStatFriends,
          color: NightMatchColors.ink,
        ),
        SideMenuStat(
          value: allTime?.points.toString(),
          label: l10n.sideMenuStatPoints,
          color: NightMatchColors.accent,
        ),
        SideMenuStat(
          value: weekly?.rank == null ? null : '#${weekly!.rank}',
          label: l10n.sideMenuStatWeek,
          color: NightMatchColors.right,
        ),
      ],
    );
  }

  /// The first letters of the first two words of the name, or an ellipsis while it loads.
  static String _initialsOf(String? displayName) {
    final words = (displayName ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2);
    if (words.isEmpty) return '…';
    return words.map((word) => String.fromCharCode(word.runes.first)).join(' ');
  }
}
