#!/usr/bin/env python3
"""UI icon, garbage prop and branding art for RESTORE BAY (original artwork)."""
import os

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "ui")
OG = os.path.join(OUT, "objects")

TILE_DEFS = """<defs>
<linearGradient id="tileBg" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#fdf6e8"/><stop offset="1" stop-color="#e7d6bd"/></linearGradient>
<linearGradient id="tileBgCool" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#f2fbff"/><stop offset="1" stop-color="#cfe6f2"/></linearGradient>
<linearGradient id="ink" x1="0" y1="0" x2="0.2" y2="1">
  <stop offset="0" stop-color="#3d4f5c"/><stop offset="1" stop-color="#1b262e"/></linearGradient>
<linearGradient id="accent" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#ffd15c"/><stop offset="1" stop-color="#f59a26"/></linearGradient>
<linearGradient id="teal" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#67e0d2"/><stop offset="1" stop-color="#1a9c93"/></linearGradient>
<linearGradient id="red" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#ff8a72"/><stop offset="1" stop-color="#cf3a26"/></linearGradient>
<linearGradient id="steel" x1="0" y1="0" x2="0.4" y2="1">
  <stop offset="0" stop-color="#ffffff"/><stop offset="0.45" stop-color="#c3ced6"/>
  <stop offset="1" stop-color="#7d8d99"/></linearGradient>
</defs>"""


GLYPH_DEFS = """<defs>
<linearGradient id="ink" x1="0" y1="0" x2="0.2" y2="1">
  <stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#bfe0ea"/></linearGradient>
<linearGradient id="accent" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#ffd976"/><stop offset="1" stop-color="#f5a02a"/></linearGradient>
<linearGradient id="teal" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#8ef2e6"/><stop offset="1" stop-color="#2bb4a7"/></linearGradient>
<linearGradient id="steel" x1="0" y1="0" x2="0.4" y2="1">
  <stop offset="0" stop-color="#ffffff"/><stop offset="0.45" stop-color="#cfdbe3"/>
  <stop offset="1" stop-color="#8d9ba6"/></linearGradient>
</defs>"""


def glyph(body):
	for name in ["tileBg", "tileBgCool"]:
		body = body.replace('fill="url(#%s)"' % name, 'fill="url(#ink)"')
	return ('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" '
			'viewBox="0 0 256 256">' + GLYPH_DEFS + body + '</svg>')


def tile(bg, body, stroke="#ffffff"):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" '
            f'viewBox="0 0 256 256">{TILE_DEFS}'
            f'<rect x="8" y="12" width="240" height="240" rx="62" fill="#1b262e" opacity="0.18"/>'
            f'<rect x="8" y="8" width="240" height="240" rx="62" fill="url(#{bg})"/>'
            f'<rect x="14" y="14" width="228" height="228" rx="57" fill="none" '
            f'stroke="{stroke}" stroke-width="3" opacity="0.55"/>'
            f'<path d="M 44,92 Q 44,34 104,34 L 152,34 Q 132,58 96,66 Q 62,74 52,104 Z" '
            f'fill="#ffffff" opacity="0.30"/>{body}</svg>')


# ---------------------------------------------------------------- icons
ICONS = {}

ICONS["play"] = tile("accent", '<path d="M 104,78 Q 104,70 112,74 L 178,122 Q 186,128 178,134 '
                               'L 112,182 Q 104,186 104,178 Z" fill="url(#ink)"/>')

ICONS["home"] = tile("tileBgCool",
                     '<path d="M 128,58 L 196,114 L 180,114 L 180,186 Q 180,194 172,194 L 84,194 '
                     'Q 76,194 76,186 L 76,114 L 60,114 Z" fill="url(#ink)"/>'
                     '<rect x="112" y="140" width="32" height="54" rx="6" fill="url(#accent)"/>')

ICONS["garage"] = tile("tileBgCool",
                       '<path d="M 128,52 L 200,112 L 200,196 L 56,196 L 56,112 Z" fill="url(#ink)"/>'
                       '<rect x="82" y="128" width="92" height="68" rx="8" fill="#68797f"/>'
                       '<g fill="#8ea0a6"><rect x="82" y="138" width="92" height="8"/>'
                       '<rect x="82" y="154" width="92" height="8"/><rect x="82" y="170" width="92" height="8"/></g>')

