from worldsmith.models.world import World
from worldsmith.services.biome_generator import generate_biomes
from worldsmith.services.civilization_generator import generate_civilizations
from worldsmith.services.heightmap_generator import generate_heightmap
from worldsmith.services.rainfall_generator import generate_rainfall
from worldsmith.services.temperature_generator import generate_temperature
from worldsmith.services.terrain_builder import build_terrain


def generate_world(
    seed, width: int = 128, height: int = 64, land_fraction: float = 0.35
) -> World:
    """Run every generation step in order for one seed."""
    hm = generate_heightmap(seed, width, height)
    terrain = build_terrain(hm, land_fraction)
    temperature = generate_temperature(terrain, seed)
    rainfall = generate_rainfall(terrain, temperature)
    biomes = generate_biomes(terrain, temperature, rainfall)
    civilizations = generate_civilizations(terrain, biomes, seed)
    return World(str(seed), hm, terrain, temperature, rainfall, biomes, civilizations)
