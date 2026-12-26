#!/usr/bin/env python3
"""Draws the Kronii Hands font: python3 hands.py ~/.local/share/fonts/kronii/KroniiHands.ttf

Every glyph is a square with the clock centre in its middle, so labels in the same place stack up.
  U+100000 + 0..59  minute hand      U+100100 + 0..59  hour hand (one step = 12 minutes)
  U+100200 + 0..59  second hand      U+100300 numerals   U+100301 minute track   U+100302 hub
"""
import sys
from math import atan2, cos, hypot, pi, radians, sin
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

EM, C = 4000, 2000          # square size and centre
R = 1900                    # radius of the dial

def arc(cx, cy, r, a, b, n=28):
    return [(cx + r * cos(radians(a + (b - a) * i / n)), cy + r * sin(radians(a + (b - a) * i / n))) for i in range(n + 1)]

def stroke(points, w):
    """Outline of a round-ended line of half width w (one contour)."""
    left, right = [], []
    for i, (x, y) in enumerate(points):
        ax, ay = points[max(i - 1, 0)]; bx, by = points[min(i + 1, len(points) - 1)]
        d = hypot(bx - ax, by - ay) or 1
        nx, ny = -(by - ay) / d * w, (bx - ax) / d * w
        left.append((x + nx, y + ny)); right.append((x - nx, y - ny))
    def cap(p, q, c):
        a = atan2(p[1] - c[1], p[0] - c[0])
        return [(c[0] + w * cos(a - pi * k / 8), c[1] + w * sin(a - pi * k / 8)) for k in range(1, 8)]
    return left + cap(left[-1], right[-1], points[-1]) + right[::-1] + cap(right[0], left[0], points[0])

def circle(r, cx=0, cy=0, n=72, hole=False):
    p = [(cx + r * cos(-2 * pi * i / n), cy + r * sin(-2 * pi * i / n)) for i in range(n)]
    return p[::-1] if hole else p

def hand(wide=1.0):
    """The scrolled hand from the wallpaper, length 1 along +y."""
    half = [
        stroke(arc(.088, .285, .098, -128, 118), .0085),        # heart
        stroke([(0, .16), (.028, .208)], .0085),
        stroke(arc(.062, .325, .044, 60, 290), .0085),          # curl inside it
        stroke(arc(.050, .165, .030, 150, 330), .0075),         # thorns
        stroke(arc(.075, .432, .034, 170, 300), .0075),
        stroke([(.042, .372), (0, .43)], .0085),
    ]
    out = [[(x * wide, y) for x, y in c] for c in half]
    out += [[(-x * wide, y) for x, y in c][::-1] for c in half]
    out.append(stroke([(0, .05), (0, .16)], .0095))
    blade = []
    for i in range(33):
        s = i / 32
        blade.append((.060 * (1 - s) ** 1.7 * min(1, s / .06 + .25) + .0012, .42 + .58 * s))
    out.append([(-x * wide, y) for x, y in blade] + [(x * wide, y) for x, y in blade[::-1]])
    return out

def numeral(text):
    """Slab numerals like the ones behind her, height 1, centred. Thick and thin strokes."""
    w = [.36 if ch == 'I' else .86 for ch in text]; x = -sum(w) / 2; out = []
    def bar(x0, y0, x1, y1, t):
        d = hypot(x1 - x0, y1 - y0); nx, ny = -(y1 - y0) / d * t, (x1 - x0) / d * t
        out.append([(x0 + nx, y0 + ny), (x1 + nx, y1 + ny), (x1 - nx, y1 - ny), (x0 - nx, y0 - ny)])
    for ch, cw in zip(text, w):
        m, h = x + cw / 2, cw / 2 - .1
        if ch == 'I': bar(m, -.47, m, .47, .06)
        if ch == 'V': bar(m - h, .47, m, -.47, .06); bar(m, -.47, m + h, .47, .024)
        if ch == 'X': bar(m - h, .47, m + h, -.47, .06); bar(m - h, -.47, m + h, .47, .024)
        for y in ((.47,) if ch == 'V' else (.47, -.47)):
            for c in ((m,) if ch == 'I' else (m - h, m + h)):
                bar(c - .14, y, c + .14, y, .024)
        x += cw
    return out

