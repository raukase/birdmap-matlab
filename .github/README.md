# birdmap – colour palettes for MATLAB

Every palette is taken from the plumage of a real bird.

I came across the R package [birdcolors](https://cran.r-project.org/web/packages/birdcolors/index.html)
that does this and liked the idea a lot – you pick a
bird you like, and your plots get its colours. On top of that you could filter the
birds by continent. I couldn't find anything like it for MATLAB, so here it is.

It's one file, `birdmap.m` – the colours are in there too. No toolbox needed,
nothing to install.

![Lilac-breasted roller with its palette and a scatter plot in its colours](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/hero.png)

## Install

Any of these works:

- In MATLAB, open **Add-Ons → Get Add-Ons**, search for *birdmap* and click
  *Add*.
- Download `birdmap-<version>.mltbx` from the
  [Releases](https://github.com/raukase/birdmap-matlab/releases) page and
  double-click it in MATLAB.
- Or just copy `birdmap.m` somewhere on your MATLAB path – it's the only file
  you need.

## Quick start

```matlab
colororder(birdmap("gouldian"))           % bar and line colours
colormap(birdmap("pheasant", 256))        % smooth colormap for surf/imagesc
birdmap()                                 % list all birds with their short names
birdmap(Continent="Africa")               % only the birds from Africa
```

Every bird has a short name (`"tit"`, `"toucan"`, `"kaka"`, …) so you don't
have to type "Southern carmine bee-eater" each time. Where a bird has a common
nickname, that's the short name – the Indian peafowl is just `"peacock"`. The
full name works as well.

`birdmap_examples.m` has two examples each for bar charts, contour plots,
colormaps and line plots. Running it is probably the fastest way to see what's
in here.

## How it works

Every bird has **5 key colours**, sorted from the most dominant one (usually the
colour that covers most of the bird) to the least.

| Call | Returns | Good for |
|---|---|---|
| `birdmap("tit")` | the 5 key colours | bars, lines, categories |
| `birdmap("tit", 3)` | the 3 most dominant key colours | same, when you have fewer series |
| `birdmap("tit", 256)` | a smooth map from dark to light | `colormap` for `surf`, `imagesc`, `contourf` |
| `birdmap("tit", 8)` | 8 steps of that map | contour plots with a few levels |

The rule is simple: up to 5 colours you get the real key colours, more than 5
and you get the interpolated gradient. A gradient makes sense for data with an
order (heights, temperatures, levels), not for separate categories – that's
why bars and lines use the key colours.

Names don't care about case, spaces, hyphens or underscores, so `"tit"`,
`"Great tit"`, `"great_tit"` and `"GreatTit"` all give you the same bird.

### Lines on a white background

Some birds have very light colours – the white bib of the toucan, the pale
lemon yellow of the goldfinch. They look great in a bar chart but almost
disappear as a thin line on a white axes. `Background` drops those for you:

```matlab
colororder(birdmap("toucan", Background="white"))   % 4 colours, no white
```

It uses the contrast ratio from the WCAG guidelines. The default minimum is 1.5,
which only removes the colours that are really hard to see; change it with
`MinContrast` if you want to be stricter. `Background="black"` works too, for
dark themes.

![Line plots](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/lines.png)

One gotcha: call `colororder` *after* `plot`, or use `hold on` first.
`plot` without `hold on` resets the axes, including the colour order.

### Other options

- `Reverse=true` flips the order, e.g. a light-to-dark colormap.
- `[C, info] = birdmap("tit")` also gives you the colour names, hex codes and
  the photo credit.

## Contour plots and colormaps

![Contour plots](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/contour.png)

![Colormaps](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/colormap.png)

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
are in [docs/birdmap_palettes.pdf](https://github.com/raukase/birdmap-matlab/blob/main/docs/birdmap_palettes.pdf).

A few honest notes:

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
.github/README.md       this README (GitHub shows it)
README.md               short version for File Exchange
birdmap.m               the function, with all birds in its BIRDS section
birdmap_examples.m      examples for bars, contours, colormaps, lines
docs/
  birdmap_palettes.pdf  all palettes with photos and colour values
  make_docs.py          builds the PDF from the birds in birdmap.m
  photos/               the source photos, named <Short>.jpg
  examples/             the images in this README (hero.png is made by make_docs.py)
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

The code is MIT licensed, see [LICENSE](https://github.com/raukase/birdmap-matlab/blob/main/LICENSE) – do whatever you like with it.
The photos are not part of that: each one keeps its own Creative Commons licence
listed above.
