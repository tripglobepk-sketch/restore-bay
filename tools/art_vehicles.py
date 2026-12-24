#!/usr/bin/env python3
"""Original vector art generator for RESTORE BAY.

Produces the exterior (front, slightly elevated) and interior (open door) views
for every vehicle in the game. Pure SVG so the art stays crisp on any phone.
No third party assets, no brands.
"""
import os

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "vehicles")
W, H = 1000, 1100


def lerp(a, b, t):
    return a + (b - a) * t


def lighten(hex_color, f):
    h = hex_color.lstrip('#')
    r, g, b = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
    r = int(r + (255 - r) * f)
    g = int(g + (255 - g) * f)
    b = int(b + (255 - b) * f)
    return '#%02x%02x%02x' % (r, g, b)


class Car:
    def __init__(self, vid, name, paint, paint_dark, paint_light, cfg):
        self.id = vid
        self.name = name
        self.paint = paint
        self.paint_dark = paint_dark
        self.paint_light = paint_light
        self.cfg = cfg


CARS = [
    Car("hatch", "Muddy Hatch", "#1f9e94", "#0d5f5a", "#63d8cf", dict(
        roof_top=196, roof_bot=246, shield_base=470, hood_end=680, bumper_bot=846,
        half=372, wheel_r=76, light="round", grille="small", rails=False,
        seat="#2f343b", trim="#c9d2d8")),
    Car("van", "Filthy Van", "#c3ccd3", "#7d888f", "#eef3f6", dict(
        roof_top=138, roof_bot=208, shield_base=452, hood_end=650, bumper_bot=880,
        half=392, wheel_r=84, light="square", grille="wide", rails=True,
        seat="#3c4148", trim="#b9c2c8")),
    Car("pickup", "Rust Pickup", "#b8402f", "#5d1a12", "#e8755f", dict(
        roof_top=176, roof_bot=236, shield_base=482, hood_end=706, bumper_bot=898,
        half=404, wheel_r=92, light="square", grille="bars", rails=True,
        seat="#4a4038", trim="#d7dee2")),
    Car("sedan", "Night Sedan", "#252b33", "#0b0e12", "#59636f", dict(
        roof_top=232, roof_bot=282, shield_base=512, hood_end=726, bumper_bot=876,
        half=390, wheel_r=80, light="slim", grille="chrome", rails=False,
        seat="#20242a", trim="#dfe5e9")),
    Car("coupe", "Track Coupe", "#efc333", "#8a6a10", "#ffe89a", dict(
        roof_top=266, roof_bot=312, shield_base=548, hood_end=768, bumper_bot=906,
        half=414, wheel_r=86, light="slim", grille="mesh", rails=False,
        seat="#2b2f36", trim="#2b2f36")),
    Car("classic", "Heritage Cruiser", "#eee4cc", "#a89c7d", "#fffdf4", dict(
        roof_top=214, roof_bot=268, shield_base=474, hood_end=700, bumper_bot=872,
        half=380, wheel_r=82, light="round", grille="classic", rails=False,
        seat="#b98a5b", trim="#e8eef2")),
]