ICONS["settings"] = tile("tileBgCool", '<g transform="translate(128,128)">'
                                       '<g fill="url(#ink)">'
                                       + "".join(f'<rect x="-13" y="-92" width="26" height="42" rx="8" '
                                                 f'transform="rotate({a})"/>' for a in range(0, 360, 45)) +
                                       '<circle r="58"/></g><circle r="26" fill="url(#accent)"/></g>')

ICONS["back"] = tile("tileBgCool", '<path d="M 104,70 L 62,128 L 104,186 L 118,172 L 88,128 L 118,84 Z" '
                                   'fill="url(#ink)"/>')

ICONS["lock"] = tile("tileBg", '<path d="M 94,112 L 94,88 A 34,34 0 0 1 162,88 L 162,112" '
                              'stroke="url(#ink)" stroke-width="18" fill="none" stroke-linecap="round"/>'
                              '<rect x="74" y="110" width="108" height="88" rx="22" fill="url(#ink)"/>'
                              '<circle cx="128" cy="146" r="12" fill="url(#accent)"/>'
                              '<rect x="122" y="152" width="12" height="26" rx="6" fill="url(#accent)"/>')

ICONS["star"] = tile("tileBg", '<path d="M 128,52 L 150,104 L 206,110 L 164,148 L 176,204 L 128,176 '
                              'L 80,204 L 92,148 L 50,110 L 106,104 Z" fill="url(#accent)" '
                              'stroke="#c97c14" stroke-width="5"/>')

ICONS["star_empty"] = tile("tileBg", '<path d="M 128,52 L 150,104 L 206,110 L 164,148 L 176,204 L 128,176 '
                                    'L 80,204 L 92,148 L 50,110 L 106,104 Z" fill="#b9c3c9" '
                                    'stroke="#8e9aa2" stroke-width="5"/>')

ICONS["coin"] = tile("tileBg", '<circle cx="128" cy="128" r="66" fill="#f0a91d"/>'
                              '<circle cx="128" cy="128" r="66" fill="none" stroke="#c07c07" stroke-width="6"/>'
                              '<circle cx="128" cy="128" r="50" fill="#ffcf4b"/>'
                              '<path d="M 128,92 L 138,118 L 166,120 L 144,138 L 151,166 L 128,150 '
                              'L 105,166 L 112,138 L 90,120 L 118,118 Z" fill="#e09110" opacity="0.85"/>'
                              '<path d="M 90,96 Q 104,68 132,62" stroke="#ffffff" stroke-width="9" '
                              'fill="none" stroke-linecap="round" opacity="0.6"/>')

ICONS["check"] = tile("tileBg", '<path d="M 74,134 L 110,172 L 184,88" stroke="url(#teal)" '
                               'stroke-width="26" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')

ICONS["close"] = tile("tileBg", '<path d="M 86,86 L 170,170 M 170,86 L 86,170" stroke="url(#ink)" '
                               'stroke-width="22" stroke-linecap="round"/>')

ICONS["sound_on"] = tile("tileBgCool", '<path d="M 92,106 L 122,106 L 156,78 L 156,178 L 122,150 L 92,150 Z" '
                                      'fill="url(#ink)"/>'
                                      '<path d="M 176,98 A 42,42 0 0 1 176,158" stroke="url(#teal)" '
                                      'stroke-width="10" fill="none" stroke-linecap="round"/>'
                                      '<path d="M 192,80 A 66,66 0 0 1 192,176" stroke="url(#teal)" '
                                      'stroke-width="10" fill="none" stroke-linecap="round" opacity="0.7"/>')

ICONS["sound_off"] = tile("tileBgCool", '<path d="M 92,106 L 122,106 L 156,78 L 156,178 L 122,150 L 92,150 Z" '
                                       'fill="url(#ink)"/>'
                                       '<path d="M 170,104 L 202,144 M 202,104 L 170,144" stroke="#c3ced6" '
                                       'stroke-width="10" stroke-linecap="round"/>')

ICONS["music_on"] = tile("tileBgCool", '<path d="M 108,166 L 108,84 L 172,70 L 172,150" stroke="url(#ink)" '
                                       'stroke-width="12" fill="none"/>'
                                       '<circle cx="96" cy="170" r="20" fill="url(#ink)"/>'
                                       '<circle cx="160" cy="154" r="20" fill="url(#ink)"/>'
                                       '<rect x="104" y="82" width="70" height="14" fill="url(#ink)"/>')

