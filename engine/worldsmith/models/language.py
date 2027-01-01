from dataclasses import dataclass, field
from typing import Optional


@dataclass
class Language:
    """The tongue of one realm.

    `parent` is the realm whose language this one grew out of (None for a root
    language). `shifts` lists the sound changes that made it different, such as
    "k > ch". `words` maps a meaning to its word.
    """

    realm: int
    name: str
    parent: Optional[int]
    shifts: list = field(default_factory=list)
    words: dict = field(default_factory=dict)
