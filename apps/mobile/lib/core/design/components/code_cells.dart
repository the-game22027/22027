import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A short code typed into separate cells (artboard `JoinCode`): rooms and leagues. One hidden
/// field takes the typing; the cells show it left to right, whatever the reading direction. When
/// the code is refused ([hasError] turns on) the cells shake and the phone buzzes once.
class CodeCells extends StatefulWidget {
  const CodeCells({
    required this.controller,
    required this.allowedCharacters,
    this.length = 6,
    this.hasError = false,
    this.onCompleted,
    this.semanticLabel,
    this.autofocus = true,
    super.key,
  });

  final TextEditingController controller;

  /// One character the code may hold, for example `[23456789A-HJKMNP-Z]`.
  final RegExp allowedCharacters;
  final int length;

  /// Red cells after the server refused the code.
  final bool hasError;
  final ValueChanged<String>? onCompleted;
  final String? semanticLabel;

  /// Opens the keyboard at once; the screen is only for typing the code.
  final bool autofocus;

  @override
  State<CodeCells> createState() => _CodeCellsState();
}

class _CodeCellsState extends State<CodeCells>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(CodeCells oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasError && !oldWidget.hasError) {
      unawaited(HapticFeedback.mediumImpact());
      unawaited(_shake.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  /// A decaying sideways wobble: four swings that fade out.
  double _offsetAt(double t) => math.sin(t * math.pi * 8) * (1 - t) * 10;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shake,
    builder: (context, child) => Transform.translate(
      offset: Offset(_offsetAt(_shake.value), 0),
      child: child,
    ),
    child: Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: widget.controller,
              autofocus: widget.autofocus,
              maxLength: widget.length,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                counterText: '',
                labelText: widget.semanticLabel,
              ),
              inputFormatters: [
                _UpperCaseFormatter(),
                FilteringTextInputFormatter.allow(widget.allowedCharacters),
              ],
              onChanged: (code) {
                if (code.length == widget.length) {
                  widget.onCompleted?.call(code);
                }
              },
            ),
          ),
        ),
        IgnorePointer(
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) => Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  for (var index = 0; index < widget.length; index++) ...[
                    if (index > 0) const SizedBox(width: MatchSpacing.small),
                    Expanded(
                      child: _Cell(
                        letter: _letterAt(index),
                        edge: _edgeAt(index),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  String _letterAt(int index) => index < widget.controller.text.length
      ? widget.controller.text[index]
      : '';

  Color _edgeAt(int index) {
    if (widget.hasError) return NightMatchColors.wrong;
    return index == widget.controller.text.length
        ? NightMatchColors.accent
        : NightMatchColors.line;
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.letter, required this.edge});

  final String letter;
  final Color edge;

  @override
  Widget build(BuildContext context) => Container(
    height: 64,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: NightMatchColors.card,
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      border: Border.all(color: edge, width: 1.5),
    ),
    child: Text(letter, style: context.matchText.digits.copyWith(fontSize: 30)),
  );
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
