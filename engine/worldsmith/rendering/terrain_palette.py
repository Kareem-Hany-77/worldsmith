def terrain_color(v: float, sea_level=None):
    """Elevation palette. Without a sea level a default of 0.35 is used."""
    sea = 0.35 if sea_level is None else sea_level
    if v <= sea:
        depth = (sea - v) / sea if sea > 0 else 0.0
        return (int(35 - 20 * depth), int(120 - 80 * depth), int(190 - 80 * depth))
    t = (v - sea) / (1.0 - sea)
    if t < 0.04:
        return (214, 198, 140)
    if t < 0.45:
        return (70, int(150 - t * 80), 60)
    if t < 0.75:
        g = int(125 - (t - 0.45) * 150)
        return (g + 25, g, g - 20)
    return (240, 240, 245)
