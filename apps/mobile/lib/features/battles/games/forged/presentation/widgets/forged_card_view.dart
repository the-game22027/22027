import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_card.dart';
import 'package:the_game/features/battles/games/forged/domain/models/forged_slot.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_captain_section.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_header.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_card_marks.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_goals_section.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_lineup_section.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_texts.dart';

/// The smallest pitch: below it the card scrolls instead of squeezing the names.
const _minPitchHeight = 210.0;

/// A match card (artboard `ForgedPlay`, the card in the middle): the header, the goals, the
/// line-ups and the captains, framed in the phase's colour, with the reveal's stamp on top.
class ForgedCardView extends StatefulWidget {
  const ForgedCardView({
    required this.card,
    required this.marks,
    required this.edge,
    required this.semanticLabel,
    required this.viewportHeight,
    super.key,
    this.initialTeam = ForgedTeam.home,
    this.stamp,
  });

  final ForgedCard card;
  final ForgedCardMarks marks;
  final Color edge;
  final String semanticLabel;

  /// The room the screen gives the card: the pitch takes what the other parts leave.
  final double viewportHeight;

  /// The line-up tab shown first (the forged side at the reveal).
  final ForgedTeam initialTeam;

  /// The stamp at the reveal: «مضروبة» in red or «نضيف» in green.
  final ({String text, Color color})? stamp;

  @override
  State<ForgedCardView> createState() => _ForgedCardViewState();
}

class _ForgedCardViewState extends State<ForgedCardView> {
  late ForgedTeam _shownTeam = widget.initialTeam;

  /// The room left for the pitch once the header, goals, tabs and captain have theirs.
  double _pitchHeight() {
    const header = 66.0;
    const goalRow = 33.0;
    const tabsAndCaptain = 96.0;
    final others = header + widget.card.goals.length * goalRow + tabsAndCaptain;
    return math.max(_minPitchHeight, widget.viewportHeight - others);
  }

  @override
  Widget build(BuildContext context) {
    final texts = ForgedTexts.of(context);
    final card = widget.card;
    final marks = widget.marks;
    String describe(ForgedSlotKind kind, String name) =>
        texts.describeChip(kind, name);
    Widget part(ForgedPart of, EdgeInsetsGeometry padding, Widget child) =>
        Opacity(
          opacity: marks.opacityOf(of),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: NightMatchColors.faintLine),
              ),
            ),
            child: Padding(padding: padding, child: child),
          ),
        );
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: Stack(
        children: [
          // Glass: the faint world shows through, blurred, under a frosted edge in the phase's colour.
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      NightMatchColors.chalk.withValues(alpha: .14),
                      NightMatchColors.chalk.withValues(alpha: .05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: widget.edge, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ForgedCardHeader(card: card),
                    part(
                      ForgedPart.goals,
                      const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 2),
                      ForgedGoalsSection(
                        card: card,
                        marks: marks,
                        describe: describe,
                      ),
                    ),
                    part(
                      ForgedPart.lineup,
                      const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 4),
                      ForgedLineupSection(
                        card: card,
                        marks: marks,
                        describe: describe,
                        shownTeam: _shownTeam,
                        onShowTeam: (team) => setState(() => _shownTeam = team),
                        pitchHeight: _pitchHeight(),
                      ),
                    ),
                    part(
                      ForgedPart.captain,
                      const EdgeInsetsDirectional.fromSTEB(12, 2, 12, 6),
                      ForgedCaptainSection(
                        card: card,
                        marks: marks,
                        describe: describe,
                        team: _shownTeam,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (widget.stamp case final stamp?)
            PositionedDirectional(
              end: 10,
              bottom: 4,
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: -10 * math.pi / 180,
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: NightMatchColors.pitchNight.withValues(alpha: .82),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: stamp.color, width: 3),
                    ),
                    child: Text(
                      stamp.text,
                      style: context.matchText.headline.copyWith(
                        fontSize: 22,
                        height: 1.3,
                        color: stamp.color,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
