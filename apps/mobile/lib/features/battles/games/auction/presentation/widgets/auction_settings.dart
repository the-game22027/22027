/// The AUCTION numbers the server publishes in the battle's config (`08` §11.6), with the
/// defaults of the dev config when one is missing; they only decide what the screen shows,
/// the server judges every bid.
class AuctionSettings {
  const AuctionSettings(this._config);

  final Map<String, Object?> _config;

  int? _read(List<String> path) {
    Object? node = _config;
    for (final key in path) {
      node = node is Map ? node[key] : null;
    }
    return node is num ? node.toInt() : null;
  }

  int get minOpeningBid => _read(['bidding', 'minOpeningBid']) ?? 1;
  int get allInPoints => _read(['points', 'allInWin']) ?? 2;
  int? get targetScore => _read(['targetScore']);
  int get stealSeconds => (_read(['steal', 'ms']) ?? 10000) ~/ 1000;
  int? get proofMs => _read(['proof', 'ms']);
  int? get turnMs => _read(['bidding', 'turnMs']);
  int? get stealMs => _read(['steal', 'ms']);
}