def defs(c):
    t = c.cfg["trim"]
    return f"""<defs>
<linearGradient id="paint" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="{c.paint_light}"/><stop offset="0.45" stop-color="{c.paint}"/>
  <stop offset="1" stop-color="{c.paint_dark}"/>
</linearGradient>
<linearGradient id="hoodG" x1="0" y1="0" x2="0.25" y2="1">
  <stop offset="0" stop-color="{c.paint}"/><stop offset="0.5" stop-color="{c.paint_light}"/>
  <stop offset="1" stop-color="{c.paint}"/>
</linearGradient>
<linearGradient id="bumperG" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="{c.paint}"/><stop offset="1" stop-color="{c.paint_dark}"/>
</linearGradient>
<linearGradient id="glass" x1="0.2" y1="0" x2="0.8" y2="1">
  <stop offset="0" stop-color="#5b6f7d"/><stop offset="0.35" stop-color="#33434f"/>
  <stop offset="1" stop-color="#101820"/>
</linearGradient>
<linearGradient id="sheen" x1="0" y1="0" x2="1" y2="1">
  <stop offset="0" stop-color="#ffffff" stop-opacity="0.55"/>
  <stop offset="1" stop-color="#ffffff" stop-opacity="0"/>
</linearGradient>
<linearGradient id="chrome" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#ffffff"/><stop offset="0.35" stop-color="{t}"/>
  <stop offset="0.55" stop-color="#8d99a3"/><stop offset="1" stop-color="#e9f0f4"/>
</linearGradient>
<linearGradient id="lens" x1="0" y1="0" x2="0.4" y2="1">
  <stop offset="0" stop-color="#fdfeff"/><stop offset="0.45" stop-color="#cfe4f2"/>
  <stop offset="1" stop-color="#7fa6c0"/>
</linearGradient>
<radialGradient id="glow"><stop offset="0" stop-color="#ffffff" stop-opacity="0.9"/>
  <stop offset="0.45" stop-color="#dff0ff" stop-opacity="0.45"/>
  <stop offset="1" stop-color="#cfe6ff" stop-opacity="0"/></radialGradient>
<radialGradient id="contact"><stop offset="0" stop-color="#0b1a12" stop-opacity="0.55"/>
  <stop offset="0.55" stop-color="#0b1a12" stop-opacity="0.28"/>
  <stop offset="1" stop-color="#0b1a12" stop-opacity="0"/></radialGradient>
<linearGradient id="tireG" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#33383d"/><stop offset="0.5" stop-color="#15181b"/>
  <stop offset="1" stop-color="#2a2f34"/>
</linearGradient>
<linearGradient id="meshG" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#3a4149"/><stop offset="1" stop-color="#12171c"/>
</linearGradient>
<radialGradient id="hoodHi"><stop offset="0" stop-color="#ffffff" stop-opacity="0.42"/>
  <stop offset="1" stop-color="#ffffff" stop-opacity="0"/></radialGradient>
</defs>"""


def mirror(inner):
    return f'<g transform="translate(1000,0) scale(-1,1)">{inner}</g>'


