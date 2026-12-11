import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:the_game/core/design/match_typography.dart';

/// The score zone of one side. Both zones are 52 wide and centred, with tabular figures,
/// so "0" and "10" share a centre and a baseline. A change counts up over 300 ms.
class BattleBarScore extends StatefulWidget {
  const BattleBarScore({super.key, required this.score, required this.color});

  final int score;
  final Color color;

  static const width = 52.0;
  static const countDuration = Duration(milliseconds: 300);

  @override
  State<BattleBarScore> createState() => _BattleBarScoreState();
}

class _BattleBarScoreState extends State<BattleBarScore> {
  late int _scoreAtCountStart;

  @override
  void initState() {
    super.initState();
    _scoreAtCountStart = widget.score;
  }

  @override
  void didUpdateWidget(BattleBarScore oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score == widget.score) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    _scoreAtCountStart = reduceMotion ? widget.score : oldWidget.score;
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final scoreChanged = _scoreAtCountStart != widget.score;
    if (reduceMotion || !scoreChanged) {
      return _ScoreDigits(score: widget.score, color: widget.color, pulse: 0);
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey(widget.score),
      tween: Tween<double>(begin: 0, end: 1),
      duration: BattleBarScore.countDuration,
      builder: (context, progress, _) => _ScoreDigits(
        score: _countedScore(_scoreAtCountStart, widget.score, progress),
        color: widget.color,
        pulse: math.sin(progress * math.pi),
      ),
    );
  }
}

/// Where the counting score is between [fromScore] and [toScore] at [progress] (0 to 1).
int _countedScore(int fromScore, int toScore, double progress) =>
    fromScore + ((toScore - fromScore) * progress).round();

class _ScoreDigits extends StatelessWidget {
  const _ScoreDigits({
    required this.score,
    required this.color,
    required this.pulse,
  });

  final int score;
  final Color color;

  /// 0 at the start and end of a count, 1 in the middle: drives the scale and the glow.
  final double pulse;

  @override
  Widget build(BuildContext context) {
    final style = context.matchText.digits.copyWith(
      fontSize: 26,
      height: 1.05,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
      shadows: pulse <= 0
          ? null
          : [
              Shadow(
                color: color.withValues(alpha: 0.7 * pulse),
                blurRadius: 14 * pulse,
              ),
            ],
    );
    return SizedBox(
      width: BattleBarScore.width,
      child: Center(
        child: Transform.scale(
          scale: 1 + 0.15 * pulse,
          child: Text(
            '$score',
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            textAlign: TextAlign.center,
            style: style,
          ),
        ),
      ),
    );
  }
}
