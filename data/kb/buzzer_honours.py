"""BUZZER templates about honours and money: the Ballon d'Or, the European Cup, World Cup awards, transfer fees
(07 §5.8). Pure after loading; the tables are curated CSVs (kb_overrides/) and Transfermarkt transfers."""

import csv
import re
from collections import Counter
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path

import psycopg

from kb.auctions import shorten_team_names
from kb.buzzer_core import NUMBER, BuzzerRound, QuestionTemplate, difficulty_of_fame, make_round, player_piece
from kb.generate import Names
from kb.topics import topic_pieces

OVERRIDES = Path(__file__).resolve().parent.parent / "kb_overrides"
FIRST_YEAR_OF_THE_CHAMPIONS_LEAGUE_NAME = 1993
# A transfer fee is a question only when it is a whole number of millions of euros of at least this many.
MIN_FEE_MILLIONS = 20


def _template(name: str, category: str, english: tuple[str, ...], arabic: tuple[str, ...], hardness: int = 0):
    return QuestionTemplate(name, category, english, arabic, hardness)


BALLON_DOR_WINNER = _template(
    "ballon-dor-winner",
    "honours",
    ("Who won", "the Ballon d'Or", "in {year}?"),
    ("من فاز", "بجائزة الكرة الذهبية (بالون دور)", "عام {year}؟"),
)
BALLON_DOR_COUNT = _template(
    "ballon-dor-count",
    "honours",
    ("How many times", "did {player} win", "the Ballon d'Or", "up to {year}?"),
    ("كم مرة", "فاز {player}", "بجائزة الكرة الذهبية (بالون دور)", "حتى عام {year}؟"),
    hardness=1,
)
EUROPEAN_CUP_WINNER = _template(
    "european-cup-winner",
    "honours",
    ("Which club", "won the {competition}", "in {year}?"),
    ("أي نادٍ", "فاز ببطولة {competition}", "عام {year}؟"),
)
EUROPEAN_CUP_TITLES = _template(
    "european-cup-titles",
    "honours",
    ("How many times", "have {club} won the European Cup", "or the Champions League", "up to {year}?"),
    ("كم مرة", "فاز {club} بكأس أوروبا للأندية", "أو دوري أبطال أوروبا", "حتى عام {year}؟"),
    hardness=1,
)
WORLD_CUP_AWARDS = {
    "Golden Ball": _template(
        "world-cup-golden-ball",
        "honours",
        ("Who won", "the Golden Ball", "at the {year}", "FIFA World Cup?"),
        ("من فاز", "بجائزة الكرة الذهبية", "في كأس العالم", "{year}؟"),
        hardness=1,
    ),
    "Golden Boot": _template(
        "world-cup-golden-boot",
        "honours",
        ("Who won", "the Golden Boot", "at the {year}", "FIFA World Cup?"),
        ("من فاز", "بجائزة الحذاء الذهبي", "في كأس العالم", "{year}؟"),
        hardness=1,
    ),
    "Golden Glove": _template(
        "world-cup-golden-glove",
        "honours",
        ("Who won", "the Golden Glove", "at the {year}", "FIFA World Cup?"),
        ("من فاز", "بجائزة القفاز الذهبي", "في كأس العالم", "{year}؟"),
        hardness=2,
    ),
    "Best Young Player": _template(
        "world-cup-best-young-player",
        "honours",
        ("Who was named", "the best young player", "at the {year}", "FIFA World Cup?"),
        ("من اختير", "أفضل لاعب شاب", "في كأس العالم", "{year}؟"),
        hardness=2,
    ),
}
TRANSFER_FEE = _template(
    "transfer-fee",
    "transfers",
    ("How many million euros", "did {buyer} reportedly pay", "for {player}", "in {year}?"),
    ("كم مليون يورو", "دفع {buyer} حسب التقارير", "مقابل {player}", "عام {year}؟"),
    hardness=2,
)
TRANSFER_BUYER = _template(
    "transfer-buyer",
    "transfers",
    ("Which club", "signed {player} from {seller}", "for a reported €{fee} million", "in {year}?"),
    ("أي نادٍ", "ضمّ {player} من {seller}", "مقابل {fee} مليون يورو حسب التقارير", "عام {year}؟"),
    hardness=1,
)
TRANSFER_SELLER = _template(
    "transfer-seller",
    "transfers",
    ("From which club", "did {buyer} sign {player}", "for a reported €{fee} million", "in {year}?"),
    ("من أي نادٍ", "ضمّ {buyer} اللاعب {player}", "مقابل {fee} مليون يورو حسب التقارير", "عام {year}؟"),
    hardness=1,
)


@dataclass(frozen=True)
class AwardRow:
    year: int
    award: str
    player_ref: str


