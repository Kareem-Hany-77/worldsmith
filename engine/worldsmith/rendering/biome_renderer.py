from worldsmith.models.biome_map import BiomeMap
from worldsmith.rendering.biome_palette import biome_color
from worldsmith.rendering.png_writer import write_png


def save_biome_png(biomes: BiomeMap, path: str, cell: int = 6) -> None:
    write_png(
        path,
        biomes.width,
        biomes.height,
        lambda x, y: biome_color(biomes.get(x, y)),
        cell,
    )
