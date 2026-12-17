# birdmap – colour palettes for MATLAB

Every palette is taken from the plumage of a real bird.

I came across the R package [birdcolors](https://cran.r-project.org/web/packages/birdcolors/index.html)
that does this and liked the idea a lot – you pick a
bird you like, and your plots get its colours. On top of that you could filter the
birds by continent. I couldn't find anything like it for MATLAB, so here it is.

It's one file, `birdmap.m` – the colours are in there too. No toolbox needed.

![Lilac-breasted roller with its palette and a scatter plot in its colours](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/hero.png)

<sub>Photo: Giles Laurent, CC BY-SA 4.0</sub>

## Install

In MATLAB: **Add-Ons → Get Add-Ons**, search for *birdmap*. Or download the
`.mltbx` from [Releases](https://github.com/raukase/birdmap-matlab/releases),
or simply copy `birdmap.m` onto your MATLAB path. Needs R2021a or newer.

## Usage

```matlab
colororder(birdmap("gouldian"))                     % 5 key colours for bars and lines
colormap(birdmap("pheasant", 256))                  % smooth map for surf/imagesc/contourf
colororder(birdmap("toucan", Background="white"))   % drop colours too light for lines
birdmap()                                           % list all birds
birdmap(Continent="Africa")                         % only the birds from Africa
```

Up to 5 colours you get the bird's real key colours (most dominant first),
more than 5 a gradient from dark to light. Further options: `Reverse=true`,
`MinContrast`, and `[C, info] = birdmap(...)` for colour names and hex codes.
`birdmap_examples.m` shows everything in plots.

![Line plots](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/lines.png)

![Contour plots](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/contour.png)

![Colormaps](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/colormap.png)

## The birds

22 birds, called by their short name:

- **Europe:** `tit`, `robin`, `kingfisher`, `jay`, `goldfinch`
- **Asia:** `mandarin`, `pheasant`, `peacock`
- **Africa:** `roller`, `bee-eater`, `crane`
- **North America:** `cardinal`, `bluejay`, `bunting`, `macaw`
- **South America:** `toucan`, `cockrock`
- **Oceania:** `lorikeet`, `gouldian`, `fairywren`, `hihi`, `kaka`

All palettes with their photos and hex values:
[birdmap_palettes.pdf](https://github.com/raukase/birdmap-matlab/blob/main/docs/birdmap_palettes.pdf).
Full names, how the colours were measured, adding your own bird and photo
credits: [GitHub repository](https://github.com/raukase/birdmap-matlab).

## Licence

Code: MIT, see [LICENSE](https://github.com/raukase/birdmap-matlab/blob/main/LICENSE). The photos keep their own Creative Commons
licences, listed in the [photo credits](https://github.com/raukase/birdmap-matlab#photo-credits).
