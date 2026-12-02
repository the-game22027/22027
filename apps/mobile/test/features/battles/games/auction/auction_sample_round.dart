import 'package:the_game/core/models/entity_ref.dart';
import 'package:the_game/features/battles/games/auction/domain/events/auction_events.dart';
import 'package:the_game/features/battles/games/auction/domain/models/auction_round.dart';

/// The artboard's lot (`AuctionPlay`), in the viewer's language.
List<AuctionListOffer> auctionSampleLists(bool isAr) => [
  AuctionListOffer(
    title: isAr
        ? 'صانعو أهداف ليفربول في دوري أبطال أوروبا 2018-19'
        : 'Liverpool assist providers in the 2018-19 Champions League',
    answerCount: 12,
  ),
  AuctionListOffer(
    title: isAr
        ? 'صانعو أهداف يوفنتوس في دوري أبطال أوروبا 2015-16'
        : 'Juventus assist providers in the 2015-16 Champions League',
    answerCount: 6,
  ),
  AuctionListOffer(
    title: isAr
        ? 'صانعو أهداف إيه سي ميلان في الدوري الإيطالي 2020-21'
        : 'AC Milan assist providers in the 2020-21 Serie A',
    answerCount: 14,
  ),
];

/// The twelve names of the first list.
List<EntityRef> auctionSampleNames(bool isAr) => [
  for (final (id, ar, en) in const [
    ('salah', 'محمد صلاح', 'Mohamed Salah'),
    ('mane', 'ساديو ماني', 'Sadio Mané'),
    ('henderson', 'جوردان هندرسون', 'Jordan Henderson'),
    ('vandijk', 'فيرجيل فان دايك', 'Virgil van Dijk'),
    ('firmino', 'روبرتو فيرمينو', 'Roberto Firmino'),
    ('shaqiri', 'شيردان شاكيري', 'Xherdan Shaqiri'),
    ('taa', 'ترنت ألكسندر-أرنولد', 'Trent Alexander-Arnold'),
    ('milner', 'جيمس ميلنر', 'James Milner'),
    ('sturridge', 'دانييل ستوريدج', 'Daniel Sturridge'),
    ('wijnaldum', 'جورجينيو فينالدوم', 'Georginio Wijnaldum'),
    ('robertson', 'أندرو روبرتسون', 'Andrew Robertson'),
    ('matip', 'جويل ماتيب', 'Joël Matip'),
  ])
    EntityRef(entityId: id, name: isAr ? ar : en),
];

AuctionAnswered auctionAnswer(
  String by,
  AuctionAnswerOutcome outcome,
  int found,
  int strikes, {
  EntityRef? player,
  AuctionAnswerPhase phase = AuctionAnswerPhase.proof,
}) => AuctionAnswered(
  serverTime: DateTime.utc(2026, 11, 12, 10, 0, 30),
  battleId: 'b-auction',
  seq: 20,
  roundNo: 1,
  participantId: by,
  phase: phase,
  outcome: outcome,
  found: found,
  strikes: strikes,
  player: player,
);

/// A name that is not in the list: what a wrong answer matched.
EntityRef auctionOutsider(String id, String ar, String en, bool isAr) =>
    EntityRef(entityId: id, name: isAr ? ar : en);
