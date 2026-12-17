function [out, info] = birdmap(name, n, opts)
%BIRDMAP Colour palettes taken from the plumage of birds.
%
%   C = BIRDMAP(BIRD) returns the 5 key colours of a bird as a 5x3 RGB
%   matrix (values 0..1), ordered from most to least dominant colour.
%   BIRD is the short name ("tit", "toucan", ...) or the full name
%   ("Great tit"); case, spaces, "-" and "_" are ignored.
%
%   C = BIRDMAP(BIRD, N) returns N colours.
%       N <= 5 : the N most dominant key colours (bars, lines, categories)
%       N >  5 : a smooth map from dark to light, interpolated between the
%                key colours (colormap for surf, imagesc, contourf, ...)
%
%   T = BIRDMAP() lists all birds (short name, name, scientific name,
%   continents) as a table.
%   T = BIRDMAP(Continent="Europe") lists only the birds of one continent.
%       Continents: Africa, Asia, Europe, North America, South America, Oceania
%
%   [C, INFO] = BIRDMAP(...) also returns a struct with names, continents,
%   colour labels, hex codes and photo credit.
%
%   Options (name-value):
%       Continent   - filter the list by continent
%       Reverse     - true flips the colour order (default false)
%       Background  - "white", "black" or an RGB triplet. Drops key colours
%                     that are hard to see on that background (contrast
%                     ratio below MinContrast). Use it for lines and
%                     markers. Ignored for smooth maps (N > 5).
%       MinContrast - minimum contrast ratio to the background (default 1.5)
%
%   Examples:
%       colororder(birdmap("gouldian"))                   % bar colours
%       colororder(birdmap("toucan", Background="white")) % line colours
%       colormap(birdmap("pheasant", 256))                % smooth colormap
%       birdmap(Continent="Africa")                       % birds from Africa
%
%   The birds are defined in this file, in the BIRDS section right below
%   the main function. Add, change or remove a bird there (see README.md).

arguments
    name (1,1) string = ""
    n double = []
    opts.Continent (1,1) string = ""
    opts.Reverse (1,1) logical = false
    opts.Background = []
    opts.MinContrast (1,1) double {mustBePositive} = 1.5
end

birds = birddata();

% ---- list mode -----------------------------------------------------------
if name == ""
    keep = true(numel(birds), 1);
    if opts.Continent ~= ""
        want = normkey(opts.Continent);
        allCont = unique([birds.Continents]);
        if ~any(normkey(allCont) == want)
            error("birdmap:unknownContinent", ...
                "Unknown continent ""%s"". Available: %s", ...
                opts.Continent, strjoin(allCont, ", "));
        end
        keep = arrayfun(@(b) any(normkey(b.Continents) == want), birds(:));
    end
    b = birds(keep);
    out = table([b.Short]', [b.Name]', [b.Scientific]', ...
        arrayfun(@(x) strjoin(x.Continents, ", "), b(:)), ...
        'VariableNames', ["Short", "Name", "Scientific", "Continents"]);
    info = b;
    return
end

% ---- palette mode --------------------------------------------------------
key = normkey(name);
idx = find(normkey([birds.Short]) == key | normkey([birds.Name]) == key, 1);
if isempty(idx)
    error("birdmap:unknownBird", "Unknown bird ""%s"". Available: %s", ...
        name, strjoin([birds.Short], ", "));
end
bird = birds(idx);
keyCols = hex2rgb(bird.Hex);
nKey = size(keyCols, 1);

if ~isempty(n) && (~isscalar(n) || n < 1 || n ~= round(n))
    error("birdmap:badN", "N must be a positive integer.");
end

if isempty(n) || n <= nKey
    % key colours, optionally without those that vanish on the background
    usable = keyCols;
    if ~isempty(opts.Background)
        bg = bgcolor(opts.Background);
        usable = keyCols(contrast(keyCols, bg) >= opts.MinContrast, :);
    end
    if isempty(n)
        out = usable;
    elseif n <= size(usable, 1)
        out = usable(1:n, :);
    else
        warning("birdmap:fewColours", ...
            "%s has only %d colours with enough contrast to the background; returning those.", ...
            bird.Short, size(usable, 1));
        out = usable;
    end
