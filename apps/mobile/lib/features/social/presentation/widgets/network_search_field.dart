import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Rounded search bar matching the `Network` artboard.
class NetworkSearchField extends StatelessWidget {
  const NetworkSearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.networkSearchLabel,
      textField: true,
      child: Container(
        height: 52,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: NightMatchColors.raised.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
          border: Border.all(color: NightMatchColors.line, width: 1.5),
        ),
        child: Row(
          children: [
            const AppIcon(
              AppIcons.search,
              size: 20,
              color: NightMatchColors.muted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                key: const Key('network-search-input'),
                controller: controller,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                style: context.matchText.body.copyWith(height: 1.2),
                decoration: InputDecoration(
                  hintText: l10n.networkSearchPlaceholder,
                  hintStyle: context.matchText.body.copyWith(
                    color: NightMatchColors.muted,
                    height: 1.2,
                  ),
                  isCollapsed: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  key: const Key('network-search-clear'),
                  tooltip: l10n.networkClearSearchTooltip,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                  onPressed: onClear,
                  icon: const AppIcon(
                    AppIcons.close,
                    size: 16,
                    color: NightMatchColors.muted,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
