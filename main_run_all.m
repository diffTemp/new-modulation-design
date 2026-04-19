function runSummary = main_run_all()
%MAIN_RUN_ALL Execute all v1 cases after passing checks.

rootDir = fileparts(mfilename('fullpath'));
addpath(genpath(rootDir));

checkSummary = main_check_all();
if ~checkSummary.all_passed
    error('Checks did not pass. Aborting execution.');
end

fprintf('Running all simulation cases...\n');

results = cell(1, 4);
results{1} = run_case_equal_regular_mc();
results{2} = run_case_sparse_equal_mc();
results{3} = run_case_sparse_weighted_mc();
results{4} = run_case_altboc_like();

compareSummary = run_compare_all(results);

runSummary = struct();
runSummary.checks = checkSummary;
runSummary.results = results;
runSummary.compare_summary = compareSummary;

fprintf('Completed all cases.\n');
fprintf('  sparse window peak lower than regular: %d\n', compareSummary.window_peak_sparse_lower_than_regular);
fprintf('  best mask fit case: %s\n', compareSummary.best_mask_fit_case);
fprintf('  any filter changes PAPR: %d\n', compareSummary.any_filter_changes_papr);
fprintf('  AltBOC-like symmetric enough: %d\n', compareSummary.altboc_is_symmetric);
fprintf('  AltBOC-like pre-filter PAPR lower than regular: %d\n', compareSummary.altboc_pre_papr_lower_than_regular);
end
