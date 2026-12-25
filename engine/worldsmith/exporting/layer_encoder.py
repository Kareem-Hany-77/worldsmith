from worldsmith.models.grid import Grid


def encode_numbers(grid: Grid, scale: int) -> dict:
    """Store a float grid as whole numbers: real value = data[i] / scale.

    Whole numbers keep the file small and avoid float formatting surprises.
    Cells run row by row, so the index of cell (x, y) is y * width + x.
    """
    data = [round(grid.get(x, y) * scale) for y in range(grid.height) for x in range(grid.width)]
    return {"scale": scale, "data": data}


def encode_ids(width: int, height: int, id_at) -> list:
    """Row-by-row list of small integer ids; id_at(x, y) gives the id of one cell."""
    return [id_at(x, y) for y in range(height) for x in range(width)]