else
    % smooth map: sort key colours by luminance, interpolate dark -> light
    lum = keyCols * [0.2126; 0.7152; 0.0722];
    [~, order] = sort(lum);
    out = interp1(linspace(0, 1, nKey), keyCols(order, :), linspace(0, 1, n));
end

if opts.Reverse
    out = flipud(out);
end
info = bird;
end

% =========================================================================
% BIRDS - add, change or remove birds here
% =========================================================================
function B = birdlist()
% One block per bird:
%
%   B = addbird(B, short name, name, scientific name, continents, ...
%       [5 colours, each with a label, most dominant colour first], ...
%       photographer, photo licence);
%
%   short name  what you type: birdmap("tit"). Must be unique.
%   continents  separated by "/", e.g. "Europe/Asia/Africa"
%               (Africa, Asia, Europe, North America, South America, Oceania)
%   colours     "#RRGGBB" followed by a short label
%   photo       docs/photos/<short name>.jpg (only needed for the PDF)
%
% Delete a block to remove a bird. The order here is the order of the list.
% After a change, rebuild the PDF:  python docs/make_docs.py
B = [];
% ---- BIRDS START ----

B = addbird(B, "tit", "Great tit", "Parus major", "Europe/Asia/Africa", ...
    ["#907D36" "yellow belly"
     "#12182C" "black head"
     "#999658" "olive back"
     "#6D686C" "blue-grey wing"
     "#D6D5D6" "white cheek"], ...
    "Frank Vassen", "CC BY 2.0");

B = addbird(B, "robin", "European robin", "Erithacus rubecula", "Europe/Asia/Africa", ...
    ["#944A24" "orange breast"
     "#947C6A" "olive-brown back"
     "#76646D" "blue-grey edge"
     "#7F7775" "buff belly"
     "#060005" "black eye"], ...
    "Francis C. Franklin", "CC BY-SA 3.0");

B = addbird(B, "kingfisher", "Common kingfisher", "Alcedo atthis", "Europe/Asia/Africa", ...
    ["#3D6F93" "cobalt wing"
     "#EEA250" "orange breast"
     "#4D93CA" "azure back"
     "#9E8E68" "buff throat"
     "#10110C" "black bill"], ...
    "Tony Wood", "CC BY 2.0");

B = addbird(B, "jay", "Eurasian jay", "Garrulus glandarius", "Europe/Asia/Africa", ...
    ["#695A4F" "pinkish-buff body"
     "#3C82A4" "blue wing patch"
     "#23221D" "black tail"
     "#B4B4AD" "white rump"
     "#5F6640" "habitat olive"], ...
    "Luc Viatour", "CC BY-SA 3.0");

B = addbird(B, "goldfinch", "European goldfinch", "Carduelis carduelis", "Europe/Asia/Africa", ...
    ["#AC9885" "tan back"
     "#D83A46" "red face"
     "#FAD50C" "yellow wing bar"
     "#20252D" "black wing"
     "#BDBBAD" "white belly"], ...
    "Giles Laurent", "CC BY-SA 4.0");

B = addbird(B, "mandarin", "Mandarin duck", "Aix galericulata", "Asia", ...
    ["#B5694D" "orange ruff"
     "#D4D8E2" "white belly"
     "#655653" "hen grey-brown"
     "#4F4A3C" "dark breast"
     "#CD4769" "coral bill"], ...
    "Francis C. Franklin", "CC BY-SA 3.0");

B = addbird(B, "pheasant", "Golden pheasant", "Chrysolophus pictus", "Asia", ...
    ["#BE351B" "scarlet breast"
     "#F1A707" "golden rump"
     "#2C3570" "royal blue wing"
     "#D9711D" "orange cape"
     "#325385" "teal mantle"], ...
    "Jmhullot", "CC BY 3.0");

B = addbird(B, "peacock", "Indian peafowl", "Pavo cristatus", "Asia", ...
    ["#0E56BD" "royal blue neck"
     "#4D7D44" "train green"
     "#92907C" "barred wing"
     "#062E50" "deep blue body"
     "#C48D53" "rufous primaries"], ...
    "Kandukuru Nagarjun", "CC BY 2.0");

