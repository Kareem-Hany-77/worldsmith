from dataclasses import dataclass

from worldsmith.core.rng import WorldRNG

CONSONANTS = list("ptkbdgmnlrsvhzf") + ["th", "sh", "ch"]
VOWELS = list("aeiou")
SHAPES = ["CV", "CVC", "CV/CVC"]


@dataclass
class Phonology:
    """Which sounds a root language has and how its syllables are built."""

    consonants: list
    vowels: list
    shape: str


def make_phonology(rng: WorldRNG) -> Phonology:
    consonants = list(CONSONANTS)
    rng.shuffle(consonants)
    vowels = list(VOWELS)
    rng.shuffle(vowels)
    return Phonology(
        consonants=sorted(consonants[: rng.randint(8, 11)]),
        vowels=sorted(vowels[: rng.randint(3, 5)]),
        shape=rng.choice(SHAPES),
    )
