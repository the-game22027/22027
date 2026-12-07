import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/models/public_user.dart';
import 'package:the_game/features/social/domain/models/user_profile.dart';
import 'package:the_game/features/social/presentation/actions/report_user_avatar.dart';
import 'package:the_game/features/social/presentation/view_models/social_actions_view_model.dart';
import 'package:the_game/features/social/presentation/view_models/social_queries.dart';
import 'package:the_game/features/social/presentation/widgets/friend_profile_actions.dart';
import 'package:the_game/features/social/presentation/widgets/friend_profile_hero.dart';
import 'package:the_game/features/social/presentation/widgets/social_confirm_dialog.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Another player's profile (`FriendProfile.dc.html`): identity hero and relationship actions.
class FriendProfileScreen extends ConsumerStatefulWidget {
  const FriendProfileScreen({required this.userId, this.onPlayWith, super.key});

  final String userId;
  final ValueChanged<PublicUser>? onPlayWith;

  @override
  ConsumerState<FriendProfileScreen> createState() =>
      _FriendProfileScreenState();
}

class _FriendProfileScreenState extends ConsumerState<FriendProfileScreen> {
  String? _addIdempotencyKey;

  Future<void> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    try {
      await action();
    } on Object catch (error) {
      if (!mounted) return;
      TopNotice.show(context, describeErrorForUser(error, l10n));
    }
  }

  void _onRequest(String? id, Future<void> Function(String) action) {
    if (id != null) _run(() => action(id));
  }

  SocialActionsViewModel get _actions =>
      ref.read(socialActionsViewModelProvider.notifier);

  Future<void> _addFriend() async {
    _addIdempotencyKey ??=
        'profile-add-${widget.userId}-${DateTime.now().microsecondsSinceEpoch}';
    await _run(() async {
      await _actions.sendFriendRequest(
        widget.userId,
        idempotencyKey: _addIdempotencyKey,
      );
      _addIdempotencyKey = null;
    });
  }

  Future<void> _removeFriend(UserProfile profile) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await askSocialConfirmation(
      context,
      title: l10n.friendsRemoveConfirmTitle(profile.user.displayName),
      body: l10n.friendsRemoveConfirmBody,
      confirmLabel: l10n.friendsRemoveButton,
      confirmKey: const Key('confirm-remove-friend'),
    );
    if (!confirmed || !mounted) return;
    await _run(() => _actions.removeFriend(profile.user.id));
  }

  Future<void> _blockUser(UserProfile profile) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await askSocialConfirmation(
      context,
      title: l10n.friendsBlockConfirmTitle(profile.user.displayName),
      body: l10n.friendsBlockConfirmBody,
      confirmLabel: l10n.friendsBlockButton,
      confirmKey: const Key('confirm-block-user'),
    );
    if (!confirmed || !mounted) return;
    await _run(() async {
      await _actions.blockUser(profile.user.id);
      if (mounted) await Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profileState = ref.watch(userProfileProvider(widget.userId));
    final isBusy = ref.watch(socialActionsViewModelProvider);
    final notifier = _actions;
    final showOfflineBanner =
        profileState.error != null && isOfflineError(profileState.error!);

    return Scaffold(
      backgroundColor: NightMatchColors.pitchNight,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 420,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 0.9,
                    colors: [
                      NightMatchColors.rival.withValues(alpha: 0.16),
                      NightMatchColors.pitchNight.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Column(
            children: [
              if (showOfflineBanner)
                SafeArea(
                  bottom: false,
                  child: OfflineBanner(message: l10n.friendsOfflineBanner),
                ),
              const ScreenHeader(title: ''),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    MatchSpacing.screenGutter,
                    MatchSpacing.small,
                    MatchSpacing.screenGutter,
                    MatchSpacing.bottomSafeGap,
                  ),
                  child: switch (profileState) {
                    AsyncData(:final value) => Column(
                      children: [
                        FriendProfileHero(profile: value),
                        const Spacer(),
                        FriendProfileActions(
                          profile: value,
                          isBusy: isBusy,
                          onPlayWith: widget.onPlayWith == null
                              ? null
                              : () => widget.onPlayWith!(value.user),
                          onAddFriend: _addFriend,
                          onAcceptRequest: () => _onRequest(
                            value.requestId,
                            notifier.acceptFriendRequest,
                          ),
                          onDeclineRequest: () => _onRequest(
                            value.requestId,
                            notifier.declineFriendRequest,
                          ),
                          onCancelRequest: () => _onRequest(
                            value.requestId,
                            (id) => notifier.cancelFriendRequest(
                              id,
                              addresseeUserId: value.user.id,
                            ),
                          ),
                          onRemoveFriend: () => _removeFriend(value),
                          onBlockUser: () => _blockUser(value),
                          onReportAvatar: value.user.avatarUrl == null
                              ? null
                              : () => reportUserAvatar(
                                  context,
                                  ref,
                                  userId: value.user.id,
                                ),
                        ),
                      ],
                    ),
                    AsyncError(:final error) => ErrorCard(
                      title: l10n.squadTitle,
                      message: describeErrorForUser(error, l10n),
                      retryLabel: l10n.tryAgainButton,
                      onRetry: () =>
                          ref.invalidate(userProfileProvider(widget.userId)),
                    ),
                    _ => const LoadingCards(count: 2),
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
