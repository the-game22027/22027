import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';

/// The language row's toggle: two short labels in a small pill, a thumb under the chosen one. It
/// only shows the state; the whole row is what a press flips (`SideMenuListCard`).
class SideMenuLanguageToggle extends StatelessWidget {
  const SideMenuLanguageToggle({required this.language, super.key});

  final AppLanguage language;

  static const _labelWidth = 38.0;
  static const _height = 30.0;
  static const _inset = 3.0;
  static const _slide = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final isEnglish = language == AppLanguage.english;
    // Fixed left-to-right, so "ع" and "EN" keep their places in both directions.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NightMatchColors.pitchNight,
          borderRadius: BorderRadius.circular(MatchRadius.pill),
          border: Border.all(color: NightMatchColors.faintLine),
        ),
        child: SizedBox(
          width: _labelWidth * 2 + _inset * 2,
          height: _height,
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: _slide,
                curve: Curves.easeOutCubic,
                left: _inset + (isEnglish ? 0 : _labelWidth),
                top: _inset,
                bottom: _inset,
                width: _labelWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: NightMatchColors.accent,
                    borderRadius: BorderRadius.circular(MatchRadius.pill),
                  ),
                ),
              ),
              Row(
                children: [
                  const SizedBox(width: _inset),
                  _Label(text: 'EN', isChosen: isEnglish),
                  _Label(text: 'ع', isChosen: !isEnglish),
                  const SizedBox(width: _inset),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.isChosen});

  final String text;
  final bool isChosen;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: SideMenuLanguageToggle._labelWidth,
    child: Center(
      child: AnimatedDefaultTextStyle(
        duration: SideMenuLanguageToggle._slide,
        style: context.matchText.label.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isChosen ? NightMatchColors.onAccent : NightMatchColors.muted,
        ),
        child: Text(text),
      ),
    ),
  );
}
