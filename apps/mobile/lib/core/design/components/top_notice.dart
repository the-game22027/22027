import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A short message that slides in at the top of the screen, like X's, instead of a snack bar the
/// floating nav bar would cover (PO, 2026-11-29). It leaves by itself; a tap closes it sooner.
abstract final class TopNotice {
  /// Finds the card in tests.
  static const cardKey = Key('top-notice');

  static OverlayEntry? _current;

  /// Shows [message] over the screen of [context].
  static void show(BuildContext context, String message) =>
      showOn(Overlay.of(context, rootOverlay: true), message);

  /// For callers that looked the overlay up before an `await`.
  static void showOn(OverlayState overlay, String message) {
    _current?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _TopNoticeCard(
        message: message,
        onDone: () {
          if (entry.mounted) entry.remove();
          if (identical(_current, entry)) _current = null;
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }
}

class _TopNoticeCard extends StatefulWidget {
  const _TopNoticeCard({required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  @override
  State<_TopNoticeCard> createState() => _TopNoticeCardState();
}

class _TopNoticeCardState extends State<_TopNoticeCard>
    with SingleTickerProviderStateMixin {
  // One run: slide in, stay, slide out. Driven by the ticker, so no timer is left behind.
  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..forward().whenComplete(widget.onDone);

  late final Animation<double> _shown = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 8,
    ),
    TweenSequenceItem(tween: ConstantTween<double>(1), weight: 84),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: 0,
      ).chain(CurveTween(curve: Curves.easeInCubic)),
      weight: 8,
    ),
  ]).animate(_life);

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + MatchSpacing.small;
    return PositionedDirectional(
      top: top,
      start: MatchSpacing.screenGutter,
      end: MatchSpacing.screenGutter,
      child: AnimatedBuilder(
        animation: _shown,
        builder: (context, child) => Opacity(
          opacity: _shown.value,
          child: Transform.translate(
            offset: Offset(0, -24 * (1 - _shown.value)),
            child: child,
          ),
        ),
        child: Semantics(
          liveRegion: true,
          child: Material(
            key: TopNotice.cardKey,
            color: NightMatchColors.raisedHigh,
            elevation: 8,
            shadowColor: NightMatchColors.studioNight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              side: const BorderSide(color: NightMatchColors.line),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              onTap: () =>
                  _life.value = _life.value < 0.92 ? 0.92 : _life.value,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: MatchSpacing.large,
                  vertical: MatchSpacing.medium,
                ),
                child: Text(
                  widget.message,
                  style: context.matchText.body.copyWith(fontSize: 15),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
