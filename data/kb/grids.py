"""GRID (football tic-tac-toe) boards: 3 clubs as rows, and columns of nationalities, clubs or honours won
(07 §5.8, games UX pass §11.2). Pure: no I/O here."""

from collections.abc import Callable, Iterable, Sequence
from dataclasses import dataclass
from itertools import combinations

from kb.generate import LICENSES, SOURCES, Names, PlayerFacts

# Fewest valid players in the emptiest cell → difficulty: a cell with few answers is hard to fill.
DIFFICULTY_BY_MIN_CELL_ANSWERS = ((15, 1), (8, 2), (5, 3), (3, 4), (0, 5))
# Never a grid column: some players are listed under the United Kingdom (citizenship) and others under
# England or Scotland (the country they play for), so a board could show the same players twice.
EXCLUDED_GRID_COUNTRIES = frozenset({"wikidata:Q145"})


@dataclass(frozen=True)
class GridHonour:
    """A competition or award a player won, as a column: the World Cup, the Ballon d'Or (`COMPETITION_WON`)."""

    ref: str
    holders: frozenset[str]


@dataclass(frozen=True)
class _Column:
    kind: str  # NATIONALITY, CLUB or COMPETITION_WON
    ref: str


def difficulty_from_emptiest_cell(fewest_answers: int) -> int:
    for min_answers, difficulty in DIFFICULTY_BY_MIN_CELL_ANSWERS:
        if fewest_answers >= min_answers:
            return difficulty
    return DIFFICULTY_BY_MIN_CELL_ANSWERS[-1][1]


def grid_rounds(
    players: Iterable[PlayerFacts],
    club_names_of: Callable[[str], Names | None],
    country_names_of: Callable[[str], Names | None],
    kb_version: str,
    *,
    count: int,
    min_answers: int = 3,
    candidate_clubs: int = 30,
    candidate_countries: int = 12,
    max_club_uses: int = 3,
    max_country_uses: int = 10,
    honours: Sequence[GridHonour] = (),
    mixed_share: float = 0.6,
) -> list[dict]:
    """Up to `count` boards whose every cell has `min_answers` valid players, spread over difficulties.

    Classic boards are 3 clubs × 3 nationalities. A share of `mixed_share` swaps one nationality column for
    another club (a player who played for both) or an honour (a player who won it), half each when both exist;
    a kind with too few boards leaves its share to the classic ones. A club is used by at most `max_club_uses`
    boards, so one bundle is not all Real Madrid; countries are few, so they may repeat more. The output is
    deterministic: candidates and boards are ordered by size, then by Wikidata id.
    """
    popularity: dict[str, int] = {}
    members: dict[_Column, set[str]] = {}
    for player in players:
        popularity[player.external_ref] = player.sitelinks
        for spell in player.spells:
            if club_names_of(spell.team_ref):
                members.setdefault(_Column("CLUB", spell.team_ref), set()).add(player.external_ref)
        for country in player.country_refs:
            if country_names_of(country) and country not in EXCLUDED_GRID_COUNTRIES:
                members.setdefault(_Column("NATIONALITY", country), set()).add(player.external_ref)
    for honour in honours:
        members[_Column("COMPETITION_WON", honour.ref)] = set(honour.holders) & popularity.keys()

    def most_famous(kind: str, limit: int) -> list[_Column]:
        """The columns whose players are the most famous in all: big clubs, not the ones with the longest lists."""
        fame = {
            column: sum(popularity[ref] for ref in members[column])
            for column in members
            if column.kind == kind
        }
        return sorted(fame, key=lambda column: (-fame[column], _qid_number(column.ref)))[:limit]

    clubs = most_famous("CLUB", candidate_clubs)
    countries = most_famous("NATIONALITY", candidate_countries)
    honour_columns = [_Column("COMPETITION_WON", honour.ref) for honour in honours]
    cells: dict[tuple[_Column, _Column], set[str]] = {}

    def cell(row: _Column, col: _Column) -> set[str]:
        key = (row, col)
        if key not in cells:
            cells[key] = members[row] & members.get(col, set())
        return cells[key]

    classic, with_club = [], []
    with_honour: dict[_Column, list] = {column: [] for column in honour_columns}
    for row in combinations(clubs, 3):
        for col in combinations(countries, 3):
            _add_board_if_full(classic, row, col, cell, min_answers)
        for special in [*(club for club in clubs if club not in row), *honour_columns]:
            if min(len(cell(club, special)) for club in row) < min_answers:
                continue
            for pair in combinations(countries, 2):
                # The special column's place varies from board to board, by its id.
                place = _qid_number(special.ref) % 3
                col = (*pair[:place], special, *pair[place:])
                target = with_honour[special] if special.kind == "COMPETITION_WON" else with_club
                _add_board_if_full(target, row, col, cell, min_answers)

    mixed = round(count * mixed_share)
    wanted_honour = mixed // 2 if honour_columns else 0
    uses: dict[_Column, int] = {}

    def max_uses_of(column: _Column) -> int:
        return {"CLUB": max_club_uses, "NATIONALITY": max_country_uses}.get(column.kind, count)

    picked: list[tuple[tuple, tuple]] = []
    for index, column in enumerate(honour_columns):
        # Each honour its own share, so the World Cup's many winners never crowd out the Ballon d'Or.
        share = wanted_honour * (index + 1) // len(honour_columns) - wanted_honour * index // len(
            honour_columns
        )
        picked += _pick_spread(with_honour[column], share, uses, max_uses_of)
    picked += _pick_spread(with_club, mixed - len(picked), uses, max_uses_of)
    picked += _pick_spread(classic, count - len(picked), uses, max_uses_of)
    if len(picked) < count:
        # A kind that came up short leaves its place to boards of any kind still free.
        taken = set(picked)
        rest = [board for boards in (*with_honour.values(), with_club, classic) for board in boards]
        picked += _pick_spread(
            [board for board in rest if (board[2], board[3]) not in taken],
            count - len(picked),
            uses,
            max_uses_of,
        )
    return [_grid_line(row, col, cell, popularity, kb_version) for row, col in picked]