@dataclass(frozen=True)
class TransferRow:
    player_ref: str
    seller_ref: str
    buyer_ref: str
    year: int
    fee_millions: int


def load_winners_by_year(path: Path) -> dict[int, str]:
    """year → wikidata_ref of a curated winners table (kb_overrides/ballon_dor.csv, ucl_winners.csv)."""
    with path.open(encoding="utf-8", newline="") as file:
        return {int(row["year"]): row["wikidata_ref"] for row in csv.DictReader(file)}


def load_world_cup_awards(connection: psycopg.Connection) -> list[AwardRow]:
    rows = connection.execute(
        """SELECT a.tournament_name, a.award_name, x.entity_ref
           FROM raw.fjelstul__award_winners a
           JOIN core.entity_xref x ON x.source = 'fjelstul' AND x.source_kind = 'PLAYER' AND x.source_id = a.player_id
           WHERE a.tournament_name LIKE '%%Men%%' AND a.award_name = ANY(%s) ORDER BY 1, 2""",
        (list(WORLD_CUP_AWARDS),),
    ).fetchall()
    out = []
    for tournament, award, player_ref in rows:
        year = re.match(r"\d{4}", tournament)
        if year:
            out.append(AwardRow(int(year.group()), award, player_ref))
    return out


def load_transfers(connection: psycopg.Connection) -> list[TransferRow]:
    rows = connection.execute(
        """SELECT p.entity_ref, f.entity_ref, b.entity_ref, left(t.transfer_date, 4)::int,
                  (t.transfer_fee::numeric / 1000000)
           FROM raw.transfermarkt__transfers t
           JOIN core.entity_xref p ON p.source = 'transfermarkt' AND p.source_kind = 'PLAYER' AND p.source_id = t.player_id
           JOIN core.entity_xref f ON f.source = 'transfermarkt' AND f.source_kind = 'CLUB' AND f.source_id = t.from_club_id
           JOIN core.entity_xref b ON b.source = 'transfermarkt' AND b.source_kind = 'CLUB' AND b.source_id = t.to_club_id
           WHERE t.transfer_fee ~ '^[0-9]+\\.[0-9]+$' AND t.transfer_fee::numeric >= %s
             AND t.transfer_fee::numeric %% 1000000 = 0 AND t.transfer_date ~ '^[0-9]{4}'""",
        (MIN_FEE_MILLIONS * 1_000_000,),
    ).fetchall()
    return [TransferRow(p, f, b, year, int(fee)) for p, f, b, year, fee in rows]


def honours_rounds(
    ballon_dor: dict[int, str],
    european_cup: dict[int, str],
    awards: list[AwardRow],
    transfers: list[TransferRow],
    famous_player_names_of: Callable[[str], Names | None],
    club_names_of: Callable[[str], Names | None],
    popularity_of: Callable[[str], int],
) -> list[BuzzerRound]:
    rounds = [
        *_ballon_dor_rounds(ballon_dor, famous_player_names_of, popularity_of),
        *_european_cup_rounds(european_cup, club_names_of),
        *_award_rounds(awards, famous_player_names_of, popularity_of),
        *_transfer_rounds(transfers, famous_player_names_of, club_names_of, popularity_of),
    ]
    return [candidate for candidate in rounds if candidate is not None]


def _ballon_dor_rounds(winners, famous_player_names_of, popularity_of):
    last_year = max(winners, default=0)
    wins = Counter(winners.values())
    rounds = []
    for year, ref in sorted(winners.items()):
        names = famous_player_names_of(ref)
        if names is None:
            continue
        fame = difficulty_of_fame(popularity_of(ref))
        subject = f"ballon-dor:{year}"
        rounds.append(
            make_round(
                BALLON_DOR_WINNER,
                key=f"buzzer:ballon-dor-winner:{year}",
                subject=subject,
                names={"year": {"en": str(year), "ar": str(year)}},
                answer_kind="PLAYER",
                answers=[ref],
                answer_names=[names],
                difficulty=fame + (1 if year < 1990 else 0),
                pieces=[player_piece(ref)],
                touches=[subject, ref],
            )
        )
    for ref, count in wins.items():
        names = famous_player_names_of(ref)
        if names is None:
            continue
        rounds.append(
            make_round(
                BALLON_DOR_COUNT,
                key=f"buzzer:ballon-dor-count:{ref.removeprefix('wikidata:')}",
                subject=f"ballon-dor-count:{ref}",
                names={"player": names, "year": {"en": str(last_year), "ar": str(last_year)}},
                answer_kind=NUMBER,
                answer_number=count,
                difficulty=difficulty_of_fame(popularity_of(ref)),
                pieces=[player_piece(ref)],
                touches=[ref],
            )
        )
    return rounds


