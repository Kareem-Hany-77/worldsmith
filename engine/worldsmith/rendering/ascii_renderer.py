from worldsmith.models.heightmap import Heightmap

ASCII_RAMP = " .:-=+*#%@"


def to_ascii(hm: Heightmap, sea_level=None) -> str:
    """ASCII preview. With a sea level, water is '~' and land uses the ramp."""
    rows = []
    last = len(ASCII_RAMP) - 1
    for y in range(hm.height):
        line = []
        for x in range(hm.width):
            v = hm.get(x, y)
            if sea_level is not None:
                if v <= sea_level:
                    line.append("~")
                    continue
                v = (v - sea_level) / (1.0 - sea_level)
            line.append(ASCII_RAMP[min(last, int(v * last))])
        rows.append("".join(line))
    return "\n".join(rows)
