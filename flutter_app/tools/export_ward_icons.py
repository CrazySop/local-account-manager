"""Rebuild original Ward artwork into a NEW staging directory, never in-place.

Developer-side tools only: Python 3.11, Pillow, PySide6, fontTools. The Flutter
app ships only the original outlines/raster assets, not these build tools.
"""
import argparse
import io
import json
import struct
import xml.etree.ElementTree as ET
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.qtPen import QtPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path
from PIL import Image
from PySide6.QtCore import QByteArray, QPointF, Qt
from PySide6.QtGui import QImage, QPainter, QPainterPath, QPainterPathStroker, QTransform
from PySide6.QtSvg import QSvgRenderer


APP = Path(__file__).resolve().parents[1]
BRAND = APP / "assets/brand"
SVG = "{http://www.w3.org/2000/svg}"
ET.register_namespace("", SVG[1:-1])


def destination(root, relative):
    p = root / relative
    p.parent.mkdir(parents=True, exist_ok=True)
    return p


def badge(size, carrier="tile"):
    root = ET.parse(BRAND / "ward-key.svg").getroot()
    elements = {e.get("id"): e for e in root.iter() if e.get("id")}
    tile, key = elements["tile"], elements["key"]
    if size <= 24:
        for n in ("body", "bit"):
            elements[n].set("d", elements["micro-" + n].get("d"))
        key.set("transform", "translate(-4 -4) scale(1.08) " + key.get("transform"))
        tile.remove(tile[1])
    if carrier == "opaque":
        tile.clear()
        ET.SubElement(tile, SVG + "rect", dict(width="100", height="100", fill="url(#enamel)"))
    if carrier == "mac":
        for group in (tile, key):
            group.set("transform", "translate(6 6) scale(.88) " + group.get("transform", ""))
    renderer = QSvgRenderer(QByteArray(ET.tostring(root)))
    assert renderer.isValid()
    pixels = size * (4 if size < 128 else 2)
    qimg = QImage(pixels, pixels, QImage.Format_RGBA8888)
    qimg.fill(Qt.transparent)
    painter = QPainter(qimg)
    renderer.render(painter)
    painter.end()
    image = Image.frombytes("RGBA", (pixels, pixels), qimg.constBits().tobytes())
    image = image.resize((size, size), Image.Resampling.LANCZOS)
    if carrier == "opaque":
        assert image.getextrema()[3] == (255, 255)
        return image.convert("RGB")
    return image


def desktop_ico(out):
    # Pillow's default ICO writer scales one large image for every entry.
    # Supply the independently drawn small master at its actual pixel sizes.
    images = []
    for size in (16, 20, 24, 32, 40, 48, 64, 128, 256):
        buf = io.BytesIO()
        badge(size).save(buf, "PNG")
        images.append((size, buf.getvalue()))
    offset = 6 + len(images) * 16
    with out.open("xb") as f:
        f.write(struct.pack("<HHH", 0, 1, len(images)))
        for size, data in images:
            f.write(struct.pack("<BBBBHHII", size % 256, size % 256, 0, 0, 1, 32, len(data), offset))
            offset += len(data)
        for _, data in images:
            f.write(data)


def adaptive(out):
    root = ET.parse(BRAND / "ward-key.svg").getroot()
    key = root.find(f"{SVG}g[@id='key']")
    a = 'xmlns:android="http://schemas.android.com/apk/res/android"'
    r = Path("android/app/src/main/res")
    for mono in (False, True):
        # The glyph stays inside the central 66dp adaptive mask-safe circle.
        lines = [f'<vector {a} android:width="108dp" android:height="108dp" android:viewportWidth="100" android:viewportHeight="100">',
                 '  <group android:pivotX="50" android:pivotY="50" android:scaleX=".82" android:scaleY=".82" android:rotation="-34">']
        colors = ["#FFFFFF"] if mono else ["#F4F7E6", "#F1BD7A"]
        for p, color in zip(key, colors):
            lines.append(f'    <path android:fillColor="{color}" android:fillType="evenOdd" android:pathData="{p.get("d")}"/>')
        lines += ["  </group>", "</vector>"]
        name = "ward_mono" if mono else "ward_key"
        destination(out, r / f"drawable/{name}.xml").write_text("\n".join(lines) + "\n", "ascii")
    for api in (26, 33):
        mono = '  <monochrome android:drawable="@drawable/ward_mono"/>\n' if api == 33 else ""
        xml = (f'<adaptive-icon {a}>\n  <background android:drawable="@color/ward_enamel"/>\n'
               f'  <foreground android:drawable="@drawable/ward_key"/>\n{mono}</adaptive-icon>\n')
        destination(out, r / f"mipmap-anydpi-v{api}/ic_launcher.xml").write_text(xml, "ascii")
    destination(out, r / "values/ward_colors.xml").write_text(
        '<resources><color name="ward_enamel">#194843</color></resources>\n', "ascii")


