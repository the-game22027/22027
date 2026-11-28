import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_command_result.dart';
import 'package:the_game/features/battles/engine/domain/models/battle_state.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/features/battles/games/mines/domain/models/mines_round.dart';
import 'package:the_game/features/battles/games/mines/presentation/actions/mines_actions.dart';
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
  bool _detectorExhausted = false;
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
    }
  }

  @override
  void didUpdateWidget(MinesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final prev = oldWidget.battle.currentRound;
    final next = widget.battle.currentRound;
    if (next is! MinesRound) return;
    _lastCriteria = next.criteria;
    if (_roundNo != next.roundNo) {
      _roundNo = next.roundNo;
      _buryAlert = null;
      _turnBanner = null;
      _scanMode = false;
      _lastScannedText = null;
      return;
    }
    final l10n = AppLocalizations.of(context);
    if (prev is MinesRound &&
        next.saidAnswers.length > prev.saidAnswers.length) {
      _turnBanner = buildMinesAnswerBanner(
        said: next.saidAnswers.last,
        round: next,
        battle: widget.battle,
        l10n: l10n,
      );
      _scanMode = false;
    } else if (prev is MinesRound &&
        next.lastScanResult != null &&
        next.lastScanResult != prev.lastScanResult) {
      final cfg = MinesDisplayConfig.fromBattleConfig(
        widget.battle.publicConfig,
      );
      _turnBanner = buildMinesScanBanner(
        scan: next.lastScanResult!,
        scannedText: _lastScannedText,
        costSeconds: cfg.detectorCostSeconds,
        l10n: l10n,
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
            _detectorExhausted = true;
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
    final config = MinesDisplayConfig.fromBattleConfig(
      widget.battle.publicConfig,
    );
    if (round is! MinesRound) {
      return MinesBetweenRoundsView(
        battle: widget.battle,
        lastFinished: lastFinished,
        criteria: _lastCriteria,
      );
    }
    if (round.phase == MinesPhase.burying) {
      return MinesBuryView(
        battle: widget.battle,
        round: round,
        config: config,
        isBusy: _isBusy,
        alert: _buryAlert,
        onBury: (text) => _bury(text, round),
      );
    }
    final detectorLeft = _detectorExhausted
        ? 0
        : (round.detectorUsesLeft ??
              (round.lastScanResult != null
                  ? (config.detectorUsesPerBattle - 1).clamp(0, 99)
                  : config.detectorUsesPerBattle));
    return MinesTurnsView(
      battle: widget.battle,
      round: round,
      config: config,
      detectorUsesLeft: detectorLeft,
      scanMode: _scanMode,
      isBusy: _isBusy,
      banner: _turnBanner,
      onToggleDetector: () => setState(() => _scanMode = !_scanMode),
      onSubmit: _submitTurn,
    );
  }
}
