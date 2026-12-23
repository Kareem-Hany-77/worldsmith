import struct
import zlib


def write_png(path: str, width: int, height: int, pixel_at, cell: int = 1) -> None:
    """Write an RGB PNG with only the standard library.

    pixel_at(x, y) returns an (r, g, b) tuple for grid cell (x, y);
    each cell is drawn as a cell x cell block of pixels.
    """
    w, h = width * cell, height * cell
    raw = bytearray()
    for py in range(h):
        raw.append(0)  # PNG filter type: none
        for px in range(w):
            raw.extend(pixel_at(px // cell, py // cell))

    def chunk(tag: bytes, body: bytes) -> bytes:
        payload = tag + body
        return struct.pack(">I", len(body)) + payload + struct.pack(">I", zlib.crc32(payload))

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)
