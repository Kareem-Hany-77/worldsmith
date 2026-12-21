import struct
import zlib

from worldsmith.heightmap import Heightmap

ASCII_RAMP = " .:-=+*#%@"


def to_ascii(hm: Heightmap) -> str:
    rows = []
    last = len(ASCII_RAMP) - 1
    for y in range(hm.height):
        rows.append(
            "".join(ASCII_RAMP[min(last, int(hm.get(x, y) * last))] for x in range(hm.width))
        )
    return "\n".join(rows)


def _color(v: float):
    """Quick elevation palette: deep sea -> shore -> lowland -> hills -> snow."""
    if v < 0.35:
        return (20, 40, int(90 + v * 300))
    if v < 0.40:
        return (210, 195, 140)
    if v < 0.60:
        return (70, int(130 + (v - 0.4) * 250), 60)
    if v < 0.80:
        g = int(120 - (v - 0.6) * 200)
        return (g + 20, g, g - 20)
    return (240, 240, 245)


def save_png(hm: Heightmap, path: str, cell: int = 6) -> None:
    """Write a colored PNG using only the standard library."""
    w, h = hm.width * cell, hm.height * cell
    raw = bytearray()
    for y in range(h):
        raw.append(0)  # PNG filter type: none
        for x in range(w):
            raw.extend(_color(hm.get(x // cell, y // cell)))

    def chunk(tag: bytes, body: bytes) -> bytes:
        payload = tag + body
        return struct.pack(">I", len(body)) + payload + struct.pack(">I", zlib.crc32(payload))

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)
