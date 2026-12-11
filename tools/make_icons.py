"""Regenerate the artwork: python3 tools/make_icons.py (needs Pillow).

The compiler scales the in-app icons to each screen (drawables.xml). Watches with a launcher
icon larger than 40 pixels use the 70-pixel one, and monochrome screens white phone icons (monkey.jungle);
the 40-pixel launcher icon is drawn by hand."""
import math
import re

from PIL import Image, ImageDraw

SS = 16  # supersampling
BLUE = (0, 170, 255, 255)


def arc(cx, cy, r, a0, a1, n=48):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)),
             cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]


# Wind glyph of the launcher icon, on a 40-unit grid.
WIND = [
    [(5, 13)] + arc(21, 8.5, 4.5, 90, -170),
    [(4, 22)] + arc(31, 17.5, 4.5, 90, -170),
    [(7, 29)] + arc(24, 33.5, 4.5, -90, 170),
]
WIND_HALF_WIDTH = 1.7

# Material Icons "call" (Apache-2.0), 24-unit grid.
PHONE = ("M6.62 10.79c1.44 2.83 3.76 5.14 6.59 6.59l2.2-2.2c.27-.27.67-.36 1.02-.24 1.12.37 2.33.57 3.57.57"
         ".55 0 1 .45 1 1V20c0 .55-.45 1-1 1-9.39 0-17-7.61-17-17 0-.55.45-1 1-1h3.5c.55 0 1 .45 1 1 0 1.25"
         ".2 2.45.57 3.57.11.35.03.74-.25 1.02l-2.2 2.2z")


def wind(size):
    s = size * SS
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    k = s / 40
    r = WIND_HALF_WIDTH * k
    for path in WIND:
        pts = [(x * k, y * k) for x, y in path]
        d.line(pts, fill=BLUE, width=int(2 * r))
        for x, y in pts:
            d.ellipse([x - r, y - r, x + r, y + r], fill=BLUE)
    return im.resize((size, size), Image.LANCZOS)


def path_points(d, steps=24):
    """Flatten an SVG path made of M/L/H/V/C commands (absolute or relative)."""
    toks = re.findall(r"[A-Za-z]|-?\d*\.?\d+(?:e-?\d+)?", d)
    pts, i, cmd, cur = [], 0, None, (0.0, 0.0)

    def num():
        nonlocal i
        i += 1
        return float(toks[i - 1])

    while i < len(toks):
        if toks[i].isalpha():
            cmd = toks[i]
            i += 1
            if cmd in "Zz":
                continue
        rel = cmd.islower()
        c = cmd.upper()
        ox, oy = cur if rel else (0.0, 0.0)
        if c in "ML":
            cur = (ox + num(), oy + num())
            pts.append(cur)
            if c == "M":
                cmd = "l" if rel else "L"
        elif c == "H":
            cur = ((cur[0] if rel else 0) + num(), cur[1])
            pts.append(cur)
        elif c == "V":
            cur = (cur[0], (cur[1] if rel else 0) + num())
            pts.append(cur)
        elif c == "C":
            p0 = cur
            p1, p2, p3 = [(ox + num(), oy + num()) for _ in range(3)]
            for k in range(1, steps + 1):
                t = k / steps
                u = 1 - t
                pts.append((u**3 * p0[0] + 3*u*u*t * p1[0] + 3*u*t*t * p2[0] + t**3 * p3[0],
                            u**3 * p0[1] + 3*u*u*t * p1[1] + 3*u*t*t * p2[1] + t**3 * p3[1]))
            cur = p3
    return pts


def phone(size, color):
    s = size * SS
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    k = s / 24
    ImageDraw.Draw(im).polygon([(x * k, y * k) for x, y in path_points(PHONE)], fill=color)
    return im.resize((size, size), Image.LANCZOS)


def slashed(im):
    """The phone with a slash through it, for monochrome screens where colour cannot tell off from on."""
    s = im.size[0] * SS
    big = im.resize((s, s), Image.NEAREST)
    mask = Image.new("L", (s, s), 0)
    d = ImageDraw.Draw(mask)
    d.line([(s * 0.9, s * 0.1), (s * 0.1, s * 0.9)], fill=255, width=int(s * 0.2))
    big.paste((0, 0, 0, 0), mask=mask)
    ImageDraw.Draw(big).line([(s * 0.88, s * 0.12), (s * 0.12, s * 0.88)], fill=(255, 255, 255, 255), width=int(s * 0.08))
    return big.resize(im.size, Image.LANCZOS)


def quantize(im):
    """Hard alpha and the 64-colour palette of MIP displays."""
    def q(c):
        return min((0, 85, 170, 255), key=lambda v: abs(v - c))

    px = im.load()
    for y in range(im.size[1]):
        for x in range(im.size[0]):
            r, g, b, a = px[x, y]
            px[x, y] = (q(r), q(g), q(b), 255) if a >= 110 else (0, 0, 0, 0)
    return im


quantize(wind(70)).save("resources-large-icon/drawables/launcher_icon.png")
quantize(wind(112)).save("resources/drawables/activity_icon.png")
quantize(phone(44, (0, 255, 0, 255))).save("resources/drawables/phone_on.png")
quantize(phone(44, (170, 170, 170, 255))).save("resources/drawables/phone_off.png")
# Monochrome screens (Instinct): white, and slashed when the phone is not connected.
quantize(phone(44, (255, 255, 255, 255))).save("resources-mono/drawables/phone_on.png")
quantize(slashed(phone(44, (255, 255, 255, 255)))).save("resources-mono/drawables/phone_off.png")
