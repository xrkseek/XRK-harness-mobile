#!/usr/bin/env python3
"""Generates lib/ui/shell/brand_glyph.g.dart from the XRK Plan A mark + seasonal hat.

Run from app/:

    python tool/make_brand_mark.py

Masters: same path data as packages/client/ui-primitives brand-mark-paths.tsx /
apps/web/public/logo-mark.svg / brand/master/logo-mark.svg. Pure Python, no deps.
"""
from __future__ import annotations

import math
import os
import re
import sys

APP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(APP, 'lib', 'ui', 'shell', 'brand_glyph.g.dart')

NUM = re.compile(r'[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?')

# Plan A Bezier petals (logo-mark.svg / BrandMark) — four closed lobes.
PETALS = (
    'M 170.31 196.42 C 143.77 155.79, 121.17 109.52, 86.44 85.2 C 66.08 70.94, 38.54 75.16, 24.91 94.61 '
    'C 11.29 114.06, 16.75 141.39, 37.11 155.64 C 71.84 179.96, 123.05 185.37, 170.31 196.42 Z '
    'M 177.69 196.42 C 224.95 185.37, 276.16 179.96, 310.89 155.64 C 331.25 141.39, 336.71 114.06, 323.09 94.61 '
    'C 309.46 75.16, 281.92 70.94, 261.56 85.2 C 226.83 109.52, 204.23 155.79, 177.69 196.42 Z '
    'M 170.6 201.95 C 128.92 215.93, 83.03 225.08, 54.17 250.16 C 36.25 265.74, 33.47 291.89, 47.96 308.56 '
    'C 62.46 325.23, 88.73 326.12, 106.66 310.54 C 135.52 285.45, 150.96 241.29, 170.6 201.95 Z '
    'M 177.4 201.95 C 197.04 241.29, 212.48 285.45, 241.34 310.54 C 259.27 326.12, 285.54 325.23, 300.04 308.56 '
    'C 314.53 291.89, 311.75 265.74, 293.83 250.16 C 264.97 225.08, 219.08 215.93, 177.4 201.95 Z'
)

CROWN = (
    'M 174 172 C 188.49 133.92, 208.5 95.84, 208.5 60 C 208.5 40.67, 193.05 25, 174 25 '
    'C 154.95 25, 139.5 40.67, 139.5 60 C 139.5 95.84, 159.51 133.92, 174 172 Z'
)

# Velvet Santa hat — local coords; baked through translate(175,46) rotate(18°) below.
HAT_SHADOW = 'M -31 7 C -12 3, 12 3, 31 7 C 33 7.5, 32 10.5, 28 10.5 C 10 6.5, -10 6.5, -28 10.5 C -32 10.5, -33 7.5, -31 7 Z'
HAT_RED = (
    'M -33 -2 C -31 -25, -12 -41, 11 -39 C 34 -37, 50 -21, 58 -1 C 52 1, 46 1, 41 0 '
    'C 35 -12, 26 -18, 14 -18 C 20 -12, 25 -6, 30 -1 Z'
)
HAT_DEEP = 'M 14 -18 C 26 -18, 35 -12, 41 0 L 30 -1 C 25 -6, 20 -12, 14 -18 Z'
HAT_HI = (
    'M -23 -9 C -20 -24, -6 -33, 11 -33 C 19 -33, 26 -30, 32 -25 '
    'C 24 -28, 16 -29, 9 -28 C -7 -26, -16 -18, -20 -7 Z'
)
HAT_FUR = (
    'M -38 -2.5 C -43 -1.5, -45.5 2.5, -43.5 6.8 C -41.5 10.8, -36.5 11.5, -31 9.8 '
    'C -23 8.2, -13 6.8, 0 6.8 C 13 6.8, 23 8.2, 31 9.8 C 36.5 11.5, 41.5 10.8, 43.5 6.8 '
    'C 45.5 2.5, 43 -1.5, 38 -2.5 C 25 -5.8, 13 -7.2, 0 -7.2 C -13 -7.2, -25 -5.8, -38 -2.5 Z'
)
HAT_FUR_SHADE = (
    'M -41.5 6.2 C -38 9.2, -33.5 9.2, -29 8.0 C -21 6.2, -11 5.0, 0 5.0 '
    'C 11 5.0, 21 6.2, 29 8.0 C 33.5 9.2, 38 9.2, 41.5 6.2 C 40.5 9.8, 36.2 10.8, 31 9.4 '
    'C 23 7.8, 13 6.4, 0 6.4 C -13 6.4, -23 7.8, -31 9.4 C -36.2 10.8, -40.5 9.8, -41.5 6.2 Z'
)
# Pom local centre / radius (SVG circle cx=57 cy=3.5 r=12).
HAT_POM = (57.0, 3.5, 12.0)

