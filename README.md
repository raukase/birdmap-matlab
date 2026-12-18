# birdmap - colour palettes for MATLAB

Colour palettes taken from the plumage of real birds, for `colororder` and
`colormap`. 22 birds from all continents, 5 key colours each, plus a smooth
dark-to-light map for surfaces and images. One file, no other toolboxes needed.
Inspired by the R package [birdcolors](https://cran.r-project.org/web/packages/birdcolors/index.html).

![Lilac-breasted roller with its palette and a scatter plot in its colours](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/hero.png)

## Installation

- **Add-On Explorer:** in MATLAB, *Home > Add-Ons > Get Add-Ons*, search for
  *birdmap*, click *Add*.
- **Toolbox file:** download `birdmap-<version>.mltbx` from
  [Releases](https://github.com/raukase/birdmap-matlab/releases) and open it in MATLAB.
- **Single file:** copy `birdmap.m` to a folder on your MATLAB path.

Requires MATLAB R2021a or newer.

## Quick start

```matlab
C = birdmap("gouldian");               % 5x3 RGB matrix, most dominant colour first
C = birdmap("gouldian", 3);            % the 3 most dominant key colours
M = birdmap("pheasant", 256);          % 256-step map from dark to light

birdmap()                              % table of all birds and their short names
birdmap(Continent="Oceania")           % only the birds from one continent
```

Up to 5 colours you get the bird's real key colours, more than 5 a smooth
gradient between them. Bird names are not case-sensitive, and the full name
works too: `birdmap("Great tit")` is the same as `birdmap("tit")`.

## Bar charts

```matlab
data = [4 6 3 5; 5 3 6 4; 2 5 4 6];

b = bar(data);                         % grouped: colour each series
C = birdmap("gouldian", numel(b));
for k = 1:numel(b)
    b(k).FaceColor = C(k, :);
end

bar(data, "stacked")                   % stacked: let colororder do it
colororder(gca, birdmap("bunting"))
```

![Bar charts](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/bars.png)

## Line plots

Some birds have very light colours that almost vanish as thin lines on a white
axes. `Background="white"` drops them (WCAG contrast ratio below `MinContrast`,
default 1.5). Use `Background="black"` for dark themes.

```matlab
t = linspace(0, 10, 200)';
plot(t, [sqrt(t), log1p(t), t/4], LineWidth=2)
colororder(gca, birdmap("goldfinch", 3, Background="white"))
```

Call `colororder` after `plot`, or use `hold on` first; `plot` without
`hold on` resets the colour order.

![Line plots](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/lines.png)

## Contour plots

Ask for as many colours as you have levels:

```matlab
[X, Y] = meshgrid(linspace(-3, 3, 120));
Z = peaks(X, Y);

contourf(X, Y, Z, 8)
colormap(gca, birdmap("fairywren", 8))
colorbar
```

![Contour plots](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/contour.png)

## Colormaps

```matlab
surf(X, Y, Z, EdgeColor="none")
colormap(gca, birdmap("pheasant", 256))

imagesc(Z), axis image
colormap(gca, birdmap("roller", 256, Reverse=true))    % light to dark
```

![Colormaps](https://raw.githubusercontent.com/raukase/birdmap-matlab/main/docs/examples/colormap.png)

All examples above are in `birdmap_examples.m`.

## The birds

| Continent | Short names |
|---|---|
| Europe | `tit` `robin` `kingfisher` `jay` `goldfinch` |
| Asia | `mandarin` `pheasant` `peacock` |
| Africa | `roller` `bee-eater` `crane` |
| North America | `cardinal` `bluejay` `bunting` `macaw` |
| South America | `toucan` `cockrock` |
| Oceania | `lorikeet` `gouldian` `fairywren` `hihi` `kaka` |

`birdmap()` lists them with full and scientific names. Every palette with its
photo, colour names and hex codes:
[birdmap_palettes.pdf](https://github.com/raukase/birdmap-matlab/blob/main/docs/birdmap_palettes.pdf).

## Syntax

```matlab
C = birdmap(bird)                 % 5 key colours (5x3, RGB 0..1)
C = birdmap(bird, n)              % n <= 5: key colours, n > 5: gradient
T = birdmap()                     % table of all birds
T = birdmap(Continent=name)       % birds of one continent
[C, info] = birdmap(...)          % plus colour names, hex codes, photo credit
```

| Option | Default | |
|---|---|---|
| `Continent` | none | Africa, Asia, Europe, North America, South America, Oceania |
| `Reverse` | `false` | flip the colour order |
| `Background` | none | `"white"`, `"black"` or an RGB triplet; drops colours with too little contrast |
| `MinContrast` | `1.5` | minimum contrast ratio for `Background` |

## Licence

Code: MIT, see [LICENSE](https://github.com/raukase/birdmap-matlab/blob/main/LICENSE).
The bird photos are from Wikimedia Commons under CC BY / CC BY-SA licences;
photographer and licence of each are in the PDF and in `info` (header image:
Giles Laurent, CC BY-SA 4.0).