ICONS["vibrate"] = tile("tileBgCool", '<rect x="98" y="56" width="60" height="144" rx="16" fill="url(#ink)"/>'
                                      '<rect x="108" y="72" width="40" height="100" rx="6" fill="#8fd8e8"/>'
                                      '<path d="M 78,96 L 66,128 L 78,160 M 178,96 L 190,128 L 178,160" '
                                      'stroke="url(#teal)" stroke-width="10" fill="none" stroke-linecap="round"/>')

ICONS["trophy"] = tile("tileBg", '<path d="M 88,64 L 168,64 L 168,110 A 40,40 0 0 1 88,110 Z" fill="url(#accent)"/>'
                                '<path d="M 88,74 L 68,74 A 20,20 0 0 0 88,110 M 168,74 L 188,74 '
                                'A 20,20 0 0 1 168,110" stroke="#c97c14" stroke-width="9" fill="none"/>'
                                '<rect x="118" y="150" width="20" height="26" fill="#c97c14"/>'
                                '<rect x="96" y="176" width="64" height="16" rx="6" fill="#c97c14"/>')

ICONS["calendar"] = tile("tileBgCool", '<rect x="62" y="78" width="132" height="118" rx="20" fill="url(#ink)"/>'
                                      '<rect x="62" y="78" width="132" height="30" rx="14" fill="url(#teal)"/>'
                                      '<rect x="86" y="60" width="14" height="30" rx="7" fill="#8ea0a6"/>'
                                      '<rect x="156" y="60" width="14" height="30" rx="7" fill="#8ea0a6"/>'
                                      '<g fill="#e9f4f8"><rect x="84" y="122" width="24" height="20" rx="5"/>'
                                      '<rect x="118" y="122" width="24" height="20" rx="5"/>'
                                      '<rect x="152" y="122" width="24" height="20" rx="5"/>'
                                      '<rect x="84" y="152" width="24" height="20" rx="5"/>'
                                      '<rect x="118" y="152" width="24" height="20" rx="5"/></g>')

ICONS["chart"] = tile("tileBgCool", '<g fill="url(#teal)"><rect x="70" y="128" width="26" height="66" rx="8"/>'
                                   '<rect x="112" y="98" width="26" height="96" rx="8"/>'
                                   '<rect x="154" y="70" width="26" height="124" rx="8"/></g>')

ICONS["shop"] = tile("tileBg", '<path d="M 66,104 L 190,104 L 178,196 L 78,196 Z" fill="url(#ink)"/>'
                              '<path d="M 90,104 A 38,38 0 0 1 166,104" stroke="url(#ink)" '
                              'stroke-width="14" fill="none"/>'
                              '<circle cx="112" cy="146" r="12" fill="url(#accent)"/>'
                              '<circle cx="146" cy="146" r="12" fill="url(#accent)"/>')

ICONS["arrow_right"] = tile("tileBg", '<path d="M 152,70 L 194,128 L 152,186 L 138,172 L 168,128 '
                                     'L 138,84 Z" fill="url(#ink)"/>')

# ---------------------------------------------------------------- tool icons
TOOLS = {}

TOOLS["washer"] = tile("tileBgCool",
                       '<path d="M 74,120 L 150,96 L 162,124 L 86,148 Z" fill="url(#ink)"/>'
                       '<path d="M 150,100 L 196,86 L 202,102 L 156,116 Z" fill="url(#steel)"/>'
                       '<rect x="84" y="146" width="26" height="46" rx="10" fill="#39434c" '
                       'transform="rotate(16 97 168)"/>'
                       '<path d="M 120,150 Q 140,190 96,206" stroke="#39434c" stroke-width="10" fill="none"/>'
                       '<circle cx="206" cy="90" r="8" fill="#9fe9ff"/>'
                       '<circle cx="220" cy="74" r="5" fill="#9fe9ff" opacity="0.8"/>')

