#!/usr/bin/env python3
"""Procedural textures and particle sprites for RESTORE BAY.

The grunge base photos come from our generated art library; everything else is
synthesised here so the game ships only original assets.
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(__file__)
ROOT = os.path.join(HERE, "..")
TEX = os.path.join(ROOT, "assets", "tex")
AI = os.path.join(ROOT, "assets", "ai")
RNG = np.random.default_rng(7)


def value_noise(h, w, cells, octaves=4, persistence=0.5):
    """Tileable value noise in [0,1]."""
    total = np.zeros((h, w), dtype=np.float32)
    amp, norm, c = 1.0, 0.0, cells
    for _ in range(octaves):
        g = RNG.random((c, c)).astype(np.float32)
        small = Image.fromarray((g * 255).astype(np.uint8), "L").resize((w, h), Image.BICUBIC)
        total += np.asarray(small, dtype=np.float32) / 255.0 * amp
        norm += amp
        amp *= persistence
        c = max(2, c * 2)
        if c > min(h, w):
            break
    total /= norm
    total -= total.min()
    total /= max(1e-6, total.max())
    return total


def save(arr, path):
    Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)).save(path)
    print("  ", os.path.relpath(path, ROOT))


def rgba_from_gray(gray, color, alpha):
    h, w = gray.shape
    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = color[0]
    out[..., 1] = color[1]
    out[..., 2] = color[2]
    out[..., 3] = np.clip(alpha * 255, 0, 255).astype(np.uint8)
    return out


def mud_texture():
    src = Image.open(os.path.join(AI, "tex_mud.png")).convert("RGB").resize((1024, 1024), Image.LANCZOS)
    a = np.asarray(src, dtype=np.float32) / 255.0
    lum = a[..., 0] * 0.3 + a[..., 1] * 0.59 + a[..., 2] * 0.11
    # brown mud is much darker than the pale background
    alpha = np.clip((0.62 - lum) * 3.4, 0, 1) ** 0.8
    alpha = np.asarray(Image.fromarray((alpha * 255).astype(np.uint8), "L")
                       .filter(ImageFilter.GaussianBlur(1.2)), dtype=np.float32) / 255.0
    out = np.zeros((1024, 1024, 4), dtype=np.uint8)
    out[..., :3] = (np.asarray(src, dtype=np.float32)).astype(np.uint8)
    out[..., 3] = np.clip(alpha * 255, 0, 255).astype(np.uint8)
    save(out.reshape(-1, 4).reshape(1024, 1024, 4), os.path.join(TEX, "grime.png"))


def rust_texture():
    src = Image.open(os.path.join(AI, "tex_rust.png")).convert("RGB").resize((1024, 1024), Image.LANCZOS)
    a = np.asarray(src, dtype=np.float32) / 255.0
    lum = a[..., 0] * 0.3 + a[..., 1] * 0.59 + a[..., 2] * 0.11
    alpha = np.clip((0.9 - lum) * 3.0, 0.25, 1.0)
    out = np.zeros((1024, 1024, 4), dtype=np.uint8)
    out[..., :3] = np.asarray(src, dtype=np.uint8)
    out[..., 3] = np.clip(alpha * 255, 0, 255).astype(np.uint8)
    save(out, os.path.join(TEX, "rust.png"))


def dirtmap(name, h, w, base, splatter, elliptical=False):
    """Grayscale-ish RGBA coverage map: 0 = no dirt, 255 = thick dirt."""
    n1 = value_noise(h, w, 6)
    n2 = value_noise(h, w, 18)
    yy = np.linspace(0, 1, h).reshape(h, 1)
    grad = np.clip((yy - (1.0 - base)) / max(1e-3, base), 0, 1) ** 1.4
    cov = grad * (0.55 + 0.65 * n1) + splatter * (n2 ** 2.2) * (0.25 + 0.75 * n2)
    if elliptical:
        yy2 = np.linspace(0, 1, h).reshape(h, 1)
        xx2 = np.linspace(0, 1, w).reshape(1, w)
        seat = 1.0 - np.sqrt(((xx2 - 0.5) / 0.62) ** 2 + ((yy2 - 0.62) / 0.55) ** 2)
        cov *= np.clip(seat * 2.2, 0.0, 1.0) ** 0.6
    cov = np.clip(cov, 0, 1)
    cov = np.where(cov < 0.14, cov * 0.5, cov)
    cov = np.asarray(Image.fromarray((cov * 255).astype(np.uint8), "L")
                     .filter(ImageFilter.GaussianBlur(2.0)), dtype=np.float32) / 255.0
    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = out[..., 1] = out[..., 2] = 255
    out[..., 3] = np.clip(cov * 255, 0, 255).astype(np.uint8)
    save(out, os.path.join(TEX, name))


def rustmap(name, h, w):
    n = value_noise(h, w, 5, octaves=5)
    yy = np.linspace(0, 1, h).reshape(h, 1)
    low = np.clip((yy - 0.25) / 0.75, 0, 1)
    cov = np.clip((n - 0.55) * 4.2, 0, 1) * (0.35 + 0.65 * low)
    cov = np.asarray(Image.fromarray((cov * 255).astype(np.uint8), "L")
                     .filter(ImageFilter.GaussianBlur(3.0)), dtype=np.float32) / 255.0
    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[..., 0] = out[..., 1] = out[..., 2] = 255
    out[..., 3] = np.clip(cov * 255, 0, 255).astype(np.uint8)
    save(out, os.path.join(TEX, name))


def foam_texture(size=512):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for _ in range(900):
        r = RNG.integers(4, 22)
        x, y = RNG.integers(0, size), RNG.integers(0, size)
        for dx in (-size, 0, size):
            for dy in (-size, 0, size):
                cx, cy = x + dx, y + dy
                if cx + r < 0 or cy + r < 0 or cx - r > size or cy - r > size:
                    continue
                s = RNG.uniform(0.72, 1.0)
                col = (int(255 * s), int(255 * s), int(255 * s), 235)
                d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=col)
    img = img.filter(ImageFilter.GaussianBlur(1.1))
    img.save(os.path.join(TEX, "foam.png"))
    print("   tex/foam.png")


def foam_pattern(size=512):
    """Bright bubbles on a black field, used by the foam shader."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 255))
    d = ImageDraw.Draw(img)
    cell = 74
    for gy in range(0, size, cell):
        for gx in range(0, size, cell):
            cx = gx + cell * 0.5 + RNG.uniform(-10, 10)
            cy = gy + cell * 0.5 + RNG.uniform(-10, 10)
            r = RNG.uniform(9, 17)
            d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 255, 255, 255))
            d.ellipse([cx - r * 0.55, cy - r * 0.55, cx + r * 0.2, cy + r * 0.2],
                      fill=(150, 190, 215, 255))
    img = img.filter(ImageFilter.GaussianBlur(1.6))
    img.save(os.path.join(TEX, "foam_pattern.png"))
    print("   tex/foam_pattern.png")


