from worldsmith.models.heightmap import Heightmap


def sea_level_for_land_fraction(hm: Heightmap, land_fraction: float) -> float:
    """Pick the elevation where `land_fraction` of the map ends up above water."""
    if not 0.0 <= land_fraction <= 1.0:
        raise ValueError("land_fraction must be between 0 and 1")
    values = sorted(v for row in hm.data for v in row)
    index = int((1.0 - land_fraction) * (len(values) - 1))
    return values[index]
