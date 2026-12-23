from worldsmith.models.grid import Grid


def box_blur(grid: Grid, passes: int = 1) -> None:
    """Average every cell with its 8 neighbours, in place.

    Wraps east-west (like the world does) and clamps at the poles.
    """
    w, h = grid.width, grid.height
    for _ in range(passes):
        source = grid.data
        result = []
        for y in range(h):
            row = []
            for x in range(w):
                total = 0.0
                count = 0
                for dy in (-1, 0, 1):
                    ny = y + dy
                    if ny < 0 or ny >= h:
                        continue
                    for dx in (-1, 0, 1):
                        total += source[ny][(x + dx) % w]
                        count += 1
                row.append(total / count)
            result.append(row)
        grid.data = result
