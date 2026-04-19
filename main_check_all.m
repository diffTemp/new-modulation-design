function checkSummary = main_check_all()
%MAIN_CHECK_ALL Run structural and numerical checks before full execution.

rootDir = fileparts(mfilename('fullpath'));
addpath(genpath(rootDir));

caseNames = get_signal_case('list');
checkSummary = struct();
checkSummary.case_names = caseNames;
checkSummary.case_checks = repmat(struct('case_name', "", 'mean_power', NaN, 'length_ok', false, ...
    'window_length_ok', false, 'papr_finite', false, 'filter_changes_signal', false, ...
    'sample_rate_integer_multiple', false), 1, numel(caseNames));

fprintf('Running MATLAB platform checks...\n');

paprConst = compute_papr(ones(1, 2048));
if abs(paprConst) > 1e-9
    error('compute_papr constant-signal sanity check failed: %.6f dB', paprConst);
end

for k = 1:numel(caseNames)
    spec = build_signal_spec(caseNames(k));
    [x, meta] = generate_case_signal(spec);
    y = apply_tx_filter(x, spec.filter_cfg, spec.sample_rate_hz);

    [fHz, pLin, ~] = compute_psd_welch(x, spec.sample_rate_hz);
    [fWin, pWinLin, ~] = compute_window_power_1mhz(fHz, pLin);

    caseCheck = struct();
    caseCheck.case_name = spec.name;
    caseCheck.mean_power = mean(abs(x).^2);
    caseCheck.length_ok = numel(x) == spec.num_samples;
    caseCheck.window_length_ok = numel(fWin) == numel(fHz) && numel(pWinLin) == numel(fHz);
    caseCheck.papr_finite = isfinite(compute_papr(x));
    caseCheck.filter_changes_signal = max(abs(y - x)) > 1e-6;
    caseCheck.sample_rate_integer_multiple = abs(spec.samples_per_chip - (spec.sample_rate_hz / spec.code_rate_hz)) < 1e-9;

    if ~caseCheck.length_ok
        error('Length check failed for case %s.', spec.name);
    end
    if abs(caseCheck.mean_power - 1) > 1e-8
        error('Normalization check failed for case %s.', spec.name);
    end
    if ~caseCheck.window_length_ok
        error('Sliding window output length mismatch for case %s.', spec.name);
    end
    if ~caseCheck.papr_finite
        error('PAPR is not finite for case %s.', spec.name);
    end
    if ~caseCheck.filter_changes_signal
        error('Filter has no effect for case %s.', spec.name);
    end
    if ~caseCheck.sample_rate_integer_multiple
        error('sample_rate/code_rate is not an integer for case %s.', spec.name);
    end
    if isfield(spec, 'signal_family') && spec.signal_family == "altboc_icd"
        if ~meta.icd_validation.all_passed
            error('ICD primary-code validation failed for case %s.', spec.name);
        end
    end

    fprintf('  [OK] %s\n', spec.name);
    checkSummary.case_checks(k) = caseCheck;
end

checkSummary.all_passed = true;
fprintf('All checks passed.\n');
end