def bubbles(size=512):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for _ in range(420):
        r = RNG.integers(8, 40)
        x, y = RNG.integers(0, size), RNG.integers(0, size)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255, 40))
        d.ellipse([x - r, y - r, x + r, y + r], outline=(255, 255, 255, 220), width=3)
        d.ellipse([x - r * 0.55, y - r * 0.6, x - r * 0.1, y - r * 0.15], fill=(255, 255, 255, 200))
    img.save(os.path.join(TEX, "bubbles.png"))
    print("   tex/bubbles.png")


def radial(name, size, color, softness=1.0, ring=False):
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)
    cx = cy = (size - 1) / 2
    r = np.sqrt((x - cx) ** 2 + (y - cy) ** 2) / (size / 2)
    a = np.clip(1 - r ** (2 * softness), 0, 1)
    if ring:
        a = np.clip(1 - np.abs(r - 0.45) * 3.2, 0, 1)
    img = np.zeros((size, size, 4), dtype=np.uint8)
    img[..., 0], img[..., 1], img[..., 2] = color
    img[..., 3] = (a * 255).astype(np.uint8)
    save(img, os.path.join(TEX, name))


def spark(size=64):
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)
    cx = cy = (size - 1) / 2
    dx, dy = (x - cx) / (size / 2), (y - cy) / (size / 2)
    core = np.clip(1 - np.sqrt(dx ** 2 + dy ** 2) * 2.6, 0, 1) ** 1.4
    star = (np.clip(1 - np.abs(dx) * 9, 0, 1) * np.clip(1 - np.abs(dy), 0, 1) +
            np.clip(1 - np.abs(dy) * 9, 0, 1) * np.clip(1 - np.abs(dx), 0, 1))
    a = np.clip(core + star, 0, 1) ** 1.2
    img = np.zeros((size, size, 4), dtype=np.uint8)
    img[..., 0], img[..., 1], img[..., 2] = (255, 255, 255)
    img[..., 3] = (a * 255).astype(np.uint8)
    save(img, os.path.join(TEX, "spark.png"))


