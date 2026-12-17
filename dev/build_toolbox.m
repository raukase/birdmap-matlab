function mltbx = build_toolbox(version)
%BUILD_TOOLBOX Package birdmap as a MATLAB toolbox (.mltbx).
%
%   BUILD_TOOLBOX("1.0.0") copies the files users need into build/birdmap,
%   writes a toolbox project file for them and packages
%   build/birdmap-1.0.0.mltbx. Attach that file to the GitHub release with
%   the same version (tag v1.0.0) when you create the release.
%
%   From the repository folder:
%       matlab -batch "addpath dev; build_toolbox('1.0.0')"
%
%   The project file is generated here, so no Toolbox Packaging dialog is
%   needed (R2022b has no scripted alternative). Keep the GUID below
%   unchanged: MATLAB uses it to recognise updates of the same toolbox.

arguments
    version (1,1) string {mustBeVersion}
end

repo  = fileparts(fileparts(mfilename("fullpath")));
build = fullfile(repo, "build");
stage = fullfile(build, "birdmap");

% ---- fresh staging folder with only what users need ----------------------
if isfolder(stage)
    rmdir(stage, "s");
end
mkdir(stage);
files = ["birdmap.m" "birdmap_examples.m" "LICENSE" "README.md"];
for f = files
    copyfile(fullfile(repo, f), fullfile(stage, f));
end

% ---- project file --------------------------------------------------------
prj   = fullfile(build, "birdmap.prj");
mltbx = fullfile(build, "birdmap-" + version + ".mltbx");
shot  = fullfile(repo, "docs", "examples", "hero.png");

summary = "Colour palettes from the plumage of real birds, for colororder and colormap.";
description = "birdmap gives you colour palettes taken from the plumage of " + ...
    "22 birds from all continents. Every bird has 5 key colours for bars and " + ...
    "lines, and a smooth dark-to-light map for surf, imagesc and contourf. " + ...
    "One file, no other toolboxes needed. Type birdmap() to list the birds " + ...
    "and run birdmap_examples to see them in plots.";

rootFiles = join("<file>" + fullfile(stage, files) + "</file>", newline);

xml = [
"<deployment-project plugin=""plugin.toolbox"" plugin-version=""1.0"">"
"  <configuration file=""" + prj + """ location=""" + build + """ name=""birdmap"" target=""target.toolbox"" target-name=""Package Toolbox"">"
"    <param.appname>birdmap</param.appname>"
"    <param.authnamewatermark>raukase</param.authnamewatermark>"
"    <param.email />"
"    <param.company />"
"    <param.summary>" + summary + "</param.summary>"
"    <param.description>" + description + "</param.description>"
"    <param.screenshot>" + shot + "</param.screenshot>"
"    <param.version>" + version + "</param.version>"
"    <param.output>" + mltbx + "</param.output>"
"    <param.products.name />"
"    <param.products.id />"
"    <param.products.version />"
"    <param.platforms />"
"    <param.guid>3f6c2a9e-7d41-4b8a-9c15-b1d2e8a4f707</param.guid>"
"    <param.exclude.filters />"
"    <param.exclude.pcodedmfiles>true</param.exclude.pcodedmfiles>"
"    <param.examples />"
"    <param.demosxml />"
"    <param.apps />"
"    <param.registered.apps />"
"    <param.docs />"
"    <param.getting.started.guide />"
"    <param.matlabpath.excludes />"
"    <param.javaclasspath.excludes />"
"    <param.exported.on.package>false</param.exported.on.package>"
"    <param.required.addons />"
"    <param.matlab.project.id />"
"    <param.matlab.project.name />"
"    <param.release.start>R2021a</param.release.start>"
"    <param.release.end>latest</param.release.end>"
"    <param.release.current.only>false</param.release.current.only>"
"    <param.compatiblity.windows>true</param.compatiblity.windows>"
"    <param.compatiblity.macos>true</param.compatiblity.macos>"
"    <param.compatiblity.linux>true</param.compatiblity.linux>"
"    <param.compatiblity.matlabonline>true</param.compatiblity.matlabonline>"
"    <param.installation.map />"
"    <param.additional.sw.names />"
"    <param.additional.sw.licenses />"
"    <param.additional.sw.win.url />"
"    <param.additional.sw.mac.url />"
"    <param.additional.sw.linux.url />"
"    <unset>"
"      <param.email />"
"      <param.company />"
"      <param.products.name />"
"      <param.products.id />"
"      <param.products.version />"
"      <param.platforms />"
"      <param.exclude.filters />"
"      <param.exclude.pcodedmfiles />"
"      <param.examples />"
"      <param.demosxml />"
"      <param.apps />"
"      <param.registered.apps />"
"      <param.docs />"
"      <param.getting.started.guide />"
"      <param.matlabpath.excludes />"
"      <param.javaclasspath.excludes />"
"      <param.exported.on.package />"
"      <param.required.addons />"
"      <param.matlab.project.id />"
"      <param.matlab.project.name />"
"      <param.release.current.only />"
"      <param.compatiblity.windows />"
"      <param.compatiblity.macos />"
"      <param.compatiblity.linux />"
"      <param.compatiblity.matlabonline />"
"      <param.installation.map />"
"      <param.additional.sw.names />"
"      <param.additional.sw.licenses />"
"      <param.additional.sw.win.url />"
"      <param.additional.sw.mac.url />"
"      <param.additional.sw.linux.url />"
"    </unset>"
"    <fileset.rootdir>"
"      <file>" + stage + "</file>"
"    </fileset.rootdir>"
"    <fileset.rootfiles>"
rootFiles
"    </fileset.rootfiles>"
"    <fileset.depfun.included />"
"    <fileset.depfun.excluded />"
"    <fileset.package />"
"    <build-deliverables>"
"      <file location=""" + build + """ name=""" + "birdmap-" + version + ".mltbx" + """ optional=""false"">" + mltbx + "</file>"
"    </build-deliverables>"
"    <workflow />"
"    <matlab>"
"      <root>" + matlabroot + "</root>"
"      <toolboxes />"
"    </matlab>"
"  </configuration>"
"</deployment-project>"
];

writelines(xml, prj);

% ---- package -------------------------------------------------------------
if isfile(mltbx)
    delete(mltbx);
end
matlab.addons.toolbox.packageToolbox(prj, mltbx);
fprintf("Built %s\n", mltbx);
end

function mustBeVersion(v)
% File Exchange only understands plain numbers like 1.0.0 (no "v", no "-beta").
if isempty(regexp(v, "^\d+(\.\d+){0,3}$", "once"))
    error("build_toolbox:version", ...
        "Version must look like 1.0.0 (no leading v, no labels), got ""%s"".", v);
end
end