def action_font(out):
    root = ET.parse(BRAND / "ward-actions.svg").getroot()
    units, scale = 1008, 42
    glyphs = {".notdef": TTGlyphPen(None).glyph()}
    cmap = {}
    for g in root.findall(SVG + "g"):
        ink = QPainterPath()
        for e in g:
            shape = QPainterPath()
            if e.tag == SVG + "circle":
                rad = float(e.get("r"))
                shape.addEllipse(QPointF(float(e.get("cx")), float(e.get("cy"))), rad, rad)
            else:
                parse_path(e.get("d"), QtPen(None, shape))
            shape = QTransform.fromScale(scale, scale).map(shape)
            if e.tag != SVG + "circle" and e.get("stroke") != "none":
                stroke = QPainterPathStroker()
                stroke.setWidth(float(e.get("stroke-width", root.get("stroke-width"))) * scale)
                stroke.setCapStyle(Qt.RoundCap)
                stroke.setJoinStyle(Qt.RoundJoin)
                shape = stroke.createStroke(shape)
            ink = ink.united(shape)
        # Normalize exterior/hole winding after expanding the round pen. The
        # source sheet's transforms position specimens, not the glyph outlines.
        pen = TTGlyphPen(None)
        polys = ink.simplified().toSubpathPolygons()
        for i, poly in enumerate(polys):
            points = [(round(p.x()), units - round(p.y())) for p in poly]
            if points[0] == points[-1]:
                points.pop()
            depth = sum(j != i and other.containsPoint(poly[0], Qt.OddEvenFill) for j, other in enumerate(polys))
            area = sum(x * v - y * u for (x, y), (u, v) in zip(points, points[1:] + points[:1]))
            if (area > 0) != bool(depth % 2):
                points.reverse()
            pen.moveTo(points[0])
            for point in points[1:]:
                pen.lineTo(point)
            pen.closePath()
        name = g.get("id")
        glyphs[name] = pen.glyph()
        cmap[int(g.get("data-code"), 16)] = name
    fb = FontBuilder(units, isTTF=True)
    fb.setupGlyphOrder(list(glyphs))
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    fb.setupHorizontalMetrics({n: (units, getattr(g, "xMin", 0)) for n, g in glyphs.items()})
    fb.setupHorizontalHeader(ascent=units, descent=0)
    fb.setupNameTable(dict(familyName="Ward Actions", styleName="Regular", fullName="Ward Actions",
                           psName="WardActions-Regular", version="Version 1.0"))
    fb.setupOS2(sTypoAscender=units, sTypoDescender=0, usWinAscent=units, usWinDescent=0)
    fb.setupPost()
    fb.font.recalcTimestamp = False
    fb.font["head"].created = fb.font["head"].modified = 3818448000
    fb.save(destination(out, "assets/brand/WardActions.ttf"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", required=True, type=Path)
    out = parser.parse_args().out.resolve()
    if out == APP or out.is_relative_to(APP):
        parser.error("export into a fresh staging directory outside flutter_app")
    out.mkdir(parents=True, exist_ok=False)
    desktop_ico(destination(out, "windows/runner/resources/app_icon.ico"))
    badge(256).save(destination(out, "assets/brand/ward-badge.png"))
    for platform, carrier in (("ios", "opaque"), ("macos", "mac")):
        assets = Path(platform) / "Runner/Assets.xcassets/AppIcon.appiconset"
        entries = json.loads((APP / assets / "Contents.json").read_text("utf8"))["images"]
        for n, size in {(x["filename"], round(float(x["size"].split("x")[0]) * int(x["scale"][0]))) for x in entries}:
            badge(size, carrier).save(destination(out, assets / n))
    for dpi, size in zip(("mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"), (48, 72, 96, 144, 192)):
        badge(size).save(destination(out, f"android/app/src/main/res/mipmap-{dpi}/ic_launcher.png"))
    adaptive(out)
    action_font(out)
    print(f"Exported {sum(p.is_file() for p in out.rglob('*'))} assets to {out}")


if __name__ == "__main__":
    main()
