import 'package:flutter/material.dart';

import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// The keypad, or the lockout panel while the server keeps me locked out (games UX pass §12.1):
/// the panel pops in over a wrong code, and when the lockout ends the keypad comes back with a
/// tap. When the lock ends comes from the server's `lockedUntil`, read on the server clock.
class VaultLockSwitch extends StatefulWidget {
  const VaultLockSwitch({
    required this.isLocked,
    required this.lockoutPanel,
    required this.keypad,
    super.key,
  });

  final bool isLocked;
  final Widget lockoutPanel;
  final Widget keypad;

  @override
  State<VaultLockSwitch> createState() => _VaultLockSwitchState();
}

class _VaultLockSwitchState extends State<VaultLockSwitch> {
  @override
  void didUpdateWidget(VaultLockSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLocked && !widget.isLocked) playTapHaptic();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: findMotionDuration(context, const Duration(milliseconds: 240)),
    switchInCurve: Curves.easeOutCubic,
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    ),
    child: widget.isLocked
        ? KeyedSubtree(
            key: const ValueKey('locked'),
            child: PopIn(
              fromScale: 0.85,
              overshootScale: 1.03,
              child: widget.lockoutPanel,
            ),
          )
        : KeyedSubtree(key: const ValueKey('keypad'), child: widget.keypad),
  );
}
