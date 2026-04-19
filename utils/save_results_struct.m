function save_results_struct(result, dataDir)
%SAVE_RESULTS_STRUCT Persist one case result as MAT for later aggregation.

if ~exist(dataDir, 'dir')
    mkdir(dataDir);
end

save(fullfile(dataDir, 'result.mat'), 'result');
end
