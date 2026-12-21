import struct
import zlib

from worldsmith.heightmap import Heightmap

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


def _color(v: float, sea_level=None):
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


def save_png(hm: Heightmap, path: str, cell: int = 6, sea_level=None) -> None:
    """Write a colored PNG using only the standard library."""
    w, h = hm.width * cell, hm.height * cell
    raw = bytearray()
    for y in range(h):
        raw.append(0)  # PNG filter type: none
        for x in range(w):
            raw.extend(_color(hm.get(x // cell, y // cell), sea_level))

    def chunk(tag: bytes, body: bytes) -> bytes:
        payload = tag + body
        return struct.pack(">I", len(body)) + payload + struct.pack(">I", zlib.crc32(payload))

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)
