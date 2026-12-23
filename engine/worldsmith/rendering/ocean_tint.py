OCEAN_TINT = (15, 35, 90)
OCEAN_BLEND = 0.55


def tint_ocean(rgb):
    """Darken a colour towards deep blue so oceans stand out from land."""
    return tuple(
        int(c * (1 - OCEAN_BLEND) + t * OCEAN_BLEND) for c, t in zip(rgb, OCEAN_TINT)
    )
