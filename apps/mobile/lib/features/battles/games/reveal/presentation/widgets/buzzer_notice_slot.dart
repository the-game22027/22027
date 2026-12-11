import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// The space under the question for one notice. It grows and shrinks smoothly, and one notice
/// fades and slides into the next (200 ms), so the buzzer below never jumps
/// (`games-ux-pass.md` §2.9). [notice] carries a key per kind of notice.
class BuzzerNoticeSlot extends StatelessWidget {
  const BuzzerNoticeSlot({required this.notice, super.key});

  final Widget? notice;

  static const _noNotice = SizedBox(
    key: ValueKey('no-notice'),
    width: double.infinity,
  );

  @override
  Widget build(BuildContext context) {
    final duration = findMotionDuration(
      context,
      const Duration(milliseconds: 200),
    );
    final notice = this.notice;
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, -0.15),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: notice == null
            ? _noNotice
            : Padding(
                key: notice.key,
                padding: const EdgeInsetsDirectional.only(
                  top: MatchSpacing.extraLarge,
                ),
                child: notice,
              ),
      ),
    );
  }
}
