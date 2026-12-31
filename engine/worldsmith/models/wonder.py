from dataclasses import dataclass


@dataclass
class Wonder:
    """A great building raised by a realm, in its capital or one of its towns."""

    name: str
    realm: int
    x: int
    y: int
    year: int
