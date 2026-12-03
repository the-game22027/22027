import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Accent-bordered search field on `FriendSearchScreen` (`FriendSearch.dc.html`).
class FriendSearchInput extends StatelessWidget {
  const FriendSearchInput({
    required this.controller,
    required this.hintText,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 52,
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: MatchSpacing.medium + 2,
    ),
    decoration: BoxDecoration(
      color: NightMatchColors.raised,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      border: Border.all(color: NightMatchColors.accent, width: 1.5),
    ),
    child: Row(
      children: [
        const Icon(Icons.search, color: NightMatchColors.muted, size: 20),
        const SizedBox(width: MatchSpacing.small + 2),
        Expanded(
          child: TextField(
            key: const Key('friend-search-input'),
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            style: context.matchText.body.copyWith(fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: EdgeInsets.zero,
              hintText: hintText,
              hintStyle: context.matchText.body.copyWith(
                color: NightMatchColors.muted,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
