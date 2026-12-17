# birdmap – details

Everything that does not fit in the short [README](../README.md): the full
bird list, how the colours were measured, how to add a bird, and the photo
credits.

## The birds

22 birds at the moment, at least two for every continent. The continents are the
bird's native range, so the great tit shows up in Europe, Asia and Africa.

| Short name | Bird | Scientific name | Continent |
|---|---|---|---|
| `tit` | Great tit | *Parus major* | Europe, Asia, Africa |
| `robin` | European robin | *Erithacus rubecula* | Europe, Asia, Africa |
| `kingfisher` | Common kingfisher | *Alcedo atthis* | Europe, Asia, Africa |
| `jay` | Eurasian jay | *Garrulus glandarius* | Europe, Asia, Africa |
| `goldfinch` | European goldfinch | *Carduelis carduelis* | Europe, Asia, Africa |
| `mandarin` | Mandarin duck | *Aix galericulata* | Asia |
| `pheasant` | Golden pheasant | *Chrysolophus pictus* | Asia |
| `peacock` | Indian peafowl | *Pavo cristatus* | Asia |
| `roller` | Lilac-breasted roller | *Coracias caudatus* | Africa |
| `bee-eater` | Southern carmine bee-eater | *Merops nubicoides* | Africa |
| `crane` | Grey crowned crane | *Balearica regulorum* | Africa |
| `cardinal` | Northern cardinal | *Cardinalis cardinalis* | North America |
| `bluejay` | Blue jay | *Cyanocitta cristata* | North America |
| `bunting` | Painted bunting | *Passerina ciris* | North America |
| `macaw` | Scarlet macaw | *Ara macao* | North America, South America |
| `toucan` | Toco toucan | *Ramphastos toco* | South America |
| `cockrock` | Andean cock-of-the-rock | *Rupicola peruvianus* | South America |
| `lorikeet` | Rainbow lorikeet | *Trichoglossus moluccanus* | Oceania |
| `gouldian` | Gouldian finch | *Erythrura gouldiae* | Oceania |
| `fairywren` | Superb fairywren | *Malurus cyaneus* | Oceania |
| `hihi` | Hihi (stitchbird) | *Notiomystis cincta* | Oceania |
| `kaka` | New Zealand kākā | *Nestor meridionalis* | Oceania |

All palettes with the photo they come from, the colour names and hex/RGB values
are in [birdmap_palettes.pdf](birdmap_palettes.pdf).

## A few honest notes

- Not every palette is great for every job. The northern cardinal is mostly
  shades of red, so it's nice for a colormap but not for six bar series. For
  categories, colourful birds like the Gouldian finch, painted bunting or toco
  toucan work best.
- For a few birds the plumage alone didn't give 5 useful colours, so one colour
  is taken from the habitat in the photo (leaves, sky, sand). It's labelled as
  "habitat …" in the PDF.
- The gradients are sorted by brightness, but the hue can jump around. If you
  need to read exact values off a colour scale, `parula` is still the safer
  choice. These palettes are more for plots that should look nice.
- Full disclosure: I vibecoded this together with Claude. I had the idea and
  steered, Claude wrote most of the code and did the colour measuring.

## How the colours were picked

Not by eye. For each bird I took one photo, drew a small box on each part of the
plumage (belly, head, wing, …) and took the median colour inside that box. For
bright colours only the more saturated half of the pixels counts, otherwise
shadows make everything look muddy. Every box was checked against the photo
afterwards.

The boxes are all in `dev/sample_colors.py`, so you can see exactly where each
colour came from and tweak it if you disagree.

## Adding, changing or removing a bird

All birds live in `birdmap.m` itself, in the section marked **BIRDS**, right
below the main function. Each bird is one block:

```matlab
B = addbird(B, "tit", "Great tit", "Parus major", "Europe/Asia/Africa", ...
    ["#907D36" "yellow belly"
     "#12182C" "black head"
     "#999658" "olive back"
     "#6D686C" "blue-grey wing"
     "#D6D5D6" "white cheek"], ...
    "Frank Vassen", "CC BY 2.0");
```

- The first string is the **short name** you type in `birdmap("…")`. Keep it
  short and unique.
