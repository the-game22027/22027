import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/actions/mines_actions.dart';
import 'package:the_game/features/battles/games/mines/presentation/view_models/mines_detector_count.dart';
import 'package:the_game/features/battles/games/mines/presentation/view_models/mines_rules.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_banner_factory.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_between_rounds_view.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_bury_view.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_category_format.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_notice_banner.dart';
import 'package:the_game/features/battles/games/mines/presentation/widgets/mines_turns_view.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Live لغم screen (`MinesPlay`, `MinesMyTurn`, `MinesDetector`, `MinesBoom`,
/// `MinesBotTurn`, `MinesResult`).
class MinesScreen extends ConsumerStatefulWidget {
  const MinesScreen({
    required this.battle,
    this.initialBanner,
    this.initialScanMode = false,
    this.initialCriteria,
    super.key,
  });

  final BattleState battle;
  final MinesBanner? initialBanner;
  final bool initialScanMode;
  final List<MinesCriterion>? initialCriteria;

  @override
  ConsumerState<MinesScreen> createState() => _MinesScreenState();
}

class _MinesScreenState extends ConsumerState<MinesScreen> {
  int? _roundNo;
  List<MinesCriterion> _lastCriteria = const [];
  MinesBanner? _buryAlert;
  MinesBanner? _turnBanner;
  bool _scanMode = false;
  bool _isBusy = false;
  final _detectorCount = MinesDetectorCount();
  String? _lastScannedText;

  @override
  void initState() {
    super.initState();
    _turnBanner = widget.initialBanner;
    _scanMode = widget.initialScanMode;
    if (widget.initialCriteria case final c?) _lastCriteria = c;
    final round = widget.battle.currentRound;
    if (round is MinesRound) {
      _roundNo = round.roundNo;
      _lastCriteria = round.criteria;
      _noteDetector(round);
    }
  }

  void _noteDetector(MinesRound round) => _detectorCount.noteRound(
    round,
    usesPerBattle: MinesRules.sentByServer(
      widget.battle,
      round,
    ).detectorUsesPerBattle,
  );

  @override
  void didUpdateWidget(MinesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final prev = oldWidget.battle.currentRound;
    final next = widget.battle.currentRound;
    if (next is! MinesRound) return;
    _lastCriteria = next.criteria;
    _noteDetector(next);
    if (_roundNo != next.roundNo) {
      _roundNo = next.roundNo;
      _buryAlert = null;
      _turnBanner = null;
      _scanMode = false;
      _lastScannedText = null;
      return;
    }
    if (prev is MinesRound && hasNewMinesTurnNews(prev, next)) {
      _turnBanner = buildMinesBannerForTurnNews(
        previous: prev,
        next: next,
        battle: widget.battle,
        scannedText: _lastScannedText,
        l10n: AppLocalizations.of(context),
      );
      _scanMode = false;
    }
  }

  Future<void> _bury(String text, MinesRound round) async {
    setState(() => _isBusy = true);
    try {
      final res = await ref
          .read(battleSessionProvider.notifier)
          .mines
          .bury(text);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final cat = formatMinesCategory(round.criteria, l10n);
      setState(() {
        if (res is BattleCommandAccepted) {
          _buryAlert = null;
        } else {
          _buryAlert =
              buildMinesBuryRejectionBanner(
                result: res,
                text: text,
                category: cat,
                l10n: l10n,
              ) ??
              _buryAlert;
        }
      });
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _submitTurn(String text) async {
    setState(() => _isBusy = true);
    try {
      final actions = ref.read(battleSessionProvider.notifier).mines;
      if (_scanMode) {
        _lastScannedText = text;
        final res = await actions.scan(text);
        if (!mounted) return;
        if (res case BattleCommandRejected(code: 'NO_DETECTOR_LEFT')) {
          setState(() {
            _detectorCount.noteNoDetectorLeft();
            _scanMode = false;
          });
        }
        return;
      }
      final res = await actions.answer(text);
      if (!mounted) return;
      if (res case BattleCommandRejected(code: 'OWN_MINE')) {
        final l10n = AppLocalizations.of(context);
        setState(() {
          _turnBanner = buildMinesOwnMineBanner(text: text, l10n: l10n);
        });
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.battle.currentRound;
    final lastFinished = widget.battle.finishedRounds.lastOrNull;
    if (round is! MinesRound) {
      return MinesBetweenRoundsView(
        battle: widget.battle,
        lastFinished: lastFinished,
        criteria: _lastCriteria,
      );
    }
    final rules = MinesRules.sentByServer(widget.battle, round);
    if (round.phase == MinesPhase.burying) {
      return MinesBuryView(
        battle: widget.battle,
        round: round,
        rules: rules,
        isBusy: _isBusy,
        alert: _buryAlert,
        onBury: (text) => _bury(text, round),
      );
    }
    final detectorLeft = rules.isDetectorKnown
        ? _detectorCount.findUsesLeft(
            usesPerBattle: rules.detectorUsesPerBattle,
          )
        : null;
    return MinesTurnsView(
      battle: widget.battle,
      round: round,
      rules: rules,
      detectorUsesLeft: detectorLeft,
      scanMode: _scanMode,
      isBusy: _isBusy,
      banner: _turnBanner,
      onToggleDetector: () => setState(() => _scanMode = !_scanMode),
      onSubmit: _submitTurn,
    );
  }
}