TOOLS["vacuum"] = tile("tileBgCool",
                       '<path d="M 108,60 L 132,60 L 146,150 L 94,150 Z" fill="url(#steel)"/>'
                       '<path d="M 90,150 L 150,150 L 166,196 L 74,196 Z" fill="url(#ink)"/>'
                       '<rect x="76" y="186" width="88" height="16" rx="8" fill="#0d1418"/>'
                       '<path d="M 130,72 Q 190,96 186,170" stroke="#4b5a66" stroke-width="12" fill="none"/>'
                       '<circle cx="186" cy="176" r="12" fill="#4b5a66"/>')

TOOLS["sponge"] = tile("tileBg",
                       '<rect x="58" y="104" width="140" height="76" rx="26" fill="#ffd77a"/>'
                       '<rect x="58" y="104" width="140" height="40" rx="20" fill="#ffe9ad"/>'
                       '<g fill="#e0a52f" opacity="0.8"><circle cx="88" cy="150" r="7"/>'
                       '<circle cx="116" cy="160" r="5"/><circle cx="150" cy="148" r="7"/>'
                       '<circle cx="176" cy="162" r="5"/><circle cx="104" cy="128" r="4"/>'
                       '<circle cx="166" cy="126" r="4"/></g>'
                       '<g fill="#ffffff" opacity="0.55"><circle cx="76" cy="172" r="8"/>'
                       '<circle cx="94" cy="180" r="6"/><circle cx="118" cy="182" r="7"/>'
                       '<circle cx="146" cy="178" r="6"/><circle cx="170" cy="180" r="7"/></g>')

TOOLS["brush"] = tile("tileBg",
                      '<rect x="70" y="70" width="116" height="50" rx="24" fill="url(#red)" '
                      'transform="rotate(-18 128 96)"/>'
                      '<rect x="76" y="112" width="104" height="34" rx="10" fill="#c3ced6" '
                      'transform="rotate(-18 128 128)"/>'
                      '<g fill="#8fd8e8" transform="rotate(-18 128 128)">'
                      + "".join(f'<rect x="{80 + i * 13}" y="140" width="9" height="48" rx="4"/>'
                                for i in range(8)) + '</g>')

TOOLS["polish"] = tile("tileBg",
                       '<rect x="92" y="86" width="72" height="112" rx="20" fill="url(#teal)"/>'
                       '<rect x="104" y="66" width="48" height="26" rx="10" fill="url(#ink)"/>'
                       '<rect x="112" y="58" width="32" height="14" rx="7" fill="#39434c"/>'
                       '<rect x="104" y="110" width="48" height="52" rx="10" fill="#eafcff" opacity="0.8"/>'
                       '<path d="M 128,120 L 132,134 L 146,138 L 132,142 L 128,156 L 124,142 L 110,138 '
                       'L 124,134 Z" fill="#2c9d94"/>')

TOOLS["foam"] = tile("tileBgCool",
                     '<rect x="86" y="92" width="84" height="112" rx="22" fill="url(#steel)"/>'
                     '<rect x="100" y="70" width="56" height="26" rx="8" fill="url(#ink)"/>'
                     '<path d="M 152,112 L 196,96" stroke="url(#ink)" stroke-width="12" stroke-linecap="round"/>'
                     '<g fill="#ffffff" opacity="0.95"><circle cx="204" cy="82" r="16"/>'
                     '<circle cx="222" cy="66" r="10"/><circle cx="188" cy="60" r="9"/>'
                     '<circle cx="212" cy="44" r="7"/></g>'
                     '<g fill="#cdeffa" opacity="0.9"><circle cx="200" cy="96" r="7"/>'
                     '<circle cx="228" cy="88" r="5"/></g>'
                     '<rect x="98" y="130" width="60" height="34" rx="10" fill="#8fe0f2" opacity="0.55"/>')

TOOLS["rust"] = tile("tileBgCool",
                     '<rect x="94" y="92" width="68" height="104" rx="16" fill="url(#red)"/>'
                     '<rect x="108" y="70" width="40" height="24" rx="8" fill="url(#ink)"/>'
                     '<path d="M 162,104 L 190,92 L 202,104 L 174,116 Z" fill="#39434c"/>'
                     '<g fill="#ffd15c" opacity="0.9"><circle cx="206" cy="86" r="6"/>'
                     '<circle cx="220" cy="72" r="4"/></g>'
                     '<rect x="108" y="128" width="40" height="40" rx="8" fill="#fff5e0" opacity="0.75"/>')

