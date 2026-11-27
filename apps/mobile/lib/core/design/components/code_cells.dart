import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// A short code typed into separate cells (artboard `JoinCode`): rooms and leagues. One hidden
/// field takes the typing; the cells show it left to right, whatever the reading direction.
class CodeCells extends StatelessWidget {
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
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: Opacity(
          opacity: 0,
          child: TextField(
            controller: controller,
            autofocus: autofocus,
            maxLength: length,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              counterText: '',
              labelText: semanticLabel,
            ),
            inputFormatters: [
              _UpperCaseFormatter(),
              FilteringTextInputFormatter.allow(allowedCharacters),
            ],
            onChanged: (code) {
              if (code.length == length) onCompleted?.call(code);
            },
          ),
        ),
      ),
      IgnorePointer(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                for (var index = 0; index < length; index++) ...[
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
  );

  String _letterAt(int index) =>
      index < controller.text.length ? controller.text[index] : '';

  Color _edgeAt(int index) {
    if (hasError) return NightMatchColors.wrong;
    return index == controller.text.length
        ? NightMatchColors.amber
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
