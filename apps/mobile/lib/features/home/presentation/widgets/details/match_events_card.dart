import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_match_facts_models.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_card.dart';
import 'package:the_game/features/home/presentation/widgets/details/details_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// "Match events", newest first: the home team's on the start side, the away team's on the end
/// side, the minute in the middle (`DetailsNextLive`).
class MatchEventsCard extends StatelessWidget {
  const MatchEventsCard({required this.events, super.key});

  final List<HubMatchEvent> events;

  @override
  Widget build(BuildContext context) => DetailsCard(
    title: AppLocalizations.of(context).matchDetailsEventsTitle,
    child: Column(
      children: [for (final event in events) _EventRow(event: event)],
    ),
  );
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});

  final HubMatchEvent event;

  @override
  Widget build(BuildContext context) {
    final entry = _EventEntry(
      event: event,
      alignEnd: event.side == HubSide.away,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        children: [
          Expanded(
            child: event.side == HubSide.home ? entry : const SizedBox.shrink(),
          ),
          SizedBox(
            width: 52,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: NightMatchColors.raised,
                  borderRadius: BorderRadius.circular(MatchRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MatchSpacing.small,
                    vertical: 3,
                  ),
                  child: Text(
                    formatEventMinute(event),
                    textDirection: TextDirection.ltr,
                    style: context.matchText.digits.copyWith(
                      fontSize: 13,
                      color: NightMatchColors.chalk,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: event.side == HubSide.away ? entry : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _EventEntry extends StatelessWidget {
  const _EventEntry({required this.event, required this.alignEnd});

  final HubMatchEvent event;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          event.playerName,
          style: context.matchText.label.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          formatEventDetail(event, l10n),
          style: context.matchText.caption.copyWith(fontSize: 11),
        ),
      ],
    );
    final icon = Semantics(
      label: formatEventKind(event.type, l10n),
      child: _EventMark(type: event.type),
    );
    return Row(
      mainAxisAlignment: alignEnd
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: alignEnd
          ? [
              Flexible(child: text),
              const SizedBox(width: MatchSpacing.small),
              icon,
            ]
          : [
              icon,
              const SizedBox(width: MatchSpacing.small),
              Flexible(child: text),
            ],
    );
  }
}

/// A ball for a goal, a card shape for a card, a short bar for a substitution.
class _EventMark extends StatelessWidget {
  const _EventMark({required this.type});

  final HubEventType type;

  @override
  Widget build(BuildContext context) {
    final (background, size, radius, color) = switch (type) {
      HubEventType.goal || HubEventType.penaltyGoal => (
        NightMatchColors.ink,
        const Size(10, 10),
        5.0,
        NightMatchColors.pitchNight,
      ),
      HubEventType.ownGoal => (
        NightMatchColors.wrong,
        const Size(10, 10),
        5.0,
        NightMatchColors.pitchNight,
      ),
      HubEventType.yellowCard => (
        NightMatchColors.raised,
        const Size(9, 13),
        2.0,
        NightMatchColors.yellowCard,
      ),
      HubEventType.redCard => (
        NightMatchColors.raised,
        const Size(9, 13),
        2.0,
        NightMatchColors.wrong,
      ),
      HubEventType.missedPenalty => (
        NightMatchColors.raised,
        const Size(10, 10),
        5.0,
        NightMatchColors.muted,
      ),
      HubEventType.substitution || HubEventType.unknown => (
        NightMatchColors.raised,
        const Size(12, 3),
        2.0,
        NightMatchColors.right,
      ),
    };
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
