function dirs = make_output_dirs(rootDir, caseName)
%MAKE_OUTPUT_DIRS Create standard output folders for a case.

caseDir = fullfile(rootDir, char(caseName));
dirs = struct();
dirs.root = rootDir;
dirs.case = caseDir;
dirs.figures = fullfile(caseDir, 'figures');
dirs.data = fullfile(caseDir, 'data');

if ~exist(rootDir, 'dir')
    mkdir(rootDir);
end
if ~exist(caseDir, 'dir')
    mkdir(caseDir);
end
if ~exist(dirs.figures, 'dir')
    mkdir(dirs.figures);
end
if ~exist(dirs.data, 'dir')
    mkdir(dirs.data);
end
end
