"""Compose brand logo and store promo art from the Gemini plates. Requires Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps

ROOT = Path('.')
PLATES = ROOT / 'docs/plates'
BRAND = ROOT / 'assets/brand'
PROMO = ROOT / 'docs/promo'
BRAND.mkdir(parents=True, exist_ok=True)
PROMO.mkdir(parents=True, exist_ok=True)
FONT_BOLD = str(ROOT / 'assets/fonts/Poppins-Bold.ttf')
FONT_SEMI = str(ROOT / 'assets/fonts/Poppins-SemiBold.ttf')
FONT_MED = str(ROOT / 'assets/fonts/Poppins-Medium.ttf')
GOLD = (255, 196, 77)
TEAL = (56, 205, 184)
WHITE = (244, 251, 255)
NAVY = (7, 19, 26)


def font(path, size):
    return ImageFont.truetype(path, size)


def rounded(img, radius):
    img = img.convert('RGBA')
    mask = Image.new('L', img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, img.width, img.height), radius=radius, fill=255)
    out = Image.new('RGBA', img.size, (0, 0, 0, 0))
    out.paste(img, (0, 0), mask)
    return out


def stitch(left, right, total_w, total_h, split):
    img = Image.new('RGB', (total_w, total_h), (0, 0, 0))
    a = Image.open(left).convert('RGB')
    b = Image.open(right).convert('RGB')
    img.paste(a.crop((0, 0, split, total_h)), (0, 0))
    img.paste(b.crop((0, 0, total_w - split, total_h)), (split, 0))
    return img


def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(len(a)))


# Recover the 1248x832 Gemini cover from two DPR-2 screenshot tiles.
cover = stitch(PLATES / 'brand_cover_left.jpg', PLATES / 'brand_cover_right.jpg', 1248, 832, 784)
cover.save(PLATES / 'brand_cover_stitched.jpg', quality=94)

# Recover the 1024x1024 Gemini emblem from its two tiles.
emblem = stitch(PLATES / 'brand_emblem_left.jpg', PLATES / 'brand_emblem_right.jpg', 1024, 1024, 856)
emblem.save(BRAND / 'emblem_square.png')
emblem_small = rounded(ImageOps.fit(emblem, (512, 512), Image.Resampling.LANCZOS), 92)
emblem_small.save(BRAND / 'emblem.png')
emblem_small.save(BRAND / 'app_icon.png')
emblem_small.save(BRAND / 'brand_logo.png')


def gradient_scrim(img, box, color=(4, 12, 18), a0=235, a1=0, vertical=True):
    overlay = Image.new('RGBA', img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    x0, y0, x1, y1 = box
    if vertical:
        for y in range(y0, y1):
            t = (y - y0) / max(1, (y1 - y0 - 1))
            d.line((x0, y, x1, y), fill=(*color, int(a0 + (a1 - a0) * t)))
    else:
        for x in range(x0, x1):
            t = (x - x0) / max(1, (x1 - x0 - 1))
            d.line((x, y0, x, y1), fill=(*color, int(a0 + (a1 - a0) * t)))
    return Image.alpha_composite(img.convert('RGBA'), overlay)


def draw_title(img, x, y, scale=1.0, align_left=True):
    d = ImageDraw.Draw(img)
    f1 = font(FONT_BOLD, int(158 * scale))
    f2 = font(FONT_BOLD, int(190 * scale))
    f3 = font(FONT_SEMI, int(34 * scale))
    # RESTORE
    for text, f, col, yy in [("RESTORE", f1, WHITE, y), ("BAY", f2, GOLD, y + int(148 * scale))]:
        d.text((x + 3, yy + 5), text, font=f, fill=(0, 0, 0))
        d.text((x, yy), text, font=f, fill=col, stroke_width=max(1, int(3 * scale)), stroke_fill=(*NAVY, 255))
    ty = y + int(372 * scale)
    d.rounded_rectangle((x, ty, x + int(90 * scale), ty + int(7 * scale)), radius=4, fill=GOLD)
    d.text((x, ty + int(24 * scale)), "DETAIL MASTER", font=f3, fill=TEAL)
    small = font(FONT_MED, int(24 * scale))
    d.text((x, ty + int(74 * scale)), "Restore a wreck.  Reveal a beauty.", font=small, fill=(215, 235, 240))
    return img


def save_jpg(img, name, quality=94):
    img.convert('RGB').save(PROMO / name, quality=quality, subsampling=0)


# --- 1920x1080 master cover ------------------------------------------------
def cover_wide(w, h, name):
    art = ImageOps.fit(cover, (w, h), Image.Resampling.LANCZOS).convert('RGBA')
    # Darken the left side so the title sits on calm negative space.
    scrim = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(scrim)
    for x in range(int(w * 0.62)):
        t = x / (w * 0.62)
        d.line((x, 0, x, h), fill=(4, 12, 18, int(210 * (1 - t) ** 1.4)))
    art = Image.alpha_composite(art, scrim).convert('RGB')
    d = ImageDraw.Draw(art)
    # Gold + teal light accents
    d.rectangle((0, h - 8, w, h), fill=GOLD)
    d.rectangle((0, h - 12, int(w * 0.36), h - 8), fill=TEAL)
    scale = w / 1920.0
    draw_title(art, int(96 * scale), int(184 * scale), scale)
    badge = rounded(ImageOps.fit(emblem, (int(156 * scale), int(156 * scale)), Image.Resampling.LANCZOS), int(30 * scale))
    art.paste(badge, (int(92 * scale), int(18 * scale)), badge)
    chip = ImageDraw.Draw(art)
    fchip = font(FONT_SEMI, int(23 * scale))
    label = "8 VEHICLES  ·  8-STAGE RESTORATION"
    tw = chip.textlength(label, font=fchip)
    cx = int(w - tw - 72 * scale)
    cy = int(h - 66 * scale)
    chip.rounded_rectangle((cx - 22 * scale, cy - 11 * scale, cx + tw + 22 * scale, cy + 38 * scale),
                           radius=int(18 * scale), fill=(7, 19, 26), outline=GOLD, width=max(1, int(2 * scale)))
    chip.text((cx, cy), label, font=fchip, fill=WHITE)
    save_jpg(art, name)


cover_wide(1920, 1080, 'cover_1920x1080.jpg')
cover_wide(1280, 720, 'cover_1280x720.jpg')

# --- 800x800 square cover ---------------------------------------------------
sq = ImageOps.fit(cover, (800, 800), Image.Resampling.LANCZOS, centering=(0.64, 0.5)).convert('RGBA')
grad = Image.new('RGBA', (800, 800), (0, 0, 0, 0))
gd = ImageDraw.Draw(grad)
for y in range(430, 800):
    t = (y - 430) / 370.0
    gd.line((0, y, 800, y), fill=(4, 12, 18, int(235 * t)))
for x in range(0, 420):
    t = x / 420.0
    gd.line((x, 0, x, 800), fill=(4, 12, 18, int(120 * (1 - t))))
sq = Image.alpha_composite(sq, grad).convert('RGB')
# Keep the square cover RGB for text drawing below.
sqd = ImageDraw.Draw(sq)
sqd.text((44, 496), "RESTORE", font=font(FONT_BOLD, 78), fill=WHITE, stroke_width=3, stroke_fill=NAVY)
sqd.text((44, 572), "BAY", font=font(FONT_BOLD, 102), fill=GOLD, stroke_width=3, stroke_fill=NAVY)
sqd.text((48, 696), "DETAIL MASTER", font=font(FONT_SEMI, 24), fill=TEAL)
sqd.rectangle((44, 684, 104, 688), fill=TEAL)
save_jpg(sq, 'cover_800x800.jpg')

# --- portrait covers (800x1200 and Playgama's 1080x1920) --------------------
bay = Image.open(PLATES / 'bay.jpg').convert('RGB')
car_path = ROOT / 'assets/studio/hatch.png'


def make_portrait(w, h, name):
    s = w / 1080.0
    port = ImageOps.fit(bay, (w, h), Image.Resampling.LANCZOS).convert('RGBA')
    port = gradient_scrim(port, (0, 0, w, int(h * 0.42)), a0=235, a1=0, vertical=True)
    port = gradient_scrim(port, (0, int(h * 0.68), w, h), a0=0, a1=245, vertical=True)
    if car_path.exists():
        cw, ch = int(w * 0.94), int(w * 0.94 / 1.5)
        cx, cy = (w - cw) // 2, int(h * 0.36)
        car = ImageOps.fit(Image.open(car_path).convert('RGBA'), (cw, ch), Image.Resampling.LANCZOS)
        glow = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        ImageDraw.Draw(glow).ellipse((int(w * 0.08), cy + int(ch * 0.2), int(w * 0.92), cy + int(ch * 1.05)),
                                     fill=(56, 205, 184, 80))
        glow = glow.filter(ImageFilter.GaussianBlur(int(46 * s)))
        port = Image.alpha_composite(port, glow)
        # Soft contact shadow.
        sh = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        ImageDraw.Draw(sh).ellipse((int(w * 0.12), cy + int(ch * 0.72), int(w * 0.88), cy + int(ch * 1.04)),
                                   fill=(0, 0, 0, 170))
        port = Image.alpha_composite(port, sh.filter(ImageFilter.GaussianBlur(int(24 * s))))
        port.alpha_composite(car, (cx, cy))
        # Muddy before half fading into clean paint.
        before = ImageOps.fit(Image.open(car_path).convert('RGBA'), (cw, ch), Image.Resampling.LANCZOS)
        dirt = Image.new('RGBA', before.size, (0, 0, 0, 0))
        dd = ImageDraw.Draw(dirt)
        for x in range(0, int(cw * 0.56)):
            t = 1.0 - x / (cw * 0.56)
            dd.line((x, 0, x, ch), fill=(74, 46, 22, int(205 * (t ** 0.7))))
        dirty = Image.alpha_composite(before, dirt)
        mask_l = Image.new('L', before.size, 0)
        md = ImageDraw.Draw(mask_l)
        for x in range(0, int(cw * 0.56)):
            t = 1.0 - x / (cw * 0.56)
            md.line((x, 0, x, ch), fill=int(245 * (t ** 0.55)))
        dirty.putalpha(Image.composite(before.getchannel('A'), Image.new('L', before.size, 0), mask_l))
        port.alpha_composite(dirty, (cx, cy))
    out = port.convert('RGB')
    d = ImageDraw.Draw(out)
    em_px = int(166 * s)
    em = rounded(ImageOps.fit(emblem, (em_px, em_px), Image.Resampling.LANCZOS), int(36 * s))
    out.paste(em, ((w - em_px) // 2, int(h * 0.045)), em)
    d.text((w // 2, int(h * 0.185)), "RESTORE", font=font(FONT_BOLD, int(108 * s)), fill=WHITE, anchor='mm',
           stroke_width=max(2, int(4 * s)), stroke_fill=NAVY)
    d.text((w // 2, int(h * 0.258)), "BAY", font=font(FONT_BOLD, int(156 * s)), fill=GOLD, anchor='mm',
           stroke_width=max(2, int(4 * s)), stroke_fill=NAVY)
    d.text((w // 2, int(h * 0.322)), "DETAIL MASTER", font=font(FONT_SEMI, int(38 * s)), fill=TEAL, anchor='mm')
    y_line = int(h * 0.835)
    d.line((w // 2 - int(110 * s), y_line, w // 2 + int(110 * s), y_line), fill=GOLD, width=max(2, int(5 * s)))
    d.text((w // 2, y_line + int(48 * s)), "RUST TO RADIANCE", font=font(FONT_SEMI, int(38 * s)), fill=WHITE, anchor='mm')
    d.text((w // 2, y_line + int(106 * s)), "8 cars  ·  8 stages  ·  one perfect shine",
           font=font(FONT_MED, int(27 * s)), fill=(200, 225, 232), anchor='mm')
    save_jpg(out, name)


make_portrait(800, 1200, 'cover_800x1200.jpg')
make_portrait(1080, 1920, 'cover_1080x1920.jpg')

# --- Store thumbnails (no lettering on the small sizes) --------------------
def thumb(w, h, name, crop_left=0.42):
    img = ImageOps.fit(cover, (w, h), Image.Resampling.LANCZOS, centering=(crop_left, 0.5))
    save_jpg(img, name)


thumb(512, 512, 'thumb_512x512.jpg')
thumb(512, 384, 'thumb_512x384.jpg', 0.5)
thumb(512, 340, 'thumb_512x340.jpg', 0.5)
thumb(200, 120, 'thumb_200x120.jpg', 0.52)

# Wide social share card with horizontal logo lockup.
wide = ImageOps.fit(cover, (1200, 630), Image.Resampling.LANCZOS).convert('RGBA')
scrim = Image.new('RGBA', (1200, 630), (0, 0, 0, 0))
sd = ImageDraw.Draw(scrim)
for x in range(640):
    t = x / 640.0
    sd.line((x, 0, x, 630), fill=(4, 12, 18, int(225 * (1 - t) ** 1.3)))
wide = Image.alpha_composite(wide, scrim).convert('RGB')
lockup = Image.new('RGBA', (520, 560), (0, 0, 0, 0))
em2 = rounded(ImageOps.fit(emblem, (180, 180), Image.Resampling.LANCZOS), 36)
lockup.alpha_composite(em2, (0, 0))
ld = ImageDraw.Draw(lockup)
ld.text((0, 204), "RESTORE", font=font(FONT_BOLD, 98), fill=WHITE)
ld.text((0, 308), "BAY", font=font(FONT_BOLD, 126), fill=GOLD)
ld.text((6, 458), "DETAIL MASTER", font=font(FONT_SEMI, 30), fill=TEAL)
wide.paste(lockup, (52, 34), lockup)
save_jpg(wide, 'cover_social_1200x630.jpg')

print('brand assets written to', BRAND, 'and', PROMO)
for p in sorted(PROMO.glob('*')):
    print(' ', p.name, p.stat().st_size)