def exterior(c):
    k = c.cfg
    rt, rb, sb, he, bb, hw = (k["roof_top"], k["roof_bot"], k["shield_base"],
                              k["hood_end"], k["bumper_bot"], k["half"])
    wr = k["wheel_r"]
    roof_hw_top = hw * 0.78
    roof_hw_bot = hw * 0.84
    shield_top_hw = hw * 0.86
    shield_bot_hw = hw * 0.94
    s = []

    s.append(f'<ellipse cx="500" cy="{bb + 46}" rx="{hw * 1.18}" ry="58" fill="url(#contact)"/>')

    # --- body silhouette -------------------------------------------------
    body = (
        f'M {500 - roof_hw_top},{rt} '
        f'C {500 - roof_hw_top - 8},{rt} {500 - roof_hw_top - 16},{rt + 8} {500 - roof_hw_top - 22},{rt + 26} '
        f'L {500 - shield_top_hw},{rb + 6} '
        f'L {500 - shield_bot_hw},{sb - 26} '
        f'C {500 - shield_bot_hw - 10},{sb + 30} {500 - hw + 26},{sb + 150} {500 - hw},{he - 60} '
        f'L {500 - hw - 6},{bb - 40} '
        f'C {500 - hw - 8},{bb - 6} {500 - hw + 22},{bb + 4} {500 - hw + 62},{bb + 6} '
        f'L {500 + hw - 62},{bb + 6} '
        f'C {500 + hw - 22},{bb + 4} {500 + hw + 8},{bb - 6} {500 + hw + 6},{bb - 40} '
        f'L {500 + hw},{he - 60} '
        f'C {500 + hw - 26},{sb + 150} {500 + shield_bot_hw + 10},{sb + 30} {500 + shield_bot_hw},{sb - 26} '
        f'L {500 + shield_top_hw},{rb + 6} '
        f'L {500 + roof_hw_top + 22},{rt + 26} '
        f'C {500 + roof_hw_top + 16},{rt + 8} {500 + roof_hw_top + 8},{rt} {500 + roof_hw_top},{rt} Z')
    s.append(f'<path d="{body}" fill="url(#paint)"/>')

    # fender shading (left, mirrored)
    half = []
    half.append(f'<path d="M {500 - shield_bot_hw + 4},{sb - 20} C {500 - hw + 30},{sb + 130} '
                f'{500 - hw - 2},{he - 90} {500 - hw - 4},{bb - 46} L {500 - hw + 60},{bb - 40} '
                f'C {500 - hw + 80},{sb + 170} {500 - shield_bot_hw - 30},{sb + 40} '
                f'{500 - shield_bot_hw + 4},{sb - 20} Z" fill="{c.paint_dark}" opacity="0.45"/>')
    # wheel arch
    half.append(f'<path d="M {500 - hw - 2},{bb - 96} q {wr * 0.5},-{wr * 0.62} {wr * 1.5},0" '
                f'stroke="{c.paint_dark}" stroke-width="7" fill="none" opacity="0.5"/>')

    # --- roof ------------------------------------------------------------
    s.append(f'<path d="M {500 - roof_hw_top + 6},{rt + 10} L {500 - roof_hw_bot},{rb} '
             f'L {500 + roof_hw_bot},{rb} L {500 + roof_hw_top - 6},{rt + 10} Z" fill="url(#paint)"/>')
    s.append(f'<path d="M {500 - roof_hw_top + 22},{rt + 22} L {500 - roof_hw_bot + 26},{rb - 8} '
             f'L {500 + roof_hw_bot - 26},{rb - 8} L {500 + roof_hw_top - 22},{rt + 22} Z" '
             f'fill="#ffffff" opacity="0.10"/>')
    if k["rails"]:
        for sign in (-1, 1):
            x = 500 + sign * (roof_hw_bot - 34)
            s.append(f'<rect x="{x - 7}" y="{rt + 6}" width="14" height="{rb - rt + 2}" rx="7" '
                     f'fill="{c.paint_dark}"/>')
            s.append(f'<rect x="{x - 4}" y="{rt + 10}" width="4" height="{rb - rt - 6}" rx="2" '
                     f'fill="#ffffff" opacity="0.35"/>')

    # --- windshield ------------------------------------------------------
    wsp = (f'M {500 - shield_top_hw + 8},{rb + 4} L {500 + shield_top_hw - 8},{rb + 4} '
           f'C {500 + shield_bot_hw - 12},{rb + 90} {500 + shield_bot_hw - 4},{sb - 60} '
           f'{500 + shield_bot_hw - 8},{sb - 30} '
           f'C {500 + 120},{sb - 12} {500 - 120},{sb - 12} {500 - shield_bot_hw + 8},{sb - 30} '
           f'C {500 - shield_bot_hw + 4},{sb - 60} {500 - shield_bot_hw + 12},{rb + 90} '
           f'{500 - shield_top_hw + 8},{rb + 4} Z')
    s.append(f'<path d="{wsp}" fill="#0f1519"/>')
    s.append(f'<path d="{wsp}" fill="url(#glass)" opacity="0.96"/>')
    # windshield reflection
    s.append(f'<path d="M {500 - 150},{rb + 20} L {500 - 60},{rb + 20} L {500 - 210},{sb - 38} '
             f'L {500 - 300},{sb - 38} Z" fill="url(#sheen)" opacity="0.20"/>')
    s.append(f'<path d="M {500 + 100},{rb + 20} L {500 + 140},{rb + 20} L {500 - 10},{sb - 38} '
             f'L {500 - 60},{sb - 38} Z" fill="url(#sheen)" opacity="0.13"/>')
    # wipers
    s.append(f'<path d="M {500 - 210},{sb - 52} L {500 - 40},{sb - 66}" stroke="#0a0d10" '
             f'stroke-width="7" stroke-linecap="round" opacity="0.85"/>')
    s.append(f'<path d="M {500 + 40},{sb - 66} L {500 + 210},{sb - 52}" stroke="#0a0d10" '
             f'stroke-width="7" stroke-linecap="round" opacity="0.85"/>')
    # A pillars + roof edge highlight
    s.append(f'<path d="M {500 - shield_top_hw + 4},{rb} L {500 - shield_bot_hw + 4},{sb - 26}" '
             f'stroke="#0c1014" stroke-width="12" stroke-linecap="round" opacity="0.75"/>')
    s.append(f'<path d="M {500 + shield_top_hw - 4},{rb} L {500 + shield_bot_hw - 4},{sb - 26}" '
             f'stroke="#0c1014" stroke-width="12" stroke-linecap="round" opacity="0.75"/>')

    # --- hood ------------------------------------------------------------
    hood = (f'M {500 - shield_bot_hw + 16},{sb - 14} '
            f'C {500 - 170},{sb + 4} {500 + 170},{sb + 4} {500 + shield_bot_hw - 16},{sb - 14} '
            f'C {500 + shield_bot_hw},{sb + 60} {500 + hw - 34},{he - 40} {500 + hw - 52},{he} '
            f'L {500 - hw + 52},{he} '
            f'C {500 - hw + 34},{he - 40} {500 - shield_bot_hw},{sb + 60} '
            f'{500 - shield_bot_hw + 16},{sb - 14} Z')
    s.append(f'<path d="{hood}" fill="url(#hoodG)"/>')
    s.append(f'<ellipse cx="500" cy="{lerp(sb, he, 0.35)}" rx="{hw * 0.62}" ry="{lerp(0, he - sb, 0.42)}" '
             f'fill="url(#hoodHi)"/>')
    # hood shutlines
    s.append(f'<path d="M {500 - hw + 74},{he - 12} C {500 - 176},{sb + 88} {500 - 158},{sb + 44} '
             f'{500 - 150},{sb + 2}" stroke="{c.paint_dark}" stroke-width="2.5" fill="none" opacity="0.22"/>')
    s.append(f'<path d="M {500 + hw - 74},{he - 12} C {500 + 176},{sb + 88} {500 + 158},{sb + 44} '
             f'{500 + 150},{sb + 2}" stroke="{c.paint_dark}" stroke-width="2.5" fill="none" opacity="0.22"/>')

    # --- grille / bumper -------------------------------------------------
    gy = he + 8
    gh = max(46, bb - gy - 62)
    gw = {"small": 0.30, "wide": 0.40, "bars": 0.42, "chrome": 0.36,
          "mesh": 0.34, "classic": 0.32}[k["grille"]]
    gx0, gx1 = 500 - hw * gw, 500 + hw * gw
    s.append(f'<rect x="{gx0}" y="{gy}" width="{gx1 - gx0}" height="{gh}" rx="14" fill="url(#meshG)"/>')
    if k["grille"] in ("bars", "wide", "chrome"):
        bars = 4 if k["grille"] != "chrome" else 3
        for i in range(bars):
            y = gy + 8 + i * (gh - 16) / max(1, bars - 1)
            s.append(f'<rect x="{gx0 + 6}" y="{y - 3}" width="{gx1 - gx0 - 12}" height="6" rx="3" '
                     f'fill="url(#chrome)" opacity="0.92"/>')
    else:
        step = 16
        x = gx0 + 8
        while x < gx1 - 8:
            s.append(f'<line x1="{x}" y1="{gy + 6}" x2="{x}" y2="{gy + gh - 6}" stroke="#424c55" '
                     f'stroke-width="4" opacity="0.55"/>')
            x += step
    # original emblem (no brand): a small shield with a spark
    s.append(f'<path d="M 500,{gy + gh * 0.5 - 15} l 15,10 l 0,16 l -15,10 l -15,-10 l 0,-16 Z" '
             f'fill="url(#chrome)"/>')
    s.append(f'<path d="M 500,{gy + gh * 0.5 - 6} l 4,8 l 8,2 l -8,3 l -4,8 l -3,-8 l -8,-3 l 8,-2 Z" '
             f'fill="{c.paint_dark}"/>')

    # bumper
    b_top = bb - 78
    s.append(f'<path d="M {500 - hw + 40},{b_top} L {500 + hw - 40},{b_top} '
             f'L {500 + hw - 20},{bb} L {500 - hw + 20},{bb} Z" fill="url(#bumperG)"/>')
    s.append(f'<rect x="{500 - hw * 0.42}" y="{b_top + 22}" width="{hw * 0.84}" height="26" rx="12" '
             f'fill="#0e1317" opacity="0.9"/>')
    s.append(f'<rect x="{500 - hw * 0.42 + 6}" y="{b_top + 28}" width="{hw * 0.84 - 12}" height="6" '
             f'rx="3" fill="#4a555f" opacity="0.5"/>')
    # plate
    s.append(f'<rect x="{500 - 66}" y="{bb - 52}" width="132" height="38" rx="7" fill="#e9eef1"/>')
    s.append(f'<rect x="{500 - 58}" y="{bb - 45}" width="116" height="24" rx="4" fill="#cdd7dd"/>')
    s.append(f'<rect x="{500 - 44}" y="{bb - 38}" width="88" height="10" rx="5" fill="#8b9aa3" opacity="0.7"/>')

    # headlights + turn signals (left, mirrored)
    ly = he + 6
    lh = 54 if k["light"] != "slim" else 30
    if k["light"] == "round":
        half.append(f'<ellipse cx="{500 - hw + 108}" cy="{ly + 24}" rx="72" ry="56" fill="url(#glow)"/>')
        half.append(f'<path d="M {500 - hw + 110},{ly - 4} a 56,{lh} 0 1,1 -1,0 Z" fill="{c.paint_dark}"/>')
        half.append(f'<ellipse cx="{500 - hw + 110}" cy="{ly + 22}" rx="50" ry="{lh - 4}" fill="url(#lens)"/>')
        half.append(f'<ellipse cx="{500 - hw + 110}" cy="{ly + 22}" rx="26" ry="{lh * 0.42}" fill="#ffffff" opacity="0.85"/>')
        half.append(f'<circle cx="{500 - hw + 110}" cy="{ly + 22}" r="9" fill="#eaf6ff"/>')
    elif k["light"] == "square":
        half.append(f'<rect x="{500 - hw + 34}" y="{ly}" width="152" height="{lh + 16}" rx="16" fill="url(#glow)"/>')
        half.append(f'<rect x="{500 - hw + 44}" y="{ly + 6}" width="136" height="{lh}" rx="12" fill="{c.paint_dark}"/>')
        half.append(f'<rect x="{500 - hw + 50}" y="{ly + 12}" width="124" height="{lh - 12}" rx="9" fill="url(#lens)"/>')
        half.append(f'<rect x="{500 - hw + 58}" y="{ly + 18}" width="46" height="{lh - 26}" rx="6" fill="#ffffff" opacity="0.75"/>')
    else:  # slim
        half.append(f'<path d="M {500 - hw + 26},{ly + 14} L {500 - hw + 196},{ly + 2} '
                    f'L {500 - hw + 200},{ly + 34} L {500 - hw + 30},{ly + 48} Z" fill="url(#glow)"/>')
        half.append(f'<path d="M {500 - hw + 32},{ly + 16} L {500 - hw + 192},{ly + 6} '
                    f'L {500 - hw + 195},{ly + 32} L {500 - hw + 36},{ly + 44} Z" fill="url(#lens)"/>')
        half.append(f'<path d="M {500 - hw + 46},{ly + 22} L {500 - hw + 160},{ly + 15} '
                    f'L {500 - hw + 162},{ly + 25} L {500 - hw + 48},{ly + 32} Z" fill="#ffffff" opacity="0.7"/>')
    # turn signal
    half.append(f'<rect x="{500 - hw + 30}" y="{ly + lh + 18}" width="86" height="18" rx="9" fill="#e08a2a" opacity="0.95"/>')
    half.append(f'<rect x="{500 - hw + 36}" y="{ly + lh + 22}" width="62" height="7" rx="3" fill="#ffd9a0" opacity="0.8"/>')
    # fog light
    half.append(f'<circle cx="{500 - hw + 96}" cy="{bb - 30}" r="20" fill="#10151a"/>')
    half.append(f'<circle cx="{500 - hw + 96}" cy="{bb - 30}" r="12" fill="url(#lens)"/>')
    # mirror
    my = sb - 40
    half.append(f'<path d="M {500 - hw + 6},{my} q -34,-16 -44,6 q -8,20 16,26 l 30,4 Z" fill="{c.paint_dark}"/>')
    half.append(f'<path d="M {500 - hw + 2},{my + 4} q -26,-10 -34,6 q -4,12 14,16 l 22,2 Z" fill="#1b2229"/>')
    half.append(f'<path d="M {500 - hw + 4},{my} q -30,-14 -40,6" stroke="#ffffff" stroke-width="3" '
                f'fill="none" opacity="0.35"/>')
    # wheel
    wy = bb - 24
    tw_ = wr * 1.25
    half.append(f'<rect x="{500 - hw + 30}" y="{wy}" width="{tw_}" height="{wr * 1.05}" '
                f'rx="{wr * 0.4}" fill="url(#tireG)"/>')
    half.append(f'<rect x="{500 - hw + 30}" y="{wy + wr * 0.62}" width="{tw_}" '
                f'height="{wr * 0.42}" rx="{wr * 0.2}" fill="#0a0d10" opacity="0.6"/>')
    half.append(f'<rect x="{500 - hw + 44}" y="{wy + 12}" width="{wr * 0.95}" height="{wr * 0.34}" '
                f'rx="{wr * 0.16}" fill="#1c242b" opacity="0.9"/>')
    half.append(f'<path d="M {500 - hw + 52},{wy + 19} L {500 - hw + 52 + wr * 0.8},{wy + 19}" '
                f'stroke="#93a1ab" stroke-width="5" opacity="0.45"/>')
    half.append(f'<path d="M {500 - hw + 36},{wy + wr * 0.9} q {wr * 0.5},14 {wr * 1.0},0" '
                f'stroke="#5c666f" stroke-width="6" fill="none" opacity="0.5"/>')
    s.append("".join(half))
    s.append(mirror("".join(half)))

    # rim light on shoulders
    s.append(f'<path d="M {500 - shield_bot_hw + 10},{sb - 26} C {500 - hw + 26},{sb + 150} '
             f'{500 - hw - 2},{he - 70} {500 - hw - 4},{bb - 46}" stroke="#ffffff" '
             f'stroke-width="4" fill="none" opacity="0.16"/>')
    s.append(f'<path d="M {500 + shield_bot_hw - 10},{sb - 26} C {500 + hw - 26},{sb + 150} '
             f'{500 + hw + 2},{he - 70} {500 + hw + 4},{bb - 46}" stroke="#ffffff" '
             f'stroke-width="4" fill="none" opacity="0.16"/>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" '
            f'viewBox="0 0 {W} {H}">{defs(c)}' + "".join(s) + "</svg>")


