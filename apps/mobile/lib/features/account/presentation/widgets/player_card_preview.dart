import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/storage/media_cache.dart';
import 'package:the_game/features/account/presentation/widgets/player_card_photo_controls.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live preview of the player's card as they type (`PlayerCardSetup.dc.html`).
class PlayerCardPreview extends StatelessWidget {
  const PlayerCardPreview({
    required this.displayName,
    required this.username,
    this.avatarUrl,
    this.favouriteTeamName,
    this.isUploadingPhoto = false,
    this.onChangePhoto,
    this.onRemovePhoto,
    super.key,
  });

  final String displayName;
  final String username;
  final String? avatarUrl;
  final String? favouriteTeamName;
  final bool isUploadingPhoto;
  final VoidCallback? onChangePhoto;
  final VoidCallback? onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trimmedName = displayName.trim();
    final trimmedUsername = username.trim();
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final initial = trimmedName.isEmpty
        ? (isRtl ? '؟' : '?')
        : trimmedName.characters.first;
    final hasPhoto = MediaCache.safeHttpsUrl(avatarUrl) != null;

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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      PlayerCardAvatarTrigger(
                        initials: initial,
                        avatarUrl: avatarUrl,
                        isUploading: isUploadingPhoto,
                        onTap: onChangePhoto,
                      ),
                      const SizedBox(width: MatchSpacing.medium),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              trimmedName.isEmpty
                                  ? l10n.signInNamePlaceholder
                                  : trimmedName,
                              style: context.matchText.label.copyWith(
                                fontSize: 18,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: MatchSpacing.tiny),
                            if (trimmedUsername.isEmpty)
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
                                  '@$trimmedUsername',
                                  style: context.matchText.caption.copyWith(
                                    fontSize: 13,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            if (favouriteTeamName case final teamName?
                                when teamName.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                l10n.signInSupportsTeam(teamName),
                                style: context.matchText.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (onChangePhoto case final changePhoto?) ...[
                    const SizedBox(height: MatchSpacing.medium),
                    PlayerCardPhotoActions(
                      hasPhoto: hasPhoto,
                      isUploading: isUploadingPhoto,
                      onChangePhoto: changePhoto,
                      onRemovePhoto: onRemovePhoto,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
