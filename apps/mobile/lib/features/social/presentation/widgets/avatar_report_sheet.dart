import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/domain/models/avatar_report_reason.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Bottom sheet letting a player pick why they are reporting another player's photo (ADR-0041).
Future<AvatarReportReason?> showAvatarReportSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final options = [
    (AvatarReportReason.inappropriate, l10n.avatarReportReasonInappropriate),
    (AvatarReportReason.offensive, l10n.avatarReportReasonOffensive),
    (AvatarReportReason.impersonation, l10n.avatarReportReasonImpersonation),
    (AvatarReportReason.other, l10n.avatarReportReasonOther),
  ];

  return showModalBottomSheet<AvatarReportReason>(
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
              l10n.avatarReportSheetTitle,
              style: sheetContext.matchText.title.copyWith(fontSize: 20),
            ),
            const SizedBox(height: MatchSpacing.tiny),
            Text(
              l10n.avatarReportSheetSubtitle,
              style: sheetContext.matchText.caption,
            ),
            const SizedBox(height: MatchSpacing.medium),
            for (final (reason, label) in options) ...[
              Material(
                color: NightMatchColors.raised,
                borderRadius: BorderRadius.circular(MatchRadius.medium),
                child: InkWell(
                  key: Key('avatar-report-reason-${reason.name}'),
                  onTap: () => Navigator.of(sheetContext).pop(reason),
                  borderRadius: BorderRadius.circular(MatchRadius.medium),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: MatchSpacing.large,
                        vertical: MatchSpacing.medium,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(label, style: sheetContext.matchText.label),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: MatchSpacing.small),
            ],
          ],
        ),
      ),
    ),
  );
}
