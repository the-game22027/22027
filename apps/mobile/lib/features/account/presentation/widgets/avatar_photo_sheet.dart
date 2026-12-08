import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

enum AvatarPhotoChoice { gallery, camera, remove }

/// Bottom sheet offering gallery, camera, and (when a photo is set) remove (ADR-0041).
Future<AvatarPhotoChoice?> showAvatarPhotoSheet(
  BuildContext context, {
  required bool hasPhoto,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<AvatarPhotoChoice>(
    context: context,
    backgroundColor: NightMatchColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(MatchRadius.card),
      ),
    ),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MatchSpacing.screenGutter,
          MatchSpacing.large,
          MatchSpacing.screenGutter,
          MatchSpacing.large,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.avatarSheetTitle,
              style: sheetContext.matchText.title.copyWith(fontSize: 20),
            ),
            const SizedBox(height: MatchSpacing.medium),
            _SheetOption(
              key: const Key('avatar-option-gallery'),
              icon: AppIcons.image,
              label: l10n.avatarPickGallery,
              onTap: () =>
                  Navigator.of(sheetContext).pop(AvatarPhotoChoice.gallery),
            ),
            const SizedBox(height: MatchSpacing.small),
            _SheetOption(
              key: const Key('avatar-option-camera'),
              icon: AppIcons.camera,
              label: l10n.avatarPickCamera,
              onTap: () =>
                  Navigator.of(sheetContext).pop(AvatarPhotoChoice.camera),
            ),
            if (hasPhoto) ...[
              const SizedBox(height: MatchSpacing.small),
              _SheetOption(
                key: const Key('avatar-option-remove'),
                icon: AppIcons.trash,
                label: l10n.avatarRemoveButton,
                color: NightMatchColors.wrong,
                onTap: () =>
                    Navigator.of(sheetContext).pop(AvatarPhotoChoice.remove),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = NightMatchColors.ink,
    super.key,
  });

  final AppIcons icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: NightMatchColors.raised,
    borderRadius: BorderRadius.circular(MatchRadius.medium),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.large,
            vertical: MatchSpacing.medium,
          ),
          child: Row(
            children: [
              AppIcon(icon, size: 20, color: color),
              const SizedBox(width: MatchSpacing.medium),
              Expanded(
                child: Text(
                  label,
                  style: context.matchText.label.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
