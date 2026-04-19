function summary = run_compare_all(results)
%RUN_COMPARE_ALL Aggregate per-case results and create comparison plots.

rootDir = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootDir));

caseNames = get_signal_case('list');

if nargin < 1 || isempty(results)
    results = cell(1, numel(caseNames));
    for k = 1:numel(caseNames)
        dataPath = fullfile(rootDir, 'outputs', char(caseNames(k)), 'data', 'result.mat');
        loaded = load(dataPath, 'result');
        results{k} = loaded.result;
    end
end

compareDir = fullfile(rootDir, 'outputs', 'compare_all');
if ~exist(compareDir, 'dir')
    mkdir(compareDir);
end

plotPsdCompare(results, fullfile(compareDir, 'compare_psd_post.png'));
plotWindowCompare(results, fullfile(compareDir, 'compare_window_power_post.png'));
plotPaprCompare(results, fullfile(compareDir, 'compare_single_papr.png'));
plotCcdfCompare(results, fullfile(compareDir, 'compare_ccdf_post.png'));

summary = struct();
summary.case_names = caseNames;
summary.window_peak_sparse_lower_than_regular = ...
    results{2}.post.window_power.max_power_db < results{1}.post.window_power.max_power_db;

maskRmse = cellfun(@(r) r.post.window_power.mask_rmse_db, results);
[~, idxBestMaskFit] = min(maskRmse);
summary.best_mask_fit_case = results{idxBestMaskFit}.spec.name;

paprChanges = cellfun(@(r) abs(r.post.single_papr_db - r.pre.single_papr_db), results);
summary.any_filter_changes_papr = any(paprChanges > 0.1);
summary.altboc_is_symmetric = results{4}.post.psd_symmetry_rmse_db < 1.0;
summary.altboc_pre_papr_lower_than_regular = ...
    results{4}.pre.single_papr_db < results{1}.pre.single_papr_db;

save(fullfile(compareDir, 'compare_summary.mat'), 'summary');
end

function plotPsdCompare(results, savePath)
fig = figure('Visible', 'off', 'Color', 'w');
hold on;
for k = 1:numel(results)
    plot(results{k}.post.psd_welch.freq_hz ./ 1e6, results{k}.post.psd_welch.psd_db, ...
        'LineWidth', 1.1, 'DisplayName', results{k}.spec.name);
end
grid on;
xlabel('Frequency Offset (MHz)');
ylabel('PSD (dB)');
legend('Location', 'best');
title('Post-Filter PSD Comparison', 'Interpreter', 'none');
saveas(fig, savePath);
close(fig);
end

function plotWindowCompare(results, savePath)
fig = figure('Visible', 'off', 'Color', 'w');
hold on;
for k = 1:numel(results)
    plot(results{k}.post.window_power.freq_hz ./ 1e6, results{k}.post.window_power.power_db, ...
        'LineWidth', 1.1, 'DisplayName', results{k}.spec.name);
end
plot(results{1}.mask.freq_hz ./ 1e6, results{1}.mask.level_db, 'k--', 'LineWidth', 1.2, 'DisplayName', 'mask');
grid on;
xlabel('Frequency Offset (MHz)');
ylabel('1 MHz Window Power (dB)');
legend('Location', 'best');
title('Post-Filter 1 MHz Sliding Power Comparison', 'Interpreter', 'none');
saveas(fig, savePath);
close(fig);
end

function plotPaprCompare(results, savePath)
fig = figure('Visible', 'off', 'Color', 'w');
vals = cellfun(@(r) [r.pre.single_papr_db, r.post.single_papr_db], results, 'UniformOutput', false);
vals = vertcat(vals{:});
bar(vals);
grid on;
xticklabels(cellfun(@(r) char(r.spec.name), results, 'UniformOutput', false));
xtickangle(20);
ylabel('PAPR (dB)');
legend({'Pre Filter', 'Post Filter'}, 'Location', 'best');
title('Single-Frame PAPR Comparison', 'Interpreter', 'none');
saveas(fig, savePath);
close(fig);
end

function plotCcdfCompare(results, savePath)
fig = figure('Visible', 'off', 'Color', 'w');
hold on;
for k = 1:numel(results)
    semilogy(results{k}.ccdf.z_grid_db, max(results{k}.ccdf.post, eps), ...
        'LineWidth', 1.1, 'DisplayName', results{k}.spec.name);
end
grid on;
xlabel('PAPR Threshold (dB)');
ylabel('CCDF');
legend('Location', 'southwest');
title('Post-Filter PAPR CCDF Comparison', 'Interpreter', 'none');
saveas(fig, savePath);
close(fig);
end
