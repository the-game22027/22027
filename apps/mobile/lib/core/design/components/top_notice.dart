import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/app_top_bar.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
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
  static void show(BuildContext context, String message, {String? detail}) =>
      showOn(Overlay.of(context, rootOverlay: true), message, detail: detail);

  /// For callers that looked the overlay up before an `await`.
  static void showOn(OverlayState overlay, String message, {String? detail}) {
    _current?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _TopNoticeCard(
        message: message,
        detail: detail,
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
  const _TopNoticeCard({
    required this.message,
    required this.onDone,
    this.detail,
  });

  final String message;
  final String? detail;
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

  /// Jumps to the leaving part of the animation.
  void _close() {
    if (_life.value < 0.92) _life.forward(from: 0.92);
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Under the top bar, so it never covers it.
    final top = AppTopBar.heightOf(context) + MatchSpacing.small;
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
        child: Dismissible(
          // A swipe to the left or the right sends it away; so does a flick up.
          key: const ValueKey('top-notice-dismissible'),
          direction: DismissDirection.horizontal,
          onDismissed: (_) => widget.onDone(),
          child: GestureDetector(
            onVerticalDragEnd: (details) {
              if ((details.primaryVelocity ?? 0) < 0) _close();
            },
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
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    MatchSpacing.large,
                    MatchSpacing.small,
                    MatchSpacing.small,
                    MatchSpacing.small,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.message,
                              style: context.matchText.body.copyWith(
                                fontSize: 15,
                              ),
                            ),
                            if (widget.detail case final detail?)
                              Text(
                                detail,
                                style: context.matchText.caption.copyWith(
                                  fontSize: 11.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _close,
                        constraints: const BoxConstraints.tightFor(
                          width: MatchSizes.touchTarget,
                          height: MatchSizes.touchTarget,
                        ),
                        icon: const AppIcon(
                          AppIcons.close,
                          size: 18,
                          color: NightMatchColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