B = addbird(B, "roller", "Lilac-breasted roller", "Coracias caudatus", "Africa", ...
    ["#1B9AAB" "turquoise belly"
     "#D5A3B2" "lilac breast"
     "#2D6DB3" "ultramarine wing"
     "#AD7B56" "rufous back"
     "#6A866A" "green crown"], ...
    "Giles Laurent", "CC BY-SA 4.0");

B = addbird(B, "bee-eater", "Southern carmine bee-eater", "Merops nubicoides", "Africa", ...
    ["#AF4E3E" "carmine body"
     "#E7585E" "pink throat"
     "#346C77" "teal crown"
     "#0A0D11" "black mask"
     "#8DBEE7" "habitat sky"], ...
    "Bernard Dupont", "CC BY-SA 2.0");

B = addbird(B, "crane", "Grey crowned crane", "Balearica regulorum", "Africa", ...
    ["#6E6C7C" "slate grey"
     "#532F2B" "chestnut"
     "#DFBD95" "straw wing"
     "#AB8058" "golden crown"
     "#7D1C13" "red wattle"], ...
    "Charles J. Sharp", "CC BY-SA 4.0");

B = addbird(B, "cardinal", "Northern cardinal", "Cardinalis cardinalis", "North America", ...
    ["#C6381A" "body red"
     "#D2553A" "crest red"
     "#754538" "tail red-brown"
     "#0D0100" "black mask"
     "#EE4943" "coral bill"], ...
    "Rhododendrites", "CC BY-SA 4.0");

B = addbird(B, "bluejay", "Blue jay", "Cyanocitta cristata", "North America", ...
    ["#41668F" "blue back"
     "#0E7CBE" "sky blue wing bars"
     "#A7AAA1" "white belly"
     "#2D2E32" "black necklace"
     "#98A0A3" "grey face"], ...
    "Rhododendrites", "CC BY-SA 4.0");

B = addbird(B, "bunting", "Painted bunting", "Passerina ciris", "North America", ...
    ["#D34A40" "red breast"
     "#1149AB" "blue head"
     "#79AC4F" "lime back"
     "#6A7F66" "olive wing"
     "#8C8F57" "habitat sage"], ...
    "Dakota L.", "CC BY 4.0");

B = addbird(B, "macaw", "Scarlet macaw", "Ara macao", "North America/South America", ...
    ["#D44B2C" "scarlet body"
     "#E9B50C" "yellow coverts"
     "#2B417C" "blue flight feathers"
     "#D65C3D" "orange tail"
     "#4E5636" "habitat green"], ...
    "Charles J. Sharp", "CC BY-SA 4.0");

B = addbird(B, "toucan", "Toco toucan", "Ramphastos toco", "South America", ...
    ["#1A1B1B" "black body"
     "#FEBC12" "orange bill"
     "#E0DFCD" "white bib"
     "#D3150E" "scarlet bill edge"
     "#6271BB" "blue eye ring"], ...
    "Giles Laurent", "CC BY-SA 4.0");

B = addbird(B, "cockrock", "Andean cock-of-the-rock", "Rupicola peruvianus", "South America", ...
    ["#F27D27" "orange crest"
     "#7A262D" "red-orange body"
     "#0A0514" "black wing"
     "#66666B" "grey tertials"
     "#82A23C" "habitat green"], ...
    "Charles J. Sharp", "CC BY-SA 4.0");

B = addbird(B, "lorikeet", "Rainbow lorikeet", "Trichoglossus moluccanus", "Oceania", ...
    ["#5B7122" "green wing"
     "#B97926" "orange breast"
     "#686994" "blue head"
     "#E4DD2D" "yellow nape"
     "#1D191B" "navy belly"], ...
    "Charles J. Sharp", "CC BY-SA 4.0");

B = addbird(B, "gouldian", "Gouldian finch", "Erythrura gouldiae", "Oceania", ...
    ["#FABD09" "yellow belly"
     "#7957C4" "purple breast"
     "#739440" "green back"
     "#E53B22" "red face"
     "#4DB8B1" "turquoise rump"], ...
    "Martybugs", "CC BY-SA 3.0");

