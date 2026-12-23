from worldsmith.models.temperature_map import TemperatureMap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.rendering.ocean_tint import tint_ocean
from worldsmith.rendering.png_writer import write_png
from worldsmith.rendering.temperature_palette import temperature_color


def save_temperature_png(
    temps: TemperatureMap, path: str, cell: int = 6, terrain: TerrainMap = None
) -> None:
    """Temperature map. If a terrain is given, oceans are darkened so coasts show."""

    def pixel(x, y):
        rgb = temperature_color(temps.get(x, y))
        if terrain is not None and not terrain.is_land(x, y):
            return tint_ocean(rgb)
        return rgb

    write_png(path, temps.width, temps.height, pixel, cell)
