import heapq

from worldsmith.models.habitability_map import HabitabilityMap
from worldsmith.models.terrain_map import TerrainMap
from worldsmith.models.terrain_type import Terrain

TERRAIN_EXTRA = {Terrain.HIGHLAND: 1.0, Terrain.MOUNTAIN: 4.0}
DIAGONAL = 1.414


def step_cost(terrain: TerrainMap, hab: HabitabilityMap, x: int, y: int) -> float:
    """What it costs to walk into cell (x, y): poor land and mountains are slow."""
    return 1.0 / (0.25 + hab.get(x, y)) + TERRAIN_EXTRA.get(terrain.classify(x, y), 0.0)


def compute_costs(terrain: TerrainMap, hab: HabitabilityMap, start: tuple) -> list:
    """Cheapest travel cost over land from `start` to every cell.

    Returns a flat list (index y * width + x). Water and anything the walk cannot
    reach hold None. The east and west edges wrap.
    """
    w, h = terrain.width, terrain.height
    costs = [None] * (w * h)
    sx, sy = start
    costs[sy * w + sx] = 0.0
    queue = [(0.0, sx, sy)]
    while queue:
        d, x, y = heapq.heappop(queue)
        if d > costs[y * w + x]:
            continue
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                ny = y + dy
                if (dx == 0 and dy == 0) or not 0 <= ny < h:
                    continue
                nx = (x + dx) % w
                if not terrain.is_land(nx, ny):
                    continue
                nd = d + step_cost(terrain, hab, nx, ny) * (DIAGONAL if dx and dy else 1.0)
                old = costs[ny * w + nx]
                if old is None or nd < old:
                    costs[ny * w + nx] = nd
                    heapq.heappush(queue, (nd, nx, ny))
    return costs
