# (celsius, (r, g, b)) stops from freezing cold to scorching hot
STOPS = [
    (-30.0, (95, 45, 160)),
    (-10.0, (50, 110, 220)),
    (5.0, (110, 200, 220)),
    (15.0, (170, 215, 90)),
    (25.0, (240, 175, 50)),
    (35.0, (200, 40, 40)),
]


def temperature_color(celsius: float):
    """Blend between the colour stops; clamps outside the range."""
    if celsius <= STOPS[0][0]:
        return STOPS[0][1]
    if celsius >= STOPS[-1][0]:
        return STOPS[-1][1]
    for (t0, c0), (t1, c1) in zip(STOPS, STOPS[1:]):
        if t0 <= celsius <= t1:
            f = (celsius - t0) / (t1 - t0)
            return tuple(int(a + (b - a) * f) for a, b in zip(c0, c1))
    return STOPS[-1][1]
