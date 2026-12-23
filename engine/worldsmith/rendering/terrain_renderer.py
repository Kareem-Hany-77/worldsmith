from worldsmith.models.heightmap import Heightmap
from worldsmith.rendering.png_writer import write_png
from worldsmith.rendering.terrain_palette import terrain_color


def save_terrain_png(hm: Heightmap, path: str, cell: int = 6, sea_level=None) -> None:
    write_png(
        path,
        hm.width,
        hm.height,
        lambda x, y: terrain_color(hm.get(x, y), sea_level),
        cell,
    )