TOOLS["wrench"] = tile("tileBgCool",
                       '<path d="M 74,182 L 150,106 A 30,30 0 1 1 176,132 L 100,208 Z" fill="url(#steel)" '
                       'stroke="#7d8d99" stroke-width="4"/>'
                       '<circle cx="164" cy="102" r="18" fill="#cfe6f2"/>')

TOOLS["hand"] = tile("tileBg",
                     '<path d="M 96,196 L 92,132 Q 90,118 102,118 Q 114,118 116,132 L 118,150 '
                     'L 118,90 Q 118,74 132,74 Q 146,74 146,90 L 146,150 L 150,96 Q 152,82 165,84 '
                     'Q 176,86 174,102 L 168,154 Q 164,196 130,198 Z" fill="#ffd9b8" '
                     'stroke="#d2a181" stroke-width="4"/>'
                     '<path d="M 132,74 Q 146,74 146,90 L 142,108 L 136,90 Z" fill="#eab894"/>')

TOOLS["trash"] = tile("tileBg",
                      '<path d="M 96,96 Q 128,80 160,96 L 176,200 L 80,200 Z" fill="#22282e"/>'
                      '<path d="M 100,92 Q 128,74 156,92 L 152,104 Q 128,92 104,104 Z" fill="#3a434c"/>'
                      '<path d="M 112,72 Q 128,58 144,72 Q 138,84 128,84 Q 118,84 112,72 Z" fill="#1a2026"/>'
                      '<path d="M 106,120 Q 116,132 108,160" stroke="#5b6873" stroke-width="8" '
                      'fill="none" stroke-linecap="round" opacity="0.7"/>')

TOOLS["cloth"] = tile("tileBg",
                      '<path d="M 74,104 Q 128,84 182,104 L 176,178 Q 128,198 80,178 Z" fill="#8fd8e8"/>'
                      '<path d="M 80,132 Q 128,150 176,132" stroke="#5cb9cf" stroke-width="8" fill="none"/>'
                      '<path d="M 84,116 Q 128,132 172,116" stroke="#ffffff" stroke-width="6" '
                      'fill="none" opacity="0.7"/>')

# ---------------------------------------------------------------- garbage props
PLAIN_STAR = ('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'
              + GLYPH_DEFS +
              '<path d="M 128,24 L 158,98 L 236,106 L 178,158 L 195,238 L 128,200 L 61,238 '
              'L 78,158 L 20,106 L 98,98 Z" fill="url(#accent)" stroke="#b06f10" stroke-width="6"/>'
              '</svg>')
PLAIN_STAR_EMPTY = ('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'
                    + GLYPH_DEFS +
                    '<path d="M 128,24 L 158,98 L 236,106 L 178,158 L 195,238 L 128,200 L 61,238 '
                    'L 78,158 L 20,106 L 98,98 Z" fill="#26333c" stroke="#77899a" stroke-width="6"/>'
                    '</svg>')
PLAIN_COIN = ('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'
              + GLYPH_DEFS +
              '<circle cx="128" cy="128" r="104" fill="#f0a91d" stroke="#b8780a" stroke-width="8"/>'
              '<circle cx="128" cy="128" r="80" fill="#ffcf4b"/>'
              '<path d="M 128,72 L 146,116 L 194,120 L 157,150 L 168,198 L 128,172 L 88,198 '
              'L 99,150 L 62,120 L 110,116 Z" fill="#d98f0e"/>'
              '<path d="M 66,92 Q 88,48 132,40" stroke="#fff6d0" stroke-width="14" fill="none" '
              'stroke-linecap="round" opacity="0.8"/></svg>')
PLAIN_LOCK = ('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'
              + GLYPH_DEFS +
              '<path d="M 92,116 L 92,88 A 36,36 0 0 1 164,88 L 164,116" stroke="#a8bcc8" '
              'stroke-width="20" fill="none" stroke-linecap="round"/>'
              '<rect x="70" y="114" width="116" height="94" rx="24" fill="#77899a"/>'
              '<circle cx="128" cy="152" r="13" fill="#28343d"/>'
              '<rect x="121" y="158" width="14" height="28" rx="7" fill="#28343d"/></svg>')
PLAIN_LOCKED_TRASH = PLAIN_LOCK

