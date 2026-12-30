"""Draws the addon list icon, the project logo and the ring for round buttons. Needs Pillow."""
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
    # the ring for round action buttons: white, tinted in the game
    ring = Image.new("RGBA", (big, big), (255, 255, 255, 0))
    ImageDraw.Draw(ring).ellipse(p((1.5, 1.5), (62.5, 62.5)), outline=(255, 255, 255, 255), width=int(5 * unit))
    ring = ring.resize((SIZE, SIZE), Image.LANCZOS)
    # white all the way to the edge: only the transparency draws the ring, so no dark fringe
    ring = Image.merge("RGBA", (*Image.new("RGB", ring.size, (255, 255, 255)).split(), ring.getchannel("A")))
    ring.save(root / "DPSPilot" / "Media" / "ring.tga")


if __name__ == "__main__":
    main()
