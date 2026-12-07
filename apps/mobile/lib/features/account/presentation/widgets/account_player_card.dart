import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Hero player identity card on `AccountScreen` (`Account.dc.html`).
class AccountPlayerCard extends StatelessWidget {
  const AccountPlayerCard({
    required this.profile,
    required this.onEditPressed,
    this.onAvatarPressed,
    super.key,
  });

  final PlayerAccountProfile profile;
  final VoidCallback onEditPressed;
  final VoidCallback? onAvatarPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final initials = _initialsFor(profile.displayName, isRtl: isRtl);
    final username = profile.username?.trim() ?? '';

    return ClipRRect(
      borderRadius: BorderRadius.circular(MatchRadius.card),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.card),
          border: Border.all(color: NightMatchColors.accent, width: 1.5),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              top: -80,
              end: -60,
              width: 260,
              height: 200,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        NightMatchColors.accent.withValues(alpha: 0.18),
                        NightMatchColors.accent.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(MatchSpacing.large),
              child: Row(
                children: [
                  Semantics(
                    button: onAvatarPressed != null,
                    label: l10n.avatarChangeButton,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        key: const Key('account-avatar-button'),
                        customBorder: const CircleBorder(),
                        onTap: onAvatarPressed,
                        child: PlayerAvatar(
                          initials: initials,
                          avatarUrl: profile.avatarUrl,
                          size: 64,
                          isMe: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.medium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.displayName,
                          style: context.matchText.label.copyWith(fontSize: 18),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: MatchSpacing.tiny),
                        if (username.isEmpty)
                          Text(
                            l10n.signInNoUsername,
                            style: context.matchText.caption.copyWith(
                              fontSize: 13,
                            ),
                          )
                        else
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '@$username',
                              style: context.matchText.caption.copyWith(
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small),
                  Material(
                    color: NightMatchColors.raised,
                    borderRadius: BorderRadius.circular(MatchRadius.small),
                    child: InkWell(
                      key: const Key('open-profile'),
                      onTap: onEditPressed,
                      borderRadius: BorderRadius.circular(MatchRadius.small),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 36),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: MatchSpacing.medium,
                            vertical: MatchSpacing.small,
                          ),
                          child: Center(
                            child: Text(
                              l10n.accountEditButton,
                              style: context.matchText.label.copyWith(
                                fontSize: 13,
                                color: NightMatchColors.accent,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _initialsFor(String displayName, {required bool isRtl}) {
  final parts = displayName
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return isRtl ? '؟' : '?';
  if (parts.length == 1) return parts.first.characters.first;
  return '${parts[0].characters.first} ${parts[1].characters.first}';
}
