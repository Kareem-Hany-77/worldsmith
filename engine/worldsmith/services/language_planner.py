from worldsmith.core.rng import WorldRNG
from worldsmith.models.civilization import Civilization
from worldsmith.models.language import Language
from worldsmith.services.phonology import make_phonology
from worldsmith.services.sound_shifts import apply_shifts, describe, pick_shifts
from worldsmith.services.word_maker import make_lexicon

DAUGHTER_CHANCE = 0.65
SUFFIXES = ["ic", "ish", "ese", "an"]


def _language_name(realm_name: str, rng: WorldRNG, taken: set) -> str:
    stem = realm_name.rstrip("aeiou") or realm_name
    order = list(SUFFIXES)
    rng.shuffle(order)
    for suffix in order:
        name = stem + suffix
        if name not in taken:
            taken.add(name)
            return name
    n = 2
    while f"{realm_name} {n}" in taken:
        n += 1
    taken.add(f"{realm_name} {n}")
    return f"{realm_name} {n}"


def _distance(civ: Civilization, a, b) -> float:
    dx = abs(a.capital[0] - b.capital[0])
    dx = min(dx, civ.width - dx)  # the world wraps east to west
    return (dx * dx + (a.capital[1] - b.capital[1]) ** 2) ** 0.5


def plan_languages(civ: Civilization, rng: WorldRNG) -> list:
    """Each realm speaks a language. A realm founded near an older one usually
    speaks a daughter of its language: the same words with sound changes. The
    rest start new families. Each realm's choices use its own random stream."""
    languages, by_realm, taken = [], {}, set()
    for realm in sorted(civ.realms, key=lambda r: (r.founded, r.id)):
        r = rng.child(f"realm-{realm.id}")
        older = [o for o in civ.realms if o.id in by_realm]
        parent = None
        if older and r.random() < DAUGHTER_CHANCE:
            parent = min(older, key=lambda o: (_distance(civ, realm, o), o.id))
        name = _language_name(realm.name, r, taken)
        if parent is None:
            words = make_lexicon(make_phonology(r), r)
            lang = Language(realm.id, name, None, [], words)
        else:
            base = by_realm[parent.id].words
            shifts = pick_shifts(r, base)
            lang = Language(realm.id, name, parent.id, describe(shifts), apply_shifts(base, shifts))
        by_realm[realm.id] = lang
        languages.append(lang)
    languages.sort(key=lambda l: l.realm)
    return languages