B = addbird(B, "fairywren", "Superb fairywren", "Malurus cyaneus", "Oceania", ...
    ["#070401" "black mask"
     "#BAD4DF" "sky blue cap"
     "#32315E" "navy breast"
     "#B1A590" "grey-white belly"
     "#AE906A" "habitat tan"], ...
    "JJ Harrison", "CC BY-SA 4.0");

B = addbird(B, "hihi", "Hihi", "Notiomystis cincta", "Oceania", ...
    ["#0D0A18" "black head"
     "#D6BA08" "yellow shoulder"
     "#63643D" "olive-buff belly"
     "#72737A" "blue-grey tail"
     "#F8FEFF" "white ear tuft"], ...
    "Charles J. Sharp", "CC BY-SA 4.0");

B = addbird(B, "kaka", "New Zealand kaka", "Nestor meridionalis", "Oceania", ...
    ["#5A2727" "olive-brown body"
     "#CF4334" "scarlet underwing"
     "#695851" "grey-brown wing"
     "#A49CA4" "grey crown"
     "#5E844E" "habitat green"], ...
    "Kate Macbeth", "CC BY-SA 4.0");

% ---- BIRDS END ----
end

function B = addbird(B, short, name, sci, continents, colours, photographer, licence)
% Check one bird block and append it to the list.
if ~isequal(size(colours), [5 2])
    error("birdmap:badBird", ...
        "birdmap.m, bird ""%s"": give exactly 5 colours, each as ""#RRGGBB"" ""label"".", short);
end
hex = upper(strtrim(colours(:, 1)))';
bad = cellfun(@isempty, regexp(cellstr(hex), '^#[0-9A-F]{6}$', 'once'));
if any(bad)
    error("birdmap:badHex", "birdmap.m, bird ""%s"": bad colour ""%s"" (use #RRGGBB).", ...
        short, hex(find(bad, 1)));
end
if ~isempty(B) && any(normkey([B.Short]) == normkey(short))
    error("birdmap:duplicate", "birdmap.m: short name ""%s"" is used twice.", short);
end
s = struct( ...
    'Short', short, ...
    'Name', name, ...
    'Scientific', sci, ...
    'Continents', strtrim(split(continents, "/"))', ...
    'Labels', strtrim(colours(:, 2))', ...
    'Hex', hex, ...
    'Photo', short + ".jpg", ...
    'Credit', photographer + ", " + licence + ", Wikimedia Commons");
if isempty(B)
    B = s;
else
    B(end+1) = s;
end
end

% =========================================================================
function birds = birddata()
% Build the bird list once; MATLAB clears the cache when this file is saved.
persistent cache
if isempty(cache)
    cache = birdlist();
end
birds = cache;
end

function rgb = hex2rgb(hex)
hex = erase(string(hex(:)), "#");
rgb = [hex2dec(extractBetween(hex, 1, 2)), ...
       hex2dec(extractBetween(hex, 3, 4)), ...
       hex2dec(extractBetween(hex, 5, 6))] / 255;
end

function bg = bgcolor(b)
if isnumeric(b) && numel(b) == 3
    bg = reshape(double(b), 1, 3);
    if any(bg > 1), bg = bg / 255; end
elseif any(strcmpi(string(b), ["white", "w"]))
    bg = [1 1 1];
elseif any(strcmpi(string(b), ["black", "k"]))
    bg = [0 0 0];
else
    error("birdmap:badBackground", ...
        "Background must be ""white"", ""black"" or an RGB triplet.");
end
end

function r = contrast(rgb, bg)
% WCAG contrast ratio between each row of rgb and the background colour
L = @(c) linearize(c) * [0.2126; 0.7152; 0.0722];
a = L(rgb); b = L(bg);
r = (max(a, b) + 0.05) ./ (min(a, b) + 0.05);
end

function c = linearize(c)
low = c <= 0.04045;
c(low) = c(low) / 12.92;
c(~low) = ((c(~low) + 0.055) / 1.055) .^ 2.4;
end

function k = normkey(s)
% case- and separator-insensitive key: "Great Tit" == "great_tit" == "greattit"
k = lower(regexprep(string(s), "[^a-zA-Z]", ""));
end
