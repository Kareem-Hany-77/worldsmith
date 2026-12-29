def hex_to_rgb(color: str) -> tuple:
    """'#a63d2f' becomes (166, 61, 47)."""
    c = color.lstrip("#")
    return int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16)


def tint(base: tuple, overlay: tuple, amount: float) -> tuple:
    """Blend `base` towards `overlay`; amount 0 keeps base, 1 gives overlay."""
    return tuple(round(b + (o - b) * amount) for b, o in zip(base, overlay))