def turn(contours, deg, scale=1, dy=0):
    a = radians(deg); out = []
    for c in contours:
        out.append([((x * scale) * cos(a) + (y * scale + dy) * sin(a), -(x * scale) * sin(a) + (y * scale + dy) * cos(a)) for x, y in c])
    return out

def glyph(contours, holes=()):
    pen = TTGlyphPen(None)
    def area(c): return sum(x0 * y1 - x1 * y0 for (x0, y0), (x1, y1) in zip(c, c[1:] + c[:1]))
    for group, sign in ((contours, -1), (holes, 1)):
        for c in group:
            if area(c) * sign < 0: c = c[::-1]           # solid shapes one way, holes the other
            p = [(round(x + C), round(y + C)) for x, y in c]
            p = [q for i, q in enumerate(p) if q != p[i - 1]]
            pen.moveTo(p[0]); [pen.lineTo(q) for q in p[1:]]; pen.closePath()
    return pen.glyph()

glyphs, cmap = {'.notdef': glyph([])}, {}
def add(code, name, contours, holes=()):
    glyphs[name] = glyph(contours, holes); cmap[code] = name

for i in range(60):
    minute = [[(x * 1480, y * 1480) for x, y in c] for c in hand() + [stroke([(0, -.05), (0, -.17)], .0095), circle(.02, 0, -.18, 24)]]
    hour = [[(x * 960, y * 960) for x, y in c] for c in hand(1.3)]
    second = [[(-9, -420), (-3.5, 1560), (3.5, 1560), (9, -420)], circle(34, 0, -330)]
    add(0x100000 + i, f'minute{i}', turn(minute, i * 6))
    add(0x100100 + i, f'hour{i}', turn(hour, i * 6))
    add(0x100200 + i, f'second{i}', turn(second, i * 6))
names = 'XII I II III IV V VI VII VIII IX X XI'.split()
add(0x100300, 'numerals', [c for i, n in enumerate(names) for c in turn(numeral(n), i * 30, 235, 1560)])
ticks = []
for i in range(60):
    w, a = (9, 1800) if i % 5 == 0 else (4.5, 1840)
    ticks += turn([[(-w, a), (-w, R - 8), (w, R - 8), (w, a)]], i * 6)
add(0x100301, 'track', ticks + [circle(R, n=180)], [circle(R - 9, n=180)])
add(0x100302, 'hub', [circle(88)], [circle(44)])

fb = FontBuilder(EM, isTTF=True)
fb.setupGlyphOrder(list(glyphs)); fb.setupCharacterMap(cmap); fb.setupGlyf(glyphs)
fb.setupHorizontalMetrics({n: (EM, fb.font['glyf'][n].xMin if hasattr(fb.font['glyf'][n], 'xMin') else 0) for n in glyphs})
fb.setupHorizontalHeader(ascent=EM, descent=0)
fb.setupNameTable({'familyName': 'Kronii Hands', 'styleName': 'Regular', 'fullName': 'Kronii Hands', 'psName': 'KroniiHands-Regular'})
fb.setupOS2(sTypoAscender=EM, sTypoDescender=0, sTypoLineGap=0, usWinAscent=EM, usWinDescent=0)
fb.setupPost(); fb.save(sys.argv[1])

# The launcher's selected row: a hand comes in from the right and points at the app
if len(sys.argv) > 2:
    w, h, length = 520, 44, 104
    d = ''.join('M' + 'L'.join(f'{w - 12 - y * length:.2f},{h / 2 + x * length:.2f}' for x, y in c) + 'Z' for c in hand() + [circle(.05)])
    open(sys.argv[2], 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}"><path fill="#d8ab62" d="{d}"/></svg>\n')
