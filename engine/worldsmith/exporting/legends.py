from worldsmith.models.biome_type import Biome
from worldsmith.models.terrain_type import Terrain
from worldsmith.rendering.biome_palette import biome_color


def biome_id(biome: Biome) -> int:
    return list(Biome).index(biome)


def terrain_id(terrain: Terrain) -> int:
    return list(Terrain).index(terrain)


def biome_legend() -> list:
    """What each biome id means, so the app never has to guess."""
    return [
        {
            "id": biome_id(b),
            "key": b.value,
            "label": b.label,
            "water": b.is_water,
            "color": list(biome_color(b)),
        }
        for b in Biome
    ]


def terrain_legend() -> list:
    return [
        {"id": terrain_id(t), "key": t.value, "label": t.label, "water": t.is_water}
        for t in Terrain
    ]
