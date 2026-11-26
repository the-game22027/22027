import 'package:freezed_annotation/freezed_annotation.dart';

part 'press_card.freezed.dart';

/// The groups of `HIGH_PRESS` cards (`08` §20.2); [unknown] for a group this app does not know yet.
enum PressCardGroup { origin, position, era, club, league, honour, unknown }

/// Who must prove the stack: the last stacker after «أثبت!» ([challenge]), or the caller ([claim]).
enum PressProofKind { challenge, claim }

/// One constraint card of a `HIGH_PRESS` stack, with its label in the viewer's language.
@freezed
abstract class PressCard with _$PressCard {
  const factory PressCard({
    required String cardId,
    required PressCardGroup group,
    required String label,
  }) = _PressCard;
}

/// One card on the stack; [addedBy] is null for the base card.
@freezed
abstract class StackedPressCard with _$StackedPressCard {
  const factory StackedPressCard({required PressCard card, String? addedBy}) =
      _StackedPressCard;
}
