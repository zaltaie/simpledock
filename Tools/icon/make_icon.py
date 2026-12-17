"""Writes the app icon, Resources/AppIcon.icon, from its geometry, then renders every PNG of it.
Usage: python3 Tools/icon/make_icon.py        (needs Xcode's Icon Composer for the PNGs)
The look and its rules: Documentation/BRAND.md."""
import json, os, shutil, subprocess
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ICON = os.path.join(ROOT, "Resources", "AppIcon.icon")
ICTOOL = "/Applications/Xcode.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool"

P = 34   # one pixel of the face, on the icon's 1024-point grid
FACE = ["##....##", "##....##", "##....##", "........", "#......#", ".######."]
BACK = "M152 300 a56 56 0 0 1 56-56 H400 a48 48 0 0 1 36 16 L488 318 H816 a56 56 0 0 1 56 56 V700 H152 Z"
FILL = ["display-p3:0.45,0.40,0.98,1.0", "display-p3:0.27,0.20,0.80,1.0"]   # violet, top to bottom

def svg(body, defs=""):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024"><defs>{defs}</defs>{body}</svg>'

def gradient(top, bottom):
    return f'<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bottom}"/></linearGradient>'

def face():
    ox, oy = 512 - 4 * P, 494
    return "".join(f'<rect x="{ox + x * P}" y="{oy + y * P}" width="{P}" height="{P}" fill="#111111"/>'
                   for y, row in enumerate(FACE) for x, c in enumerate(row) if c == "#")

# Front to back: (name, svg, glass, shadow)
LAYERS = [
    ("face", svg(face()), False, 0),
    ("front", svg('<rect x="152" y="368" width="720" height="452" rx="64" fill="url(#g)"/>', gradient("#F2F0FF", "#D8D5FF")), True, 0.5),
    ("back", svg(f'<path d="{BACK}" fill="url(#g)"/>', gradient("#D9D6FF", "#BDB8FF")), True, 0.2),
]

def write_icon():
    shutil.rmtree(os.path.join(ICON, "Assets"), ignore_errors=True)
    os.makedirs(os.path.join(ICON, "Assets"))
    groups = []
    for name, body, glass, shadow in LAYERS:
        open(os.path.join(ICON, "Assets", f"{name}.svg"), "w").write(body)
        groups.append({"layers": [{"glass": glass, "image-name": f"{name}.svg", "name": name}],
                       "shadow": {"kind": "neutral", "opacity": shadow},
                       "translucency": {"enabled": False, "value": 0.5}})
    doc = {"fill": {"linear-gradient": FILL, "orientation": {"start": {"x": 0.5, "y": 0}, "stop": {"x": 0.5, "y": 1}}},
           "groups": groups, "supported-platforms": {"squares": "shared"}}
    json.dump(doc, open(os.path.join(ICON, "icon.json"), "w"), indent=2)

def render(rendition, out, px=1024):
    subprocess.run([ICTOOL, ICON, "--export-image", "--output-file", out, "--platform", "macOS",
                    "--rendition", rendition, "--width", str(px), "--height", str(px), "--scale", "1"],
                   check=True, capture_output=True)

def write_pngs():
    tmp = os.path.join(ROOT, "build", "icon"); os.makedirs(tmp, exist_ok=True)
    render("Default", f"{tmp}/Default.png")
    big = Image.open(f"{tmp}/Default.png")
    for path, side in [("Documentation/media/icon.png", 256), ("website/public/assets/icon.png", 256),
                       ("website/public/assets/icon-64.png", 64), ("website/public/apple-touch-icon.png", 180),
                       ("Tools/video/assets/icon.png", 256)]:
        big.resize((side, side), Image.LANCZOS).save(os.path.join(ROOT, path), optimize=True)
    # The brand sheet: every appearance, then 64, 32 and 16 px.
    looks = ["Default", "Dark", "ClearLight", "ClearDark", "TintedLight", "TintedDark"]
    s = 220
    sheet = Image.new("RGB", (len(looks) * s + 290, s + 20), (236, 235, 232))
    for i, look in enumerate(looks):
        render(look, f"{tmp}/{look}.png", 512)
        im = Image.open(f"{tmp}/{look}.png").convert("RGBA").resize((s - 20, s - 20), Image.LANCZOS)
        sheet.paste(im, (20 + i * s, 20), im)
    x = len(looks) * s + 20
    for side in (64, 32, 16):
        im = big.convert("RGBA").resize((side, side), Image.LANCZOS)
        sheet.paste(im, (x, (s + 20 - side) // 2), im); x += side + 26
    sheet.save(os.path.join(ROOT, "Documentation/media/brand-icon.png"), optimize=True)

if __name__ == "__main__":
    write_icon()
    write_pngs()
    print("Wrote Resources/AppIcon.icon and its PNGs")
