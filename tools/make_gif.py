#!/usr/bin/env python3
"""Assemble a directory of PNG frames into a looping, palette-optimised GIF.

    python3 tools/make_gif.py build/s25_frames/today docs/screenshots/today.gif

The frames are `frame_NNN.png`, played in name order. Every frame is scaled to
--width and mapped to one palette taken from a sample of them all, without
dithering: an app's flat colours compress far better undithered, and one
palette keeps colours from flickering between frames. Runs of identical frames
become one longer frame. If the GIF comes out over --max-bytes, it is made
again narrower (to 360 px), then with fewer colours (to 64), then with every
second and then every fourth frame, each held longer, and last narrower still
(to --min-width), until it fits or cannot shrink further.

tools/s25_frame.py, which puts the README's frames in a phone, calls
[make_gif] on them.

Needs Pillow (`pip install pillow`); nothing else in tools/ does.
"""

from __future__ import annotations

import argparse
import io
import sys
from pathlib import Path

# Slower than it first was (owner, 2026-11-16: "the gifs should be a bit
# slower"): 11 frames a second, then 7.
DEFAULT_FPS = 7


def frame_paths(directory: Path) -> list[Path]:
    """The frames in [directory], in play order."""
    return sorted(directory.glob("frame_*.png"))


def encode(frames, width: int, colors: int, fps: float) -> bytes:
    """[frames], scaled to [width] and mapped to one palette of [colors],
    as a GIF that loops forever at [fps]."""
    from PIL import Image, ImageChops

    scaled = []
    for frame in frames:
        rgb = frame.convert("RGB")
        if rgb.width != width:
            height = round(rgb.height * width / rgb.width)
            rgb = rgb.resize((width, height), Image.Resampling.LANCZOS)
        scaled.append(rgb)
    # One palette from a sample of the frames, stacked.
    sample = scaled[:: max(1, len(scaled) // 12)]
    sheet = Image.new("RGB", (width, sum(f.height for f in sample)))
    y = 0
    for f in sample:
        sheet.paste(f, (0, y))
        y += f.height
    # The median cut alone merges small patches of colour (a skill's chip turns
    # grey): one k-means pass moves the entries back onto them.
    palette = sheet.quantize(
        colors=colors - 1, method=Image.Quantize.MEDIANCUT, kmeans=1
    )
    # The first pixel is the flat background: it keeps its exact colour, in an
    # entry of its own, so a GIF stands on the same colour as the stills.
    corner = scaled[0].getpixel((0, 0))
    table = palette.getpalette()[: 3 * (colors - 1)]
    background = len(table) // 3
    palette.putpalette(table + list(corner))
    mapped = []
    for f in scaled:
        image = f.quantize(palette=palette, dither=Image.Dither.NONE)
        r, g, b = ImageChops.difference(f, Image.new("RGB", f.size, corner)).split()
        same = ImageChops.lighter(ImageChops.lighter(r, g), b).point(lambda v: 255 if v == 0 else 0)
        image.paste(background, mask=same)
        mapped.append(image)
    out = io.BytesIO()
    mapped[0].save(
        out,
        format="GIF",
        save_all=True,
        append_images=mapped[1:],
        duration=round(1000 / fps),
        loop=0,
        optimize=True,
        disposal=1,
    )
    return out.getvalue()


def make_gif(
    frames_dir: Path,
    out: Path,
    *,
    fps: float = DEFAULT_FPS,
    width: int = 360,
    min_width: int = 240,
    colors: int = 128,
    max_bytes: int = 1_500_000,
) -> tuple[int, int, int, int]:
    """Writes [out] from [frames_dir]; returns its size in bytes, the width
    and colours it was made with, and the step between the frames kept."""
    from PIL import Image

    paths = frame_paths(frames_dir)
    if not paths:
        raise SystemExit(f"no frame_*.png in {frames_dir}")
    frames = [Image.open(p) for p in paths]
    step = 1
    # Narrower only as far as a README shows it crisply, before anything else.
    crisp = max(360, min_width)
    while True:
        data = encode(frames[::step], width, colors, fps / step)
        if len(data) <= max_bytes:
            break
        if width > crisp:
            width = max(crisp, width - 20)
        elif colors > 64:
            colors = max(64, colors - 16)
        elif step < 4:
            step *= 2
        elif width > min_width:
            width = max(min_width, width - 20)
        else:
            break
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(data)
    return len(data), width, colors, step


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("frames", type=Path, help="directory of frame_NNN.png")
    parser.add_argument("out", type=Path, help="the GIF to write")
    parser.add_argument("--fps", type=float, default=DEFAULT_FPS)
    parser.add_argument("--width", type=int, default=360)
    parser.add_argument("--min-width", type=int, default=240)
    parser.add_argument("--colors", type=int, default=128)
    parser.add_argument("--max-bytes", type=int, default=1_500_000)
    args = parser.parse_args(argv)
    size, width, colors, step = make_gif(
        args.frames,
        args.out,
        fps=args.fps,
        width=args.width,
        min_width=args.min_width,
        colors=args.colors,
        max_bytes=args.max_bytes,
    )
    print(f"{args.out}: {size / 1e6:.2f} MB, {width} px wide, {colors} colours, every {step} frame")
    if size > args.max_bytes:
        print("over --max-bytes even at the smallest settings", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
