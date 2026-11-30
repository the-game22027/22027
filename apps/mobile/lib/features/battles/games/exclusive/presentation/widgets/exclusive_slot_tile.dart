import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/exclusive/domain/models/exclusive_parts.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One of your own boxes (artboard `ExclusiveWrite`): a name, a «قريتك» read on a friend, or
/// empty. The × empties it, which frees the box. Only you ever see what is in it.
class ExclusiveSlotTile extends StatelessWidget {
  const ExclusiveSlotTile({
    required this.slotNo,
    this.entry,
    this.readTargetName,
    this.onClear,
    super.key,
  });

  /// 1-based, as drawn.
  final int slotNo;
  final ExclusiveEntry? entry;

  /// The friend a read is aimed at.
  final String? readTargetName;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRead = entry?.kind == ExclusiveEntryKind.read;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 8, 6),
      decoration: BoxDecoration(
        color: isRead
            ? NightMatchColors.rival.withValues(alpha: 0.07)
            : entry == null
            ? NightMatchColors.card
            : NightMatchColors.raised,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isRead
              ? NightMatchColors.rival.withValues(alpha: 0.6)
              : NightMatchColors.line,
          width: isRead ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 18,
            child: Text(
              '$slotNo',
              textAlign: TextAlign.center,
              style: context.matchText.digits.copyWith(
                fontSize: 14,
                color: NightMatchColors.muted,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isRead && readTargetName != null)
                  Text(
                    l10n.exclusiveSlotReadTag(readTargetName!),
                    style: context.matchText.label.copyWith(
                      fontSize: 11,
                      color: NightMatchColors.rival,
                    ),
                  ),
                Text(
                  entry?.text ?? l10n.exclusiveSlotEmpty,
                  style: context.matchText.label.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: entry == null
                        ? NightMatchColors.disabled
                        : NightMatchColors.ink,
                  ),
                ),
              ],
            ),
          ),
          if (entry != null)
            Semantics(
              button: true,
              label: l10n.exclusiveClearSlot,
              child: GestureDetector(
                onTap: onClear,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: NightMatchColors.raisedHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const AppIcon(
                    AppIcons.close,
                    size: 14,
                    color: NightMatchColors.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
