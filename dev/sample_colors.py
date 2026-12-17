"""Measure the 5 key colours of a bird from its photo - a helper for birdmap.m.

The colours are stored only in birdmap.m (BIRDS section). This script just
suggests them: for every bird in REGIONS below it takes the median colour
inside each box on docs/photos/<short>.jpg, draws a control image to
dev/check/check_<short>.png, and prints the colour lines ready to paste into
the bird's addbird block. It never changes birdmap.m itself.

    python dev/sample_colors.py              # all birds in REGIONS
    python dev/sample_colors.py hihi kaka    # only these

Boxes are (x0, y0, x1, y1) in pixels of the 500 px wide photo, dominant colour
first. Modes: median (all pixels), vivid (more saturated half, against
shadows), light / dark (brightest 30 % / darkest 20 %), red / green / blue
(pixels where that channel dominates most).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
IMG_DIR = ROOT / "docs" / "photos"
OUT_DIR = ROOT / "dev" / "check"
sys.path.insert(0, str(ROOT / "docs"))
from make_docs import read_birds  # noqa: E402

# short name -> list of (label, box, mode), dominant colour first
REGIONS = {
    "tit": [
        ("yellow belly", (230, 140, 280, 170), "vivid"),
        ("black head", (160, 72, 190, 92), "dark"),
        ("olive back", (240, 72, 275, 90), "median"),
        ("blue-grey wing", (325, 90, 350, 102), "median"),
        ("white cheek", (185, 100, 205, 118), "median"),
    ],
    "cardinal": [
        ("body red", (220, 230, 290, 310), "median"),
        ("crest red", (225, 75, 245, 105), "vivid"),
        ("tail red-brown", (240, 480, 270, 560), "median"),
        ("black mask", (205, 135, 270, 190), "dark"),
        ("coral bill", (230, 150, 245, 165), "vivid"),
    ],
    "macaw": [
        ("scarlet body", (140, 105, 160, 135), "vivid"),
        ("yellow coverts", (185, 120, 215, 132), "vivid"),
        ("blue flight feathers", (225, 145, 255, 155), "vivid"),
        ("orange tail", (285, 195, 330, 220), "red"),
        ("habitat green", (40, 270, 80, 290), "median"),
    ],
    "roller": [
        ("turquoise belly", (225, 155, 260, 185), "vivid"),
        ("lilac breast", (170, 95, 195, 120), "median"),
        ("ultramarine wing", (190, 105, 230, 145), "blue"),
        ("rufous back", (225, 105, 275, 145), "red"),
        ("green crown", (185, 50, 225, 75), "green"),
    ],
    "lorikeet": [
        ("green wing", (175, 220, 200, 280), "vivid"),
        ("orange breast", (240, 160, 290, 210), "vivid"),
        ("blue head", (300, 75, 355, 130), "blue"),
        ("yellow nape", (270, 95, 285, 115), "vivid"),
        ("navy belly", (280, 245, 305, 275), "median"),
    ],
    "robin": [
        ("orange breast", (165, 140, 230, 200), "vivid"),
        ("olive-brown back", (270, 140, 320, 180), "median"),
        ("blue-grey edge", (240, 150, 262, 200), "median"),
        ("buff belly", (205, 225, 275, 265), "light"),
        ("black eye", (172, 112, 184, 124), "dark"),
    ],
    "kingfisher": [
        ("cobalt wing", (230, 230, 290, 290), "vivid"),
        ("orange breast", (185, 200, 205, 250), "vivid"),
        ("azure back", (320, 300, 380, 400), "blue"),
        ("buff throat", (180, 168, 198, 185), "light"),
        ("black bill", (70, 140, 130, 150), "dark"),
    ],
    "jay": [
        ("pinkish-buff body", (230, 150, 290, 200), "vivid"),
        ("blue wing patch", (190, 150, 250, 180), "blue"),
        ("black tail", (70, 280, 110, 310), "dark"),
        ("white rump", (160, 210, 190, 235), "median"),
        ("habitat olive", (20, 20, 90, 90), "median"),
    ],
    "goldfinch": [
        ("tan back", (240, 110, 280, 140), "median"),
        ("red face", (198, 70, 218, 95), "red"),
        ("yellow wing bar", (240, 165, 265, 195), "vivid"),
        ("black wing", (210, 140, 235, 165), "dark"),
        ("white belly", (205, 180, 230, 220), "median"),
    ],
    "mandarin": [
        ("orange ruff", (150, 120, 190, 170), "vivid"),
        ("white belly", (130, 230, 190, 280), "light"),
        ("hen grey-brown", (300, 160, 350, 220), "median"),
        ("dark breast", (105, 180, 130, 200), "median"),
        ("coral bill", (195, 110, 212, 130), "red"),
    ],
    "pheasant": [
        ("scarlet breast", (185, 260, 215, 320), "red"),
        ("golden rump", (270, 330, 300, 370), "vivid"),
        ("royal blue wing", (220, 300, 260, 330), "blue"),
        ("orange cape", (225, 200, 250, 235), "red"),
        ("teal mantle", (205, 245, 245, 262), "blue"),
    ],
    "peacock": [
        ("royal blue neck", (315, 150, 340, 200), "blue"),
        ("train green", (150, 350, 220, 450), "green"),
        ("barred wing", (230, 220, 300, 270), "median"),
        ("deep blue body", (300, 230, 322, 262), "blue"),
        ("rufous primaries", (205, 285, 225, 305), "red"),
    ],
    "bee-eater": [
        ("carmine body", (210, 140, 260, 180), "red"),
        ("pink throat", (165, 105, 195, 130), "vivid"),
        ("teal crown", (165, 80, 195, 92), "blue"),
        ("black mask", (140, 88, 175, 98), "dark"),
        ("habitat sky", (300, 40, 400, 100), "median"),
    ],
    "crane": [
        ("slate grey", (170, 120, 230, 150), "median"),
        ("chestnut", (100, 190, 130, 230), "median"),
        ("straw wing", (150, 170, 190, 210), "median"),
        ("golden crown", (250, 40, 280, 65), "median"),
        ("red wattle", (268, 76, 280, 92), "red"),
    ],
    "bluejay": [
        ("blue back", (190, 200, 280, 260), "median"),
        ("sky blue wing bars", (160, 320, 200, 370), "blue"),
        ("white belly", (260, 320, 300, 380), "median"),
        ("black necklace", (250, 165, 272, 190), "dark"),
        ("grey face", (290, 150, 310, 175), "median"),
    ],
    "bunting": [
        ("red breast", (215, 130, 250, 165), "red"),
        ("blue head", (215, 60, 250, 85), "blue"),
        ("lime back", (255, 100, 300, 125), "green"),
        ("olive wing", (270, 140, 310, 165), "median"),
        ("habitat sage", (50, 50, 150, 150), "median"),
    ],
    "toucan": [
        ("black body", (130, 130, 220, 190), "median"),
        ("orange bill", (310, 30, 380, 60), "vivid"),
        ("white bib", (225, 60, 260, 100), "median"),
        ("scarlet bill edge", (380, 80, 420, 100), "red"),
        ("blue eye ring", (262, 35, 280, 50), "blue"),
    ],
    "cockrock": [
        ("orange crest", (120, 150, 190, 190), "vivid"),
        ("red-orange body", (160, 320, 230, 400), "vivid"),
        ("black wing", (280, 330, 340, 380), "dark"),
        ("grey tertials", (350, 320, 380, 360), "median"),
        ("habitat green", (30, 250, 90, 350), "median"),
    ],
    "gouldian": [
        ("yellow belly", (150, 230, 250, 290), "vivid"),
        ("purple breast", (90, 150, 170, 200), "vivid"),
        ("green back", (200, 130, 260, 180), "green"),
        ("red face", (110, 40, 170, 70), "red"),
        ("turquoise rump", (310, 310, 340, 340), "vivid"),
    ],
    "fairywren": [
        ("black mask", (230, 100, 260, 125), "dark"),
        ("sky blue cap", (235, 70, 280, 85), "median"),
        ("navy breast", (285, 120, 318, 155), "blue"),
        ("grey-white belly", (200, 170, 260, 200), "median"),
        ("habitat tan", (400, 200, 480, 280), "median"),
    ],
    "hihi": [
        ("black head", (205, 200, 240, 230), "dark"),
        ("yellow shoulder", (283, 205, 300, 240), "vivid"),
        ("olive-buff belly", (305, 240, 340, 270), "median"),
        ("blue-grey tail", (295, 40, 330, 100), "median"),
        ("white ear tuft", (238, 183, 262, 193), "light"),
    ],
    "kaka": [
        ("olive-brown body", (225, 230, 260, 280), "median"),
        ("scarlet underwing", (165, 200, 200, 240), "red"),
        ("grey-brown wing", (60, 225, 130, 255), "median"),
        ("grey crown", (212, 180, 236, 192), "light"),
        ("habitat green", (20, 180, 120, 300), "green"),
    ],
}


def pick(patch, mode):
    """Select the pixels that represent the plumage colour, return their median."""
    rgb = patch.astype(float) / 255
    mx, mn = rgb.max(1), rgb.min(1)
    sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-9), 0)
    r, g, b = rgb.T
    if mode == "dark":
        sel = mx <= np.percentile(mx, 20)
    elif mode == "light":
        sel = mx >= np.percentile(mx, 70)
    elif mode == "vivid":
        score = sat * mx
        sel = score >= np.percentile(score, 50)
    elif mode in ("red", "green", "blue"):
        ch = {"red": r - np.maximum(g, b), "green": g - np.maximum(r, b), "blue": b - np.maximum(r, g)}[mode]
        sel = ch >= np.percentile(ch, 80)
    else:
        sel = np.ones(len(rgb), bool)
    return tuple(int(v) for v in np.median(patch[sel], axis=0))


def sample(short, regions):
    img = Image.open(IMG_DIR / f"{short}.jpg").convert("RGB")
    arr = np.asarray(img)
    marked = img.copy()
    d = ImageDraw.Draw(marked)
    cols = []
    for label, (x0, y0, x1, y1), mode in regions:
        rgb = pick(arr[y0:y1, x0:x1].reshape(-1, 3), mode)
        cols.append((label, "#%02X%02X%02X" % rgb))
        d.rectangle((x0, y0, x1, y1), outline=(255, 0, 255), width=2)
    # control image: photo with boxes, colour strip below
    W, H = marked.size
    sheet = Image.new("RGB", (W, H + 60), "white")
    sheet.paste(marked, (0, 0))
    sd = ImageDraw.Draw(sheet)
    w = W // len(cols)
    for i, (_, hx) in enumerate(cols):
        sd.rectangle((i * w, H, (i + 1) * w, H + 60), fill=hx)
    sheet.save(OUT_DIR / f"check_{short}.png")
    return cols


def main():
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    wanted = sys.argv[1:] or list(REGIONS)
    unknown = [w for w in wanted if w not in REGIONS]
    if unknown:
        sys.exit(f"No REGIONS for: {', '.join(unknown)}")
    current = {b["Short"]: b["Hex"] for b in read_birds()}
    for short in wanted:
        cols = sample(short, REGIONS[short])
        hexes = [h for _, h in cols]
        note = ""
        if short not in current:
            note = "   <- not in birdmap.m yet"
        elif current[short] != hexes:
            note = "   <- differs from birdmap.m"
        print(f"{short}:{note}")
        for i, (label, h) in enumerate(cols):
            pre = "    [" if i == 0 else "     "
            post = "], ..." if i == len(cols) - 1 else ""
            print(f'{pre}"{h}" "{label}"{post}')


if __name__ == "__main__":
    main()
