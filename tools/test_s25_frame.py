"""Tests for s25_frame.py: each screen in the phone, on the app's dark
background, and the GIFs made of them."""

import math
import os
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

try:
    from PIL import Image, ImageDraw
except ImportError:  # pragma: no cover
    Image = None

import make_gif
import s25_frame

SCREEN = (360, 780)


def _render(screen_colour):
    """A stand-in for one of s25_shell.cjs's renders: a silver phone with a
    19.5:9 screen, on a transparent canvas."""
    canvas = Image.new("RGBA", (400, 840), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    draw.rounded_rectangle((10, 10, 389, 829), radius=40, fill=(180, 180, 180, 255))
    draw.rectangle((20, 30, 379, 809), fill=screen_colour + (255,))
    return canvas


def _shell():
    return s25_frame.Shell(_render((0, 0, 0)), _render((255, 255, 255)))


def _screen(colour):
    return Image.new("RGB", SCREEN, colour)


def _darkest(image, box):
    return min(sum(p) for p in image.crop(box).getdata()) / 3


def _lightest(image, box):
    return max(sum(p) for p in image.crop(box).getdata()) / 3


@unittest.skipIf(Image is None, "Pillow is not installed")
class FrameTest(unittest.TestCase):
    def test_the_screen_is_found_from_the_two_renders(self):
        shell = _shell()
        self.assertEqual(shell.body.size, (380, 820))
        self.assertEqual(shell.screen, (10, 20, 370, 800))

    def test_a_picture_stands_the_phone_on_the_app_s_dark_background(self):
        picture = s25_frame.picture(_shell(), _screen((200, 40, 40)), 400)
        self.assertEqual(picture.width, 400)
        for corner in ((0, 0), (picture.width - 1, picture.height - 1)):
            self.assertEqual(picture.getpixel(corner), s25_frame.BACKGROUND)
        # The screenshot is in the middle, its colour unchanged.
        middle = picture.getpixel((picture.width // 2, picture.height // 2))
        self.assertEqual(middle, (200, 40, 40))

    def test_the_bars_are_drawn_in_an_ink_that_shows(self):
        for colour, darkest, lightest in (
            ((250, 250, 250), True, False),
            ((10, 10, 10), False, True),
        ):
            screen = s25_frame.with_system_bars(_screen(colour))
            # The status bar's band, and the gesture handle's middle.
            for box in ((0, 0, 360, 32), (150, 767, 210, 771)):
                if darkest:
                    self.assertLess(_darkest(screen, box), 80)
                if lightest:
                    self.assertGreater(_lightest(screen, box), 180)
            # The app between the bars is left as it was.
            self.assertEqual(screen.crop((0, 32, 360, 756)).getcolors(), [(360 * 724, colour)])

    def test_the_hero_is_the_phones_side_by_side(self):
        shell = _shell()
        screens = [_screen(c) for c in ((200, 40, 40), (40, 200, 40), (40, 40, 200))]
        hero = s25_frame.hero(shell, screens, phone_width=190)
        gap, pad = round(190 * 0.08), round(190 * 0.12)
        self.assertEqual(hero.width, 3 * 190 + 2 * gap + 2 * pad)
        y = hero.height // 2
        for i, screen in enumerate(screens):
            x = pad + i * (190 + gap) + 95
            self.assertEqual(hero.getpixel((x, y)), screen.getpixel((0, 0)))
        self.assertEqual(hero.getpixel((0, 0)), s25_frame.BACKGROUND)

    def test_a_gif_over_its_limit_keeps_fewer_frames_not_a_smaller_picture(self):
        with tempfile.TemporaryDirectory() as tmp:
            frames = Path(tmp) / "frames"
            frames.mkdir()
            for i in range(12):
                noise = Image.frombytes("RGB", (360, 40), os.urandom(360 * 40 * 3))
                noise.save(frames / f"frame_{i:03d}.png")
            out = Path(tmp) / "out.gif"
            full = make_gif.make_gif(frames, out, colors=64, min_width=320)[0]
            limit = math.floor(full * 0.6)
            size, width, _, step = make_gif.make_gif(
                frames, out, colors=64, min_width=320, max_bytes=limit
            )
            self.assertLessEqual(size, limit)
            self.assertEqual((width, step), (360, 2))
            with Image.open(out) as gif:
                self.assertEqual(gif.n_frames, 6)
                # Each kept frame is held twice as long: it plays no faster.
                self.assertGreater(gif.info["duration"], 200)

    def test_the_command_writes_every_picture(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "shell").mkdir()
            _render((0, 0, 0)).save(root / "shell" / "shell_black.png")
            _render((255, 255, 255)).save(root / "shell" / "shell_white.png")
            capture = root / "capture"
            (capture / "static").mkdir(parents=True)
            for name in s25_frame.STILLS:
                _screen((240, 240, 240)).save(capture / "static" / f"{name}.png")
            for name in s25_frame.GIFS:
                (capture / name).mkdir()
                for i in range(2):
                    _screen((100 * i, 120, 120)).save(capture / name / f"frame_{i:03d}.png")
            out = root / "out"
            args = [str(root / "shell"), str(capture), str(out), "--work", str(root / "work")]
            self.assertEqual(s25_frame.main(args), 0)
            written = sorted(p.name for p in out.iterdir())
            expected = [f"{n}.png" for n in (*s25_frame.STILLS, "hero")]
            expected += [f"{n}.gif" for n in s25_frame.GIFS]
            self.assertEqual(written, sorted(expected))
            with Image.open(out / "today.gif") as gif:
                self.assertEqual(gif.width, s25_frame.GIF_WIDTH)
                self.assertEqual(gif.n_frames, 2)
                self.assertEqual(gif.convert("RGB").getpixel((0, 0)), s25_frame.BACKGROUND)


if __name__ == "__main__":
    unittest.main()