def _european_cup_rounds(winners, club_names_of):
    last_year = max(winners, default=0)
    titles = Counter(winners.values())
    rounds = []
    for year, ref in sorted(winners.items()):
        names = club_names_of(ref)
        if names is None:
            continue
        competition = (
            {"en": "Champions League", "ar": "دوري أبطال أوروبا"}
            if year >= FIRST_YEAR_OF_THE_CHAMPIONS_LEAGUE_NAME
            else {"en": "European Cup", "ar": "كأس أوروبا للأندية"}
        )
        subject = f"european-cup:{year}"
        rounds.append(
            make_round(
                EUROPEAN_CUP_WINNER,
                key=f"buzzer:european-cup-winner:{year}",
                subject=subject,
                names={"competition": competition, "year": {"en": str(year), "ar": str(year)}},
                answer_kind="CLUB",
                answers=[ref],
                answer_names=[names],
                difficulty=1 if year >= 2000 else 2 if year >= 1980 else 3,
                pieces=[topic_pieces(clubs=[ref], competitions=["champions-league"])],
                touches=[subject],
            )
        )
    for ref, count in titles.items():
        names = club_names_of(ref)
        if names is None:
            continue
        rounds.append(
            make_round(
                EUROPEAN_CUP_TITLES,
                key=f"buzzer:european-cup-titles:{ref.removeprefix('wikidata:')}",
                subject=f"european-cup-titles:{ref}",
                names={
                    "club": shorten_team_names(names),
                    "year": {"en": str(last_year), "ar": str(last_year)},
                },
                answer_kind=NUMBER,
                answer_number=count,
                difficulty=2,
                pieces=[topic_pieces(clubs=[ref], competitions=["champions-league"])],
            )
        )
    return rounds


def _award_rounds(awards, famous_player_names_of, popularity_of):
    rounds = []
    for award in awards:
        names = famous_player_names_of(award.player_ref)
        if names is None:
            continue
        template = WORLD_CUP_AWARDS[award.award]
        subject = f"world-cup-award:{award.year}:{award.award}"
        rounds.append(
            make_round(
                template,
                key=f"buzzer:{template.name}:{award.year}",
                subject=subject,
                names={"year": {"en": str(award.year), "ar": str(award.year)}},
                answer_kind="PLAYER",
                answers=[award.player_ref],
                answer_names=[names],
                difficulty=difficulty_of_fame(popularity_of(award.player_ref)),
                pieces=[player_piece(award.player_ref), topic_pieces(competitions=["world-cup"])],
                touches=[subject, award.player_ref],
            )
        )
    return rounds


def _transfer_rounds(transfers, famous_player_names_of, club_names_of, popularity_of):
    rounds = []
    for transfer in transfers:
        player, seller, buyer = (
            famous_player_names_of(transfer.player_ref),
            club_names_of(transfer.seller_ref),
            club_names_of(transfer.buyer_ref),
        )
        if player is None or seller is None or buyer is None or transfer.seller_ref == transfer.buyer_ref:
            continue
        fee = {"en": str(transfer.fee_millions), "ar": str(transfer.fee_millions)}
        year = {"en": str(transfer.year), "ar": str(transfer.year)}
        names = {
            "player": player,
            "seller": shorten_team_names(seller),
            "buyer": shorten_team_names(buyer),
            "fee": fee,
            "year": year,
        }
        tag = f"{transfer.player_ref.removeprefix('wikidata:')}:{transfer.year}"
        fame = difficulty_of_fame(popularity_of(transfer.player_ref))
        subject = f"transfer:{tag}"
        pieces = [
            player_piece(transfer.player_ref),
            topic_pieces(clubs=[transfer.seller_ref, transfer.buyer_ref]),
        ]
        common = {
            "subject": subject,
            "difficulty": fame,
            "pieces": pieces,
            "touches": [subject, transfer.player_ref],
        }
        rounds += [
            make_round(
                TRANSFER_FEE,
                key=f"buzzer:transfer-fee:{tag}",
                names=names,
                answer_kind=NUMBER,
                answer_number=transfer.fee_millions,
                **common,
            ),
            make_round(
                TRANSFER_BUYER,
                key=f"buzzer:transfer-buyer:{tag}",
                names=names,
                answer_kind="CLUB",
                answers=[transfer.buyer_ref],
                answer_names=[buyer],
                **common,
            ),
            make_round(
                TRANSFER_SELLER,
                key=f"buzzer:transfer-seller:{tag}",
                names=names,
                answer_kind="CLUB",
                answers=[transfer.seller_ref],
                answer_names=[seller],
                **common,
            ),
        ]
    return rounds
