"""Draws the addon list icon and the project logo: a play mark in a ring on a dark plate. Needs Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw

SIZE, SCALE = 64, 8
GOLD, DARK, NEXT = (239, 208, 138, 255), (21, 24, 29, 255), (85, 214, 176, 255)


def main():
    big = SIZE * SCALE
    image = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    unit = big / 64
    p = lambda *points: [(x * unit, y * unit) for x, y in points]
    draw.ellipse(p((1, 1), (63, 63)), fill=DARK, outline=GOLD, width=int(3 * unit))
    # the next spell, and beside it the small mark of a cooldown
    draw.polygon(p((19, 16), (19, 48), (44, 32)), fill=NEXT)
    draw.rounded_rectangle(p((45, 38), (54, 47)), radius=2 * unit, fill=GOLD)
    root = Path(__file__).resolve().parents[1]
    image.resize((SIZE, SIZE), Image.LANCZOS).save(root / "DPSPilot" / "Media" / "icon.tga")
    image.resize((400, 400), Image.LANCZOS).save(root / "docs" / "logo.png")


if __name__ == "__main__":
    main()
