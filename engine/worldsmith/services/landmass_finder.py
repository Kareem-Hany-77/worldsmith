from collections import deque

from worldsmith.models.landmass import Landmass
from worldsmith.models.terrain_map import TerrainMap

CONTINENT_SHARE = 0.02  # a landmass this big (of all cells) is a continent


def find_landmasses(terrain: TerrainMap) -> list:
    """Find connected land regions (4-neighbour flood fill), biggest first."""
    width, height = terrain.width, terrain.height
    seen = [[False] * width for _ in range(height)]
    found = []
    min_continent = max(1, int(width * height * CONTINENT_SHARE))
    for sy in range(height):
        for sx in range(width):
            if seen[sy][sx] or not terrain.is_land(sx, sy):
                continue
            cells = []
            queue = deque([(sx, sy)])
            seen[sy][sx] = True
            while queue:
                x, y = queue.popleft()
                cells.append((x, y))
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if (
                        0 <= nx < width
                        and 0 <= ny < height
                        and not seen[ny][nx]
                        and terrain.is_land(nx, ny)
                    ):
                        seen[ny][nx] = True
                        queue.append((nx, ny))
            found.append(Landmass(cells, len(cells) >= min_continent))
    found.sort(key=lambda m: m.size, reverse=True)
    return found
