#!/usr/bin/env python3
"""Carsai OS - boot screen generator.

Generates every pre-boot / boot-time screen so the whole boot flow is
Carsai-branded (no Debian visuals):

  * branding/boot/isolinux/splash.png  - BIOS (syslinux) menu background 640x480
  * branding/boot/grub/splash.png      - GRUB (UEFI) menu background 800x600
  * branding/boot/plymouth/logo.png    - boot splash logo (rasterised from SVG)
  * branding/boot/plymouth/track.png   - 1x1 progress-bar track pixel
  * branding/boot/plymouth/fill.png    - 1x1 progress-bar fill pixel
  * branding/wallpapers/carsai-lock.png - login / lock screen background

The version string is parsed from CHANGELOG.md (highest released tag).

Regenerate after touching palettes or layouts:

    python3 branding/src/generate-boot-screens.py

Outputs are committed; scripts/build-iso.sh copies them into the live-build
config tree (bootloaders overrides + plymouth theme + wallpapers).
"""

from __future__ import annotations

import os
import re
import sys

import cairosvg
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
BOOT = os.path.join(ROOT, "branding", "boot")
WALLS = os.path.join(ROOT, "branding", "wallpapers")
LOGO_SVG = os.path.join(ROOT, "branding", "logo", "carsai-os-icon.svg")
CHANGELOG = os.path.join(ROOT, "CHANGELOG.md")

BG_TOP = (10, 10, 18)       # #0A0A12
BG_BOTTOM = (16, 16, 30)    # #10101E
CYAN = (0, 229, 255)        # #00E5FF
PINK = (255, 46, 196)       # #FF2EC4
GREY = (138, 147, 178)      # #8A93B2
DEJAVU_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
DEJAVU = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"


def current_version() -> str:
    """Highest released version from CHANGELOG.md (fallback: dev)."""
    try:
        text = open(CHANGELOG, encoding="utf-8").read()
        versions = re.findall(
            r"^## \[?(v?\d+\.\d+\.\d+[-a-z0-9.]*)\]?", text, re.M
        )
        if versions:
            return versions[0]
    except OSError:
        pass
    return "dev"


