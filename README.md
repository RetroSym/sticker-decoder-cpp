# sticker-decoder-cpp

Turns a Telegram sticker into plain pictures: still **WebP**, animated **.tgs** (Lottie) and video **.webm** (VP9 with transparency). One function, the same on a PC and on a Symbian^3 phone. It was written for [RetroTele](https://github.com/RetroSym/RetroTele), which plays the result with OpenGL ES.

```cpp
#include "core.h"
int e = convert("sticker.tgs", "sticker.stk", 176, 0);   // longer side in px; 1 = first picture only
```

0 means the file is there; a negative number says why not.

## The STK1 file

- `STK1`, then little-endian uint16: width, height, number of pictures, milliseconds per picture
- uint32 for each picture: where it begins, and one more for the end
- a picture is a list of (uint16 skip, uint16 count): `skip` pixels stay as they were, then `count` new ones follow as R G B A, the colours multiplied by A. With bit 15 of `count` set, one pixel follows for all of them

Only what changes is stored, so playing needs little memory and no decoder.

## Build

```sh
HOST=1 sh build.sh      # PC: build/host in out size still
sh tests/run.sh         # needs python3 with Pillow; ffmpeg for the .webm test
sh build.sh             # Symbian^3: build/tgstick.exe, a small converter process
```

The first build fetches rlottie and libvpx and takes a few minutes. The Symbian build needs [symbian3-toolchain-linux](https://github.com/RetroSym/symbian3-toolchain-linux) (GCC 16.2). `symbian/` holds an example program that converts every `.job` file of a folder in a process of its own, so a broken sticker cannot end your app. Change its UID before you ship it.

## Status

- Ran on a real Nokia 808 inside RetroTele 0.38.0 with all three kinds of stickers. At 176 px an animated one took 1.5 to 3.4 s and a video one 1.0 s; still pictures at 96 px took 0.1 to 1.7 s
- The PC tests pass
- The Symbian build was not repeated from this repo's layout; RetroTele builds the same source
- Not tested on other phones

## Support

sticker-decoder-cpp is free. If it is useful to you, you can support its development.

[![Support on Patreon](https://img.shields.io/badge/Support%20on-Patreon-F96854?style=for-the-badge&logo=patreon&logoColor=white)](https://www.patreon.com/c/manojanasuri)

## Credit

If you build on this, a link back to this repository is appreciated.

## License

MIT for the code of this repo. The parts it uses keep their own licences: [rlottie](https://github.com/Samsung/rlottie) (MIT, with parts under FTL, MPL and others) and [libvpx](https://chromium.googlesource.com/webm/libvpx) (BSD) in `licenses/`, [libwebp](https://chromium.googlesource.com/webm/libwebp) (BSD) in `webp/COPYING`.
