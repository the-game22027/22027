from kb.catalog import search_forms_of_entry
from kb.name_cleaning import (
    NameOverride,
    NameRow,
    clean_entity_names,
    foreign_scripts_in_name,
    has_team_or_award_words,
    replace_latin_lookalike_letters,
    strip_trailing_disambiguation,
    suspicious_label_reasons,
)

BALLON_DOR_ALIAS = "جائزة الكرة الذهبية الأوروبية"


def rows_of(*rows: tuple[str, str, str, str, str]) -> list[NameRow]:
    return [NameRow(*row) for row in rows]


def test_a_trailing_disambiguation_is_dropped_from_a_person_name():
    assert strip_trailing_disambiguation("بيبي (لاعب كرة قدم، 1983)") == "بيبي"
    assert strip_trailing_disambiguation("Pepe (footballer, born 1983)") == "Pepe"
    assert strip_trailing_disambiguation("(only parentheses)") == "(only parentheses)"


def test_a_club_keeps_its_disambiguation_and_a_player_loses_it():
    names = clean_entity_names(
        rows_of(
            ("wikidata:Q1", "PLAYER", "ar", "بيبي (لاعب كرة قدم، 1983)", "LABEL"),
            ("wikidata:Q1", "PLAYER", "en", "Pepe", "LABEL"),
            ("wikidata:Q2", "CLUB", "en", "Nacional (Uruguay)", "LABEL"),
            ("wikidata:Q2", "CLUB", "ar", "نادي ناسيونال", "LABEL"),
        )
    )
    assert names.labels["wikidata:Q1"]["ar"] == "بيبي"
    assert names.labels["wikidata:Q2"]["en"] == "Nacional (Uruguay)"


def test_letters_outside_the_locale_script_are_found_but_digits_and_ordinals_are_not():
    assert foreign_scripts_in_name("Αrda Güler", "en") == {"GREEK"}
    assert foreign_scripts_in_name("Manfred Ugalde", "ar") == {"LATIN"}
    assert foreign_scripts_in_name("بايرن ميونخ 1860", "ar") == set()
    assert foreign_scripts_in_name("Associação Naval 1º de Maio", "en") == set()
    assert foreign_scripts_in_name("Kylian Mbappé", "en") == set()


def test_greek_and_cyrillic_look_alikes_become_latin_only_when_the_rest_is_latin():
    assert replace_latin_lookalike_letters("Αrda Güler") == "Arda Güler"
    assert replace_latin_lookalike_letters("Христо Стоичков") is None
    assert replace_latin_lookalike_letters("Arda Güler") is None


def test_a_refused_label_falls_back_to_a_clean_alias_else_the_entity_has_no_label():
    names = clean_entity_names(
        rows_of(
            ("wikidata:Q1", "PLAYER", "ar", "Manfred Ugalde", "LABEL"),
            ("wikidata:Q1", "PLAYER", "en", "Manfred Ugalde", "LABEL"),
            ("wikidata:Q2", "PLAYER", "ar", "Brandon Aguilera", "LABEL"),
            ("wikidata:Q2", "PLAYER", "ar", "براندون أغيليرا", "ALIAS"),
            ("wikidata:Q2", "PLAYER", "en", "Brandon Aguilera", "LABEL"),
        )
    )
    assert names.both_labels_of("wikidata:Q1") is None
    assert names.labels["wikidata:Q2"]["ar"] == "براندون أغيليرا"
    assert names.aliases["wikidata:Q2"]["ar"] == []


def test_an_award_name_is_never_a_player_alias():
    names = clean_entity_names(
        rows_of(
            ("wikidata:Q39444", "PLAYER", "ar", "رونالدينيو", "LABEL"),
            ("wikidata:Q39444", "PLAYER", "ar", "رونالدينو", "ALIAS"),
            ("wikidata:Q39444", "PLAYER", "ar", BALLON_DOR_ALIAS, "ALIAS"),
            ("wikidata:Q39444", "PLAYER", "en", "Ronaldinho", "LABEL"),
            ("wikidata:Q39444", "PLAYER", "en", "Ballon d'Or", "ALIAS"),
        )
    )
    assert names.aliases["wikidata:Q39444"] == {"en": [], "ar": ["رونالدينو"]}
    entry = {
        "names": names.labels["wikidata:Q39444"],
        "aliases": names.aliases["wikidata:Q39444"],
    }
    assert "جايزه الكره الذهبيه الاوروبيه" not in search_forms_of_entry(entry)