TRASH = {}
TRASH["bag"] = ('<path d="M 40,64 Q 100,44 160,64 L 176,180 Q 100,200 24,180 Z" fill="#1d2328"/>'
                '<path d="M 44,62 Q 100,42 156,62 L 150,78 Q 100,62 50,78 Z" fill="#333b42"/>'
                '<path d="M 66,34 Q 100,14 134,34 Q 126,54 100,54 Q 74,54 66,34 Z" fill="#11161a"/>'
                '<path d="M 52,92 Q 62,120 54,168" stroke="#5a6672" stroke-width="10" fill="none" '
                'stroke-linecap="round" opacity="0.75"/>'
                '<path d="M 120,100 Q 130,130 122,164" stroke="#5a6672" stroke-width="6" fill="none" '
                'stroke-linecap="round" opacity="0.5"/>')
TRASH["bottle"] = ('<path d="M 82,54 L 118,54 L 118,72 L 134,96 L 134,178 Q 100,190 66,178 '
                   'L 66,96 L 82,72 Z" fill="#3f9c6a"/>'
                   '<path d="M 82,54 L 118,54 L 118,66 L 82,66 Z" fill="#2c6f4c"/>'
                   '<rect x="78" y="40" width="44" height="18" rx="6" fill="#d8e6ee"/>'
                   '<path d="M 80,112 L 80,168" stroke="#9ce0b6" stroke-width="9" stroke-linecap="round" '
                   'opacity="0.7"/>'
                   '<rect x="74" y="124" width="52" height="26" rx="4" fill="#f4e6c8" opacity="0.9"/>')
TRASH["can"] = ('<path d="M 74,60 L 126,60 L 130,180 Q 100,188 70,180 Z" fill="#cf3a26"/>'
                '<path d="M 74,60 L 126,60 L 127,84 L 73,84 Z" fill="#e2553f"/>'
                '<ellipse cx="100" cy="60" rx="26" ry="9" fill="#c3ced6"/>'
                '<ellipse cx="100" cy="58" rx="18" ry="6" fill="#8d99a3"/>'
                '<rect x="74" y="108" width="54" height="20" fill="#f4e6c8" opacity="0.9"/>'
                '<path d="M 82,64 L 82,174" stroke="#ffffff" stroke-width="7" opacity="0.35"/>')
TRASH["box"] = ('<path d="M 36,86 L 100,64 L 164,86 L 164,164 L 100,186 L 36,164 Z" fill="#c99a5c"/>'
                '<path d="M 36,86 L 100,108 L 164,86 L 100,64 Z" fill="#e3b678"/>'
                '<path d="M 100,108 L 100,186" stroke="#a97c42" stroke-width="4"/>'
                '<path d="M 60,76 L 128,60" stroke="#a97c42" stroke-width="8" opacity="0.6"/>'
                '<rect x="108" y="120" width="40" height="30" rx="4" fill="#f4e6c8" opacity="0.85"/>')
TRASH["tire"] = ('<circle cx="100" cy="104" r="74" fill="#1a1f23"/>'
                 '<circle cx="100" cy="104" r="74" fill="none" stroke="#2c343a" stroke-width="10"/>'
                 '<circle cx="100" cy="104" r="40" fill="#8d99a3"/>'
                 '<circle cx="100" cy="104" r="26" fill="#5b6873"/>'
                 '<g fill="#39434c">' + "".join(f'<rect x="94" y="60" width="12" height="20" rx="4" '
                                                f'transform="rotate({a} 100 104)"/>'
                                                for a in range(0, 360, 45)) + '</g>')
TRASH["rag"] = ('<path d="M 44,96 Q 76,64 108,86 Q 140,64 168,92 Q 184,132 156,156 '
                'Q 128,184 96,160 Q 58,170 44,132 Z" fill="#c3ced6"/>'
                '<path d="M 62,110 Q 92,132 122,110 Q 148,92 160,116" stroke="#9aa7b0" '
                'stroke-width="9" fill="none"/>'
                '<path d="M 70,140 Q 100,158 134,136" stroke="#dfe8ee" stroke-width="7" fill="none"/>')
TRASH["cup"] = ('<path d="M 66,66 L 134,66 L 122,184 L 78,184 Z" fill="#f4f1e6"/>'
                '<path d="M 66,66 L 134,66 L 131,92 L 69,92 Z" fill="#e2553f"/>'
                '<path d="M 62,58 L 138,58 L 136,72 L 64,72 Z" fill="#d8d2bd"/>'
                '<rect x="76" y="104" width="48" height="44" rx="6" fill="#c99a5c" opacity="0.9"/>')

