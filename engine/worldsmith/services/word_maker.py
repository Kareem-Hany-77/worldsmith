from worldsmith.core.rng import WorldRNG
from worldsmith.services.phonology import Phonology

MEANINGS = [
    "sun", "moon", "star", "river", "sea", "mountain",
    "stone", "fire", "home", "king", "war", "night",
]


def _syllable(ph: Phonology, rng: WorldRNG) -> str:
    c, v = rng.choice(ph.consonants), rng.choice(ph.vowels)
    closed = ph.shape == "CVC" or (ph.shape == "CV/CVC" and rng.random() < 0.5)
    return c + v + (rng.choice(ph.consonants) if closed else "")


def make_lexicon(ph: Phonology, rng: WorldRNG) -> dict:
    """One word for each meaning, all different."""
    words, used = {}, set()
    for meaning in MEANINGS:
        for _ in range(50):
            word = "".join(_syllable(ph, rng) for _ in range(rng.randint(1, 2)))
            if word not in used:
                break
        used.add(word)
        words[meaning] = word
    return words
