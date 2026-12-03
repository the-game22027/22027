import 'package:flutter/material.dart';
import 'package:the_game/core/design/components/pressable_surface.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// One row of the grouped list: an accent icon, the label, a value on the far side, a chevron.
class SideMenuRowData {
  const SideMenuRowData({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.trailing,
  });

  final AppIcons icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  /// Replaces the value and the chevron: a row that shows its own state (the language toggle).
  final Widget? trailing;
}

/// The list of the side menu as one solid card with hairlines between its rows.
class SideMenuListCard extends StatelessWidget {
  const SideMenuListCard({required this.rows, super.key});

  final List<SideMenuRowData> rows;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: NightMatchColors.faintLine),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: NightMatchColors.faintLine,
              ),
            _SideMenuRow(row: rows[index]),
          ],
        ],
      ),
    ),
  );
}

class _SideMenuRow extends StatelessWidget {
  const _SideMenuRow({required this.row});

  final SideMenuRowData row;

  @override
  Widget build(BuildContext context) {
    final text = context.matchText;
    return PressableSurface(
      borderRadius: BorderRadius.zero,
      onTap: row.onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MatchSpacing.medium + 2,
          ),
          child: Row(
            children: [
              AppIcon(row.icon, color: NightMatchColors.accent),
              const SizedBox(width: MatchSpacing.medium + 2),
              Expanded(
                child: Text(
                  row.label,
                  style: text.body.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (row.trailing case final trailing?)
                trailing
              else ...[
                if (row.value case final value? when value.isNotEmpty) ...[
                  Text(value, style: text.caption.copyWith(fontSize: 13)),
                  const SizedBox(width: MatchSpacing.small),
                ],
                const AppIcon(
                  AppIcons.chevronStart,
                  size: 18,
                  color: NightMatchColors.disabled,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