def gradient_bg(width: int, height: int) -> Image.Image:
    """Dark vertical gradient with faint scanlines + neon diagonals."""
    img = Image.new("RGB", (width, height))
    px = img.load()
    for y in range(height):
        t = y / max(1, height - 1)
        r = int(BG_TOP[0] + (BG_BOTTOM[0] - BG_TOP[0]) * t)
        g = int(BG_TOP[1] + (BG_BOTTOM[1] - BG_TOP[1]) * t)
        b = int(BG_TOP[2] + (BG_BOTTOM[2] - BG_TOP[2]) * t)
        for x in range(width):
            px[x, y] = (r, g, b)

    # faint scanlines
    scan = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    sd = ImageDraw.Draw(scan)
    for y in range(0, height, 4):
        sd.line([(0, y), (width, y)], fill=(255, 255, 255, 5), width=1)
    img = Image.alpha_composite(img.convert("RGBA"), scan)

    # neon diagonal beams (right side)
    beams = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    bd = ImageDraw.Draw(beams)
    for i, (col, alpha) in enumerate(((CYAN, 26), (PINK, 22), (CYAN, 14))):
        off = int(height * (0.55 + 0.13 * i))
        for j in range(3):
            bd.line(
                [(width - off - j * 60, height), (width - off + height // 3 - j * 60, 0)],
                fill=col + (alpha,),
                width=2,
            )
    beams = beams.filter(ImageFilter.GaussianBlur(2))
    img = Image.alpha_composite(img, beams)
    return img


def draw_mark(img: Image.Image, cx: int, cy: int, size: int, accent=CYAN) -> None:
    """Neon rounded-square monogram mark (matches carsai-os-icon.svg)."""
    d = ImageDraw.Draw(img, "RGBA")
    half = size // 2
    radius = int(size * 0.24)
    # outer glow
    for grow, alpha in ((size + 14, 30), (size + 8, 46), (size, 160)):
        pad = (grow - size) // 2
        d.rounded_rectangle(
            [cx - half - pad, cy - half - pad, cx + half + pad, cy + half + pad],
            radius=radius + pad,
            outline=accent + (alpha,),
            width=2,
        )
    # inner "C" arc
    r = int(size * 0.30)
    d.arc([cx - r, cy - r, cx + r, cy + r], start=55, end=305, fill=accent + (255,), width=max(3, size // 22))
    # accent node (pink) on the top-right of the frame
    d.ellipse(
        [cx + half - 4, cy - half - 4, cx + half + 4, cy + half + 4],
        fill=PINK + (255,),
    )


def make_splash(width: int, height: int, out_path: str, version: str) -> None:
    """Boot menu background (BIOS syslinux + GRUB)."""
    img = gradient_bg(width, height)
    d = ImageDraw.Draw(img, "RGBA")

    scale = height / 480.0
    mark_cx, mark_cy = int(56 * scale), int(56 * scale)
    mark_size = int(52 * scale)
    draw_mark(img, mark_cx, mark_cy, mark_size)

    fs_title = max(18, int(30 * scale))
    fs_sub = max(10, int(14 * scale))
    fs_hint = max(9, int(12 * scale))

    f_title = ImageFont.truetype(DEJAVU_BOLD, fs_title)
    f_sub = ImageFont.truetype(DEJAVU, fs_sub)
    f_hint = ImageFont.truetype(DEJAVU, fs_hint)

    tx = mark_cx + mark_size // 2 + int(18 * scale)
    ty = mark_cy - int(20 * scale)
    d.text((tx, ty), "CARSAI OS", font=f_title, fill=CYAN + (255,))
    d.text((tx + 1, ty + fs_title + int(2 * scale)), f"Linux leve com identidade neon  •  {version}", font=f_sub, fill=GREY + (255,))

    # thin HUD underline below the wordmark
    uy = ty + fs_title + fs_sub + int(10 * scale)
    d.line([(tx, uy), (tx + int(210 * scale), uy)], fill=CYAN + (70,), width=2)
    d.line([(tx, uy), (tx + int(70 * scale), uy)], fill=PINK + (180,), width=2)

    # bottom hint (PT, single short line, clear of the boot menu rows)
    d.text((int(24 * scale), height - int(30 * scale)),
           "ENTER inicia a sessão live  •  nada é gravado no disco", font=f_hint, fill=GREY + (210,))

    # corner HUD brackets
    m = int(14 * scale)
    ln = int(28 * scale)
    for (x0, y0, dx, dy) in ((m, m, 1, 1), (width - m, m, -1, 1), (m, height - m, 1, -1), (width - m, height - m, -1, -1)):
        d.line([(x0, y0), (x0 + dx * ln, y0)], fill=CYAN + (120,), width=2)
        d.line([(x0, y0), (x0, y0 + dy * ln)], fill=CYAN + (120,), width=2)

    # project URL, top-right (below the HUD bracket)
    url = "github.com/carsaimz/carsai-os"
    uw = d.textlength(url, font=f_hint)
    d.text((width - int(20 * scale) - uw, m + ln + int(10 * scale)), url, font=f_hint, fill=GREY + (150,))

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.convert("RGB").save(out_path, "PNG")
    print(f"boot-screens: wrote {os.path.relpath(out_path, ROOT)}")


def rasterise_logo(out_path: str, size: int = 512) -> None:
    """Render the project logo SVG to a PNG for Plymouth."""
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    cairosvg.svg2png(url=LOGO_SVG, write_to=out_path, output_width=size, output_height=size)
    print(f"boot-screens: wrote {os.path.relpath(out_path, ROOT)}")


def pixel_png(path: str, rgba: tuple) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    Image.new("RGBA", (1, 1), rgba).save(path, "PNG")
    print(f"boot-screens: wrote {os.path.relpath(path, ROOT)}")


def make_lock_wallpaper(out_path: str, width: int = 1920, height: int = 1080) -> None:
    """Login/lock background: dark, blurred neon, ready for glass UI."""
    img = gradient_bg(width, height).convert("RGBA")

    # large soft colour blooms (cyan + pink), heavily blurred
    blooms = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    bd = ImageDraw.Draw(blooms)
    bd.ellipse([width * 0.55, height * 0.05, width * 1.15, height * 0.75], fill=CYAN + (38,))
    bd.ellipse([-width * 0.15, height * 0.45, width * 0.45, height * 1.15], fill=PINK + (30,))
    blooms = blooms.filter(ImageFilter.GaussianBlur(160))
    img = Image.alpha_composite(img, blooms)

    # subtle grid
    grid = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grid)
    step = 72
    for x in range(0, width, step):
        gd.line([(x, 0), (x, height)], fill=(255, 255, 255, 6))
    for y in range(0, height, step):
        gd.line([(0, y), (width, y)], fill=(255, 255, 255, 6))
    img = Image.alpha_composite(img, grid)

    # darken the centre band so the login dialog pops
    band = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    bd2 = ImageDraw.Draw(band)
    bd2.rectangle([0, height * 0.28, width, height * 0.78], fill=(5, 6, 12, 70))
    band = band.filter(ImageFilter.GaussianBlur(90))
    img = Image.alpha_composite(img, band)

    d = ImageDraw.Draw(img, "RGBA")
    f_sub = ImageFont.truetype(DEJAVU, 22)
    d.text((40, height - 54), "CARSAI OS  •  github.com/carsaimz/carsai-os", font=f_sub, fill=GREY + (170,))

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.convert("RGB").save(out_path, "PNG")
    print(f"boot-screens: wrote {os.path.relpath(out_path, ROOT)}")


def main() -> None:
    # CLI override (used by the release CI so the splash always shows the
    # tag being released): python3 generate-boot-screens.py --version 0.1.3-alpha
    if "--version" in sys.argv:
        version = sys.argv[sys.argv.index("--version") + 1]
    else:
        version = current_version()
    print(f"boot-screens: version = {version}")

    make_splash(640, 480, os.path.join(BOOT, "isolinux", "splash.png"), version)
    make_splash(800, 600, os.path.join(BOOT, "grub", "splash.png"), version)
    rasterise_logo(os.path.join(BOOT, "plymouth", "logo.png"), 512)
    # progress-bar pixels for the plymouth script theme (tiled at runtime)
    pixel_png(os.path.join(BOOT, "plymouth", "track.png"), (255, 255, 255, 36))
    pixel_png(os.path.join(BOOT, "plymouth", "fill.png"), CYAN + (255,))
    make_lock_wallpaper(os.path.join(WALLS, "carsai-lock.png"))


if __name__ == "__main__":
    main()