- **Continents** are separated by `/`. Use Africa, Asia, Europe, North America,
  South America or Oceania.
- Then come the **5 colours**, the most dominant one first, each with a label
  saying what it is (the label only shows up in the PDF).
- The last two strings are the photographer and the photo licence. The photo
  itself goes to `docs/photos/<short name>.jpg`.

To **change** a colour, edit its hex code. To **remove** a bird, delete its
block (and its photo). To **add** one, copy a block and fill it in. If you get
something wrong – a typo in a hex code, 4 colours instead of 5, a short name
used twice – `birdmap` tells you which bird is the problem. You can type the
colours in by hand or measure them from the photo:

1. Put a photo (500 px wide) into `docs/photos/<short name>.jpg`.
2. Add boxes for its 5 colours to `REGIONS` in `dev/sample_colors.py`.
3. Run `python dev/sample_colors.py <short name>`. It prints the 5 colour lines
   ready to paste into the bird's block, and writes
   `dev/check/check_<short name>.png` with the boxes drawn on the photo – worth
   a look. It never changes `birdmap.m` on its own.

Afterwards rebuild the PDF with `python docs/make_docs.py`.

The Python scripts need `numpy`, `pillow` and `matplotlib`. You only need them
for measuring colours and building the PDF; `birdmap.m` itself is plain MATLAB.

## Requirements

MATLAB R2021a or newer (for the `Name=value` syntax). Tested with R2022b.

## Folder layout

```
birdmap.m               the function, with all birds in its BIRDS section
birdmap_examples.m      examples for bars, contours, colormaps, lines
docs/
  birdmap_palettes.pdf  all palettes with photos and colour values
  DETAILS.md            this file
  make_docs.py          builds the PDF from the birds in birdmap.m
  photos/               the source photos, named <Short>.jpg
  examples/             the images in the README (hero.png is made by make_docs.py)
dev/
  sample_colors.py      measures the colours in the photos (helper)
  build_toolbox.m       packages the .mltbx for a release
```

## Making a release

```matlab
addpath dev
build_toolbox("1.1.0")      % -> build/birdmap-1.1.0.mltbx
```

Then create a GitHub release with the tag `v1.1.0` and attach the `.mltbx`
right away, before publishing it. File Exchange picks up new releases on its
own and offers the attached toolbox for download.

## Photo credits

All photos come from [Wikimedia Commons](https://commons.wikimedia.org), mostly
the lead images of the English Wikipedia articles about each bird. Every one of
them is published under a free Creative Commons licence (CC BY or CC BY-SA),
which allows sharing them as long as the photographer is credited and the
licence is named. They are included here unchanged, only scaled down to
500 px width.

| Bird | Photographer | Licence |
|---|---|---|
| Great tit | Frank Vassen | [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) |
| European robin | Francis C. Franklin | [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) |
| Common kingfisher | Tony Wood | [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) |
| Eurasian jay | Luc Viatour | [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) |
| European goldfinch | Giles Laurent | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| Mandarin duck | Francis C. Franklin | [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) |
| Golden pheasant | Jmhullot | [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/) |
| Indian peafowl | Kandukuru Nagarjun | [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) |
| Lilac-breasted roller | Giles Laurent | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| Southern carmine bee-eater | Bernard Dupont | [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0/) |
| Grey crowned crane | Charles J. Sharp | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| Northern cardinal | Rhododendrites | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| Blue jay | Rhododendrites | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| Painted bunting | Dakota L. | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Scarlet macaw | Charles J. Sharp | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| Toco toucan | Giles Laurent | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| Andean cock-of-the-rock | Charles J. Sharp | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| Rainbow lorikeet | Charles J. Sharp | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| Gouldian finch | Martybugs | [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) |
| Superb fairywren | JJ Harrison | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| Hihi | Charles J. Sharp | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| New Zealand kākā | Kate Macbeth | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |

The credits are also stored with each bird in `birdmap.m` and printed in the PDF.
Thanks to all of these photographers for sharing their work.

## Licence

The code is MIT licensed, see [LICENSE](../LICENSE) – do whatever you like with it.
The photos are not part of that: each one keeps its own Creative Commons licence
listed above.
