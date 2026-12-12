"""Topics of a bundle line (07 §5.9, ADR-0020): what a room's host filters on, separate from `category`.

A line says what it is about as a list of pieces: a piece names clubs, players, competitions or nations. A round
about one player or one match takes every topic one of its pieces touches; a board of many pieces (GRID, HEX,
BRIDGE) takes a topic only when at least `board_share` of its pieces belong to it, otherwise a 16-club board would
carry almost every league and the filter would mean nothing.

Most lines already name their pieces in `content`. Lines whose content is only text (a match title, a list title)
get them from their generator as a `_topicPieces` hint, which the bundle removes before writing.
"""

import tomllib
from collections.abc import Callable, Iterable
from dataclasses import dataclass, field
from pathlib import Path

TOPICS_FILE = Path(__file__).parent.parent / "config" / "topics.toml"
TOPIC_PIECES_KEY = "_topicPieces"
BOARD_GAME_TYPES = frozenset({"GRID", "HEX", "BRIDGE", "SIEGE"})
NATIONAL_KINDS = frozenset({"COUNTRY", "NATIONAL_TEAM"})
# A WHO_IS_PLAYER clue that names the player's nation: the round touches national teams without naming one.
NATIONALITY_CLUE = "nationality-clue"


@dataclass(frozen=True)
class Topic:
    slug: str
    names: dict[str, str]
    leagues: frozenset[str]
    competitions: frozenset[str]
    national_teams: bool


@dataclass(frozen=True)
class TopicPiece:
    clubs: tuple[str, ...] = ()
    players: tuple[str, ...] = ()
    competitions: tuple[str, ...] = ()
    nations: tuple[str, ...] = ()


@dataclass(frozen=True)
class TopicFacts:
    """What the rule needs from the knowledge base: each club's league, each player's clubs, an entity's kind."""

    leagues_of_club: dict[str, frozenset[str]]
    clubs_of_player: dict[str, frozenset[str]]
    kind_of: Callable[[str], str | None]


@dataclass
class TopicCounts:
    """Rounds per (topic, game type, difficulty), printed by `kb bundle` (07 §5.9: counted, not guessed)."""

    rounds: dict[tuple[str, str, int], int] = field(default_factory=dict)

    def add(self, line: dict) -> None:
        for slug in line.get("topics", []):
            key = (slug, line["gameType"], line["difficulty"])
            self.rounds[key] = self.rounds.get(key, 0) + 1


def load_topics(path: Path = TOPICS_FILE) -> list[Topic]:
    data = tomllib.loads(path.read_text(encoding="utf-8"))
    topics = [
        Topic(
            slug=entry["slug"],
            names={"en": entry["name_en"], "ar": entry["name_ar"]},
            leagues=frozenset(entry.get("leagues", [])),
            competitions=frozenset(entry.get("competitions", [])),
            national_teams=entry.get("national_teams", False),
        )
        for entry in data["topics"]
    ]
    slugs = [topic.slug for topic in topics]
    if len(set(slugs)) != len(slugs):
        raise ValueError(f"{path}: a topic slug is listed twice")
    return topics


def topic_pieces(
    clubs: Iterable[str] = (),
    players: Iterable[str] = (),
    competitions: Iterable[str] = (),
    nations: Iterable[str] = (),
) -> dict:
    """One piece of a `_topicPieces` hint, as a generator attaches it to a line."""
    return {
        "clubs": list(clubs),
        "players": list(players),
        "competitions": list(competitions),
        "nations": list(nations),
    }


def pieces_of_line(line: dict, kind_of: Callable[[str], str | None]) -> list[TopicPiece]:
    """What the line is about: its generator's hint, or what its content names."""
    if TOPIC_PIECES_KEY in line:
        return [
            TopicPiece(**{key: tuple(value) for key, value in piece.items()})
            for piece in line[TOPIC_PIECES_KEY]
        ]
    content = line["content"]
    match line["gameType"]:
        case "CAREER":
            return [TopicPiece(clubs=tuple(spell["club"] for spell in content["spells"]))]
        case "WHO_IS_PLAYER":
            uses_nation = any(clue["kind"] == "NATIONALITY" for clue in content["clues"])
            return [
                TopicPiece(players=(content["player"],), nations=(NATIONALITY_CLUE,) if uses_nation else ())
            ]
        case "IMPOSTER":
            return [TopicPiece(players=(content["secret"],))]
        case "ONE_TWO":
            return [TopicPiece(players=(content["seed"],))]
        case "GRID":
            return [_piece_of_criterion(criterion) for criterion in [*content["rows"], *content["cols"]]]
        case "MINES":
            return [
                _piece_of_criterion(criterion) for criterion in content["criteria"] if "entity" in criterion
            ]
        case "BRIDGE":
            return [_piece_of_entity(club, kind_of) for club in content["clubs"]]
        case "SIEGE":
            return [_piece_of_entity(cell["club"]["id"], kind_of) for cell in content["cells"]]
        case _:
            return [
                _piece_of_entity(ref, kind_of) for answer in line["answers"] for ref in answer["entities"]
            ]


def tag_line_topics(line: dict, topics: list[Topic], facts: TopicFacts, board_share: float) -> list[str]:
    """The line's topic slugs, in topic file order (07 §5.9 tagging rule)."""
    pieces = pieces_of_line(line, facts.kind_of)
    if not pieces:
        return []
    shares = [
        sum(_piece_belongs_to(piece, topic, facts) for piece in pieces) / len(pieces) for topic in topics
    ]
    if line["gameType"] in BOARD_GAME_TYPES:
        return [topic.slug for topic, share in zip(topics, shares, strict=True) if share >= board_share]
    return [topic.slug for topic, share in zip(topics, shares, strict=True) if share > 0]


def _piece_of_criterion(criterion: dict) -> TopicPiece:
    if criterion["kind"] == "CLUB":
        return TopicPiece(clubs=(criterion["entity"],))
    if criterion["kind"] == "COMPETITION_WON":
        # An honour (World Cup, Ballon d'Or) names no club, league or nation of the board.
        return TopicPiece()
    return TopicPiece(nations=(criterion["entity"],))


def _piece_of_entity(ref: str, kind_of: Callable[[str], str | None]) -> TopicPiece:
    kind = kind_of(ref)
    if kind == "PLAYER":
        return TopicPiece(players=(ref,))
    if kind in NATIONAL_KINDS:
        return TopicPiece(nations=(ref,))
    return TopicPiece(clubs=(ref,))


def _piece_belongs_to(piece: TopicPiece, topic: Topic, facts: TopicFacts) -> bool:
    if topic.competitions & set(piece.competitions):
        return True
    national_clubs = [club for club in piece.clubs if facts.kind_of(club) in NATIONAL_KINDS]
    if topic.national_teams and (piece.nations or national_clubs):
        return True
    clubs = set(piece.clubs)
    for player in piece.players:
        clubs |= facts.clubs_of_player.get(player, frozenset())
    return any(topic.leagues & facts.leagues_of_club.get(club, frozenset()) for club in clubs)
