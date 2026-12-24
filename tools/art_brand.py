#!/usr/bin/env python3
"""Builds the launcher icon and boot splash as real PNGs with the game font."""
import os
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(__file__)
ROOT = os.path.abspath(os.path.join(HERE, ".."))
UI = os.path.join(ROOT, "assets", "ui")
FONT = os.path.join(ROOT, "assets", "fonts", "Poppins-Bold.ttf")
EMBLEM = os.path.join(UI, "logo_emblem.png")


def vertical_gradient(size, top, bottom):
    img = Image.new("RGB", size, top)
    d = ImageDraw.Draw(img)
    for y in range(size[1]):
        t = y / max(1, size[1] - 1)
        c = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        d.line([(0, y), (size[0], y)], fill=c)
    return img


def emblem_layer(px):
    e = Image.open(EMBLEM).convert("RGBA")
    # the preview raster has a light grey plate; key it out by luminosity near the corners
    return e.resize((px, px), Image.LANCZOS)


def keyed_emblem(px):
    e = Image.open(EMBLEM).convert("RGBA")
    px_data = e.load()
    w, h = e.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px_data[x, y]
            # the rasteriser composites on light grey (209,217,219)
            if abs(r - 209) < 26 and abs(g - 217) < 26 and abs(b - 219) < 26:
                px_data[x, y] = (r, g, b, 0)
    return e.resize((px, px), Image.LANCZOS)


def main():
    icon = vertical_gradient((512, 512), (26, 92, 104), (7, 19, 24))
    glow = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([-60, -140, 300, 240], fill=(255, 255, 255, 16))
    icon = Image.alpha_composite(icon.convert("RGBA"), glow)
    emb = keyed_emblem(300)
    icon.alpha_composite(emb, (106, 58))
    d = ImageDraw.Draw(icon)
    f = ImageFont.truetype(FONT, 40)
    text = "RESTORE BAY"
    w = d.textlength(text, font=f)
    d.text(((512 - w) / 2, 392), text, font=f, fill=(206, 238, 248))
    mask = Image.new("L", (512, 512), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, 511, 511], radius=112, fill=255)
    out = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    out.paste(icon, (0, 0), mask)
    out.save(os.path.join(UI, "app_icon.png"))

    splash = vertical_gradient((512, 512), (10, 22, 28), (18, 48, 58))
    splash = splash.convert("RGBA")
    splash.alpha_composite(keyed_emblem(300), (106, 74))
    d = ImageDraw.Draw(splash)
    f2 = ImageFont.truetype(FONT, 38)
    t2 = "RESTORE BAY"
    w2 = d.textlength(t2, font=f2)
    d.text(((512 - w2) / 2, 400), t2, font=f2, fill=(206, 238, 248))
    f3 = ImageFont.truetype(FONT, 18)
    t3 = "DETAIL MASTER"
    w3 = d.textlength(t3, font=f3)
    d.text(((512 - w3) / 2, 448), t3, font=f3, fill=(159, 198, 212))
    splash.convert("RGB").save(os.path.join(UI, "splash.png"))
    print("brand art written")


if __name__ == "__main__":
    main()
