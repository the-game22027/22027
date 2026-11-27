import 'dart:async';

import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/design_space.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/features/splash/domain/models/splash_step.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Shown while the session is read from secure storage at startup (artboard `Splash`):
/// pitch lights off → floodlights on → wordmark and tagline (~2.5 s).
class SplashScreen extends StatefulWidget {
  const SplashScreen({this.fixedStep, super.key});

  /// Pins the splash to one artboard step for tests and goldens.
  final SplashStep? fixedStep;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _lightsOnDelay = Duration(milliseconds: 500);
  static const _wordmarkDelay = Duration(milliseconds: 1200);
  static const _wordmarkFadeDuration = Duration(milliseconds: 600);

  late SplashStep _step;
  Timer? _lightsTimer;
  Timer? _wordmarkTimer;
  bool _didScheduleSequence = false;

  @override
  void initState() {
    super.initState();
    _step = widget.fixedStep ?? SplashStep.lightsOff;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didScheduleSequence || widget.fixedStep != null) return;
    _didScheduleSequence = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) == true) {
      _step = SplashStep.wordmark;
      return;
    }
    _lightsTimer = Timer(_lightsOnDelay, () {
      if (mounted) setState(() => _step = SplashStep.lightsOn);
    });
    _wordmarkTimer = Timer(_wordmarkDelay, () {
      if (mounted) setState(() => _step = SplashStep.wordmark);
    });
  }

  @override
  void didUpdateWidget(SplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.fixedStep != null && widget.fixedStep != oldWidget.fixedStep) {
      _lightsTimer?.cancel();
      _wordmarkTimer?.cancel();
      _step = widget.fixedStep!;
    }
  }

  @override
  void dispose() {
    _lightsTimer?.cancel();
    _wordmarkTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final step = widget.fixedStep ?? _step;
    final isInstant =
        widget.fixedStep != null ||
        MediaQuery.maybeDisableAnimationsOf(context) == true;
    return Scaffold(
      body: PitchWorld(
        lightsOn: step != SplashStep.lightsOff,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final topOffset = DesignSpace(constraints.biggest).y(340);
            return Stack(
              fit: StackFit.expand,
              children: [
                PositionedDirectional(
                  top: topOffset,
                  start: MatchSpacing.extraLarge,
                  end: MatchSpacing.extraLarge,
                  child: AnimatedOpacity(
                    opacity: step == SplashStep.wordmark ? 1 : 0,
                    duration: isInstant ? Duration.zero : _wordmarkFadeDuration,
                    curve: Curves.easeOutCubic,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.appTitle,
                          textAlign: TextAlign.center,
                          style: context.matchText.headlineLarge.copyWith(
                            fontSize: 72,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.splashTagline,
                          textAlign: TextAlign.center,
                          style: context.matchText.body.copyWith(
                            color: NightMatchColors.muted,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
