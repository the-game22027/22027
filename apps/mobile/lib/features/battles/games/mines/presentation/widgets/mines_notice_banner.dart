import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// Visual tone for a live alert banner on `MinesScreen`.
enum MinesBannerKind { boom, red, own, radarMine, radarClear }

/// Server-driven live alert shown on `MinesScreen` (`MinesPlay.dc.html`).
class MinesBanner {
  const MinesBanner({
    required this.kind,
    required this.title,
    required this.body,
  });

  final MinesBannerKind kind;
  final String title;
  final String body;
}

/// Alert banner card (`role="alert"`) with either a tilted red card or radar icon.
class MinesNoticeBanner extends StatelessWidget {
  const MinesNoticeBanner({required this.banner, super.key});

  final MinesBanner banner;

  @override
  Widget build(BuildContext context) {
    final (edge, titleColor, isRedCard) = switch (banner.kind) {
      MinesBannerKind.boom => (
        NightMatchColors.wrong,
        NightMatchColors.wrong,
        true,
      ),
      MinesBannerKind.red => (
        NightMatchColors.wrong,
        NightMatchColors.ink,
        true,
      ),
      MinesBannerKind.own => (
        NightMatchColors.accent,
        NightMatchColors.accent,
        false,
      ),
      MinesBannerKind.radarMine => (
        NightMatchColors.yellowCard,
        NightMatchColors.yellowCard,
        false,
      ),
      MinesBannerKind.radarClear => (
        NightMatchColors.right,
        NightMatchColors.right,
        false,
      ),
    };

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          border: Border.all(color: edge),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isRedCard)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Transform.rotate(
                  angle: -10 * math.pi / 180,
                  child: Container(
                    width: 14,
                    height: 20,
                    decoration: BoxDecoration(
                      color: NightMatchColors.wrong,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(Icons.radar_rounded, size: 18, color: edge),
              ),
            const SizedBox(width: MatchSpacing.medium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    banner.title,
                    style: context.matchText.label.copyWith(color: titleColor),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    banner.body,
                    style: context.matchText.caption.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
