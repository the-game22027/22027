import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';
import 'package:the_game/features/battles/games/reveal/domain/models/reveal_round.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_moment.dart';
import 'package:the_game/features/battles/games/reveal/presentation/view_models/buzzer_word_schedule.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_question_header.dart';
import 'package:the_game/features/battles/games/reveal/presentation/widgets/buzzer_question_text.dart';

/// The question as the server reveals it (`BuzzerReveal`): each new clue's words fade in one
/// after another on a layout that never moves, with grey bars for the steps still hidden. When
/// someone holds the buzz the text completes within 150 ms instead of pausing, because the
/// server already counted every clue it sent (`games-ux-pass.md` §2.1). Reduced motion shows
/// whole clues at once.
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

  /// The server's pause between clues (`revealIntervalMs`), to pace the words.
  final int? revealIntervalMs;

  @override
  State<BuzzerQuestionCard> createState() => _BuzzerQuestionCardState();
}

class _BuzzerQuestionCardState extends State<BuzzerQuestionCard>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _schedule = BuzzerWordSchedule();
  bool _isMotionReduced = false;
  bool _hasStarted = false;

  /// The time of the frame being drawn, in ms: a clue's words are timed from the frame that
  /// showed the server's event, not from the ticker's first tick one frame later.
  double get _nowMs =>
      SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds /
      1000;

  /// Whether a frame is being drawn, so [_nowMs] is the moment it shows on screen.
  bool get _isDrawingFrame =>
      SchedulerBinding.instance.schedulerPhase != SchedulerPhase.idle;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_handleTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isMotionReduced = isReducedMotionOn(context);
    if (_hasStarted) return;
    _hasStarted = true;
    // Clue 1 that just arrived flows in; a screen opened later shows what is out at once.
    final isLiveStart =
        widget.round.revealedClues.length == 1 &&
        widget.flow != BuzzerRevealFlow.paused;
    _takeNewClues(canFlow: isLiveStart);
  }

  @override
  void didUpdateWidget(BuzzerQuestionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final clueCount = widget.round.revealedClues.length;
    if (widget.round.roundNo != oldWidget.round.roundNo ||
        clueCount < _schedule.clueCount) {
      _schedule.clear();
    }
    if (clueCount > _schedule.clueCount) _takeNewClues(canFlow: true);
    final isNewlyHeld =
        widget.flow == BuzzerRevealFlow.paused &&
        oldWidget.flow != BuzzerRevealFlow.paused;
    if (isNewlyHeld) {
      _schedule.completeAllWords(nowMs: _nowMs);
      _startTicking();
    }
  }

  void _takeNewClues({required bool canFlow}) {
    final clues = widget.round.revealedClues;
    if (!canFlow || _isMotionReduced || !_isDrawingFrame) {
      _schedule.showNewCluesAtOnce(clues);
      return;
    }
    _schedule.flowNewClues(
      clues,
      nowMs: _nowMs,
      revealIntervalMs: widget.revealIntervalMs,
    );
    if (widget.flow == BuzzerRevealFlow.paused) {
      _schedule.completeAllWords(nowMs: _nowMs);
    }
    _startTicking();
  }

  /// Draws a frame for as long as a word is still fading, then rests.
  void _startTicking() {
    if (!_ticker.isActive && !_schedule.isSettledAt(_nowMs)) _ticker.start();
  }

  void _handleTick(Duration _) {
    setState(() {});
    if (_schedule.isSettledAt(_nowMs)) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.round.revealedClues.length;
    final nowMs = _nowMs;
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
            BuzzerQuestionText(
              words: [
                for (final word in _schedule.words)
                  (word.text, word.findOpacityAt(nowMs)),
              ],
              hiddenSteps: [
                for (var step = shown; step < widget.round.stepCount; step++)
                  step,
              ],
              fadingBars: [
                for (final clue in _schedule.fadingBarClues)
                  (clue, _schedule.findBarOpacityOfClue(clue, nowMs)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
