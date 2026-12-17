%% birdmap examples
% Two examples each for bar charts, contour plots, colormaps and line plots,
% every one with a different bird. Run the whole script or one section at a
% time (Ctrl+Enter). Birds are given by their short name, see birdmap().
%
% Rule of thumb:
%   birdmap(bird)       5 distinct key colours -> bars, lines, categories
%   birdmap(bird, N)    N <= 5: the N most dominant key colours
%                       N >  5: smooth dark -> light map -> contour, surf, imagesc

[X, Y] = meshgrid(linspace(-3, 3, 120));
Z = peaks(X, Y);
t = linspace(0, 10, 200)';

%% 1  Bar charts - one distinct colour per series (no gradient)
data = [4 6 3 5; 5 3 6 4; 2 5 4 6];          % 3 groups x 4 series

figure('Name', 'Bar charts');
tiledlayout(1, 2, 'TileSpacing', 'compact');

% grouped: set the colours of the bar series directly
nexttile
b = bar(data);
C = birdmap("gouldian", numel(b));      % the 4 most dominant colours
for k = 1:numel(b)
    b(k).FaceColor = C(k, :);
end
ylim([0 9])                             % room for the legend
legend("Series " + (1:numel(b)), 'Location', 'northwest', 'NumColumns', 2)
xticklabels(["Test A", "Test B", "Test C"])
title('Grouped  -  Gouldian finch')

% stacked: colororder hands the colours to the series automatically
nexttile
bar(data, 'stacked');
colororder(gca, birdmap("bunting"));
xlim([0.4 3.6]); ylim([0 25])
legend("Series " + (1:size(data, 2)), 'Location', 'northwest', 'NumColumns', 2)
xticklabels(["Test A", "Test B", "Test C"])
title('Stacked  -  Painted bunting')

%% 2  Contour plots - a few ordered steps from dark to light
figure('Name', 'Contour plots');
tiledlayout(1, 2, 'TileSpacing', 'compact');

nexttile
nLevels = 8;
contourf(X, Y, Z, nLevels);
colormap(gca, birdmap("fairywren", nLevels));
colorbar
title('8 levels  -  Superb fairywren')

nexttile
nLevels = 12;
contourf(X, Y, Z, nLevels, 'LineColor', 'none');
colormap(gca, birdmap("kingfisher", nLevels));
colorbar
title('12 levels  -  Common kingfisher')

%% 3  Colormaps - smooth gradient for surfaces and images
figure('Name', 'Colormaps');
tiledlayout(1, 2, 'TileSpacing', 'compact');

nexttile
surf(X, Y, Z, 'EdgeColor', 'none');
colormap(gca, birdmap("pheasant", 256));
colorbar
title('surf  -  Golden pheasant')

nexttile
imagesc(Z); axis image
colormap(gca, birdmap("roller", 256, Reverse=true));   % light -> dark
colorbar
title('imagesc, reversed  -  Lilac-breasted roller')

%% 4  Line plots - line colours picked automatically from the palette
% Background="white" drops key colours that would be hard to see on a white
% axes (e.g. the toucan's white bib). colororder then gives every line the
% next colour; with more lines than colours MATLAB starts over.
% Set colororder AFTER plot: plot() without "hold on" resets the axes.
figure('Name', 'Line plots');
tiledlayout(1, 2, 'TileSpacing', 'compact');

nexttile
C = birdmap("toucan", Background="white");    % 4 of 5 colours remain
hold on
for k = 1:size(C, 1)
    plot(t, sin(t + k/2) .* exp(-t/(4 + k)), 'LineWidth', 2);
end
hold off
colororder(gca, C);
legend("k = " + (1:size(C, 1)))
title('Damped oscillations  -  Toco toucan')

nexttile
plot(t, [sqrt(t), log1p(t), t/4], 'LineWidth', 2);
colororder(gca, birdmap("goldfinch", 3, Background="white"));
legend(["sqrt", "log", "linear"], 'Location', 'northwest')
title('3 lines  -  European goldfinch')
