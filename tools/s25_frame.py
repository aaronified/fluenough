#!/usr/bin/env python3
"""Make the README's pictures: every screen in a Samsung Galaxy S25 Ultra.

    node tools/s25_shell.cjs <appscreen> <node_modules> build/s25
    python3 tools/s25_frame.py build/s25 build/readme_gifs docs/screenshots

The first argument holds the phone, front on, as tools/s25_shell.cjs renders
it from appscreen's 3D model; the second what
tools/readme_gifs/readme_gifs_test.dart captured. Into the third go:

- `home.png`, `decks.png` and `progress.png`, from `static/`;
- `hero.png`, those three phones side by side;
- `deck-path.gif`, `today.gif`, `progress.gif`, `review.gif` and
  `learning-session.gif`, from the directories of frames of the same names,
  joined by tools/make_gif.py.

Each screen gets Android's status bar (the time, a notification dot, wifi,
signal and battery) and gesture handle, over the room the capture leaves for
them, and each picture stands on the app's own dark background.

Needs Pillow (`pip install pillow`).
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import make_gif

REPO = Path(__file__).resolve().parent.parent

# The app's dark background (the launch screen's, fluenough-brand/android).
BACKGROUND = (0x0F, 0x15, 0x11)

# The phone's screen, and the room the capture leaves for the system's bars,
# in dips. tools/readme_gifs/readme_gifs_test.dart lays the app out to these.
SCREEN_DIPS = (360, 780)
STATUS_BAR_DIPS = 32
GESTURE_BAR_DIPS = 24

# The capture's clock is fixed at 19:00 (AppState.test), so the app says
# "Good evening"; the status bar says the same time.
TIME = "7:00"
FONT = REPO / "assets" / "fonts" / "Roboto-Medium.ttf"

# The bars' ink, on a light screen and on a dark one.
DARK_INK = (29, 27, 32)
LIGHT_INK = (236, 230, 226)

STILLS = ("home", "decks", "progress")
GIFS = ("deck-path", "today", "progress", "review", "learning-session")

# Pictures are wider than the README shows them (210 px, and the hero the
# page's width), so that they stay sharp on a dense screen.
STILL_WIDTH = 600
HERO_PHONE_WIDTH = 520
GIF_WIDTH = 420
# A GIF that does not fit is never shrunk below this: the words stay readable.
GIF_MIN_WIDTH = 320
GIF_MAX_BYTES = 1_500_000
PNG_MAX_BYTES = 400_000

# The room around a phone, as a share of the picture's width.
_MARGIN = 0.035
# The system bars are drawn this many times too large, then shrunk.
_SUPERSAMPLE = 4


class Shell:
    """The phone, cut to its own bounds, with what its screen covers."""

    def __init__(self, black, white):
        from PIL import ImageChops

        black = black.convert("RGBA")
        # A white screen less a black one is the screen alone: how much of
        # each pixel it covers, its rounded corners included.
        matte = ImageChops.subtract(white.convert("RGB"), black.convert("RGB")).convert("L")
        box = black.getchannel("A").getbbox()
        self.body = black.crop(box)
        self.matte = matte.crop(box)
        self.screen = self.matte.point(lambda v: 255 if v > 127 else 0).getbbox()
        if self.screen is None:
            raise ValueError("the shell renders show no screen")
        self._sized = {}

    @classmethod
    def load(cls, directory: Path) -> "Shell":
        from PIL import Image

        with Image.open(directory / "shell_black.png") as black:
            with Image.open(directory / "shell_white.png") as white:
                return cls(black, white)

    def sized(self, width: int):
        """The phone [width] pixels wide: its body, its screen's cover, and
        the box the screen is in."""
        from PIL import Image

        if width not in self._sized:
            scale = width / self.body.width
            size = (width, round(self.body.height * scale))
            # Premultiplied, so that the clear background adds no fringe.
            body = self.body.convert("RGBa").resize(size, Image.Resampling.LANCZOS).convert("RGBA")
            matte = self.matte.resize(size, Image.Resampling.LANCZOS)
            left, top, right, bottom = self.screen
            box = (
                int(left * scale),
                int(top * scale),
                min(size[0], round(right * scale + 0.5)),
                min(size[1], round(bottom * scale + 0.5)),
            )
            self._sized[width] = (body, matte, box)
        return self._sized[width]


def _band_colour(image, box):
    """The commonest colour of [box] in [image]."""
    band = image.crop(box)
    return max(band.getcolors(band.width * band.height))[1]


def _ink(colour):
    r, g, b = colour[:3]
    return LIGHT_INK if 0.299 * r + 0.587 * g + 0.114 * b < 128 else DARK_INK


def with_system_bars(screen):
    """[screen] (the app at the phone's size) with the status bar over its top
    and the gesture handle over its bottom, each in the ink that shows on what
    the app drew there."""
    from PIL import Image, ImageDraw, ImageFont

    screen = screen.convert("RGB")
    width, height = screen.size
    dip = width / SCREEN_DIPS[0]
    top_ink = _ink(_band_colour(screen, (0, 0, width, max(1, round(STATUS_BAR_DIPS * dip)))))
    low_ink = _ink(_band_colour(screen, (0, height - max(1, round(GESTURE_BAR_DIPS * dip)), width, height)))

    s = dip * _SUPERSAMPLE
    size = (width * _SUPERSAMPLE, height * _SUPERSAMPLE)
    cover = Image.new("L", size, 0)
    colour = Image.new("RGB", size, top_ink)
    d = ImageDraw.Draw(cover)
    # The status bar, centred 17 dips down: the time and a dot at the left.
    middle = 17 * s
    font = ImageFont.truetype(str(FONT), round(14 * s))
    d.text((24 * s, middle), TIME, fill=255, font=font, anchor="lm")
    x = 24 * s + d.textlength(TIME, font=font) + 6 * s
    d.ellipse((x, middle - 2.5 * s, x + 5 * s, middle + 2.5 * s), fill=255)
    # At the right: an upright battery, a signal wedge and a wifi fan.
    right = (SCREEN_DIPS[0] - 22) * s
    foot = 23 * s
    d.rectangle((right - 6.25 * s, 10 * s, right - 2.25 * s, 11.5 * s), fill=255)
    d.rounded_rectangle((right - 8.5 * s, 11 * s, right, foot), radius=1.2 * s, fill=255)
    signal = right - 12 * s
    d.polygon([(signal - 12 * s, foot), (signal, foot), (signal, foot - 12 * s)], fill=255)
    radius = 13.5 * s
    centre = signal - 12 * s - 3 * s - radius * 0.7071
    d.pieslice((centre - radius, foot - radius, centre + radius, foot + radius), 225, 315, fill=255)
    # The gesture handle, 11 dips above the bottom.
    colour.paste(low_ink, (0, size[1] // 2, size[0], size[1]))
    pill = (
        (SCREEN_DIPS[0] / 2 - 48) * s,
        size[1] - 13 * s,
        (SCREEN_DIPS[0] / 2 + 48) * s,
        size[1] - 9 * s,
    )
    d.rounded_rectangle(pill, radius=2 * s, fill=255)

    cover = cover.resize((width, height), Image.Resampling.LANCZOS)
    colour = colour.resize((width, height), Image.Resampling.NEAREST)
    screen.paste(colour, (0, 0), cover)
    return screen


def phone(shell: Shell, screenshot, width: int):
    """[screenshot] in the phone, [width] pixels wide, on the background."""
    from PIL import Image, ImageChops

    body, matte, box = shell.sized(width)
    left, top, right, bottom = box
    content = screenshot.convert("RGB").resize((right - left, bottom - top), Image.Resampling.LANCZOS)
    layer = Image.new("RGB", body.size)
    layer.paste(with_system_bars(content), (left, top))
    layer = ImageChops.multiply(layer, Image.merge("RGB", (matte, matte, matte)))
    framed = Image.new("RGB", body.size, BACKGROUND)
    framed.paste(body, (0, 0), body)
    return ImageChops.add(framed, layer)


def picture(shell: Shell, screenshot, width: int):
    """One phone with room around it, [width] pixels wide in all."""
    from PIL import Image

    margin = round(width * _MARGIN)
    framed = phone(shell, screenshot, width - 2 * margin)
    out = Image.new("RGB", (width, framed.height + 2 * margin), BACKGROUND)
    out.paste(framed, (margin, margin))
    return out


def hero(shell: Shell, screenshots, phone_width: int = HERO_PHONE_WIDTH):
    """The [screenshots] in phones side by side."""
    from PIL import Image

    phones = [phone(shell, s, phone_width) for s in screenshots]
    gap = round(phone_width * 0.08)
    pad = round(phone_width * 0.12)
    width = sum(p.width for p in phones) + gap * (len(phones) - 1) + 2 * pad
    out = Image.new("RGB", (width, max(p.height for p in phones) + 2 * pad), BACKGROUND)
    x = pad
    for p in phones:
        out.paste(p, (x, pad))
        x += p.width + gap
    return out


def write_png(image, path: Path, max_bytes: int) -> int:
    """Writes [image] to [path], with a palette of 256 colours if it is over
    [max_bytes] without; returns its size."""
    from PIL import Image

    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, format="PNG", optimize=True)
    if path.stat().st_size > max_bytes:
        image.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(
            path, format="PNG", optimize=True
        )
    return path.stat().st_size


def dress_frames(shell: Shell, source: Path, out: Path, width: int = GIF_WIDTH) -> int:
    """Every `frame_NNN.png` of [source] in the phone, written to [out];
    returns how many."""
    from PIL import Image

    frames = make_gif.frame_paths(source)
    if not frames:
        raise SystemExit(f"no frame_*.png in {source}")
    out.mkdir(parents=True, exist_ok=True)
    for old in make_gif.frame_paths(out):
        old.unlink()
    for frame in frames:
        with Image.open(frame) as screenshot:
            picture(shell, screenshot, width).save(out / frame.name, compress_level=1)
    return len(frames)


def main(argv: list[str] | None = None) -> int:
    from PIL import Image

    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("shell", type=Path, help="where s25_shell.cjs wrote")
    parser.add_argument("capture", type=Path, help="where the capture wrote")
    parser.add_argument("out", type=Path, help="where the pictures go")
    parser.add_argument("--work", type=Path, default=Path("build/s25_frames"))
    args = parser.parse_args(argv)
    shell = Shell.load(args.shell)
    over = []

    screens = []
    for name in STILLS:
        screen = Image.open(args.capture / "static" / f"{name}.png").convert("RGB")
        screens.append(screen)
        size = write_png(picture(shell, screen, STILL_WIDTH), args.out / f"{name}.png", PNG_MAX_BYTES)
        print(f"{name}.png: {size / 1e3:.0f} KB")
        if size > PNG_MAX_BYTES:
            over.append(f"{name}.png")
    size = write_png(hero(shell, screens), args.out / "hero.png", 3 * PNG_MAX_BYTES)
    print(f"hero.png: {size / 1e3:.0f} KB")
    if size > 3 * PNG_MAX_BYTES:
        over.append("hero.png")

    for name in GIFS:
        count = dress_frames(shell, args.capture / name, args.work / name)
        size, width, colors, step = make_gif.make_gif(
            args.work / name,
            args.out / f"{name}.gif",
            width=GIF_WIDTH,
            min_width=GIF_MIN_WIDTH,
            max_bytes=GIF_MAX_BYTES,
        )
        kept = len(range(0, count, step))
        print(
            f"{name}.gif: {size / 1e6:.2f} MB, {width} px wide, {colors} colours, "
            f"{kept} of {count} frames"
        )
        if size > GIF_MAX_BYTES:
            over.append(f"{name}.gif")

    if over:
        print(f"over the size limit at the smallest settings: {', '.join(over)}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
