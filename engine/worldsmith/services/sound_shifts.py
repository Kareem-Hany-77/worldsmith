import re

from worldsmith.core.rng import WorldRNG

SHIFTS = [
    ("k", "ch"), ("t", "th"), ("p", "f"), ("b", "v"), ("d", "th"), ("g", "h"),
    ("s", "sh"), ("a", "o"), ("e", "i"), ("o", "u"), ("l", "r"), ("m", "n"),
]


_SOUND = re.compile(r"th|sh|ch|.")  # digraphs are one sound each


def _sounds(word: str) -> list:
    return _SOUND.findall(word)


def pick_shifts(rng: WorldRNG, words: dict, count: int = 3) -> list:
    """Choose sound changes that actually change at least one word."""
    pool = [s for s in SHIFTS if any(s[0] in _sounds(w) for w in words.values())]
    rng.shuffle(pool)
    return pool[:count]


def apply_shifts(words: dict, shifts: list) -> dict:
    """Change every sound of every word at once (a changed sound is not changed
    again by a later shift). Words that end up the same get
    their last vowel doubled, so each meaning keeps its own word."""
    shifted, used = {}, set()
    for meaning, word in words.items():
        table = dict(shifts)
        word = "".join(table.get(sound, sound) for sound in _sounds(word))
        while word in used:
            word += word[-1]
        used.add(word)
        shifted[meaning] = word
    return shifted


def describe(shifts: list) -> list:
    return [f"{old} > {new}" for old, new in shifts]
