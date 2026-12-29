#!/bin/sh
# Makes a WebP picture and a .tgs drawing, converts both and reads the result. Needs python3 with
# Pillow and build/host (HOST=1 sh build.sh). With ffmpeg (libvpx-vp9) a .webm clip as well.
set -e
cd "$(dirname "$0")/.."; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
python3 - "$T" <<'P'
import gzip, json, struct, subprocess, shutil, sys
from PIL import Image
T = sys.argv[1]
def run(src, size, still): return subprocess.call(["build/host", src, T + "/o.stk", str(size), str(still)])
def read():
    d = open(T + "/o.stk", "rb").read(); assert d[:4] == b"STK1"
    w, h, n, ms = struct.unpack("<4H", d[4:12]); at = struct.unpack("<%dI" % (n + 1), d[12:16 + 4 * n])
    px = [(0, 0, 0, 0)] * (w * h); out = []
    for i in range(n):
        p, q = at[i], 0
        while p < at[i + 1]:
            skip, c = struct.unpack("<HH", d[p:p + 4]); p += 4; q += skip
            if c & 0x8000: px[q:q + (c & 0x7fff)] = [tuple(d[p:p + 4])] * (c & 0x7fff); p += 4; q += c & 0x7fff
            else:
                for _ in range(c): px[q] = tuple(d[p:p + 4]); p += 4; q += 1
        assert q <= w * h; out.append(list(px))
    return w, h, ms, out
im = Image.new("RGBA", (512, 256), (0, 0, 0, 0)); im.paste((255, 0, 0, 255), (0, 0, 256, 256)); im.save(T + "/a.webp", lossless=True)
assert run(T + "/a.webp", 128, 0) == 0
w, h, ms, f = read(); assert (w, h, len(f)) == (128, 64, 1) and f[0][w * 32 + 20] == (255, 0, 0, 255) and f[0][w * 32 + 100][3] == 0
k = lambda v: {"a": 0, "k": v}
move = {"a": 1, "k": [{"t": 0, "s": [128, 256], "e": [384, 256], "i": {"x": [1], "y": [1]}, "o": {"x": [0], "y": [0]}}, {"t": 30, "s": [384, 256]}]}
lot = {"v": "5.5.2", "fr": 60, "ip": 0, "op": 30, "w": 512, "h": 512, "tgs": 1, "layers": [{"ty": 4, "ip": 0, "op": 30, "st": 0, "ind": 1,
  "ks": {"o": k(100), "r": k(0), "p": move, "a": k([0, 0]), "s": k([100, 100])},
  "shapes": [{"ty": "gr", "it": [{"ty": "rc", "p": k([0, 0]), "s": k([200, 200]), "r": k(0)}, {"ty": "fl", "c": k([0, 0, 1, 1]), "o": k(100)},
    {"ty": "tr", "p": k([0, 0]), "a": k([0, 0]), "s": k([100, 100]), "r": k(0), "o": k(100)}]}]}]}
gzip.open(T + "/b.tgs", "wb").write(json.dumps(lot).encode())
assert run(T + "/b.tgs", 128, 0) == 0
w, h, ms, f = read(); assert (w, h) == (128, 128) and len(f) > 5 and f[0] != f[-1] and f[0][w * 64 + 32] == (0, 0, 255, 255), (w, h, len(f), f[0][w * 64 + 32])
assert run(T + "/b.tgs", 96, 1) == 0 and len(read()[3]) == 1
open(T + "/c.tgs", "wb").write(b"nonsense"); assert run(T + "/c.tgs", 96, 1) != 0
print("webp ok, tgs ok (%d pictures), broken file refused" % len(f))
if shutil.which("ffmpeg"):
    subprocess.check_call(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", "testsrc=s=512x512:r=30:d=1", "-pix_fmt", "yuva420p", "-c:v", "libvpx-vp9", "-b:v", "200k", T + "/d.webm"])
    assert run(T + "/d.webm", 128, 0) == 0; w, h, ms, f = read(); assert (w, h) == (128, 128) and len(f) > 5; print("webm ok (%d pictures)" % len(f))
P
