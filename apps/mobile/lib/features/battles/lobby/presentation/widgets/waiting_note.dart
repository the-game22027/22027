import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A line that says the screen is waiting for somebody, never a card or a button: three dots that
/// breathe one after the other, then the text in the muted colour. Nothing about it can be tapped,
/// so nothing about it looks tappable (PO, 2026-11-30).
class WaitingNote extends StatefulWidget {
  const WaitingNote({required this.text, super.key});

  final String text;

  @override
  State<WaitingNote> createState() => _WaitingNoteState();
}

class _WaitingNoteState extends State<WaitingNote>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  /// One dot is bright while the breath passes it.
  double _opacityOfDot(int index) {
    final distance = ((_breath.value * 3) - index).abs();
    final wrapped = distance > 1.5 ? 3 - distance : distance;
    return (1 - wrapped).clamp(0.25, 1.0);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: widget.text,
    excludeSemantics: true,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedBuilder(
          animation: _breath,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < 3; index++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: Opacity(
                    opacity: _opacityOfDot(index),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: NightMatchColors.muted,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(dimension: 5),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            widget.text,
            textAlign: TextAlign.center,
            style: context.matchText.caption.copyWith(
              fontSize: 13,
              color: NightMatchColors.muted,
            ),
          ),
        ),
      ],
    ),
  );
}
