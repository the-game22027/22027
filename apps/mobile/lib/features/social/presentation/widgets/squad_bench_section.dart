import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/social/domain/models/connected_user.dart';
import 'package:the_game/features/social/domain/models/social_page.dart';
import 'package:the_game/features/social/presentation/widgets/squad_bench_extras.dart';
import 'package:the_game/features/social/presentation/widgets/squad_bench_seat.dart';
import 'package:the_game/features/social/presentation/widgets/squad_bench_states.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "على الدكة دلوقتي": horizontal bench of friends to pick for your next room, plus the
/// empty-bench Discover prompt when your squad has no friends yet (`SquadNext.dc.html`).
class SquadBenchSection extends StatelessWidget {
  const SquadBenchSection({
    required this.friendsState,
    required this.pickedFriendIds,
    required this.onToggleFriend,
    required this.onOpenProfile,
    required this.onOpenDiscover,
    required this.onRetry,
    this.presenceByUserId = const {},
    super.key,
  });

  final AsyncValue<SocialPage<ConnectedUser>> friendsState;
  final Set<String> pickedFriendIds;
  final ValueChanged<String> onToggleFriend;
  final ValueChanged<String> onOpenProfile;
  final VoidCallback onOpenDiscover;
  final VoidCallback onRetry;
  final Map<String, SquadBenchStatus> presenceByUserId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final friends = friendsState.asData?.value.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              l10n.squadBenchTitle,
              style: context.matchText.title.copyWith(fontSize: 16),
            ),
            const SizedBox(width: MatchSpacing.small),
            Expanded(
              child: Text(
                _buildHeaderNote(l10n, friends),
                style: context.matchText.caption.copyWith(fontSize: 12.5),
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        switch (friendsState) {
          AsyncData(:final value) => _buildBench(value.items),
          AsyncError(:final error) => ErrorCard(
            title: l10n.squadTitle,
            message: describeErrorForUser(error, l10n),
            retryLabel: l10n.tryAgainButton,
            onRetry: onRetry,
          ),
          _ => const SquadBenchLoadingRow(),
        },
      ],
    );
  }

  Widget _buildBench(List<ConnectedUser> friends) {
    final sorted = _sortFriendsByPresence(friends);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.only(top: 4, bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SquadBenchMeSeat(),
              for (final friend in sorted) ...[
                const SizedBox(width: MatchSpacing.small),
                SquadBenchFriendSeat(
                  user: friend.user,
                  isPicked: pickedFriendIds.contains(friend.user.id),
                  status:
                      presenceByUserId[friend.user.id] ??
                      const SquadBenchStatus(),
                  onTogglePick: () => onToggleFriend(friend.user.id),
                  onOpenProfile: () => onOpenProfile(friend.user.id),
                ),
              ],
              const SizedBox(width: MatchSpacing.small),
              SquadBenchAddSeat(onTap: onOpenDiscover),
            ],
          ),
        ),
        if (friends.isEmpty) ...[
          const SizedBox(height: 10),
          SquadBenchEmptyBanner(onOpenDiscover: onOpenDiscover),
        ],
      ],
    );
  }

  List<ConnectedUser> _sortFriendsByPresence(List<ConnectedUser> friends) {
    if (presenceByUserId.isEmpty) return friends;
    int rank(String userId) => switch (presenceByUserId[userId]?.presence) {
      SquadBenchPresence.online => 0,
      SquadBenchPresence.inRoom => 1,
      SquadBenchPresence.unknown || null => 2,
      SquadBenchPresence.offline => 3,
    };
    return [...friends]..sort((a, b) => rank(a.user.id) - rank(b.user.id));
  }

  String _buildHeaderNote(AppLocalizations l10n, List<ConnectedUser>? friends) {
    if (friends == null) return '';
    if (friends.isEmpty) return l10n.squadBenchEmptyNote;
    final onlineCount = friends
        .where(
          (f) =>
              presenceByUserId[f.user.id]?.presence ==
              SquadBenchPresence.online,
        )
        .length;
    if (onlineCount > 0) return l10n.squadBenchOnlineNote(onlineCount);
    final validPicked = friends
        .where((f) => pickedFriendIds.contains(f.user.id))
        .length;
    if (validPicked > 0) return l10n.squadBenchPickedNote(validPicked);
    return l10n.squadBenchPickHint;
  }
}
