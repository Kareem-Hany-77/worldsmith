def wind_direction(lat: float) -> int:
    """Prevailing wind for a latitude (0 = equator, 1 = pole).

    +1 means the wind blows towards the east (x increases), -1 towards the west.
    Like Earth: trade winds near the equator and polar easterlies blow east to west,
    the mid-latitude westerlies blow west to east.
    """
    if lat < 1.0 / 3.0 or lat > 2.0 / 3.0:
        return -1
    return 1