BIN = ('<svg xmlns="http://www.w3.org/2000/svg" width="320" height="320" viewBox="0 0 320 320">'
       + TILE_DEFS +
       '<defs><linearGradient id="binG" x1="0" y1="0" x2="0" y2="1">'
       '<stop offset="0" stop-color="#e8c88e"/><stop offset="1" stop-color="#b98a4e"/></linearGradient>'
       '<linearGradient id="linerG" x1="0" y1="0" x2="0" y2="1">'
       '<stop offset="0" stop-color="#3a434c"/><stop offset="1" stop-color="#141a1f"/></linearGradient></defs>'
       '<path d="M 74,150 L 246,150 L 232,300 L 88,300 Z" fill="url(#binG)"/>'
       '<path d="M 74,150 L 246,150 L 244,168 L 76,168 Z" fill="#f4e0bb" opacity="0.7"/>'
       '<g stroke="#a5783d" stroke-width="4" opacity="0.7"><path d="M 96,172 L 100,296"/>'
       '<path d="M 124,172 L 126,296"/><path d="M 152,172 L 152,296"/>'
       '<path d="M 180,172 L 178,296"/><path d="M 208,172 L 204,296"/></g>'
       '<path d="M 60,120 Q 160,86 260,120 L 250,168 Q 160,140 70,168 Z" fill="url(#linerG)"/>'
       '<path d="M 60,120 Q 160,86 260,120 L 256,136 Q 160,106 64,136 Z" fill="#4d5964" opacity="0.9"/>'
       '<path d="M 84,134 Q 130,120 150,150" stroke="#6b7a86" stroke-width="6" fill="none" opacity="0.8"/>'
       '<path d="M 200,126 Q 230,134 240,156" stroke="#6b7a86" stroke-width="6" fill="none" opacity="0.7"/>'
       '</svg>')

LOGO_EMBLEM = ('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'
               '<defs><linearGradient id="acc" x1="0" y1="0" x2="0" y2="1">'
               '<stop offset="0" stop-color="#ffe08a"/><stop offset="1" stop-color="#f0921e"/></linearGradient></defs>'
               '<path d="M 128,18 L 222,86 L 222,178 L 128,246 L 34,178 L 34,86 Z" fill="url(#acc)"/>'
               '<path d="M 128,44 L 198,98 L 198,166 L 128,220 L 58,166 L 58,98 Z" fill="#0d1c22"/>'
               '<path d="M 128,86 L 145,124 L 186,130 L 155,158 L 164,200 L 128,178 L 92,200 L 101,158 '
               'L 70,130 L 111,124 Z" fill="url(#acc)"/></svg>')

LOGO = ('<svg xmlns="http://www.w3.org/2000/svg" width="720" height="320" viewBox="0 0 720 320">'
        '<defs><linearGradient id="lg" x1="0" y1="0" x2="0" y2="1">'
        '<stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#bfe9f5"/></linearGradient>'
        '<linearGradient id="acc" x1="0" y1="0" x2="0" y2="1">'
        '<stop offset="0" stop-color="#ffd15c"/><stop offset="1" stop-color="#f59a26"/></linearGradient></defs>'
        '<g transform="translate(60,60)">'
        '<path d="M 100,10 L 178,58 L 178,138 L 100,186 L 22,138 L 22,58 Z" fill="url(#acc)"/>'
        '<path d="M 100,34 L 156,68 L 156,128 L 100,162 L 44,128 L 44,68 Z" fill="#0f1b21"/>'
        '<path d="M 100,54 L 112,84 L 144,90 L 120,112 L 126,144 L 100,128 L 74,144 L 80,112 '
        'L 56,90 L 88,84 Z" fill="url(#acc)"/></g>'
        '<g font-family="Poppins" font-weight="800" fill="url(#lg)">'
        '<text x="290" y="122" font-size="76" letter-spacing="2">RESTORE</text>'
        '<text x="292" y="182" font-size="52" letter-spacing="10" fill="url(#acc)">BAY</text>'
        '<text x="292" y="222" font-size="22" letter-spacing="3" fill="#9fc6d4">DETAIL MASTER</text>'
        '</g></svg>')

