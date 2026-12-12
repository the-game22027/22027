import 'dart:async';

import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/pop_in.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';

/// «اتكشف الرقم n للاتنين!» over the code plate (games UX pass §12.1): it pops in when a digit
/// leaks and fades away after 3 seconds, so it tells the news and then leaves the plate clear.
/// A new leak brings a new toast (its key is the position).
class VaultLeakToast extends StatefulWidget {
  const VaultLeakToast({required this.label, super.key});

  final String label;

  static const showFor = Duration(seconds: 3);

  @override
  State<VaultLeakToast> createState() => _VaultLeakToastState();
}

class _VaultLeakToastState extends State<VaultLeakToast> {
  bool _isShown = true;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    _hide = Timer(VaultLeakToast.showFor, () {
      if (mounted) setState(() => _isShown = false);
    });
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: _isShown ? 1 : 0,
    duration: findMotionDuration(context, const Duration(milliseconds: 300)),
    child: Semantics(
      liveRegion: true,
      child: PopIn(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: NightMatchColors.yellowCard,
            borderRadius: BorderRadius.circular(MatchRadius.pill),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.medium,
              vertical: MatchSpacing.tiny,
            ),
            child: Text(
              widget.label,
              style: context.matchText.label.copyWith(
                fontSize: 13,
                color: NightMatchColors.onAccent,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
