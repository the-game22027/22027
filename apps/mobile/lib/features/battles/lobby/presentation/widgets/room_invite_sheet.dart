import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/invite_friends_view_model.dart';
import 'package:the_game/features/battles/lobby/presentation/widgets/invite_friend_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Opens the invite sheet over the lobby (artboard `RoomInviteSheet`).
Future<void> showRoomInviteSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: NightMatchColors.card,
  barrierColor: NightMatchColors.pitchNight.withValues(alpha: 0.72),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(MatchRadius.sheet),
    ),
  ),
  builder: (context) => const RoomInviteSheet(),
);

/// The host or a member picks friends and sends one in-app invite each (`03` §3.6).
class RoomInviteSheet extends ConsumerWidget {
  const RoomInviteSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final invite = ref.watch(inviteFriendsViewModelProvider);
    final viewModel = ref.read(inviteFriendsViewModelProvider.notifier);
    final count = invite.pickedIds.length;
    return SizedBox(
      height: 620,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          10,
          MatchSpacing.screenGutter,
          MatchSpacing.bottomSafeGap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: NightMatchColors.track,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.roomInviteTitle,
                    style: context.matchText.title.copyWith(fontSize: 20),
                  ),
                ),
                IconButton.filled(
                  tooltip: l10n.roomInviteClose,
                  style: IconButton.styleFrom(
                    backgroundColor: NightMatchColors.raised,
                    foregroundColor: NightMatchColors.ink,
                  ),
                  icon: const AppIcon(AppIcons.close, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: viewModel.search,
              decoration: InputDecoration(
                hintText: l10n.roomInviteSearchHint,
                prefixIcon: const AppIcon(AppIcons.search),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _FriendList(state: invite, l10n: l10n),
            ),
            if (invite.sendErrorCode != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: MatchSpacing.small,
                ),
                child: Text(
                  _sendErrorText(l10n, invite.sendErrorCode!),
                  style: context.matchText.caption.copyWith(
                    color: NightMatchColors.wrong,
                  ),
                ),
              ),
            if (invite.isSent)
              AccentButton(
                label: l10n.roomInviteDone,
                onPressed: () => Navigator.of(context).pop(),
              )
            else
              AccentButton(
                label: count == 0
                    ? l10n.roomInvitePickFriends
                    : l10n.roomInviteSend(count),
                isBusy: invite.isSending,
                onPressed: count == 0 ? null : viewModel.sendInvites,
              ),
          ],
        ),
      ),
    );
  }

  String _sendErrorText(AppLocalizations l10n, String code) => switch (code) {
    'ROOM_FULL' => l10n.roomInviteErrorFull,
    'TOO_MANY_INVITEES' => l10n.roomInviteErrorTooMany,
    _ => l10n.errorUnexpected,
  };
}

class _FriendList extends ConsumerWidget {
  const _FriendList({required this.state, required this.l10n});

  final InviteFriendsState state;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(inviteFriendsViewModelProvider.notifier);
    if (state.loadErrorCode != null) {
      return SingleChildScrollView(
        child: ErrorCard(
          title: l10n.roomInviteLoadFailed,
          message: l10n.errorUnexpected,
          retryLabel: l10n.tryAgainButton,
          onRetry: viewModel.loadFriends,
        ),
      );
    }
    final friends = state.friends;
    if (friends == null) return const LoadingCards(count: 3);
    final shown = state.shownFriends;
    if (shown.isEmpty) {
      return Text(
        friends.isEmpty ? l10n.roomInviteNoFriends : l10n.roomInviteNoMatch,
        style: context.matchText.body.copyWith(color: NightMatchColors.muted),
      );
    }
    return ListView.separated(
      itemCount: shown.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final friend = shown[index];
        return InviteFriendRow(
          name: friend.displayName,
          avatarUrl: friend.avatarUrl,
          isPicked: state.pickedIds.contains(friend.id),
          result: state.outcomes?[friend.id],
          onTap: () => viewModel.toggleFriend(friend.id),
        );
      },
    );
  }
}
