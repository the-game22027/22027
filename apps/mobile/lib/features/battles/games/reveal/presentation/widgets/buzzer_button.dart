import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pulse_ring.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/shake_on_signal.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_button_face.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_waiting_ring.dart';

/// The big round buzzer and its line underneath. A press squishes it, sends a ring out and plays
/// the tap haptic; then a ring turns around it until the server answers, because only
/// `round:buzzed` says whose buzz it is (`games-ux-pass.md` §2.2). Grey when [onBuzz] is null.
/// When the rival got there first it shakes once, greys out and [alert] replaces [hint].
class BuzzerButton extends StatefulWidget {
  const BuzzerButton({
    this.hint,
    this.alert,
    this.onBuzz,
    this.isWaitingForServer = false,
    this.hasLostTheRace = false,
    super.key,
  });

  static const diameter = 168.0;

  final String? hint;

  /// «{name} سبقك!», in the rival's colour, instead of [hint].
  final String? alert;
  final VoidCallback? onBuzz;
  final bool isWaitingForServer;
  final bool hasLostTheRace;

  @override
  State<BuzzerButton> createState() => _BuzzerButtonState();
}

class _BuzzerButtonState extends State<BuzzerButton>
    with SingleTickerProviderStateMixin {
  /// The space between the button and the ring that turns while the server answers.
  static const _ringGap = 10.0;

  late final AnimationController _squish = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
    reverseDuration: const Duration(milliseconds: 140),
  )..addStatusListener(_releaseWhenSquished);
  late final Animation<double> _scale = Tween(
    begin: 1.0,
    end: 0.92,
  ).animate(_squish);
  int _pressCount = 0;

  bool get _isLive => widget.onBuzz != null && !widget.hasLostTheRace;

  void _releaseWhenSquished(AnimationStatus status) {
    if (status == AnimationStatus.completed) _squish.reverse();
  }

  void _press() {
    final onBuzz = widget.onBuzz;
    if (!_isLive || widget.isWaitingForServer || onBuzz == null) return;
    playTapHaptic();
    if (!isReducedMotionOn(context)) {
      setState(() => _pressCount++);
      _squish.forward(from: 0);
    }
    onBuzz();
  }

  @override
  void dispose() {
    _squish.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alert = widget.alert;
    final line = alert ?? widget.hint;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShakeOnSignal(
          signal: widget.hasLostTheRace ? true : null,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              PulseRing(
                trigger: _pressCount == 0 ? null : _pressCount,
                color: NightMatchColors.accent,
                spread: 44,
                duration: const Duration(milliseconds: 450),
                child: ScaleTransition(
                  scale: _scale,
                  child: BuzzerButtonFace(
                    diameter: BuzzerButton.diameter,
                    isLive: _isLive,
                    onTap: _press,
                  ),
                ),
              ),
              // Positioned, so the ring around the button never changes the layout.
              if (widget.isWaitingForServer)
                const Positioned(
                  left: -_ringGap,
                  top: -_ringGap,
                  right: -_ringGap,
                  bottom: -_ringGap,
                  child: BuzzerWaitingRing(
                    key: ValueKey('buzzer-waiting-ring'),
                    diameter: BuzzerButton.diameter + 2 * _ringGap,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (line != null)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 40),
            child: Text(
              line,
              textAlign: TextAlign.center,
              style: alert != null
                  ? context.matchText.label.copyWith(
                      fontSize: 16,
                      color: NightMatchColors.rival,
                    )
                  : context.matchText.caption.copyWith(
                      color: NightMatchColors.muted,
                      height: 1.6,
                    ),
            ),
          ),
      ],
    );
  }
}
