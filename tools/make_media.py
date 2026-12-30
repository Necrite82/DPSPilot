"""Draws the parts of the cockpit window: screw, knob, lamp, lever and the small signs. Needs Pillow."""
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

MEDIA = Path(__file__).resolve().parents[1] / "DPSPilot" / "Media"
CLEAR = (0, 0, 0, 0)


def canvas(size, scale=8):
    return Image.new("RGBA", (size * scale, size * scale), CLEAR), size * scale


def save(image, name, size):
    image.resize((size, size), Image.LANCZOS).save(MEDIA / (name + ".tga"))


def white(image):
    """White all the way to the edge: only the transparency draws the shape, so no dark fringe after tinting."""
    return Image.merge("RGBA", (*Image.new("RGB", image.size, (255, 255, 255)).split(), image.getchannel("A")))


def screw():
    image, n = canvas(32)
    pen = ImageDraw.Draw(image)
    pen.ellipse([n * .06, n * .06, n * .94, n * .94], fill=(8, 9, 11, 255))
    pen.ellipse([n * .14, n * .14, n * .86, n * .86], fill=(70, 76, 84, 255))
    pen.ellipse([n * .18, n * .16, n * .80, n * .78], fill=(98, 105, 114, 255))
    pen.ellipse([n * .24, n * .24, n * .80, n * .82], fill=(78, 84, 92, 255))
    # the slot, a little turned
    a = math.radians(32)
    dx, dy = math.cos(a) * n * .34, math.sin(a) * n * .34
    pen.line([n / 2 - dx, n / 2 - dy, n / 2 + dx, n / 2 + dy], fill=(14, 15, 18, 255), width=int(n * .1))
    save(image, "screw", 32)


def knob():
    image, n = canvas(128, 4)
    pen = ImageDraw.Draw(image)
    c = n / 2
    pen.ellipse([n * .02, n * .04, n * .98, n], fill=(0, 0, 0, 110))
    pen.ellipse([n * .04, n * .04, n * .96, n * .96], fill=(22, 24, 28, 255))
    # the grip: short ridges all around
    for i in range(36):
        a = math.radians(i * 10)
        pen.line([c + math.cos(a) * n * .40, c + math.sin(a) * n * .40, c + math.cos(a) * n * .455, c + math.sin(a) * n * .455],
                 fill=(64, 69, 77, 255), width=int(n * .018))
    pen.ellipse([n * .13, n * .13, n * .87, n * .87], fill=(40, 44, 50, 255))
    pen.ellipse([n * .16, n * .15, n * .84, n * .83], fill=(58, 63, 71, 255))
    pen.ellipse([n * .19, n * .20, n * .84, n * .86], fill=(46, 50, 57, 255))
    pen.rounded_rectangle([c - n * .028, n * .07, c + n * .028, n * .40], n * .02, fill=(238, 244, 247, 255))
    save(image, "knob", 128)


def lamp():
    image, n = canvas(64, 4)
    glow = Image.new("L", image.size, 0)
    ImageDraw.Draw(glow).ellipse([n * .22, n * .22, n * .78, n * .78], fill=150)
    glow = glow.filter(ImageFilter.GaussianBlur(n * .10))
    ImageDraw.Draw(glow).ellipse([n * .32, n * .32, n * .68, n * .68], fill=255)
    image.putalpha(glow)
    save(white(image), "lamp", 64)


def lever():
    """A flip switch from the front, thrown upwards. Turned over in the game for the other way."""
    image, n = canvas(64)
    pen = ImageDraw.Draw(image)
    c = n / 2
    pen.ellipse([c - n * .30, n * .52 - n * .30, c + n * .30, n * .52 + n * .30], fill=(9, 10, 12, 255))
    points = [(c + math.cos(math.radians(a)) * n * .25, n * .52 + math.sin(math.radians(a)) * n * .25) for a in range(0, 360, 60)]
    pen.polygon(points, fill=(84, 90, 99, 255))
    pen.ellipse([c - n * .15, n * .52 - n * .15, c + n * .15, n * .52 + n * .15], fill=(30, 33, 38, 255))
    pen.polygon([(c - n * .075, n * .52), (c + n * .075, n * .52), (c + n * .105, n * .12), (c - n * .105, n * .12)], fill=(176, 183, 192, 255))
    pen.polygon([(c - n * .075, n * .52), (c - n * .02, n * .52), (c - n * .03, n * .12), (c - n * .105, n * .12)], fill=(214, 220, 227, 255))
    pen.ellipse([c - n * .125, n * .03, c + n * .125, n * .26], fill=(226, 231, 237, 255))
    pen.ellipse([c - n * .095, n * .05, c + n * .05, n * .17], fill=(248, 250, 252, 255))
    save(image, "lever", 64)


def power():
    image, n = canvas(64)
    pen = ImageDraw.Draw(image)
    pen.arc([n * .2, n * .24, n * .8, n * .84], start=-55, end=235, fill=(255, 255, 255, 255), width=int(n * .09))
    pen.line([n / 2, n * .14, n / 2, n * .5], fill=(255, 255, 255, 255), width=int(n * .09))
    save(white(image), "power", 64)


def pointer():
    image, n = canvas(32)
    ImageDraw.Draw(image).polygon([(n * .2, n * .12), (n * .86, n * .5), (n * .2, n * .88)], fill=(255, 255, 255, 255))
    save(white(image), "pointer", 32)


def glass():
    """A faint streak of light across the screen."""
    n = 256
    image = Image.new("L", (n, n), 0)
    pen = ImageDraw.Draw(image)
    pen.polygon([(n * .08, 0), (n * .40, 0), (n * .10, n), (-n * .22, n)], fill=11)
    pen.polygon([(n * .50, 0), (n * .57, 0), (n * .27, n), (n * .20, n)], fill=6)
    image = image.filter(ImageFilter.GaussianBlur(14))
    out = Image.new("RGBA", (n, n), (255, 255, 255, 0))
    out.putalpha(image)
    out.save(MEDIA / "glass.tga")


if __name__ == "__main__":
    for draw in (screw, knob, lamp, lever, power, pointer, glass):
        draw()
