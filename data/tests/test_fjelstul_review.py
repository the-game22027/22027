from kb.fjelstul_review import (
    BirthDateCandidate,
    UnlinkedSquadPlayer,
    build_review_rows,
    fold_name,
    normalize_birth_date,
)


def player(
    player_id: str,
    name: str,
    family_name: str,
    given_name: str,
    birth_date: str,
    tournaments: tuple[str, ...] = ("WC-2002",),
) -> UnlinkedSquadPlayer:
    return UnlinkedSquadPlayer(player_id, name, family_name, given_name, birth_date, tournaments)


def test_a_birth_date_must_name_the_exact_day() -> None:
    assert normalize_birth_date("1982-02-17 00:00:00") == "1982-02-17"
    assert normalize_birth_date("1982-02-17") == "1982-02-17"
    assert normalize_birth_date("1982") is None
    assert normalize_birth_date("1982-02") is None
    assert normalize_birth_date("not available") is None
    assert normalize_birth_date(None) is None


def test_a_name_is_compared_without_case_or_accents() -> None:
    assert fold_name("Luis Suárez") == "luis suarez"
    assert "suarez" in fold_name("Luis SUÁREZ")


def test_review_rows_carry_the_candidate_count_and_sort_by_sitelinks() -> None:
    players = [player("P-1", "Adriano", "Adriano", "not applicable", "1982-02-17")]
    candidates = {
        "1982-02-17": [
            BirthDateCandidate("Q2", "Adriano", 58),
            BirthDateCandidate("Q1", "Adriano Leite Ribeiro", 100),
            BirthDateCandidate("Q3", "Someone Else", 500),
        ]
    }
    rows = build_review_rows(players, candidates)
    assert [row["candidate_qid"] for row in rows] == ["Q1", "Q2"]
    assert {row["candidate_count"] for row in rows} == {"2"}
    assert rows[0]["fjelstul_player_id"] == "P-1"
    assert rows[0]["birth_date"] == "1982-02-17"
    assert rows[0]["tournaments"] == "WC-2002"


def test_the_given_name_is_the_token_when_the_family_name_is_not_applicable() -> None:
    players = [player("P-29415", "Xavi", "not applicable", "Xavi", "1980-01-25")]
    candidates = {"1980-01-25": [BirthDateCandidate("Q17500", "Xavi Hernández", 96)]}
    assert [row["candidate_qid"] for row in build_review_rows(players, candidates)] == ["Q17500"]


def test_a_candidate_with_another_name_or_day_is_not_listed() -> None:
    players = [player("P-30486", "Luis Suárez", "Suárez", "Luis", "1987-01-24")]
    candidates = {
        "1987-01-24": [BirthDateCandidate("Q999", "Luis Suárez Miramontes", 80)],
        "1987-01-25": [BirthDateCandidate("Q26517", "Luis Suárez", 113)],
    }
    rows = build_review_rows(players, candidates)
    assert [row["candidate_qid"] for row in rows] == ["Q999"]


def test_a_player_without_a_candidate_has_no_row() -> None:
    players = [player("P-1", "Some One", "One", "Some", "1982-02-17")]
    assert build_review_rows(players, {}) == []
