"""Build docs/birdmap_palettes.pdf from the birds in birdmap.m.

The birds are stored only in birdmap.m (BIRDS section). After adding,
changing or removing a bird there, rebuild the PDF:

    python docs/make_docs.py
"""
import re
from datetime import date
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.colors import ListedColormap
from matplotlib.patches import Rectangle

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
PDF = HERE / "birdmap_palettes.pdf"
A4 = (11.69, 8.27)  # landscape, inches


# ---- read the birds from birdmap.m ------------------------------------------------
FIELDS = ["Short", "Name", "Scientific", "Continents"] + \
         [f"c{i}" for i in range(10)] + ["Photographer", "License"]


def read_birds(path=ROOT / "birdmap.m"):
    """Parse the addbird(...) blocks between '% ---- BIRDS START' and '% ---- BIRDS END'."""
    text = Path(path).read_text(encoding="utf-8")
    m = re.search(r"^% ---- BIRDS START ----$(.*?)^% ---- BIRDS END ----$", text, re.S | re.M)
    if not m:
        raise SystemExit(f"{path}: BIRDS START/END markers not found")
    code = "\n".join(re.sub(r"%.*", "", line) for line in m.group(1).splitlines())
    birds = []
    for stmt in re.findall(r"addbird\(B,(.*?)\);", code, re.S):
        vals = re.findall(r'"([^"]*)"', stmt)
        if len(vals) != len(FIELDS):
            raise SystemExit(f"birdmap.m: block {vals[:1]} has {len(vals)} strings, expected {len(FIELDS)}")
        r = dict(zip(FIELDS, (v.strip() for v in vals)))
        birds.append({
            "Short": r["Short"],
            "Name": r["Name"],
            "Scientific": r["Scientific"],
            "Continents": [c.strip() for c in r["Continents"].split("/")],
            "Hex": [r[f"c{2 * i}"].upper() for i in range(5)],
            "Labels": [r[f"c{2 * i + 1}"] for i in range(5)],
            "Photo": r["Short"] + ".jpg",
            "Credit": f'{r["Photographer"]}, {r["License"]}, Wikimedia Commons',
        })
    return birds


def hex2rgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)]) / 255


def smooth(key, n=256):
    """Same as birdmap(name, n) for n > 5: sort by luminance, interpolate."""
    lum = key @ np.array([0.2126, 0.7152, 0.0722])
    s = key[np.argsort(lum)]
    x = np.linspace(0, 1, len(s))
    xi = np.linspace(0, 1, n)
    return np.column_stack([np.interp(xi, x, s[:, c]) for c in range(3)])


def strip(ax, cols):
    ax.imshow(cols[np.newaxis, :, :], aspect="auto", interpolation="nearest")
    ax.set_axis_off()


# ---- pages ---------------------------------------------------------------------
PER_PAGE = 11


def overview(pdf, birds):
    """Title + usage, then the palette overview, PER_PAGE birds per page."""
    for p in range(0, len(birds), PER_PAGE):
        overview_page(pdf, birds[p:p + PER_PAGE], first=(p == 0), total=len(birds))


def overview_page(pdf, birds, first, total):
    fig = plt.figure(figsize=A4)
    if not first:
        top = 0.90
        fig.text(0.05, 0.93, "Overview (continued)", fontsize=16, weight="bold")
        overview_rows(fig, birds, top)
        pdf.savefig(fig)
        plt.close(fig)
        return
    fig.text(0.05, 0.93, "birdmap — colour palettes from bird plumage",
             fontsize=22, weight="bold")
    usage = [
        'C = birdmap("tit")                   % 5 key colours, most dominant first (5x3 RGB)',
        'C = birdmap("tit", 3)                % the 3 most dominant colours',
        'C = birdmap("tit", 256)              % smooth map dark -> light, for colormap()',
        'T = birdmap(Continent="Europe")      % table of the birds of one continent',
        'C = birdmap("toucan", Background="white")   % drop colours too light for lines on white',
        'Short name ("tit") or full name ("Great tit") both work.',
    ]
    fig.text(0.05, 0.89, "\n".join(usage), family="monospace", fontsize=9.5, va="top")
    fig.text(0.05, 0.72, f"{total} birds · continents = native range · generated {date.today():%Y-%m-%d}",
             fontsize=9, color="0.4")
    overview_rows(fig, birds, 0.66)
    pdf.savefig(fig)
    plt.close(fig)


