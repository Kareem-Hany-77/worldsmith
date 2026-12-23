from worldsmith.models.temperature_map import TemperatureMap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.rendering.png_writer import write_png
from worldsmith.rendering.temperature_palette import temperature_color

OCEAN_TINT = (15, 35, 90)
OCEAN_BLEND = 0.55


def save_temperature_png(
    temps: TemperatureMap, path: str, cell: int = 6, terrain: TerrainMap = None
) -> None:
    """Temperature map. If a terrain is given, oceans are darkened so coasts show."""

    def pixel(x, y):
        r, g, b = temperature_color(temps.get(x, y))
        if terrain is not None and not terrain.is_land(x, y):
            return tuple(
                int(c * (1 - OCEAN_BLEND) + t * OCEAN_BLEND)
                for c, t in zip((r, g, b), OCEAN_TINT)
            )
        return (r, g, b)

    write_png(path, temps.width, temps.height, pixel, cell)
