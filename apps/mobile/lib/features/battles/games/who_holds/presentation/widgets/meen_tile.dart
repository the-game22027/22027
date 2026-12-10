import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/who_holds/domain/models/who_holds_models.dart';
import 'package:the_game/features/battles/games/who_holds/presentation/widgets/meen_seats.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// One of the seven fact tiles on [MeenCard] (`design/preview/project/MeenCard.dc.html`).
/// Flips with a 350 ms 3D `rotateY` turn when opened; falls back to a cross-fade when
/// reduced motion is enabled.
class MeenTile extends StatefulWidget {
  const MeenTile({
    required this.tile,
    required this.isMine,
    required this.forceOpen,
    super.key,
  });

  final WhoHoldsTile tile;
  final bool isMine;
  final bool forceOpen;

  @override
  State<MeenTile> createState() => _MeenTileState();
}

class _MeenTileState extends State<MeenTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _isOpen => widget.forceOpen || widget.tile.isOpen;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
      value: _isOpen ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(MeenTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasOpen = oldWidget.forceOpen || oldWidget.tile.isOpen;
    if (_isOpen != wasOpen) {
      if (_isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = meenTileLabel(widget.tile.axis, l10n);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final visible = _isOpen || widget.isMine;
    final valueText = widget.tile.value?.displayText ?? '?';
    final semanticValue = visible
        ? valueText
        : l10n.whoHoldsTileClosedSemantics;

    final child = reducedMotion
        ? AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: _TileFace(
              key: ValueKey(_isOpen),
              label: label,
              tile: widget.tile,
              isOpen: _isOpen,
              isMine: widget.isMine,
            ),
          )
        : AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final angle = _controller.value * math.pi;
              final showFront = angle >= math.pi / 2;
              final face = _TileFace(
                label: label,
                tile: widget.tile,
                isOpen: showFront,
                isMine: widget.isMine,
              );
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0018)
                  ..rotateY(angle),
                child: showFront
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.rotationY(math.pi),
                        child: face,
                      )
                    : face,
              );
            },
          );
    return Semantics(label: '$label, $semanticValue', child: child);
  }
}

class _TileFace extends StatelessWidget {
  const _TileFace({
    required this.label,
    required this.tile,
    required this.isOpen,
    required this.isMine,
    super.key,
  });

  final String label;
  final WhoHoldsTile tile;
  final bool isOpen;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final isHiddenCond = tile.axis == WhoHoldsTileAxis.hiddenCondition;
    final visible = isOpen || isMine;
    final value = tile.value;
    final isNumeric = visible && (value?.isNumeric ?? false);
    final text = visible ? (value?.displayText ?? '?') : '?';
    final bg = isOpen
        ? (isHiddenCond
              ? NightMatchColors.warningStrip
              : NightMatchColors.raisedHigh)
        : NightMatchColors.pitchNight;
    final edgeColor = isOpen
        ? (isHiddenCond
              ? NightMatchColors.yellowCard.withValues(alpha: 0.45)
              : NightMatchColors.line)
        : NightMatchColors.faintLine;
    final textColor = isOpen
        ? NightMatchColors.ink
        : (isMine
              ? NightMatchColors.muted
              : NightMatchColors.chalk.withValues(alpha: 0.32));

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(MatchSpacing.small),
        border: Border.all(color: edgeColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: context.matchText.caption.copyWith(
                fontSize: 8.5,
                height: 1.1,
                color: isOpen
                    ? NightMatchColors.muted
                    : NightMatchColors.muted.withValues(alpha: 0.7),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style:
                (isNumeric ? context.matchText.digits : context.matchText.label)
                    .copyWith(
                      fontSize: visible ? (isNumeric ? 14 : 9.5) : 16,
                      height: 1.1,
                      color: textColor,
                    ),
          ),
        ],
      ),
    );
  }
}
