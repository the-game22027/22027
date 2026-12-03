import 'dart:async';

import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/home/domain/models/hub_detail_models.dart';
import 'package:the_game/features/home/presentation/widgets/matches_formatters.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Highlighted Man-of-the-Match poll card on `Details.dc.html`.
class MotmVoteCard extends StatefulWidget {
  const MotmVoteCard({
    required this.poll,
    required this.onSelectCandidate,
    super.key,
  });

  final MotmPoll poll;
  final ValueChanged<String> onSelectCandidate;

  @override
  State<MotmVoteCard> createState() => _MotmVoteCardState();
}

class _MotmVoteCardState extends State<MotmVoteCard> {
  Timer? _countdownTimer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _startTickerIfOpen();
  }

  @override
  void didUpdateWidget(covariant MotmVoteCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.poll.closesAt != widget.poll.closesAt ||
        oldWidget.poll.serverTime != widget.poll.serverTime) {
      _elapsedSeconds = 0;
      _startTickerIfOpen();
    }
  }

  void _startTickerIfOpen() {
    _countdownTimer?.cancel();
    if (widget.poll.remainingWindow <= Duration.zero) return;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _elapsedSeconds++);
      if (widget.poll.remainingWindow - Duration(seconds: _elapsedSeconds) <=
          Duration.zero) {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final remaining =
        widget.poll.remainingWindow - Duration(seconds: _elapsedSeconds);
    final selected = widget.poll.selectedCandidate;
    return SolidCard(
      isHighlighted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.matchesMotmTitle,
                  style: context.matchText.title.copyWith(fontSize: 18),
                ),
              ),
              const SizedBox(width: MatchSpacing.small),
              Text(
                formatMotmCountdown(remaining),
                textDirection: TextDirection.ltr,
                style: context.matchText.digits.copyWith(
                  fontSize: 24,
                  color: NightMatchColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.matchesMotmRuleCaption,
            style: context.matchText.caption.copyWith(height: 1.5),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: MatchSpacing.small,
            runSpacing: MatchSpacing.small,
            children: [
              for (final candidate in widget.poll.candidates)
                _MotmCandidateChip(
                  candidate: candidate,
                  isSelected:
                      candidate.playerId == widget.poll.selectedPlayerId,
                  onTap: () => widget.onSelectCandidate(candidate.playerId),
                ),
            ],
          ),
          if (selected != null) ...[
            const SizedBox(height: 10),
            Text(
              l10n.matchesMotmVotedConfirmation(selected.name),
              style: context.matchText.caption.copyWith(
                color: NightMatchColors.right,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MotmCandidateChip extends StatelessWidget {
  const _MotmCandidateChip({
    required this.candidate,
    required this.isSelected,
    required this.onTap,
  });

  final MotmCandidate candidate;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = StadiumBorder(
      side: isSelected
          ? BorderSide.none
          : const BorderSide(color: NightMatchColors.line),
    );
    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? NightMatchColors.ink : NightMatchColors.raised,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: MatchSpacing.small,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Text(
                candidate.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.matchText.label.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? NightMatchColors.pitchNight
                      : NightMatchColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
