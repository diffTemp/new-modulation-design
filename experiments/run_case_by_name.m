function result = run_case_by_name(caseName)
%RUN_CASE_BY_NAME Run one simulation case end-to-end.

rootDir = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootDir));

spec = build_signal_spec(caseName);
dirs = make_output_dirs(spec.output_root, spec.name);

[xPre, genMeta] = generate_case_signal(spec);
yPost = apply_tx_filter(xPre, spec.filter_cfg, spec.sample_rate_hz);

[fWelchPre, pWelchPreLin, pWelchPreDb] = compute_psd_welch(xPre, spec.sample_rate_hz);
[fWelchPost, pWelchPostLin, pWelchPostDb] = compute_psd_welch(yPost, spec.sample_rate_hz);
[fFftPre, pFftPreLin, pFftPreDb] = compute_psd_fft(xPre, spec.sample_rate_hz);
[fFftPost, pFftPostLin, pFftPostDb] = compute_psd_fft(yPost, spec.sample_rate_hz);

[fWinPre, winPreLin, winPreDb] = compute_window_power_1mhz(fWelchPre, pWelchPreLin);
[fWinPost, winPostLin, winPostDb] = compute_window_power_1mhz(fWelchPost, pWelchPostLin);
mask = get_mask_template(spec.mask_name, fWinPre);

singlePaprPreDb = compute_papr(xPre);
singlePaprPostDb = compute_papr(yPost);

paprSamplesPreDb = zeros(spec.ccdf_realizations, 1);
paprSamplesPostDb = zeros(spec.ccdf_realizations, 1);

for r = 1:spec.ccdf_realizations
    specR = apply_realization_variation(spec, r);
    xR = generate_case_signal(specR);
    if iscell(xR)
        xR = xR{1};
    end
    if isstruct(xR)
        error('Unexpected structured output while collecting CCDF.');
    end
    yR = apply_tx_filter(xR, spec.filter_cfg, spec.sample_rate_hz);
    paprSamplesPreDb(r) = compute_papr(xR);
    paprSamplesPostDb(r) = compute_papr(yR);
end

zGridDb = linspace(floor(min([paprSamplesPreDb; paprSamplesPostDb])) - 1, ...
                   ceil(max([paprSamplesPreDb; paprSamplesPostDb])) + 1, 250);
[zGridDb, ccdfPre] = compute_ccdf(paprSamplesPreDb, zGridDb);
[~, ccdfPost] = compute_ccdf(paprSamplesPostDb, zGridDb);

preWelch = struct('freq_hz', fWelchPre, 'psd_linear', pWelchPreLin, 'psd_db', pWelchPreDb);
postWelch = struct('freq_hz', fWelchPost, 'psd_linear', pWelchPostLin, 'psd_db', pWelchPostDb);
preFft = struct('freq_hz', fFftPre, 'psd_linear', pFftPreLin, 'psd_db', pFftPreDb);
postFft = struct('freq_hz', fFftPost, 'psd_linear', pFftPostLin, 'psd_db', pFftPostDb);

preWin = buildWindowStruct(fWinPre, winPreLin, winPreDb, mask.level_db);
postWin = buildWindowStruct(fWinPost, winPostLin, winPostDb, mask.level_db);

plot_waveform(xPre, spec.sample_rate_hz, fullfile(dirs.figures, 'waveform_pre.png'), sprintf('%s Waveform', spec.name));
plot_psd(preWelch, postWelch, preFft, postFft, fullfile(dirs.figures, 'psd_compare.png'), sprintf('%s PSD', spec.name));
plot_window_power(preWin, postWin, mask, fullfile(dirs.figures, 'window_power_compare.png'), sprintf('%s Window Power', spec.name));
plot_papr_ccdf(singlePaprPreDb, singlePaprPostDb, zGridDb, ccdfPre, ccdfPost, fullfile(dirs.figures, 'papr_ccdf.png'), sprintf('%s PAPR', spec.name));

result = struct();
result.spec = spec;
result.output_dirs = dirs;
result.generation_meta = genMeta;
result.pre.waveform = xPre;
result.post.waveform = yPost;
result.pre.psd_welch = preWelch;
result.post.psd_welch = postWelch;
result.pre.psd_fft = preFft;
result.post.psd_fft = postFft;
result.pre.window_power = preWin;
result.post.window_power = postWin;
result.mask = mask;
result.pre.single_papr_db = singlePaprPreDb;
result.post.single_papr_db = singlePaprPostDb;
result.pre.papr_samples_db = paprSamplesPreDb;
result.post.papr_samples_db = paprSamplesPostDb;
result.ccdf.z_grid_db = zGridDb;
result.ccdf.pre = ccdfPre;
result.ccdf.post = ccdfPost;
result.pre.psd_symmetry_rmse_db = estimateSymmetryRmse(preWelch.freq_hz, preWelch.psd_db);
result.post.psd_symmetry_rmse_db = estimateSymmetryRmse(postWelch.freq_hz, postWelch.psd_db);
result.notes = spec.expected_notes;

save_results_struct(result, dirs.data);
end

function out = buildWindowStruct(freqHz, powerLin, powerDb, maskDb)
out = struct();
out.freq_hz = freqHz;
out.power_linear = powerLin;
out.power_db = powerDb;
out.delta_db = powerDb - maskDb;
out.max_power_db = max(powerDb);
out.mask_rmse_db = sqrt(mean((powerDb - maskDb).^2));
end

function rmseDb = estimateSymmetryRmse(freqHz, psdDb)
positive = freqHz > 0;
negative = freqHz < 0;
posDb = psdDb(positive);
negDb = flipud(psdDb(negative));
numCompare = min(numel(posDb), numel(negDb));

if numCompare == 0
    rmseDb = NaN;
    return;
end

rmseDb = sqrt(mean((posDb(1:numCompare) - negDb(1:numCompare)).^2));
end
