# (mm per year, (r, g, b)) from desert to rainforest
STOPS = [
    (0.0, (225, 200, 140)),
    (250.0, (215, 185, 110)),
    (600.0, (170, 200, 100)),
    (1200.0, (70, 160, 80)),
    (2000.0, (30, 120, 120)),
    (3000.0, (25, 60, 150)),
]


def rainfall_color(mm: float):
    """Blend between the colour stops; clamps outside the range."""
    if mm <= STOPS[0][0]:
        return STOPS[0][1]
    if mm >= STOPS[-1][0]:
        return STOPS[-1][1]
    for (m0, c0), (m1, c1) in zip(STOPS, STOPS[1:]):
        if m0 <= mm <= m1:
            f = (mm - m0) / (m1 - m0)
            return tuple(int(a + (b - a) * f) for a, b in zip(c0, c1))
    return STOPS[-1][1]