def _add_board_if_full(boards: list, row: tuple, col: tuple, cell: Callable, min_answers: int) -> None:
    sizes = [len(cell(club, column)) for club in row for column in col]
    fewest = min(sizes)
    if fewest >= min_answers:
        boards.append((difficulty_from_emptiest_cell(fewest), -sum(sizes), row, col))


def _pick_spread(boards: list, count: int, uses: dict, max_uses_of: Callable) -> list[tuple[tuple, tuple]]:
    """Up to `count` boards taken in turn from each difficulty, so the bundle spreads over them."""
    boards.sort(key=lambda board: (board[0], board[1], _refs_of(board[2]), _refs_of(board[3])))
    by_difficulty: dict[int, list[tuple[tuple, tuple]]] = {}
    for difficulty, _, row, col in boards:
        by_difficulty.setdefault(difficulty, []).append((row, col))
    picked: list[tuple[tuple, tuple]] = []
    queues = [iter(by_difficulty[difficulty]) for difficulty in sorted(by_difficulty)]
    while len(picked) < count and queues:
        for queue in list(queues):
            if len(picked) >= count:
                break
            board = next(
                (
                    b
                    for b in queue
                    if all(uses.get(column, 0) < max_uses_of(column) for column in (*b[0], *b[1]))
                ),
                None,
            )
            if board is None:
                queues.remove(queue)
                continue
            for column in (*board[0], *board[1]):
                uses[column] = uses.get(column, 0) + 1
            picked.append(board)
    return picked


def _grid_line(
    row: tuple[_Column, ...],
    col: tuple[_Column, ...],
    cell: Callable[[_Column, _Column], set[str]],
    popularity: dict[str, int],
    kb_version: str,
) -> dict:
    answers = []
    for r, club in enumerate(row):
        for c, column in enumerate(col):
            valid = sorted(cell(club, column), key=lambda ref: (-popularity.get(ref, 0), _qid_number(ref)))
            answers.append({"slot": r * 3 + c, "entities": valid})
    fewest = min(len(answer["entities"]) for answer in answers)
    key = "grid:" + "-".join(_qid(c.ref) for c in row) + ":" + "-".join(_qid(c.ref) for c in col)
    return {
        "externalKey": key,
        "type": "GAME",
        "gameType": "GRID",
        "category": "grids",
        "difficulty": difficulty_from_emptiest_cell(fewest),
        "content": {
            "rows": [{"kind": club.kind, "entity": club.ref} for club in row],
            "cols": [{"kind": column.kind, "entity": column.ref} for column in col],
        },
        "answers": answers,
        "provenance": {"facts": [], "sources": SOURCES, "licenses": LICENSES, "kbVersion": kb_version},
        "validUntil": None,  # TODO(DEC-62): a club's current players change with transfers
        "humanReviewed": {"en": False, "ar": False},
    }


def _refs_of(columns: tuple[_Column, ...]) -> tuple[str, ...]:
    return tuple(column.ref for column in columns)


def _qid(external_ref: str) -> str:
    return external_ref.removeprefix("wikidata:")


def _qid_number(external_ref: str) -> int:
    qid = external_ref.removeprefix("wikidata:Q")
    return int(qid) if qid.isdigit() else 0