def test_a_person_alias_that_names_a_club_country_or_competition_is_refused_and_the_club_keeps_its_own():
    names = clean_entity_names(
        rows_of(
            ("wikidata:Q10", "PLAYER", "en", "Everton Soares", "LABEL"),
            ("wikidata:Q10", "PLAYER", "en", "Juventus", "ALIAS"),
            ("wikidata:Q10", "PLAYER", "en", "Everton", "ALIAS"),
            ("wikidata:Q10", "PLAYER", "ar", "كأس أمريكا الجنوبية 2007", "ALIAS"),
            ("wikidata:Q11", "CLUB", "en", "Juventus FC", "LABEL"),
            ("wikidata:Q11", "CLUB", "en", "Juventus", "ALIAS"),
            ("wikidata:Q12", "CLUB", "en", "Everton F.C.", "LABEL"),
            ("wikidata:Q12", "CLUB", "en", "Everton", "ALIAS"),
            ("wikidata:Q12", "CLUB", "ar", BALLON_DOR_ALIAS, "ALIAS"),
        )
    )
    # "Everton" is a club alias too, so the player loses it; the club keeps it, and loses only the award.
    assert names.aliases["wikidata:Q10"] == {"en": [], "ar": []}
    assert names.aliases["wikidata:Q11"]["en"] == ["Juventus"]
    assert names.aliases["wikidata:Q12"] == {"en": ["Everton"], "ar": []}


def test_team_and_award_words_are_whole_words_only():
    assert has_team_or_award_words("منتخب سوازيلند لكرة القدم")
    assert has_team_or_award_words("Toledo FC")
    assert not has_team_or_award_words("كارلوس هنريكي كاسيميرو")
    assert not has_team_or_award_words("Zaid Al-Bawardi")


def test_a_names_csv_label_wins_and_a_reviewed_alias_is_never_refused():
    names = clean_entity_names(
        rows_of(
            ("wikidata:Q66241169", "PLAYER", "ar", "جود بيلينغهام نرجس ح", "LABEL"),
            ("wikidata:Q66241169", "PLAYER", "en", "Jude Bellingham", "LABEL"),
            ("wikidata:Q73965", "CLUB", "ar", "الهلال", "LABEL"),
            ("wikidata:Q73965", "CLUB", "ar", "نادي الهلال", "ALIAS"),
            ("wikidata:Q73965", "CLUB", "en", "Al Hilal", "LABEL"),
        ),
        [
            NameOverride("wikidata:Q66241169", "ar", "جود بيلينغهام", "LABEL"),
            NameOverride("wikidata:Q73965", "ar", "نادي الهلال", "ALIAS"),
        ],
    )
    assert names.labels["wikidata:Q66241169"]["ar"] == "جود بيلينغهام"
    assert names.aliases["wikidata:Q73965"]["ar"] == ["نادي الهلال"]
    assert not [fix for fix in names.fixes if fix.action == "REFUSED"]


def test_a_vandalized_arabic_label_is_listed_for_review():
    assert suspicious_label_reasons("جود بيلينغهام نرجس ح", "PLAYER", "ar", "Jude Bellingham") == [
        "ONE_LETTER_WORD",
        "MORE_WORDS_THAN_ENGLISH",
    ]
    assert suspicious_label_reasons("محمد صلاح", "PLAYER", "ar", "Mohamed Salah") == []
    names = clean_entity_names(
        rows_of(
            ("wikidata:Q1", "PLAYER", "ar", "جود بيلينغهام نرجس ح", "LABEL"),
            ("wikidata:Q1", "PLAYER", "en", "Jude Bellingham", "LABEL"),
        )
    )
    assert [(fix.action, fix.cleaned) for fix in names.fixes] == [("REVIEW", "جود بيلينغهام نرجس ح")]


def test_a_person_alias_with_brackets_left_in_the_middle_is_refused():
    names = clean_entity_names(
        rows_of(
            ("wikidata:Q39230", "PLAYER", "ar", "ماركينيوس", "LABEL"),
            ("wikidata:Q39230", "PLAYER", "ar", "ماركينهوس", "ALIAS"),
            ("wikidata:Q39230", "PLAYER", "ar", "ماركينيوس (لاعب كرة قدم مواليد 1994) من اصل مغربي", "ALIAS"),
            ("wikidata:Q39230", "PLAYER", "en", "Marquinhos", "LABEL"),
        )
    )
    assert names.aliases["wikidata:Q39230"] == {"en": [], "ar": ["ماركينهوس"]}
