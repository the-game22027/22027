import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';

/// The language row's toggle: "EN", a track with a round knob, "ع". The knob sits by the chosen
/// language, whose label is bright and the other's dim. It only shows the state; the whole row is
/// what a press flips (`SideMenuListCard`).
class SideMenuLanguageToggle extends StatelessWidget {
  const SideMenuLanguageToggle({required this.language, super.key});

  final AppLanguage language;

  static const _trackWidth = 54.0;
  static const _trackHeight = 30.0;
  static const _inset = 3.0;
  static const _knob = _trackHeight - 2 * _inset;
  static const _slide = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final isEnglish = language == AppLanguage.english;
    // Fixed left to right, so "EN" and "ع" keep their sides in both directions.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Label(text: 'EN', isChosen: isEnglish),
          const SizedBox(width: MatchSpacing.small),
          DecoratedBox(
            decoration: BoxDecoration(
              color: NightMatchColors.pitchNight,
              borderRadius: BorderRadius.circular(MatchRadius.pill),
              border: Border.all(color: NightMatchColors.line),
            ),
            child: SizedBox(
              width: _trackWidth,
              height: _trackHeight,
              child: AnimatedAlign(
                duration: _slide,
                curve: Curves.easeOutCubic,
                alignment: isEnglish
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: const Padding(
                  padding: EdgeInsets.all(_inset),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: NightMatchColors.ink,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(dimension: _knob - 2),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: MatchSpacing.small),
          _Label(text: 'ع', isChosen: !isEnglish),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.isChosen});

  final String text;
  final bool isChosen;

  @override
  Widget build(BuildContext context) => AnimatedDefaultTextStyle(
    duration: SideMenuLanguageToggle._slide,
    style: context.matchText.label.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: isChosen ? NightMatchColors.ink : NightMatchColors.disabled,
    ),
    child: Text(text),
  );
}