def droplet(size=64):
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)
    dx, dy = (x - 31.5) / 30.0, (y - 31.5) / 30.0
    d = np.sqrt(dx ** 2 + dy ** 2)
    a = np.clip(1 - d, 0, 1) ** 0.9
    img = np.zeros((size, size, 4), dtype=np.uint8)
    img[..., 0], img[..., 1], img[..., 2] = (215, 240, 255)
    img[..., 3] = (a * 255).astype(np.uint8)
    save(img, os.path.join(TEX, "droplet.png"))


def streak(w=256, h=64):
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    a = np.clip(1 - np.abs(yy / h - 0.5) * 2.2, 0, 1) ** 1.6
    a *= np.sin(np.clip(xx / w, 0, 1) * np.pi) ** 0.6
    img = np.zeros((h, w, 4), dtype=np.uint8)
    img[..., 0], img[..., 1], img[..., 2] = 255, 255, 255
    img[..., 3] = (a * 255).astype(np.uint8)
    save(img, os.path.join(TEX, "streak.png"))


def vignette(w=360, h=640):
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    dx = (xx - w / 2) / (w / 2)
    dy = (yy - h / 2) / (h / 2)
    r = np.sqrt(dx ** 2 + dy ** 2)
    a = np.clip((r - 0.55) / 0.75, 0, 1) ** 1.5 * 0.85
    img = np.zeros((h, w, 4), dtype=np.uint8)
    img[..., 3] = (a * 255).astype(np.uint8)
    save(img, os.path.join(TEX, "vignette.png"))


def shadow(w=512, h=256):
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    dx = (xx - w / 2) / (w / 2)
    dy = (yy - h / 2) / (h / 2)
    r = np.sqrt(dx ** 2 + dy ** 2)
    a = np.clip(1 - r, 0, 1) ** 1.7
    img = np.zeros((h, w, 4), dtype=np.uint8)
    img[..., 3] = (a * 210).astype(np.uint8)
    save(img, os.path.join(TEX, "shadow.png"))


def main():
    os.makedirs(TEX, exist_ok=True)
    print("textures")
    mud_texture()
    rust_texture()
    dirtmap("dirt_ext.png", 512, 512, base=0.95, splatter=1.0)
    dirtmap("dirt_int.png", 512, 512, base=0.92, splatter=0.95, elliptical=True)
    rustmap("rust_ext.png", 512, 512)
    foam_texture()
    foam_pattern()
    bubbles()
    radial("soft.png", 64, (255, 255, 255), softness=1.4)
    radial("glow_white.png", 128, (255, 255, 255), softness=1.1)
    radial("glow_warm.png", 128, (255, 214, 140), softness=1.1)
    radial("ring.png", 128, (255, 255, 255), ring=True)
    spark()
    droplet()
    streak()
    vignette()
    shadow()


if __name__ == "__main__":
    main()
