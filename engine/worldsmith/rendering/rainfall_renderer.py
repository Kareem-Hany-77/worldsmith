from worldsmith.models.rainfall_map import RainfallMap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.rendering.ocean_tint import tint_ocean
from worldsmith.rendering.png_writer import write_png
from worldsmith.rendering.rainfall_palette import rainfall_color


def save_rainfall_png(
    rain: RainfallMap, path: str, cell: int = 6, terrain: TerrainMap = None
) -> None:
    """Rainfall map. If a terrain is given, oceans are darkened so coasts show."""

    def pixel(x, y):
        if terrain is not None and not terrain.is_land(x, y):
            return tint_ocean((60, 90, 140))
        return rainfall_color(rain.get(x, y))

    write_png(path, rain.width, rain.height, pixel, cell)
