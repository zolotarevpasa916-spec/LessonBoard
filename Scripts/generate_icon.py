"""Generate the original LessonBoard calendar icon without external dependencies."""
from pathlib import Path
import struct
import zlib

SIZE = 1024
OUT = Path("App/Assets.xcassets/AppIcon.appiconset/AppIcon.png")


def rounded(x, y, left, top, right, bottom, radius):
    if not (left <= x < right and top <= y < bottom):
        return False
    cx = min(max(x, left + radius), right - radius - 1)
    cy = min(max(y, top + radius), bottom - radius - 1)
    return (x - cx) ** 2 + (y - cy) ** 2 <= radius ** 2


def chunk(kind, payload):
    return struct.pack(">I", len(payload)) + kind + payload + struct.pack(
        ">I", zlib.crc32(kind + payload) & 0xFFFFFFFF
    )


def pixel(x, y):
    # Four calendar cells on an indigo background.
    t = y / (SIZE - 1)
    base = (int(97 - 37 * t), int(115 - 36 * t), int(246 - 35 * t))
    if rounded(x, y, 190, 218, 834, 836, 114):
        base = (237, 241, 255)
        if rounded(x, y, 244, 345, 780, 782, 64):
            base = (215, 223, 253)
        for left in (282, 530):
            for top in (395, 580):
                if rounded(x, y, left, top, left + 210, top + 150, 44):
                    return (88, 106, 227) if (left, top) == (282, 395) else (255, 255, 255)
    for left in (335, 611):
        if rounded(x, y, left, 172, left + 78, 291, 35):
            return (243, 246, 255)
    return base


raw = bytearray()
for y in range(SIZE):
    raw.append(0)
    for x in range(SIZE):
        raw.extend(pixel(x, y))

png = b"\x89PNG\r\n\x1a\n" + chunk(
    b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0)
) + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b"")
OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_bytes(png)
print(f"Generated {OUT} ({len(png)} bytes)")