def overview_rows(fig, birds, top):
    bottom = 0.04
    row = (top - bottom) / PER_PAGE
    fig.text(0.465, top + 0.01, "key colours (dominant first)", ha="center", fontsize=9)
    fig.text(0.80, top + 0.01, "birdmap(short, 256)", ha="center", fontsize=9)
    for i, b in enumerate(birds):
        y = top - (i + 1) * row
        key = np.array([hex2rgb(h) for h in b["Hex"]])
        fig.text(0.05, y + 0.62 * row, f'"{b["Short"]}"', fontsize=11, weight="bold", family="monospace")
        fig.text(0.05, y + 0.40 * row, b["Name"], fontsize=9)
        fig.text(0.05, y + 0.18 * row, f'{b["Scientific"]}  ·  {", ".join(b["Continents"])}',
                 fontsize=8.5, color="0.35")
        strip(fig.add_axes([0.30, y + 0.15 * row, 0.33, 0.7 * row]), key)
        strip(fig.add_axes([0.66, y + 0.15 * row, 0.28, 0.7 * row]), smooth(key))


def bird_page(pdf, b):
    key = np.array([hex2rgb(h) for h in b["Hex"]])
    fig = plt.figure(figsize=A4)
    fig.text(0.05, 0.93, b["Name"], fontsize=20, weight="bold")
    fig.text(0.95, 0.895, f'birdmap("{b["Short"]}")', fontsize=13, ha="right", family="monospace")
    fig.text(0.05, 0.895, f'{b["Scientific"]}', fontsize=12, style="italic")
    fig.text(0.95, 0.93, ", ".join(b["Continents"]), fontsize=12, ha="right", color="0.35")

    # photo
    ax = fig.add_axes([0.05, 0.40, 0.42, 0.47])
    ax.imshow(plt.imread(HERE / "photos" / b["Photo"]))
    ax.set_axis_off()
    fig.text(0.26, 0.375, "Photo: " + b["Credit"], fontsize=7.5, ha="center", color="0.4")

    # key colours
    for k, (lab, hx) in enumerate(zip(b["Labels"], b["Hex"])):
        y = 0.79 - k * 0.093
        fig.patches.append(Rectangle((0.52, y), 0.08, 0.075, transform=fig.transFigure,
                                     facecolor=key[k], edgecolor="0.6", lw=0.6))
        rgb = " ".join(f"{int(round(v * 255)):3d}" for v in key[k])
        fig.text(0.62, y + 0.047, f"{k + 1}  {lab}", fontsize=11.5)
        fig.text(0.62, y + 0.015, f"{hx}    RGB {rgb}", fontsize=10, family="monospace", color="0.3")

    # example: lines with colororder
    ax = fig.add_axes([0.07, 0.07, 0.38, 0.24])
    t = np.linspace(0, 2 * np.pi, 200)
    for k in range(len(key)):
        ax.plot(t, np.sin(t + 0.6 * k) + 0.4 * k, color=key[k], lw=2.5)
    ax.set_xlim(t[0], t[-1])
    ax.set_title(f'colororder(birdmap("{b["Short"]}"))', fontsize=9, family="monospace")
    ax.tick_params(labelsize=8)

    # example: surface data with colormap
    ax = fig.add_axes([0.55, 0.07, 0.38, 0.24])
    x, y = np.meshgrid(np.linspace(-3, 3, 200), np.linspace(-3, 3, 200))
    z = (3 * (1 - x) ** 2 * np.exp(-x**2 - (y + 1) ** 2)
         - 10 * (x / 5 - x**3 - y**5) * np.exp(-x**2 - y**2)
         - 1 / 3 * np.exp(-(x + 1) ** 2 - y**2))  # MATLAB peaks()
    im = ax.imshow(z, cmap=ListedColormap(smooth(key)), origin="lower")
    ax.set_axis_off()
    fig.colorbar(im, ax=ax, fraction=0.04)
    ax.set_title(f'colormap(birdmap("{b["Short"]}", 256))', fontsize=9, family="monospace")

    pdf.savefig(fig)
    plt.close(fig)


def main():
    birds = read_birds()
    for b in birds:
        assert len(b["Hex"]) == len(b["Labels"]) == 5, b["Name"]
    tmp = PDF.with_suffix(".tmp.pdf")
    with PdfPages(tmp) as pdf:
        overview(pdf, birds)
        for b in birds:
            bird_page(pdf, b)
    try:
        tmp.replace(PDF)
        print(f"Written: {PDF} ({len(birds)} birds)")
    except PermissionError:
        alt = PDF.with_name(PDF.stem + "_new.pdf")
        tmp.replace(alt)
        print(f"{PDF.name} is open in another program - written to {alt.name} instead.\n"
              f"Close the viewer and rerun to update {PDF.name}.")


if __name__ == "__main__":
    main()