HAT_TX = 175.0
HAT_TY = 46.0
HAT_DEG = 18.0


def tokenize(d: str):
    out = []
    i = 0
    while i < len(d):
        c = d[i]
        if c in 'MmCcLlHhVvQqTtSsAaZz':
            out.append(c)
            i += 1
        elif c in ', \t\n\r':
            i += 1
        else:
            m = NUM.match(d, i)
            if not m:
                raise ValueError(repr(d[i:i + 20]))
            out.append(float(m.group()))
            i = m.end()
    return out


def expand(d: str):
    toks = tokenize(d)
    cmds = []
    i = 0
    cx = cy = sx = sy = 0.0

    def take(n):
        nonlocal i
        vals = toks[i:i + n]
        i += n
        return vals

    while i < len(toks):
        cmd = toks[i]
        if not isinstance(cmd, str):
            raise ValueError(f'expected cmd at {i}: {cmd}')
        i += 1
        if cmd == 'M':
            x, y = take(2)
            cx, cy = x, y
            sx, sy = x, y
            cmds.append(('M', x, y))
            while i < len(toks) and not isinstance(toks[i], str):
                x, y = take(2)
                cx, cy = x, y
                cmds.append(('L', x, y))
        elif cmd == 'm':
            dx, dy = take(2)
            cx, cy = cx + dx, cy + dy
            sx, sy = cx, cy
            cmds.append(('M', cx, cy))
            while i < len(toks) and not isinstance(toks[i], str):
                dx, dy = take(2)
                cx, cy = cx + dx, cy + dy
                cmds.append(('L', cx, cy))
        elif cmd == 'C':
            while i < len(toks) and not isinstance(toks[i], str):
                a, b, c, d_, e, f = take(6)
                cmds.append(('C', a, b, c, d_, e, f))
                cx, cy = e, f
        elif cmd == 'c':
            while i < len(toks) and not isinstance(toks[i], str):
                a, b, c, d_, e, f = take(6)
                cmds.append(('C', cx + a, cy + b, cx + c, cy + d_, cx + e, cy + f))
                cx, cy = cx + e, cy + f
        elif cmd == 'L':
            while i < len(toks) and not isinstance(toks[i], str):
                x, y = take(2)
                cmds.append(('L', x, y))
                cx, cy = x, y
        elif cmd == 'l':
            while i < len(toks) and not isinstance(toks[i], str):
                dx, dy = take(2)
                cx, cy = cx + dx, cy + dy
                cmds.append(('L', cx, cy))
        elif cmd == 'H':
            while i < len(toks) and not isinstance(toks[i], str):
                x, = take(1)
                cmds.append(('L', x, cy))
                cx = x
        elif cmd == 'h':
            while i < len(toks) and not isinstance(toks[i], str):
                dx, = take(1)
                cx += dx
                cmds.append(('L', cx, cy))
        elif cmd == 'V':
            while i < len(toks) and not isinstance(toks[i], str):
                y, = take(1)
                cmds.append(('L', cx, y))
                cy = y
        elif cmd == 'v':
            while i < len(toks) and not isinstance(toks[i], str):
                dy, = take(1)
                cy += dy
                cmds.append(('L', cx, cy))
        elif cmd in 'Zz':
            cmds.append(('Z',))
            cx, cy = sx, sy
        else:
            raise ValueError(f'unsupported {cmd}')
    return cmds


