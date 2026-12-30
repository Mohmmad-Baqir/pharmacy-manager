"""Join the sale pictures into one moving picture (animated PNG).

Run from app/ after `flutter test tool/showcase_pictures.dart`:
    python tool/make_film.py
"""

import pathlib
import struct
import zlib

FRAMES = pathlib.Path("build/film")
OUT = pathlib.Path("../docs/images/showcase/sale.png")
SECONDS = [2, 1, 1.5, 2, 3.5]


def chunks(data):
    at = 8
    while at < len(data):
        size, kind = struct.unpack(">I4s", data[at : at + 8])
        yield kind, data[at + 8 : at + 8 + size]
        at += size + 12


def chunk(kind, body):
    return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))


pictures = [list(chunks((FRAMES / f"film-{i}.png").read_bytes())) for i in range(len(SECONDS))]
header = pictures[0][0][1]
if any(p[0] != (b"IHDR", header) for p in pictures):
    raise SystemExit("The frames differ in size or colour type.")
width, height = struct.unpack(">II", header[:8])

out = [b"\x89PNG\r\n\x1a\n", chunk(b"IHDR", header), chunk(b"acTL", struct.pack(">II", len(pictures), 0))]
order = 0
for i, (picture, seconds) in enumerate(zip(pictures, SECONDS)):
    timing = struct.pack(">IIIIIHHBB", order, width, height, 0, 0, int(seconds * 1000), 1000, 0, 0)
    out.append(chunk(b"fcTL", timing))
    order += 1
    pixels = b"".join(body for kind, body in picture if kind == b"IDAT")
    if i == 0:
        out.append(chunk(b"IDAT", pixels))
    else:
        out.append(chunk(b"fdAT", struct.pack(">I", order) + pixels))
        order += 1
out.append(chunk(b"IEND", b""))
OUT.write_bytes(b"".join(out))
print(f"{OUT}: {len(pictures)} frames, {OUT.stat().st_size // 1024} KB")