def interior(c):
    k = c.cfg
    seat, seat_d = k["seat"], "#0e1114"
    seat_hi = lighten(seat, 0.30)
    # simple shade helper for a leather seat colour
    s = [f"""<defs>
<linearGradient id="cabin" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#3a4956"/><stop offset="0.5" stop-color="#25313b"/>
  <stop offset="1" stop-color="#141c23"/></linearGradient>
<linearGradient id="seatG" x1="0.2" y1="0" x2="0.9" y2="1">
  <stop offset="0" stop-color="{seat_hi}"/><stop offset="0.45" stop-color="{seat}"/>
  <stop offset="1" stop-color="#0b0e11"/></linearGradient>
<linearGradient id="seatG2" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="{seat_hi}"/><stop offset="0.6" stop-color="{seat}"/>
  <stop offset="1" stop-color="#0a0d10"/></linearGradient>
<linearGradient id="dashG" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#3f4b56"/><stop offset="1" stop-color="#161d24"/></linearGradient>
<linearGradient id="doorG" x1="0" y1="0" x2="1" y2="1">
  <stop offset="0" stop-color="#2b3742"/><stop offset="0.55" stop-color="#18212a"/>
  <stop offset="1" stop-color="#0d1418"/></linearGradient>
<linearGradient id="floorG" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#28323c"/><stop offset="1" stop-color="#131a20"/></linearGradient>
<radialGradient id="cabinLight"><stop offset="0" stop-color="#cfe4f2" stop-opacity="0.20"/>
  <stop offset="1" stop-color="#cfe4f2" stop-opacity="0"/></radialGradient>
</defs>"""]

    s.append(f'<rect width="{W}" height="{H}" fill="url(#cabin)"/>')
    # sky seen through the far window
    s.append('<rect x="120" y="118" width="760" height="300" rx="26" fill="#33525f"/>')
    s.append('<ellipse cx="640" cy="240" rx="230" ry="150" fill="#8fbfcf" opacity="0.55"/>')
    s.append('<ellipse cx="640" cy="240" rx="140" ry="90" fill="#d8eef5" opacity="0.45"/>')
    s.append('<rect x="120" y="118" width="760" height="300" rx="26" fill="#0a1016" opacity="0.35"/>')
    s.append('<rect x="120" y="392" width="760" height="46" fill="#05080b"/>')
    s.append('<ellipse cx="500" cy="300" rx="330" ry="200" fill="url(#cabinLight)"/>')
    s.append('<ellipse cx="470" cy="620" rx="420" ry="260" fill="#cfe4f2" opacity="0.06"/>')

    # dashboard across the top
    s.append('<path d="M 60,250 C 220,190 780,190 940,250 L 940,430 '
             'C 760,392 240,392 60,430 Z" fill="url(#dashG)"/>')
    s.append('<path d="M 60,250 C 220,196 780,196 940,250 L 940,282 '
             'C 760,230 240,230 60,282 Z" fill="#3b454e" opacity="0.55"/>')
    # vents
    for x in (210, 470, 730):
        s.append(f'<rect x="{x}" y="300" width="86" height="26" rx="10" fill="#080c10"/>')
        for i in range(4):
            s.append(f'<rect x="{x + 8 + i * 19}" y="304" width="12" height="18" rx="4" fill="#39434c"/>')
    # instrument cluster behind wheel
    s.append('<ellipse cx="215" cy="352" rx="96" ry="46" fill="#0a0f14"/>')
    s.append('<ellipse cx="215" cy="352" rx="80" ry="34" fill="#16222c"/>')
    s.append('<ellipse cx="186" cy="352" rx="20" ry="18" fill="#3c6f8a" opacity="0.85"/>')
    s.append('<ellipse cx="246" cy="352" rx="20" ry="18" fill="#8a6a3c" opacity="0.75"/>')
    # infotainment screen
    s.append('<rect x="640" y="278" width="230" height="118" rx="14" fill="#05080b"/>')
    s.append('<rect x="650" y="288" width="210" height="98" rx="9" fill="#14202b"/>')
    s.append('<rect x="662" y="300" width="90" height="10" rx="5" fill="#2f8fb0" opacity="0.8"/>')
    s.append('<rect x="662" y="320" width="150" height="8" rx="4" fill="#39505f"/>')
    s.append('<rect x="662" y="338" width="120" height="8" rx="4" fill="#39505f"/>')
    s.append('<rect x="662" y="356" width="168" height="8" rx="4" fill="#303f4b"/>')

    # steering wheel
    s.append('<g transform="translate(215,470) rotate(-14)">')
    s.append('<ellipse cx="0" cy="0" rx="132" ry="112" fill="none" stroke="#0a0d11" stroke-width="30"/>')
    s.append('<ellipse cx="0" cy="0" rx="132" ry="112" fill="none" stroke="#242b33" stroke-width="16"/>')
    s.append('<ellipse cx="-30" cy="-30" rx="86" ry="70" fill="none" stroke="#3d4650" stroke-width="5" opacity="0.5"/>')
    s.append('<rect x="-92" y="-14" width="184" height="26" rx="12" fill="#1b2129"/>')
    s.append('<rect x="-20" y="-10" width="40" height="110" rx="12" fill="#1b2129"/>')
    s.append('<ellipse cx="0" cy="0" rx="46" ry="38" fill="#232b34"/>')
    s.append('<ellipse cx="0" cy="0" rx="46" ry="38" fill="none" stroke="#4d5862" stroke-width="3" opacity="0.7"/>')
    s.append('</g>')

    # centre console
    s.append('<path d="M 432,560 L 596,560 L 636,940 L 392,940 Z" fill="#141a20"/>')
    s.append('<rect x="470" y="596" width="90" height="26" rx="10" fill="#0a0e12"/>')
    s.append('<rect x="470" y="640" width="90" height="26" rx="10" fill="#0a0e12"/>')
    s.append('<path d="M 500,700 q -18,44 0,86 q 18,-42 0,-86 Z" fill="#2c353e"/>')

    # floor
    s.append('<path d="M 60,700 L 940,700 L 940,1010 L 60,1010 Z" fill="url(#floorG)"/>')
    s.append('<path d="M 60,700 L 940,700 L 940,740 L 60,740 Z" fill="#000000" opacity="0.35"/>')

    # passenger seat (right, further away)
    s.append('<g transform="translate(690,430)">')
    s.append('<path d="M -96,0 q -24,-96 12,-168 q 20,-42 74,-42 q 54,0 70,44 q 26,74 4,166 Z" fill="url(#seatG2)"/>')
    s.append('<path d="M -90,10 q -34,66 -22,150 l 214,0 q 8,-84 -18,-150 Z" fill="url(#seatG)"/>')
    s.append('<path d="M -60,-140 q 42,-34 104,-8" stroke="#ffffff" stroke-width="4" opacity="0.10" fill="none"/>')
    s.append('<path d="M -74,40 q 66,-26 138,-4" stroke="#000000" stroke-width="6" opacity="0.35" fill="none"/>')
    s.append('</g>')
    # driver seat (left, closer)
    s.append('<g transform="translate(300,452) scale(1.12)">')
    s.append('<path d="M -96,0 q -24,-96 12,-168 q 20,-42 74,-42 q 54,0 70,44 q 26,74 4,166 Z" fill="url(#seatG2)"/>')
    s.append('<path d="M -92,12 q -38,70 -24,158 l 222,0 q 10,-90 -20,-158 Z" fill="url(#seatG)"/>')
    s.append('<path d="M -58,-146 q 44,-34 106,-6" stroke="#ffffff" stroke-width="4" opacity="0.10" fill="none"/>')
    s.append('<path d="M -78,44 q 70,-30 146,-6" stroke="#000000" stroke-width="7" opacity="0.38" fill="none"/>')
    s.append('<path d="M -66,-96 q 62,-26 128,0" stroke="#000000" stroke-width="4" opacity="0.25" fill="none"/>')
    s.append('<path d="M -78,-30 q 74,-22 152,0" stroke="#000000" stroke-width="3" opacity="0.22" fill="none"/>')
    s.append('<path d="M -40,-150 q 40,-22 84,0" stroke="#ffffff" stroke-width="3" opacity="0.16" fill="none"/>')
    s.append('<path d="M -120,120 L 120,120" stroke="#000000" stroke-width="8" opacity="0.30"/>')
    s.append('</g>')

    # door frame on the left and the roof edge
    s.append('<path d="M 0,0 L 96,0 L 66,1100 L 0,1100 Z" fill="url(#doorG)"/>')
    s.append(f'<path d="M 88,0 L 96,0 L 66,1100 L 58,1100 Z" fill="{c.paint}" opacity="0.75"/>')
    s.append('<path d="M 0,0 L 1000,0 L 1000,86 L 0,86 Z" fill="url(#doorG)"/>')
    s.append(f'<path d="M 0,78 L 1000,78 L 1000,92 L 0,92 Z" fill="{c.paint}" opacity="0.7"/>')
    s.append('<path d="M 0,86 L 1000,86 L 1000,112 L 0,112 Z" fill="#000000" opacity="0.35"/>')
    s.append('<path d="M 936,0 L 1000,0 L 1000,1100 L 948,1100 C 968,760 960,360 936,0 Z" fill="url(#doorG)"/>')
    s.append(f'<path d="M 936,0 L 944,0 C 966,360 972,760 954,1100 L 948,1100 C 968,760 960,360 936,0 Z" fill="{c.paint}" opacity="0.6"/>')
    # door card detail
    s.append('<rect x="14" y="300" width="54" height="150" rx="18" fill="#1d262e"/>')
    s.append('<rect x="24" y="330" width="34" height="60" rx="10" fill="#2c3944" opacity="0.8"/>')
    # sill at the bottom
    s.append('<path d="M 60,1000 L 940,1000 L 940,1100 L 40,1100 Z" fill="url(#doorG)"/>')
    s.append(f'<path d="M 60,1000 L 940,1000 L 940,1012 L 40,1012 Z" fill="{c.paint}" opacity="0.75"/>')
    s.append('<path d="M 60,1000 L 940,1000 L 940,1030 L 40,1030 Z" fill="#ffffff" opacity="0.10"/>')
    s.append('<path d="M 60,1030 L 940,1030 L 940,1100 L 40,1100 Z" fill="#000000" opacity="0.35"/>')
    # ambient edge light
    s.append('<path d="M 96,120 L 96,980" stroke="#ffffff" stroke-width="3" opacity="0.10"/>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" '
            f'viewBox="0 0 {W} {H}">' + "".join(s) + "</svg>")


def main():
    os.makedirs(OUT, exist_ok=True)
    for c in CARS:
        with open(os.path.join(OUT, f"{c.id}_exterior.svg"), "w") as f:
            f.write(exterior(c))
        with open(os.path.join(OUT, f"{c.id}_interior.svg"), "w") as f:
            f.write(interior(c))
        print("wrote", c.id)


if __name__ == "__main__":
    main()
