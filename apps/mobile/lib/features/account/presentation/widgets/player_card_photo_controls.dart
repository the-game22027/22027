import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/player_avatar.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Tappable avatar with camera badge (or spinner while uploading) for [PlayerCardPreview].
class PlayerCardAvatarTrigger extends StatelessWidget {
  const PlayerCardAvatarTrigger({
    required this.initials,
    required this.avatarUrl,
    required this.isUploading,
    required this.onTap,
    super.key,
  });

  final String initials;
  final String? avatarUrl;
  final bool isUploading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        PlayerAvatar(
          initials: initials,
          avatarUrl: avatarUrl,
          size: 56,
          isMe: true,
        ),
        if (isUploading)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: NightMatchColors.pitchNight.withValues(alpha: 0.65),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: NightMatchColors.accent,
                  ),
                ),
              ),
            ),
          )
        else if (onTap != null)
          PositionedDirectional(
            bottom: -2,
            end: -2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: NightMatchColors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: NightMatchColors.card, width: 2),
              ),
              child: const SizedBox.square(
                dimension: 22,
                child: Center(
                  child: AppIcon(
                    AppIcons.camera,
                    size: 12,
                    color: NightMatchColors.onAccent,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    if (onTap == null) return avatar;
    return GestureDetector(
      key: const Key('avatar-photo-trigger'),
      onTap: isUploading ? null : onTap,
      child: avatar,
    );
  }
}

/// Add/change and remove pills below the player card preview (`PlayerCardSetup.dc.html`).
class PlayerCardPhotoActions extends StatelessWidget {
  const PlayerCardPhotoActions({
    required this.hasPhoto,
    required this.isUploading,
    required this.onChangePhoto,
    this.onRemovePhoto,
    super.key,
  });

  final bool hasPhoto;
  final bool isUploading;
  final VoidCallback onChangePhoto;
  final VoidCallback? onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.only(top: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: NightMatchColors.faintLine)),
      ),
      child: Wrap(
        spacing: MatchSpacing.small,
        runSpacing: MatchSpacing.small,
        children: [
          _PhotoPill(
            key: const Key('change-avatar-button'),
            label: hasPhoto ? l10n.avatarChangeButton : l10n.avatarAddButton,
            onTap: isUploading ? null : onChangePhoto,
          ),
          if (hasPhoto && onRemovePhoto != null)
            _PhotoPill(
              key: const Key('remove-avatar-button'),
              label: l10n.avatarRemoveButton,
              isDestructive: true,
              onTap: isUploading ? null : onRemovePhoto,
            ),
        ],
      ),
    );
  }
}

class _PhotoPill extends StatelessWidget {
  const _PhotoPill({
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) => Material(
    color: isDestructive ? Colors.transparent : NightMatchColors.raised,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MatchRadius.small),
      side: isDestructive
          ? BorderSide(color: NightMatchColors.wrong.withValues(alpha: 0.45))
          : BorderSide.none,
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MatchRadius.small),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.medium,
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: context.matchText.label.copyWith(
                fontSize: 13,
                color: isDestructive
                    ? NightMatchColors.wrong
                    : NightMatchColors.accent,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
