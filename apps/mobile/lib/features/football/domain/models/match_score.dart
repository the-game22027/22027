import 'package:freezed_annotation/freezed_annotation.dart';

part 'match_score.freezed.dart';

@freezed
abstract class MatchScore with _$MatchScore {
  const factory MatchScore({
    required int home,
    required int away,

    /// How a knockout match was decided, for example `PENALTIES`; `null` for regular time.
    String? decidedBy,
    PenaltyShootoutScore? penalties,
  }) = _MatchScore;
}

@freezed
abstract class PenaltyShootoutScore with _$PenaltyShootoutScore {
  const factory PenaltyShootoutScore({required int home, required int away}) =
      _PenaltyShootoutScore;
}
