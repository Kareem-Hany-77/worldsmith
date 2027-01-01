from worldsmith.core.rng import WorldRNG
from worldsmith.services.phonology import make_phonology
from worldsmith.services.sound_shifts import apply_shifts, pick_shifts
from worldsmith.services.word_maker import MEANINGS, make_lexicon
from worldsmith.services.world_generator import generate_world


def make(seed="tongue"):
    return generate_world(seed, 96, 48, land_fraction=0.4).civilizations


def test_every_realm_has_one_language_with_a_word_for_each_meaning():
    civ = make()
    assert [l.realm for l in civ.languages] == [r.id for r in civ.realms]
    for lang in civ.languages:
        assert list(lang.words) == MEANINGS
        assert all(lang.words.values())


def test_words_inside_a_language_are_all_different():
    for lang in make().languages:
        assert len(set(lang.words.values())) == len(MEANINGS)


def test_language_names_are_unique():
    names = [l.name for l in make().languages]
    assert len(names) == len(set(names))


def test_the_oldest_realm_speaks_a_root_language_and_parents_are_older():
    civ = make()
    first = min(civ.realms, key=lambda r: (r.founded, r.id))
    assert civ.languages[first.id].parent is None
    for lang in civ.languages:
        if lang.parent is not None:
            assert civ.realms[lang.parent].founded <= civ.realms[lang.realm].founded
            assert lang.shifts


def test_some_languages_are_daughters_and_some_start_new_families():
    langs = make("hello").languages
    assert any(l.parent is not None for l in langs)
    assert any(l.parent is None for l in langs)


def test_a_daughter_is_the_parent_with_the_listed_sound_changes():
    civ = make("hello")
    by_realm = {l.realm: l for l in civ.languages}
    for lang in civ.languages:
        if lang.parent is None:
            continue
        shifts = [tuple(s.split(" > ")) for s in lang.shifts]
        assert lang.words == apply_shifts(by_realm[lang.parent].words, shifts)


def test_same_seed_same_languages():
    assert make().languages == make().languages


def test_shifts_change_each_sound_once_and_keep_digraphs_whole():
    assert apply_shifts({"a": "sha", "b": "sas"}, [("s", "sh"), ("a", "o")]) == {"a": "sho", "b": "shosh"}
    assert apply_shifts({"a": "tat"}, [("t", "th"), ("h", "x")]) == {"a": "thath"}


def test_shifts_that_merge_words_keep_them_apart():
    out = apply_shifts({"a": "ka", "b": "ta"}, [("k", "t")])
    assert out["a"] != out["b"]


def test_picked_shifts_always_touch_a_word():
    rng = WorldRNG("s")
    words = make_lexicon(make_phonology(rng), rng)
    for old, _ in pick_shifts(rng, words):
        assert any(old in w for w in words.values())
