import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_question_text.dart';

/// Whether the reveal is running, stopped by a buzz, or going on after a wrong answer.
enum BuzzerRevealFlow { running, paused, goingOn }

/// The question streaming smoothly character by character as each server clue arrives,
/// with grey bars for the remaining steps. Pauses in place when someone buzzes.
class BuzzerQuestionCard extends StatefulWidget {
  const BuzzerQuestionCard({
    required this.round,
    this.flow = BuzzerRevealFlow.running,
    this.isHighlighted = false,
    this.revealIntervalMs,
    super.key,
  });

  final RevealRound round;
  final BuzzerRevealFlow flow;
  final bool isHighlighted;
  final int? revealIntervalMs;

  @override
  State<BuzzerQuestionCard> createState() => _BuzzerQuestionCardState();
}

class _BuzzerQuestionCardState extends State<BuzzerQuestionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late int _fromChars;
  late int _targetChars;

  String get _fullText => widget.round.revealedClues.join(' ');
  int get _fullCharCount => _fullText.characters.length;

  int get _visibleCharCount {
    if (_fromChars >= _targetChars) return _targetChars;
    return (_fromChars + ((_targetChars - _fromChars) * _controller.value))
        .floor()
        .clamp(0, _targetChars);
  }

  bool get _animationsOff => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    final total = _fullCharCount;
    // Animate clue 1 from zero on live start; static/resync mounts with 2+ clues show at once.
    final shouldAnimateFirst =
        widget.round.revealedClues.length == 1 &&
        widget.flow != BuzzerRevealFlow.paused &&
        !_animationsOff;
    if (shouldAnimateFirst) {
      _fromChars = 0;
      _targetChars = total;
      _startTyping(total);
    } else {
      _fromChars = total;
      _targetChars = total;
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant BuzzerQuestionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newTotal = _fullCharCount;
    if (widget.round.roundNo != oldWidget.round.roundNo) {
      _controller.stop();
      _fromChars = 0;
      _targetChars = newTotal;
      if (newTotal > 0 &&
          widget.flow != BuzzerRevealFlow.paused &&
          !_animationsOff) {
        _startTyping(newTotal);
      } else {
        _fromChars = newTotal;
        _controller.value = 1;
      }
      return;
    }

    if (widget.round.revealedClues.length >
        oldWidget.round.revealedClues.length) {
      final current = _visibleCharCount;
      _fromChars = current;
      _targetChars = newTotal;
      if (_animationsOff) {
        _fromChars = newTotal;
        _controller.value = 1;
      } else if (widget.flow != BuzzerRevealFlow.paused) {
        _startTyping(newTotal - current);
      }
      return;
    }

    if (widget.flow == BuzzerRevealFlow.paused &&
        oldWidget.flow != BuzzerRevealFlow.paused) {
      _fromChars = _visibleCharCount;
      _controller
        ..stop()
        ..value = 0;
    } else if (widget.flow != BuzzerRevealFlow.paused &&
        oldWidget.flow == BuzzerRevealFlow.paused &&
        _fromChars < _targetChars) {
      _startTyping(_targetChars - _fromChars);
    }
  }

  void _startTyping(int charsToReveal) {
    if (charsToReveal <= 0) {
      _fromChars = _targetChars;
      _controller.value = 1;
      return;
    }
    final intervalMs = widget.revealIntervalMs;
    final targetMs = intervalMs != null
        ? (intervalMs * 0.88).round().clamp(
            charsToReveal * 28,
            charsToReveal * 75,
          )
        : charsToReveal * 45;
    _controller
      ..duration = Duration(milliseconds: targetMs.clamp(220, 2200))
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.round.revealedClues.length;
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 220),
        padding: const EdgeInsetsDirectional.all(20),
        decoration: BoxDecoration(
          color: NightMatchColors.card,
          borderRadius: BorderRadius.circular(MatchRadius.card),
          border: Border.all(
            color: widget.isHighlighted
                ? NightMatchColors.accent
                : NightMatchColors.line,
            width: widget.isHighlighted ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BuzzerQuestionHeader(
              flow: widget.flow,
              shownSteps: shown,
              totalSteps: widget.round.stepCount,
            ),
            const SizedBox(height: MatchSpacing.large),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => BuzzerStreamingText(
                visibleText: _fullText.characters
                    .take(_visibleCharCount)
                    .toString(),
                isTyping:
                    _controller.isAnimating && _visibleCharCount < _targetChars,
                shownSteps: shown,
                totalSteps: widget.round.stepCount,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