def hat_map(x: float, y: float) -> tuple[float, float]:
    rad = math.radians(HAT_DEG)
    c, s = math.cos(rad), math.sin(rad)
    return HAT_TX + c * x - s * y, HAT_TY + s * x + c * y


def map_cmds(cmds):
    out = []
    for c in cmds:
        if c[0] == 'M':
            x, y = hat_map(c[1], c[2])
            out.append(('M', x, y))
        elif c[0] == 'L':
            x, y = hat_map(c[1], c[2])
            out.append(('L', x, y))
        elif c[0] == 'C':
            pts = [hat_map(c[i], c[i + 1]) for i in range(1, 7, 2)]
            out.append(('C', pts[0][0], pts[0][1], pts[1][0], pts[1][1], pts[2][0], pts[2][1]))
        elif c[0] == 'Z':
            out.append(('Z',))
        else:
            raise ValueError(c[0])
    return out


def f(v: float) -> str:
    s = f'{v:.4f}'.rstrip('0').rstrip('.')
    return '0' if s in ('-0', '') else s


def dart_path(cmds, name: str) -> str:
    lines = [f'  static final Path {name} = Path()']
    for c in cmds:
        if c[0] == 'M':
            lines.append(f'    ..moveTo({f(c[1])}, {f(c[2])})')
        elif c[0] == 'L':
            lines.append(f'    ..lineTo({f(c[1])}, {f(c[2])})')
        elif c[0] == 'C':
            lines.append(
                f'    ..cubicTo({f(c[1])}, {f(c[2])}, {f(c[3])}, {f(c[4])}, {f(c[5])}, {f(c[6])})'
            )
        elif c[0] == 'Z':
            lines.append('    ..close()')
    return '\n'.join(lines) + ';'


def flatten(cmds, n=64):
    pts = []
    cur = None
    start = None
    for c in cmds:
        if c[0] == 'M':
            cur = (c[1], c[2])
            start = cur
            pts.append(cur)
        elif c[0] == 'L':
            cur = (c[1], c[2])
            pts.append(cur)
        elif c[0] == 'C':
            p0 = cur
            c1 = (c[1], c[2])
            c2 = (c[3], c[4])
            p3 = (c[5], c[6])
            for k in range(1, n + 1):
                t = k / n
                mt = 1 - t
                x = mt ** 3 * p0[0] + 3 * mt * mt * t * c1[0] + 3 * mt * t * t * c2[0] + t ** 3 * p3[0]
                y = mt ** 3 * p0[1] + 3 * mt * mt * t * c1[1] + 3 * mt * t * t * c2[1] + t ** 3 * p3[1]
                pts.append((x, y))
            cur = p3
        elif c[0] == 'Z' and start is not None:
            pts.append(start)
    return pts


def area_centroid(poly):
    a = cx = cy = 0.0
    for (x0, y0), (x1, y1) in zip(poly, poly[1:] + poly[:1]):
        k = x0 * y1 - x1 * y0
        a += k
        cx += (x0 + x1) * k
        cy += (y0 + y1) * k
    a /= 2
    if abs(a) < 1e-12:
        return 0.0, poly[0][0], poly[0][1]
    return a, cx / (6 * a), cy / (6 * a)


def split_subpaths(cmds):
    subs = []
    cur = []
    for c in cmds:
        if c[0] == 'M' and cur:
            subs.append(cur)
            cur = [c]
        else:
            cur.append(c)
    if cur:
        subs.append(cur)
    return subs


