import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The bench of the shown team, all the names side by side in small muted text, so it takes a
/// line or two and not a list. It cannot be forged: a swapped starter comes from here.
class ForgedBenchRow extends StatelessWidget {
  const ForgedBenchRow({required this.bench, super.key});

  final List<EntityRef> bench;

  @override
  Widget build(BuildContext context) {
    if (bench.isEmpty) return const SizedBox.shrink();
    final style = context.matchText.caption.copyWith(fontSize: 11, height: 1.5);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 10),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '${AppLocalizations.of(context).forgedBench}: ',
              style: style.copyWith(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: bench.map((player) => player.name).join(' · ')),
          ],
        ),
        style: style,
      ),
    );
  }
}
