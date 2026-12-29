from worldsmith.models.world import World
from worldsmith.rendering.biome_palette import biome_color
from worldsmith.rendering.png_writer import write_png
from worldsmith.rendering.realm_palette import hex_to_rgb, tint

BORDER_TINT = 0.55
CAPITAL_COLOR = (255, 255, 255)
SEA_DIM = 0.35


def save_realm_png(world: World, year: int, path: str, cell: int = 6) -> None:
    """The world in `year`: land tinted by its owner, white dots for living capitals."""
    civ = world.civilizations
    owners = civ.owners_at(year)
    w = world.biomes.width
    capitals = {
        r.capital for r in civ.realms if r.power_at(year) > 0
    }
    colors = {r.id: hex_to_rgb(r.color) for r in civ.realms}

    def pixel(x: int, y: int):
        base = biome_color(world.biomes.get(x, y))
        if (x, y) in capitals:
            return CAPITAL_COLOR
        owner = owners[y * w + x]
        if owner >= 0:
            return tint(base, colors[owner], BORDER_TINT)
        if world.biomes.get(x, y).is_water:
            return tint(base, (0, 0, 0), SEA_DIM)
        return base

    write_png(path, w, world.biomes.height, pixel, cell)