SPLASH = ('<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">'
          '<rect width="512" height="512" fill="#0a1418"/>'
          '<g transform="translate(256,240)">'
          '<path d="M 0,-150 L 118,-70 L 118,74 L 0,154 L -118,74 L -118,-70 Z" fill="#f59a26"/>'
          '<path d="M 0,-124 L 94,-58 L 94,62 L 0,128 L -94,62 L -94,-58 Z" fill="#0f1b21"/>'
          '<path d="M 0,-84 L 18,-36 L 68,-26 L 32,8 L 42,58 L 0,34 L -42,58 L -32,8 '
          'L -68,-26 L -18,-36 Z" fill="#ffd15c"/></g>'
          '<text x="256" y="440" font-family="Poppins" font-weight="700" font-size="34" '
          'text-anchor="middle" fill="#bfe9f5" letter-spacing="6">RESTORE BAY</text></svg>')

APP_ICON = ('<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">'
            '<defs><linearGradient id="bg" x1="0" y1="0" x2="0.4" y2="1">'
            '<stop offset="0" stop-color="#1f7f8f"/><stop offset="1" stop-color="#0a1a20"/></linearGradient>'
            '<linearGradient id="acc" x1="0" y1="0" x2="0" y2="1">'
            '<stop offset="0" stop-color="#ffe08a"/><stop offset="1" stop-color="#f0921e"/></linearGradient></defs>'
            '<rect width="512" height="512" rx="112" fill="url(#bg)"/>'
            '<circle cx="150" cy="120" r="130" fill="#ffffff" opacity="0.07"/>'
            '<g transform="translate(256,236)">'
            '<path d="M 0,-150 L 118,-70 L 118,74 L 0,154 L -118,74 L -118,-70 Z" fill="url(#acc)"/>'
            '<path d="M 0,-124 L 94,-58 L 94,62 L 0,128 L -94,62 L -94,-58 Z" fill="#0d1c22"/>'
            '<path d="M 0,-84 L 18,-36 L 68,-26 L 32,8 L 42,58 L 0,34 L -42,58 L -32,8 '
            'L -68,-26 L -18,-36 Z" fill="url(#acc)"/></g>'
            '<text x="256" y="452" font-family="Poppins" font-weight="700" font-size="38" '
            'text-anchor="middle" fill="#cdeef8" letter-spacing="5">RESTORE BAY</text></svg>')


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(OG, exist_ok=True)
    for name, svg in ICONS.items():
        open(os.path.join(OUT, f"ic_{name}.svg"), "w").write(svg)
        body = svg.split('opacity="0.30"/>', 1)[-1].rsplit("</svg>", 1)[0]
        open(os.path.join(OUT, f"glyph_{name}.svg"), "w").write(glyph(body))
    for name, svg in TOOLS.items():
        open(os.path.join(OUT, f"tool_{name}.svg"), "w").write(svg)
    for name, inner in TRASH.items():
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="200" height="200" '
               f'viewBox="0 0 200 200">' + TILE_DEFS + inner + '</svg>')
        open(os.path.join(OG, f"trash_{name}.svg"), "w").write(svg)
    open(os.path.join(OUT, "bin.svg"), "w").write(BIN)
    open(os.path.join(OUT, "glyph_star.svg"), "w").write(PLAIN_STAR)
    open(os.path.join(OUT, "glyph_star_empty.svg"), "w").write(PLAIN_STAR_EMPTY)
    open(os.path.join(OUT, "glyph_coin.svg"), "w").write(PLAIN_COIN)
    open(os.path.join(OUT, "glyph_lock.svg"), "w").write(PLAIN_LOCK)
    open(os.path.join(OUT, "logo.svg"), "w").write(LOGO)
    open(os.path.join(OUT, "logo_emblem.svg"), "w").write(LOGO_EMBLEM)
    open(os.path.join(OUT, "splash.svg"), "w").write(SPLASH)
    open(os.path.join(OUT, "app_icon.svg"), "w").write(APP_ICON)
    open(os.path.join(os.path.dirname(__file__), "..", "icon.svg"), "w").write(APP_ICON)
    print("ui art:", len(ICONS), "icons,", len(TOOLS), "tools,", len(TRASH), "props")


if __name__ == "__main__":
    main()