def main():
    petals = expand(PETALS)
    crown = expand(CROWN)
    hat_parts = {
        'hatShadow': map_cmds(expand(HAT_SHADOW)),
        'hatRed': map_cmds(expand(HAT_RED)),
        'hatDeep': map_cmds(expand(HAT_DEEP)),
        'hatHi': map_cmds(expand(HAT_HI)),
        'hatFur': map_cmds(expand(HAT_FUR)),
        'hatFurShade': map_cmds(expand(HAT_FUR_SHADE)),
    }
    pom_c = hat_map(HAT_POM[0], HAT_POM[1])
    # Approximate radius under rotation (uniform scale 1).
    pom_r = HAT_POM[2]

    tot = cx = cy = 0.0
    xs = []
    ys = []
    for sub in split_subpaths(petals) + [crown] + list(hat_parts.values()):
        pts = flatten(sub)
        if not pts:
            continue
        xs += [p[0] for p in pts]
        ys += [p[1] for p in pts]
        a, x, y = area_centroid(pts)
        tot += a
        cx += a * x
        cy += a * y
    xs += [pom_c[0] - pom_r, pom_c[0] + pom_r]
    ys += [pom_c[1] - pom_r, pom_c[1] + pom_r]
    if abs(tot) < 1e-12:
        sys.exit('empty ink')
    cx, cy = cx / tot, cy / tot
    box = (min(xs), min(ys), max(xs), max(ys))
    w, h = box[2] - box[0], box[3] - box[1]

    hat_blocks = '\n\n'.join(dart_path(cmds, name) for name, cmds in hat_parts.items())
    pom_block = (
        f'  /// Santa pom (absolute after hat transform).\n'
        f'  static final Path hatPom = Path()\n'
        f'    ..addOval(Rect.fromCircle(center: const Offset({f(pom_c[0])}, {f(pom_c[1])}), radius: {f(pom_r)}));'
    )

    out = f'''// GENERATED by tool/make_brand_mark.py from the XRK Plan A mark + seasonal hat
// (same geometry as apps/web BrandMark / brand/master/logo-mark.svg). Do not edit
// by hand; change the masters and re-run the tool.
//
// The XRK sunflower mark in the 348 design grid (scaled into the launcher's
// 108 grid by BrandMark / Android adaptive mipmaps).

// dart format off
import 'dart:ui' as ui;
import 'dart:ui' show Color, Offset, Path, Rect, Shader, Radius, RRect;

/// Paths, fills and measurements of the brand glyph (see `brand_mark.dart`).
abstract final class BrandGlyph {{
  /// Design grid of the petal masters.
  static const grid = 348.0;

  /// The glyph's ink box in the design grid (petals + crown + hat).
  static const box = Rect.fromLTRB({f(box[0])}, {f(box[1])}, {f(box[2])}, {f(box[3])});

  /// Width / height of [box].
  static const aspect = {w / h:.6f};

  /// Visual centre: area centroid of the ink, in the design grid.
  static const centroid = Offset({f(cx)}, {f(cy)});

  /// The tile: the 72-unit visible square of the launcher icon (108 grid).
  static const tileBox = Rect.fromLTWH(18, 18, 72, 72);

  /// Side petals (cream / currentColor).
{dart_path(petals, 'petals')}

  /// Crown petal (amber accent).
{dart_path(crown, 'crown')}

  /// Seasonal velvet Santa hat (absolute coords after translate+rotate).
{hat_blocks}

{pom_block}

  /// Rounded plate behind the mark on a tile.
  static final Path tile = Path()
    ..addRRect(RRect.fromRectAndRadius(tileBox, const Radius.circular(16)));

  static final Shader tileFill = ui.Gradient.linear(
    const Offset(18, 18),
    const Offset(90, 90),
    const [Color(0xFF141414), Color(0xFF2A2A2A)],
  );

  static const Color petalsLight = Color(0xFFE8E8E6);
  static const Color petalsDark = Color(0xFFE8E8E6);
  static const Color crownAccent = Color(0xFFEAB039);
  static const Color hatRedFill = Color(0xFFD43C33);
  static const Color hatDeepFill = Color(0xFFA8261F);
  static const Color hatHiFill = Color(0xFFE6554B);
  static const Color hatFurFill = Color(0xFFFAF8F2);
  static const Color hatFurShadeFill = Color(0xFFE3DED1);
}}
'''
    with open(OUT, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(out)
    print(
        f'wrote {os.path.relpath(OUT, APP)}: box {box}, aspect {w / h:.4f}, '
        f'centroid ({cx:.3f}, {cy:.3f}) = ({(cx - box[0]) / w:.4f}, {(cy - box[1]) / h:.4f}) of the box'
    )


if __name__ == '__main__':
    main()
